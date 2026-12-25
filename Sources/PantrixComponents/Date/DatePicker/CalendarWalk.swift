import PantrixFoundation
import SwiftUI

/// What a calendar keeps of its own: the month on show and whether its years are, a stretch's first day while its last
/// is being chosen, where the keys are, and the day under a pointer.
@Observable
@MainActor
final class CalendarWalk {
    /// The month on show, or nil until the calendar is.
    var shown: CalendarMonth?
    /// Whether the years are on show, in place of the days.
    var showsYears = false
    /// A stretch's first day, while its last is still to be chosen.
    var first: PantrixDate?
    /// The day the keys were last on, or that was last pressed.
    var focused: PantrixDate?
    /// The day under a pointer.
    var pointed: PantrixDate?
    /// The year the keys are on, while the years are on show.
    var year: Int?

    /// Turns the calendar to a month, and tells a screen reader where that is another one.
    func turn(to month: CalendarMonth, _ strings: PantrixStrings) {
        guard month != shown else { return }
        shown = month
        announce(strings.name(of: month), isUrgent: false)
    }
}

/// Whether a part that is walked by keys holds them, and shows where they are.
///
/// A press gives a part the keys as well, and shows no ring: it is drawn from the first key on, unless the theme's
/// `platform` shows it to everybody.
package struct KeysHeld: Equatable {
    package var isShown = false
    /// Whether a press is giving the part the keys.
    package var isByPress = false

    package init(isShown: Bool = false, isByPress: Bool = false) {
        self.isShown = isShown
        self.isByPress = isByPress
    }
}

extension View {
    /// Has a keyboard's keys walk a part of a picker, which is one stop for them however much it holds.
    ///
    /// - Parameters:
    ///   - isEnabled: Whether it takes the keys.
    ///   - holds: Whether it has them.
    ///   - keys: Whether their ring is shown.
    ///   - walk: Takes a key, and tells whether it is one of the part's.
    package func takesKeys(
        _ isEnabled: Bool,
        holds: FocusState<Bool>.Binding,
        keys: Binding<KeysHeld>,
        walk: @escaping (KeyPress) -> Bool
    ) -> some View {
        focusable(isEnabled, interactions: .edit)
            .focused(holds)
            .focusEffectDisabled()
            .onKeyPress(phases: [.down, .repeat]) { press in
                guard isEnabled, walk(press) else { return .ignored }
                keys.wrappedValue.isShown = true
                return .handled
            }
            .onChange(of: holds.wrappedValue) { _, isHeld in
                keys.wrappedValue = KeysHeld(isShown: isHeld && !keys.wrappedValue.isByPress)
            }
            .showsKeys(keys, while: holds.wrappedValue)
    }

    /// Shows the ring of a part that has the keys however it came to them, where the theme's `platform` asks for that.
    ///
    /// - Parameters:
    ///   - keys: Whether the ring is shown.
    ///   - isHeld: Whether the part has the keys.
    package func showsKeys(_ keys: Binding<KeysHeld>, while isHeld: Bool) -> some View {
        modifier(KeysForEveryone(isHeld: isHeld, keys: keys))
    }
}

private struct KeysForEveryone: ViewModifier {
    let isHeld: Bool
    @Binding var keys: KeysHeld
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let isMissing = isHeld && !keys.isShown && !theme.platform.showFocusRingOnlyForKeyboard
        content.onChange(of: isMissing, initial: true) { if isMissing { keys.isShown = true } }
    }
}

extension PantrixStrings {
    /// A month with its year, as a calendar's title says it: `October 2026`.
    func name(of month: CalendarMonth) -> String {
        longMonthYear(month: month.firstDay.month, year: month.firstDay.year)
    }
}
