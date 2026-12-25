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

extension PantrixStrings {
    /// A month with its year, as a calendar's title says it: `October 2026`.
    func name(of month: CalendarMonth) -> String {
        longMonthYear(month: month.firstDay.month, year: month.firstDay.year)
    }
}
