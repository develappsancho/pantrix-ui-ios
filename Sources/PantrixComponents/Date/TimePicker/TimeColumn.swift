import PantrixFoundation
import SwiftUI

/// A column of a time picker: its name over it, and its values, five rows of them on show and the rest a scroll away,
/// with room above the first and below the last so that each can stand in the middle. The chosen value is scrolled to
/// the middle row when the picker is shown and whenever it changes.
struct TimeColumn: View {
    let part: TimePart
    let look: TimeLook
    let keysAt: FocusState<TimePart?>.Binding
    /// Goes to the column beside this one by a key, and tells whether it is one that does.
    let walkAcross: (KeyEquivalent) -> Bool
    let choose: (PantrixTime) -> Void
    private var around = Surroundings()
    @State private var scroll: ScrollPosition
    @State private var keys = KeysHeld()
    /// The value the keys are on.
    @State private var walked: Int?
    /// The digits typed lately, which the next one is read after.
    @State private var typed = ""

    /// The rows of a column on show.
    static let rows: CGFloat = 5
    /// How tall a column's name is, as a share of a row.
    static let nameShare: CGFloat = 0.75

    init(
        part: TimePart,
        look: TimeLook,
        keysAt: FocusState<TimePart?>.Binding,
        walkAcross: @escaping (KeyEquivalent) -> Bool,
        choose: @escaping (PantrixTime) -> Void
    ) {
        self.part = part
        self.look = look
        self.keysAt = keysAt
        self.walkAcross = walkAcross
        self.choose = choose
        let columns = look.columns
        let place = (columns.chosen(in: part) ?? columns.around(in: part)).flatMap {
            columns.values(of: part).firstIndex(of: $0)
        }
        // With nothing to stand at, the first value is in the top row.
        _scroll = State(initialValue: ScrollPosition(y: CGFloat(place ?? 2) * look.row))
    }

    var body: some View {
        let theme = around.theme
        let (row, paint) = (look.row, look.paint)
        let values = columns.values(of: part)
        let chosen = columns.chosen(in: part)
        let stop = stop(among: values)
        VStack(spacing: 0) {
            PantrixText(
                theme.strings.name(of: part),
                style: theme.typography.footnote,
                color: around.isEnabled ? paint.heading : paint.disabled,
                maxLines: 1,
                role: .label
            )
            .fixedSize()
            .frame(height: row * Self.nameShare)
            .padding(.bottom, look.style.gap)
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(values, id: \.self) { value in
                        ValueCell(
                            written: theme.strings.written(value, in: part, is24Hour: columns.is24Hour),
                            said: theme.strings.said(value, in: part, is24Hour: columns.is24Hour),
                            isChosen: value == chosen,
                            isChoosable: columns.takes(value, in: part),
                            isWalked: keys.isShown && value == stop,
                            look: look,
                            tag: look.tag.map { "\($0).\(part.tagPart)_\(key(of: value))" }
                        ) {
                            pressed(value)
                        }
                    }
                }
                .padding(.vertical, row * 2)
            }
            .scrollPosition($scroll)
            .frame(height: row * Self.rows)
        }
        .frame(width: look.style.columnWidth)
        .focusable(around.isEnabled && stop != nil, interactions: .edit)
        .focused(keysAt, equals: part)
        .focusEffectDisabled()
        // Keys that are typed fast go on from the value the last one came to, though that is not drawn yet.
        .onKeyPress(phases: [.down, .repeat]) { takes($0, from: walked ?? stop) ? .handled : .ignored }
        .onChange(of: keysAt.wrappedValue == part) { _, isHeld in
            keys = KeysHeld(isShown: isHeld && !keys.isByPress)
        }
        .onChange(of: chosen) { _, value in
            walked = nil
            guard let place = value.flatMap(values.firstIndex) else { return }
            withAnimation(theme.motion.animation(theme.motion.normal)) { scroll.scrollTo(y: CGFloat(place) * row) }
        }
        // Digits typed a while ago start nothing: the next one is read alone.
        .task(id: typed) { if !typed.isEmpty, (try? await Task.sleep(for: .seconds(1))) != nil { typed = "" } }
    }

    private var columns: TimeColumns { look.columns }

    private func key(of value: Int) -> String { part == .period ? (value == 0 ? "am" : "pm") : "\(value)" }

    /// The value the keys start on: the chosen one, or the one they were last on, or the one the column stands around,
    /// or the first that can be chosen.
    private func stop(among values: [Int]) -> Int? {
        let open = values.filter { columns.takes($0, in: part) }
        return [columns.chosen(in: part), walked, columns.around(in: part)].compactMap(\.self).first(
            where: open.contains
        )
            ?? open.first
    }

    private func pressed(_ value: Int) {
        keys = KeysHeld(isByPress: keysAt.wrappedValue != part)
        keysAt.wrappedValue = part
        walk(to: value)
    }

    private func walk(to value: Int) {
        walked = value
        if let time = columns.pressed(value, in: part) { choose(time) }
    }

    private func takes(_ press: KeyPress, from stop: Int?) -> Bool {
        if walkAcross(press.key) { return true }
        // A digit typed is the column's, even where it writes none of its values.
        let digit = press.modifiers.isDisjoint(with: [.command, .control, .option]) ? digits(of: press.characters) : ""
        let isDigit = digit.count == 1 && part != .period
        guard let target = isDigit ? self.typed(digit) : columns.walked(press.key, from: stop, in: part) else {
            return isDigit
        }
        keys.isShown = true
        if target != stop || columns.chosen(in: part) == nil { walk(to: target) }
        return true
    }

    /// The value a digit types, read after the one typed just before it where the two write one of the column's values,
    /// and alone where they do not: `1` then `4` is fourteen, and `2` then `5` is five.
    private func typed(_ digit: String) -> Int? {
        let withBefore = typed.count == 1 ? columns.typed(typed + digit, in: part) : nil
        typed = withBefore == nil ? digit : typed + digit
        return withBefore ?? columns.typed(digit, in: part)
    }
}

/// One value of a column: its room, which a press anywhere in chooses it, and the pill in the middle of it.
private struct ValueCell: View {
    let written: String
    let said: String
    let isChosen: Bool
    let isChoosable: Bool
    let isWalked: Bool
    let look: TimeLook
    let tag: String?
    let press: () -> Void
    @State private var isHovered = false
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let (row, style) = (look.row, look.style)
        let ink = look.paint.ink(
            isChosen: isChosen,
            .init(isEnabled: isEnabled, isChoosable: isChoosable, isHovered: isHovered)
        )
        Button(action: press) {
            PantrixText(written, style: theme.typography.label, color: ink.number, maxLines: 1, role: .decorative)
                .fixedSize()
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .frame(width: (style.columnWidth ?? 0) * 0.8, height: style.markHeight)
                    .background { MarkFill(ink: ink, state: state, isWalked: isWalked, shape: theme.shapes.full) }
                    .frame(width: style.columnWidth, height: row)
                    .contentShape(.rect)
            }
        )
        .disabled(!isChoosable)
        .onHover { isHovered = $0 }
        .accessibilityLabel(said)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .pantrixTestTag(tag)
    }
}
