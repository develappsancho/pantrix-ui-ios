import PantrixFoundation
import SwiftUI

/// What a time picker is told besides what is chosen.
struct TimeOptions {
    var first: PantrixTime?
    var last: PantrixTime?
    var step = 1
    var is24Hour = true
    var style: PantrixTimePickerStyle?
    var colors: PantrixTimePickerColors?
    var tagKey: String?
    /// The time the columns stand at while nothing is chosen: a field's now.
    var around: PantrixTime?
    /// Whether it takes the keyboard's keys as it appears: a field's picker.
    var takesKeysAtOnce = false

    init(
        first: PantrixTime?,
        last: PantrixTime?,
        step: Int,
        is24Hour: Bool,
        style: PantrixTimePickerStyle?,
        colors: PantrixTimePickerColors?,
        tagKey: String?
    ) {
        precondition((1...60).contains(step), "Minutes are 1 to 60 apart: \(step)")
        self.first = first
        self.last = last
        self.step = step
        self.is24Hour = is24Hour
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }
}

/// What a time picker's parts are drawn with: one object that all of them point at.
@MainActor
final class TimeLook {
    let columns: TimeColumns
    let style: PantrixTimePickerStyle
    let paint: TimePickerPaint
    let tag: String?

    init(columns: TimeColumns, style: PantrixTimePickerStyle, paint: TimePickerPaint, tag: String?) {
        self.columns = columns
        self.style = style
        self.paint = paint
        self.tag = tag
    }

    /// How tall a value's room is.
    var row: CGFloat { style.cellSize ?? 0 }
}

/// The columns of a time picker, side by side.
struct TimePickerView: View {
    let selected: PantrixTime?
    @Kept var options: TimeOptions
    let choose: (PantrixTime) -> Void
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    @FocusState private var keysAt: TimePart?

    init(selected: PantrixTime?, options: TimeOptions, choose: @escaping (PantrixTime) -> Void) {
        self.selected = selected
        self.options = options
        self.choose = choose
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixTimePickerStyle.self, override: options.style)
        let paint = TimePickerPaint(options.colors, in: around.colors)
        let tag = around.tag("TimePicker", options.tagKey)
        let columns = TimeColumns(
            selected: selected,
            is24Hour: options.is24Hour,
            step: options.step,
            bounds: TimeBounds(first: options.first, last: options.last),
            around: options.around
        )
        let look = TimeLook(columns: columns, style: style, paint: paint, tag: tag)
        func column(_ part: TimePart) -> some View {
            TimeColumn(
                part: part,
                look: look,
                keysAt: $keysAt,
                walkAcross: { walkAcross($0, from: part, among: columns.parts) }
            ) {
                chosen($0, in: part, tag)
            }
        }
        // The hours stand before the minutes as a time is written, left to right in every language; the half of the
        // day comes after them in the language's own direction, as it is written after the time.
        return HStack(spacing: theme.spacing.sm) {
            HStack(spacing: 0) {
                column(.hour)
                HourMark(look: look)
                column(.minute)
            }
            .environment(\.layoutDirection, .leftToRight)
            if !options.is24Hour { column(.period) }
        }
        .padding(style.padding ?? 0)
        .accessibilityElement(children: .contain)
        .checkContrast("TimePicker") { [isEnabled = around.isEnabled] in isEnabled ? paint.pairs : [] }
        .pantrixTestTag(tag)
        .onAppear { if options.takesKeysAtOnce { keysAt = .hour } }
    }

    /// Goes to the column beside one, on the side the arrow points to as it is seen.
    private func walkAcross(_ key: KeyEquivalent, from part: TimePart, among parts: [TimePart]) -> Bool {
        guard key == .leftArrow || key == .rightArrow else { return false }
        let seen = direction == .rightToLeft ? parts.filter { $0 == .period } + parts.filter { $0 != .period } : parts
        guard let place = seen.firstIndex(of: part) else { return false }
        let next = place + (key == .rightArrow ? 1 : -1)
        if seen.indices.contains(next) { keysAt = seen[next] }
        return true
    }

    /// Hands the time on, tells a screen reader of it and reports which column chose it. What is reported carries no
    /// time.
    private func chosen(_ time: PantrixTime, in part: TimePart, _ tag: String?) {
        around.theme.haptics.perform(.selection)
        around.track("TimePicker", "select", tag: tag, props: ["part": part.rawValue])
        choose(time)
        let words = around.theme.strings.time(hour: time.hour, minute: time.minute, is24Hour: options.is24Hour)
        announce(words, isUrgent: false)
    }
}

/// The mark between the hours and the minutes, beside the middle row, where a chosen value stands.
private struct HourMark: View {
    let look: TimeLook
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        PantrixText(
            ":",
            style: theme.typography.label,
            color: isEnabled ? look.paint.content : look.paint.disabled,
            maxLines: 1,
            role: .decorative
        )
        .fixedSize()
        .padding(.horizontal, theme.spacing.xs)
        .frame(height: look.row * TimeColumn.rows)
        .padding(.top, look.row * TimeColumn.nameShare + (look.style.gap ?? 0))
    }
}
