import PantrixFoundation
import SwiftUI

/// A time field's kind: four digits with a colon after the hour, and the time picker that opens from the button at the
/// box's end. By a clock of twelve hours the half of the day stands in the box beside the digits, as a button that
/// turns it, and `A` and `P` on a keyboard turn it too.
struct TimeKind: PickerKind {
    var clock: TimeOptions
    var presentation: PantrixDatePickerPresentation
    private let bounds: TimeBounds

    let closesOnChoice = false
    let buttonPart = "Clock"
    let buttonIcon = PantrixVector.clock

    init(clock: TimeOptions, presentation: PantrixDatePickerPresentation) {
        self.clock = clock
        self.presentation = presentation
        bounds = TimeBounds(first: clock.first, last: clock.last)
        self.clock.takesKeysAtOnce = true
    }

    private var digits: TimeDigits { TimeDigits(is24Hour: clock.is24Hour) }

    func resolved(_ locale: PantrixLocale, _ screen: PantrixClock) -> TimeKind {
        var kind = self
        // Where the picker stands while nothing is chosen.
        kind.clock.around = screen.time()
        return kind
    }

    func read(_ typed: String, isAfterNoon: Bool, beside value: PantrixTime?) -> Typed<PantrixTime> {
        digits.read(typed, isAfterNoon: isAfterNoon, second: value?.second ?? 0)
    }

    func digits(of value: PantrixTime) -> String { digits.digits(of: value) }

    func isAfterNoon(_ value: PantrixTime) -> Bool? { value.hour >= 12 }

    func takes(_ value: PantrixTime) -> Bool { bounds.takes(hour: value.hour, minute: value.minute) }

    func problem(_ typed: Typed<PantrixTime>, isEngaged: Bool, in strings: PantrixStrings) -> String? {
        switch typed {
        case .nothing: nil
        case .part: isEngaged ? nil : strings.timeFormat(pattern(in: strings))
        case .noSuch: strings.noSuchTime
        case .whole(let time): takes(time) ? nil : outside(strings)
        }
    }

    private func outside(_ strings: PantrixStrings) -> String? {
        func words(_ time: PantrixTime) -> String {
            strings.time(hour: time.hour, minute: time.minute, is24Hour: clock.is24Hour)
        }
        return switch (clock.first, clock.last) {
        case (let first?, let last?): strings.timeBetween(words(first), words(last))
        case (let first?, nil): strings.timeFrom(words(first))
        case (nil, let last?): strings.timeUntil(words(last))
        case (nil, nil): nil
        }
    }

    func rules(_ typing: PickerTyping, _ strings: PantrixStrings) -> FieldRules {
        let (digits, language) = (digits, Array(strings.digits))
        let halves = [[strings.am, "AM", "A.M."], [strings.pm, "PM", "P.M."]]
        return FieldRules(
            maxLength: TimeDigits.digitCount,
            input: digits.typed,
            output: { marked($0, in: language, by: ":", after: [2]) },
            written: { added in
                if !digits.is24Hour, ["a", "p"].contains(added.lowercased()) {
                    typing.namedHalf = added.lowercased() == "p"
                    return nil
                }
                guard let written = TimeDigits.time(writtenAs: added, halves: halves) else { return nil }
                // An hour of twelve written with no half of the day is of the half the box shows.
                if written.saysItsHalf || !(1...12).contains(written.time.hour) {
                    typing.namedHalf = written.time.hour >= 12
                }
                return digits.digits(of: written.time)
            }
        )
    }

    func pattern(in strings: PantrixStrings) -> String { "\(strings.hourLetters):\(strings.minuteLetters)" }

    func partsSaid(in strings: PantrixStrings) -> String { strings.listed(strings.hour, strings.minute) }

    func buttonName(in strings: PantrixStrings) -> String { strings.chooseTime }

    func picker(
        value: PantrixTime?,
        fills: Bool,
        tagKey: String?,
        choose: @escaping (PantrixTime) -> Void
    ) -> TimePickerView {
        TimePickerView(selected: value, options: clock, choose: choose)
    }

    @ViewBuilder
    func beside(isAfterNoon: Bool, isReadOnly: Bool, tag: String?, turn: @escaping () -> Void) -> some View {
        if !clock.is24Hour {
            HalfOfTheDay(isAfterNoon: isAfterNoon, tag: tag, turn: turn).disabled(isReadOnly)
        }
    }
}

/// The half of the day of a time field of twelve hours, in the box beside the digits: its word, which a press turns. A
/// screen reader hears it as a button named for the two halves, with the one it is as its value.
private struct HalfOfTheDay: View {
    let isAfterNoon: Bool
    let tag: String?
    let turn: () -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.fieldLook) private var field

    var body: some View {
        let look = field.wrappedValue
        let target = theme.platform.minTouchTarget
        let words = isAfterNoon ? theme.strings.pm : theme.strings.am
        let shape = PantrixShape.rounded(theme.spacing.xs)
        Button(action: turn) {
            PantrixText(words, style: theme.typography.label, color: look.icon, maxLines: 1, role: .decorative)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .padding(.horizontal, theme.spacing.xs)
                    .frame(height: look.iconSize + look.iconPadding)
                    .background { PressCover(state: state, ink: look.icon, shape: shape) }
                    .focusRing(
                        state.isFocused,
                        shape: shape,
                        color: look.icon,
                        width: theme.platform.focusRingWidth
                    )
                    .frame(minWidth: target, minHeight: min(look.height, target))
                    .contentShape(.rect)
            }
        )
        .accessibilityLabel(theme.strings.period)
        .accessibilityValue(words)
        .pantrixTestTag(tag)
    }
}
