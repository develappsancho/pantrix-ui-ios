import PantrixFoundation
import SwiftUI

/// What a calendar is told besides what it chooses.
struct CalendarOptions {
    let bounds: DayBounds
    let firstDayOfWeek: Int?
    /// The day that is marked as today, or nil for the one it is.
    let today: PantrixDate?
    let style: PantrixDatePickerStyle?
    let colors: PantrixDatePickerColors?
    let tagKey: String?
    /// Whether it takes more width than its own where it is given it.
    var fills = true
    /// Whether it takes the keyboard's keys as it appears: a field's calendar.
    var takesKeysAtOnce = false

    init(
        bounds: DayBounds,
        firstDayOfWeek: Int?,
        today: PantrixDate?,
        style: PantrixDatePickerStyle?,
        colors: PantrixDatePickerColors?,
        tagKey: String?
    ) {
        precondition(
            firstDayOfWeek.map { (1...7).contains($0) } ?? true,
            "A week starts on one of its days, 1 for Monday to 7 for Sunday: \(firstDayOfWeek ?? 0)"
        )
        self.bounds = bounds
        self.firstDayOfWeek = firstDayOfWeek
        self.today = today
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }
}

/// What a calendar's parts are drawn with: one object that all of them point at.
@MainActor
final class CalendarLook {
    let style: PantrixDatePickerStyle
    let paint: DatePickerPaint
    let tag: String?
    let firstDayOfWeek: Int
    let today: PantrixDate
    let isRightToLeft: Bool

    init(
        style: PantrixDatePickerStyle,
        paint: DatePickerPaint,
        tag: String?,
        firstDayOfWeek: Int,
        today: PantrixDate,
        isRightToLeft: Bool
    ) {
        self.style = style
        self.paint = paint
        self.tag = tag
        self.firstDayOfWeek = firstDayOfWeek
        self.today = today
        self.isRightToLeft = isRightToLeft
    }

    /// The tag of a part of the calendar, by its own key.
    func tag(of part: String, _ key: String) -> String? {
        tag.map { "\($0).\(pantrixTestTagOf(part, tagKey: key))" }
    }
}

/// A calendar, whichever it chooses: its title and arrows, and its days or its years.
struct CalendarView: View {
    let choosing: Choosing
    @Kept var options: CalendarOptions

    var body: some View {
        PantrixToday { CalendarPage(choosing: choosing, options: options, today: options.today ?? $0) }
    }
}

private struct CalendarPage: View {
    let choosing: Choosing
    @Kept var options: CalendarOptions
    let today: PantrixDate
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    @State private var walk = CalendarWalk()

    init(choosing: Choosing, options: CalendarOptions, today: PantrixDate) {
        self.choosing = choosing
        self.options = options
        self.today = today
    }

    var body: some View {
        let look = look
        let bounds = options.bounds
        let month = bounds.nearest(to: walk.shown ?? CalendarMonth(of: choosing.days.first ?? today))
        CalendarWidth(own: look.style.width, widest: look.style.widest, fills: options.fills) {
            VStack(spacing: 0) {
                CalendarTitle(look: look, walk: walk, month: month, bounds: bounds) {
                    around.track("DatePicker", "years", tag: look.tag)
                }
                .padding(.bottom, look.style.gap)
                if walk.showsYears {
                    CalendarYears(look: look, walk: walk, month: month, bounds: bounds)
                } else {
                    CalendarWeekdays(look: look)
                    CalendarDays(
                        look: look,
                        walk: walk,
                        month: month,
                        bounds: bounds,
                        choosing: choosing,
                        takesKeysAtOnce: options.takesKeysAtOnce
                    ) {
                        press($0, look.tag)
                    }
                }
            }
            .padding(look.style.padding ?? 0)
        }
        .accessibilityElement(children: .contain)
        .checkContrast("DatePicker") { [isEnabled = around.isEnabled, paint = look.paint] in
            isEnabled ? paint.pairs : []
        }
        .pantrixTestTag(look.tag)
        // A day that was chosen elsewhere and is not on show: the calendar turns to it.
        .onChange(of: choosing.days, initial: true) { _, days in
            if walk.shown == nil {
                walk.shown = month
            } else if let first = days.first, !days.contains(where: { CalendarMonth(of: $0) == walk.shown }) {
                walk.shown = bounds.nearest(to: CalendarMonth(of: first))
            }
        }
    }

    private var look: CalendarLook {
        CalendarLook(
            style: around.theme.style(PantrixDatePickerStyle.self, override: options.style),
            paint: DatePickerPaint(options.colors, in: around.colors),
            tag: around.tag("DatePicker", options.tagKey),
            firstDayOfWeek: options.firstDayOfWeek ?? around.theme.locale.firstDayOfWeek,
            today: today,
            isRightToLeft: direction == .rightToLeft
        )
    }

    /// Hands the day to the caller, or chooses a stretch's first or last day. What is reported carries no day.
    private func press(_ day: PantrixDate, _ tag: String?) {
        around.theme.haptics.perform(.selection)
        func report(_ part: String) { around.track("DatePicker", "select", tag: tag, props: ["part": part]) }
        switch choosing {
        case .day(_, let choose):
            report("day")
            choose(day)
        case .stretch(_, let choose):
            switch StretchPress(on: day, first: walk.first) {
            case .first(let day):
                walk.first = day
                report("start")
            case .chosen(let range):
                walk.first = nil
                report("end")
                choose(range)
            }
        }
    }
}

/// The calendar's title, the month and the year on show, between the arrows that turn it back and on. The title shows
/// the years in place of the days, where the calendar takes days of more than one year.
private struct CalendarTitle: View {
    let look: CalendarLook
    let walk: CalendarWalk
    let month: CalendarMonth
    let bounds: DayBounds
    let onYears: () -> Void
    private var around = Surroundings()

    init(
        look: CalendarLook,
        walk: CalendarWalk,
        month: CalendarMonth,
        bounds: DayBounds,
        onYears: @escaping () -> Void
    ) {
        self.look = look
        self.walk = walk
        self.month = month
        self.bounds = bounds
        self.onYears = onYears
    }

    var body: some View {
        let strings = around.theme.strings
        CalendarRows(cell: look.style.cellSize ?? 0) {
            HStack(spacing: 0) {
                arrow(.chevronBack, strings.previousMonth, "previous", by: -1)
                title.frame(maxWidth: .infinity, maxHeight: .infinity)
                arrow(.chevronForward, strings.nextMonth, "next", by: 1)
            }
        }
    }

    private func arrow(_ icon: PantrixVector, _ name: String, _ key: String, by months: Int) -> some View {
        let theme = around.theme
        let style = theme.style(PantrixIconButtonStyle.self)
        return IconButtonCore(
            accessibilityLabel: name,
            variant: .text,
            size: .small,
            shape: theme.shapes.full,
            colors: PantrixButtonColors(container: .clear, content: look.paint.content),
            tag: look.tag(of: "IconButton", key),
            touchTarget: theme.platform.minTouchTarget,
            style: style,
            disabledContent: look.paint.disabled
        ) {
            walk.turn(to: month + months, theme.strings)
        } content: {
            PantrixIcon(icon, size: theme.iconSize(style[.small].iconSize ?? .medium))
        }
        // Past the calendar's first or last month there is nothing to turn to.
        .disabled(bounds.nearest(to: month + months) == month || walk.showsYears)
        .opacity(walk.showsYears ? 0 : 1)
        .accessibilityHidden(walk.showsYears)
    }

    @ViewBuilder
    private var title: some View {
        let theme = around.theme
        let years = bounds.years(around: look.today, shown: month.firstDay.year)
        let colour = around.isEnabled ? look.paint.content : look.paint.disabled
        let words = PantrixText(
            theme.strings.name(of: month),
            style: theme.typography.label.merged(with: PantrixTextStyle(weight: .semibold)),
            color: colour,
            maxLines: 1,
            role: .label
        )
        if years.count == 1 {
            words.pantrixTestTag(look.tag(of: "Button", "years"))
        } else {
            Button {
                walk.showsYears.toggle()
                walk.year = nil
                if walk.showsYears { onYears() }
            } label: {
                HStack(spacing: theme.spacing.xs) {
                    // What is left of the title is cut before the chevron is.
                    words.layoutPriority(-1)
                    PantrixIcon(.chevronDown, size: 16, tint: colour)
                        .rotationEffect(.degrees(walk.showsYears ? 180 : 0))
                        .animation(theme.motion.animation(theme.motion.fast), value: walk.showsYears)
                }
                .padding(.horizontal, theme.spacing.sm)
                .frame(maxHeight: .infinity)
            }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background { PressCover(state: state, ink: colour, shape: .capsule) }
                        .focusRing(
                            state.isFocused,
                            shape: .capsule,
                            color: around.ring,
                            width: theme.platform.focusRingWidth
                        )
                        .contentShape(.rect)
                }
            )
            .accessibilityValue(walk.showsYears ? theme.strings.expanded : theme.strings.collapsed)
            .accessibilityHint(walk.showsYears ? "" : theme.strings.chooseYear)
            .pantrixTestTag(look.tag(of: "Button", "years"))
        }
    }
}
