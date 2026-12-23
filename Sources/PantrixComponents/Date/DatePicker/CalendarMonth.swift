import PantrixFoundation
import SwiftUI

/// A month of the calendar, told from the others by how many there are before it since the year nought.
struct CalendarMonth: Hashable, Comparable {
    let count: Int

    init(count: Int) { self.count = count }

    init(of day: PantrixDate) { count = day.year * 12 + day.month - 1 }

    var firstDay: PantrixDate {
        PantrixDate(year: count.floored(by: 12), month: count - count.floored(by: 12) * 12 + 1, day: 1)
    }

    var days: Int { PantrixDate.daysInMonth(year: firstDay.year, month: firstDay.month) }

    static func < (lhs: CalendarMonth, rhs: CalendarMonth) -> Bool { lhs.count < rhs.count }

    static func + (month: CalendarMonth, months: Int) -> CalendarMonth { CalendarMonth(count: month.count + months) }

    /// What the month's six weeks hold, each week from the day it starts on: a day of the month, or nil for a place
    /// before its first day or after its last. Six weeks hold any month, and make a calendar as tall in every one.
    ///
    /// - Parameter firstDayOfWeek: The day the weeks start on, 1 for Monday to 7 for Sunday.
    func places(from firstDayOfWeek: Int) -> [PantrixDate?] {
        let first = firstDay
        let before = (first.dayOfWeek - firstDayOfWeek + 7) % 7
        return (0..<42).map { (0..<days).contains($0 - before) ? first.adding(days: $0 - before) : nil }
    }

    /// The day of the month that the keys start on: the first of the ones that are wanted which is in the month and
    /// can be walked to, or else the month's first day that can be chosen, or the first that can be walked to.
    ///
    /// - Parameters:
    ///   - bounds: The days the calendar takes.
    ///   - wanted: The days it would rather be, the first before the others.
    func stop(in bounds: DayBounds, wanted: [PantrixDate?]) -> PantrixDate? {
        let own = (0..<days).map { firstDay.adding(days: $0) }
        return wanted.compactMap(\.self).first { CalendarMonth(of: $0) == self && bounds.reaches($0) }
            ?? own.first(where: bounds.takes) ?? own.first(where: bounds.reaches)
    }
}

extension Int {
    /// The quotient rounded down, and not towards nought.
    fileprivate func floored(by divisor: Int) -> Int { (self - ((self % divisor) + divisor) % divisor) / divisor }
}

/// The days a calendar reaches and the ones it lets be chosen: from its first to its last, where they are given, and of
/// those the ones it takes. A day between them that it does not take can be walked to, and not chosen.
struct DayBounds {
    let first: PantrixDate?
    let last: PantrixDate?
    let isEnabled: ((PantrixDate) -> Bool)?

    init(first: PantrixDate?, last: PantrixDate?, isEnabled: ((PantrixDate) -> Bool)?) {
        if let first, let last {
            precondition(first <= last, "The first day a calendar takes comes first: \(first), \(last)")
        }
        self.first = first
        self.last = last
        self.isEnabled = isEnabled
    }

    /// Whether a day can be walked to: whether it is between the two ends.
    func reaches(_ day: PantrixDate) -> Bool { day >= first ?? day && day <= last ?? day }

    /// Whether a day can be chosen.
    func takes(_ day: PantrixDate) -> Bool { reaches(day) && isEnabled?(day) != false }

    /// A day, or the end of the calendar's days it is past.
    func nearest(to day: PantrixDate) -> PantrixDate { max(first ?? day, min(last ?? day, day)) }

    /// A month, or the month of the end of the calendar's days it is past.
    func nearest(to month: CalendarMonth) -> CalendarMonth {
        max(first.map(CalendarMonth.init) ?? month, min(last.map(CalendarMonth.init) ?? month, month))
    }

    /// The years to choose from: from the first day's to the last's, or a hundred years either side of today where the
    /// calendar has no end that way, and the one on show among them whatever the ends.
    func years(around today: PantrixDate, shown: Int) -> ClosedRange<Int> {
        min(first?.year ?? today.year - 100, shown)...max(last?.year ?? today.year + 100, shown)
    }
}

/// The day a key walks to from another, or nil for a key that does not walk: a day with the arrows across, the other
/// way round right to left; a week with the ones up and down; a month with Page Up and Page Down, and a year with
/// Shift; the first and the last day of the week with Home and End.
///
/// - Parameters:
///   - key: The key.
///   - isShifted: Whether Shift is held.
///   - day: The day it is pressed on.
///   - isRightToLeft: Whether the days run from the right.
///   - firstDayOfWeek: The day the weeks start on, 1 for Monday to 7 for Sunday.
func dayTarget(
    _ key: KeyEquivalent,
    isShifted: Bool,
    from day: PantrixDate,
    isRightToLeft: Bool,
    firstDayOfWeek: Int
) -> PantrixDate? {
    let intoTheWeek = (day.dayOfWeek - firstDayOfWeek + 7) % 7
    switch key {
    case .rightArrow: return day.adding(days: isRightToLeft ? -1 : 1)
    case .leftArrow: return day.adding(days: isRightToLeft ? 1 : -1)
    case .downArrow: return day.adding(days: 7)
    case .upArrow: return day.adding(days: -7)
    case .pageDown: return isShifted ? day.adding(years: 1) : day.adding(months: 1)
    case .pageUp: return isShifted ? day.adding(years: -1) : day.adding(months: -1)
    case .home: return day.adding(days: -intoTheWeek)
    case .end: return day.adding(days: 6 - intoTheWeek)
    default: return nil
    }
}

/// What a calendar chooses: one day, or a stretch of days.
enum Choosing {
    case day(PantrixDate?, choose: (PantrixDate) -> Void)
    case stretch(PantrixDateRange?, choose: (PantrixDateRange) -> Void)

    /// The days that are chosen: the calendar turns to show one of them where it shows none.
    var days: [PantrixDate] {
        switch self {
        case .day(let day, _): day.map { [$0] } ?? []
        case .stretch(let range, _): range.map { [$0.start, $0.end] } ?? []
        }
    }
}

/// A day's place in a stretch of days.
enum StretchPlace {
    case start
    case within
    case end
}

/// How a day is drawn and said, from what is chosen.
struct DayMarks: Equatable {
    /// Whether it is drawn in the chosen day's round mark: the day chosen, a stretch's first or last.
    var isChosen = false
    /// Whether a band runs under it: a day of a stretch of more than one day.
    var isBanded = false
    /// Whether the band runs on from it towards the day before, in the same row.
    var runsBefore = false
    /// Whether the band runs on towards the day after.
    var runsAfter = false
    /// Whether the band is the lighter one, to the day under a pointer.
    var isPreview = false
    var places: [StretchPlace] = []
}

/// What is chosen, as a calendar draws it.
struct ChosenDays {
    /// The days in the chosen day's mark.
    var ends: Set<PantrixDate> = []
    /// The stretch a band runs under, its two ends among `ends`, or nil.
    var band: PantrixDateRange?
    /// Whether the band is the lighter one, of a stretch that is not chosen yet.
    var isPreview = false
    var isStretch = false

    /// - Parameters:
    ///   - choosing: What the calendar chooses.
    ///   - first: The first day of a stretch whose last is being chosen, or nil.
    ///   - pointed: The day the band of such a stretch runs to: the one under a pointer, or the one the keys are on.
    init(_ choosing: Choosing, first: PantrixDate?, pointed: PantrixDate?) {
        switch choosing {
        case .day(let day, _): if let day { ends = [day] }
        case .stretch(let range, _):
            isStretch = true
            if let first {
                ends = [first]
                if let pointed, pointed > first { band = PantrixDateRange(start: first, end: pointed) }
                isPreview = true
            } else if let range {
                ends = [range.start, range.end]
                band = range
            }
        }
    }

    /// How a day in a column of the week is drawn and said.
    func marks(of day: PantrixDate, column: Int) -> DayMarks {
        var marks = DayMarks(isChosen: ends.contains(day))
        if let band, band.start != band.end, band.contains(day) {
            marks.isBanded = true
            marks.isPreview = isPreview
            marks.runsBefore = day != band.start && column > 0 && day.day > 1
            marks.runsAfter = day != band.end && column < 6 && day.day < CalendarMonth(of: day).days
        }
        guard isStretch else { return marks }
        if day == band?.start ?? ends.first { marks.places.append(.start) }
        if !isPreview, let band {
            if day > band.start, day < band.end { marks.places.append(.within) }
            if day == band.end { marks.places.append(.end) }
        }
        return marks
    }
}

/// What a press on a day makes of a stretch: its first day while its last is still to be chosen, or the stretch.
enum StretchPress: Equatable {
    case first(PantrixDate)
    case chosen(PantrixDateRange)

    /// - Parameters:
    ///   - day: The day that was pressed.
    ///   - first: The stretch's first day, or nil for one that has none yet. A press before it starts the stretch
    ///     again.
    init(on day: PantrixDate, first: PantrixDate?) {
        if let first, day >= first {
            self = .chosen(PantrixDateRange(start: first, end: day))
        } else {
            self = .first(day)
        }
    }
}
