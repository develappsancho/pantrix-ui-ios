import PantrixFoundation
import SwiftUI

/// The days of the week over the month's columns, by their short names. They are for the eye: a day's whole name is
/// said with each day.
struct CalendarWeekdays: View {
    let look: CalendarLook
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        CalendarRows(columns: 7, cell: look.style.cellSize ?? 0, share: Self.share) {
            ForEach(0..<7) { column in
                PantrixText(
                    theme.strings.shortWeekday((look.firstDayOfWeek - 1 + column) % 7 + 1),
                    style: theme.typography.footnote,
                    color: isEnabled ? look.paint.weekday : look.paint.disabled,
                    maxLines: 1,
                    role: .decorative
                )
                .fixedSize()
            }
        }
    }

    /// How tall the row is, as a share of a day's room.
    static let share: CGFloat = 0.75
}

/// The month's six weeks: a day in each place of the month, and nothing before its first day and after its last.
struct CalendarDays: View {
    let look: CalendarLook
    let walk: CalendarWalk
    let month: CalendarMonth
    let bounds: DayBounds
    let choosing: Choosing
    let takesKeysAtOnce: Bool
    let press: (PantrixDate) -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var holdsKeys: Bool
    @State private var keys = KeysHeld()

    /// A place of the six weeks.
    private struct Place: Identifiable {
        let index: Int
        let day: PantrixDate?

        /// A day is itself wherever it stands. An empty place is told from the others by where it is.
        var id: Int { day?.epochDays ?? .min + index }
    }

    private var stop: PantrixDate? {
        month.stop(in: bounds, wanted: [walk.focused, walk.first] + choosing.days + [look.today])
    }

    var body: some View {
        let stop = isEnabled ? stop : nil
        let chosen = ChosenDays(
            choosing,
            first: walk.first,
            pointed: walk.pointed ?? (keys.isShown ? walk.focused : nil)
        )
        let places = month.places(from: look.firstDayOfWeek).enumerated().map(Place.init)
        CalendarRows(columns: 7, cell: look.style.cellSize ?? 0) {
            ForEach(places) { place in
                if let day = place.day {
                    DayCell(
                        day: day,
                        marks: chosen.marks(of: day, column: place.index % 7),
                        isChoosable: bounds.takes(day),
                        isWalked: keys.isShown && day == stop,
                        look: look,
                        walk: walk
                    ) {
                        pressed(day)
                    }
                } else {
                    Color.clear
                }
            }
        }
        .takesKeys(stop != nil, holds: $holdsKeys, keys: $keys) { key in
            stop.map { walked(key, from: lately ?? $0) } ?? false
        }
        .onAppear { if takesKeysAtOnce { holdsKeys = true } }
    }

    /// The day a key came to that is not drawn yet: keys that are typed fast go on from there.
    private var lately: PantrixDate? {
        walk.focused.flatMap { CalendarMonth(of: $0) == walk.shown && bounds.reaches($0) ? $0 : nil }
    }

    private func pressed(_ day: PantrixDate) {
        walk.focused = day
        keys = KeysHeld(isByPress: !holdsKeys)
        holdsKeys = true
        press(day)
    }

    private func walked(_ key: KeyPress, from day: PantrixDate) -> Bool {
        if key.key == .return || key.key == .space {
            if bounds.takes(day) {
                walk.focused = day
                press(day)
            }
            return true
        }
        let target = dayTarget(
            key.key,
            isShifted: key.modifiers.contains(.shift),
            from: day,
            isRightToLeft: look.isRightToLeft,
            firstDayOfWeek: look.firstDayOfWeek
        )
        guard let target = target.map(bounds.nearest) else { return false }
        walk.focused = target
        walk.turn(to: CalendarMonth(of: target), theme.strings)
        return true
    }
}

/// One day: its room, which a press anywhere in chooses it, and the round mark in the middle of it. A band of a stretch
/// runs under its room.
private struct DayCell: View {
    let day: PantrixDate
    let marks: DayMarks
    let isChoosable: Bool
    /// Whether a keyboard's keys are on it.
    let isWalked: Bool
    let look: CalendarLook
    let walk: CalendarWalk
    let press: () -> Void
    private var around = Surroundings()

    init(
        day: PantrixDate,
        marks: DayMarks,
        isChoosable: Bool,
        isWalked: Bool,
        look: CalendarLook,
        walk: CalendarWalk,
        press: @escaping () -> Void
    ) {
        self.day = day
        self.marks = marks
        self.isChoosable = isChoosable
        self.isWalked = isWalked
        self.look = look
        self.walk = walk
        self.press = press
    }

    var body: some View {
        let theme = around.theme
        let ink = look.paint.ink(
            of: marks,
            .init(
                isEnabled: around.isEnabled,
                isChoosable: isChoosable,
                isToday: day == look.today,
                isHovered: walk.pointed == day
            )
        )
        Button(action: press) { Color.clear }
            .buttonStyle(
                PressStyle { room, state in
                    room
                        .background {
                            if marks.isBanded {
                                StretchBand(marks: marks, share: look.style.share, isRightToLeft: look.isRightToLeft)
                                    .fill(ink.band)
                            }
                        }
                        .overlay {
                            MarkInItsRoom(height: look.style.share) {
                                MarkFill(ink: ink, state: state, isWalked: isWalked, shape: .capsule)
                            }
                        }
                        .overlay {
                            // By itself, and not in the mark: in a room too narrow for it, it runs past the mark.
                            PantrixText(
                                theme.strings.number(day.day),
                                style: theme.typography.label,
                                color: ink.number,
                                maxLines: 1,
                                role: .decorative
                            )
                            .fixedSize()
                        }
                        .contentShape(.rect)
                }
            )
            .disabled(!isChoosable)
            .onHover { isOver in
                if isOver { walk.pointed = day } else if walk.pointed == day { walk.pointed = nil }
            }
            .accessibilityLabel(theme.strings.longDate(day: day.day, month: day.month, year: day.year))
            .accessibilityValue(said(in: theme.strings))
            .accessibilityAddTraits(marks.isChosen ? .isSelected : [])
            .pantrixTestTag(look.tag.map { "\($0).Day_\(day.description.replacing("-", with: "_"))" })
    }

    /// The day's place in a stretch, and whether it is today.
    private func said(in strings: PantrixStrings) -> String {
        let places = marks.places.map { place in
            switch place {
            case .start: strings.rangeStart
            case .within: strings.inRange
            case .end: strings.rangeEnd
            }
        }
        return (places + (day == look.today ? [strings.today] : [])).joined(separator: strings.listSeparator)
    }
}

/// The mark of a day or of a year: its fill, the ring of today, and what a pointer, a press and the keys add.
struct MarkFill: View {
    let ink: DatePickerPaint.Ink
    let state: PressState
    let isWalked: Bool
    let shape: PantrixShape
    private var around = Surroundings()

    init(ink: DatePickerPaint.Ink, state: PressState, isWalked: Bool, shape: PantrixShape) {
        self.ink = ink
        self.state = state
        self.isWalked = isWalked
        self.shape = shape
    }

    var body: some View {
        shape.fill(ink.fill)
            // A pointer is drawn in the ink's fill, which can be a colour of its own.
            .overlay { PressCover(state: PressState(isPressed: state.isPressed), ink: ink.number, shape: shape) }
            .edge(ink.ring, width: hairline, in: shape)
            .focusRing(
                isWalked || state.isFocused,
                shape: shape,
                color: around.ring,
                width: around.theme.platform.focusRingWidth
            )
    }
}
