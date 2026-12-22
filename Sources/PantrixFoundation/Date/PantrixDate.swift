import Foundation

/// How far a clock on the wall is ahead of UTC at a moment, in seconds: the device's own by
/// `PantrixClock.systemUTCOffset`.
public typealias PantrixUTCOffset = @Sendable (Date) -> TimeInterval

/// A day of the calendar, with no time and no time zone: a birthday, a due date.
///
/// Foundation's `Date` is a moment, which falls on one day in Istanbul and on another in New York. This is the day
/// itself, by the Gregorian calendar.
public struct PantrixDate: Hashable, Comparable, Sendable, CustomStringConvertible {
    /// The year.
    public let year: Int
    /// The month, 1 for January.
    public let month: Int
    /// The day of the month.
    public let day: Int

    /// - Parameters:
    ///   - year: The year.
    ///   - month: The month, 1 for January.
    ///   - day: The day of the month, one the month has.
    public init(year: Int, month: Int, day: Int) {
        precondition((1...12).contains(month), "A month is one of 1 to 12, January first: \(month)")
        let last = Self.daysInMonth(year: year, month: month)
        precondition((1...last).contains(day), "A day of \(year)-\(month) is one of 1 to \(last): \(day)")
        self.year = year
        self.month = month
        self.day = day
    }

    /// The day a number of days after 1 January 1970, or before it where the number is negative.
    ///
    /// - Parameter epochDays: The number of days.
    public init(epochDays: Int) {
        // The civil calendar out of a count of days, by eras of four hundred years that start in March.
        let shifted = epochDays + 719_468
        let era = shifted.flooredQuotient(146_097)
        let dayOfEra = shifted - era * 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let fromMarch = (5 * dayOfYear + 2) / 153
        let month = fromMarch < 10 ? fromMarch + 3 : fromMarch - 9
        self.init(
            year: yearOfEra + era * 400 + (month <= 2 ? 1 : 0),
            month: month,
            day: dayOfYear - (153 * fromMarch + 2) / 5 + 1
        )
    }

    /// The day a moment falls on.
    ///
    /// - Parameters:
    ///   - moment: The moment.
    ///   - offset: How far the clock on the wall is ahead of UTC then, in seconds: the device's own unless given.
    public init(_ moment: Date, offset: TimeInterval? = nil) {
        let wall = moment.timeIntervalSince1970 + (offset ?? PantrixClock.systemUTCOffset(moment))
        self.init(epochDays: Int((wall / 86_400).rounded(.down)))
    }

    /// Today, by the device's own clock. A view that is to change at midnight reads `PantrixClock` instead.
    public static func today() -> PantrixDate { PantrixDate(Date()) }

    /// The day an ISO 8601 text writes, `2026-10-17`, or nil for a text that writes none.
    ///
    /// - Parameter text: The text.
    public static func parse(_ text: String) -> PantrixDate? {
        guard let match = text.wholeMatch(of: /(-?[0-9]{4,})-([0-9]{2})-([0-9]{2})/),
            let year = Int(match.output.1), let month = Int(match.output.2), let day = Int(match.output.3),
            (1...12).contains(month), (1...daysInMonth(year: year, month: month)).contains(day)
        else { return nil }
        return PantrixDate(year: year, month: month, day: day)
    }

    /// How many days a month has.
    ///
    /// - Parameters:
    ///   - year: The year, which February asks for.
    ///   - month: The month, 1 for January.
    public static func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 2: isLeapYear(year) ? 29 : 28
        case 4, 6, 9, 11: 30
        default: 31
        }
    }

    /// Whether a year has a 29 February.
    ///
    /// - Parameter year: The year.
    public static func isLeapYear(_ year: Int) -> Bool {
        year.isMultiple(of: 4) && (!year.isMultiple(of: 100) || year.isMultiple(of: 400))
    }

    /// The day of the week, 1 for Monday to 7 for Sunday.
    public var dayOfWeek: Int {
        // 1 January 1970 was a Thursday, the fourth day.
        (epochDays + 3).flooredRemainder(7) + 1
    }

    /// How many days the day is after 1 January 1970, or before it where negative.
    public var epochDays: Int {
        let counted = month <= 2 ? year - 1 : year
        let era = counted.flooredQuotient(400)
        let yearOfEra = counted - era * 400
        let dayOfYear = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
        return era * 146_097 + yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear - 719_468
    }

    /// The day a number of days later, or earlier where negative.
    ///
    /// - Parameter days: How many.
    public func adding(days: Int) -> PantrixDate { PantrixDate(epochDays: epochDays + days) }

    /// The same day of a month a number of months later, or its last day where it has no such day: 31 January and one
    /// month is 28 February.
    ///
    /// - Parameter months: How many.
    public func adding(months: Int) -> PantrixDate {
        let counted = year * 12 + month - 1 + months
        let toYear = counted.flooredQuotient(12)
        let toMonth = counted.flooredRemainder(12) + 1
        return PantrixDate(year: toYear, month: toMonth, day: min(day, Self.daysInMonth(year: toYear, month: toMonth)))
    }

    /// The same day a number of years later, or 28 February where the year has no 29th.
    ///
    /// - Parameter years: How many.
    public func adding(years: Int) -> PantrixDate {
        PantrixDate(
            year: year + years,
            month: month,
            day: min(day, Self.daysInMonth(year: year + years, month: month))
        )
    }

    /// The moment this day has a time at.
    ///
    /// On the day a clock is put forward a time is skipped, and the moment is as far after the change as the time was
    /// asked for; on the day it is put back a time comes twice, and the moment is the first.
    ///
    /// - Parameters:
    ///   - time: The time by the clock on the wall.
    ///   - offsetAt: How far that clock is ahead of UTC at a moment: the device's own unless given.
    public func at(_ time: PantrixTime, offsetAt: PantrixUTCOffset = PantrixClock.systemUTCOffset) -> Date {
        let wall = Date(timeIntervalSince1970: TimeInterval(epochDays * 86_400 + time.secondOfDay))
        // The clock's offsets either side of the time: the same, but on the day it is put back or forward.
        let before = offsetAt(wall - 43_200)
        let after = offsetAt(wall + 43_200)
        let early = wall - before
        let late = wall - after
        let isEarlyShown = offsetAt(early) == before
        let isLateShown = offsetAt(late) == after
        if isEarlyShown, isLateShown { return min(early, late) }
        return isLateShown ? late : early
    }

    public static func < (lhs: PantrixDate, rhs: PantrixDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    /// The day as ISO 8601 writes it: `2026-10-17`.
    public var description: String {
        let digits = String(abs(year))
        let padded = String(repeating: "0", count: max(0, 4 - digits.count)) + digits
        return "\(year < 0 ? "-" : "")\(padded)-\(twoDigits(month))-\(twoDigits(day))"
    }
}

/// A stretch of days, with its first and its last in it.
public struct PantrixDateRange: Hashable, Sendable, CustomStringConvertible {
    /// The first day.
    public let start: PantrixDate
    /// The last day.
    public let end: PantrixDate

    /// - Parameters:
    ///   - start: The first day.
    ///   - end: The last day, the first or one after it.
    public init(start: PantrixDate, end: PantrixDate) {
        precondition(end >= start, "A stretch of days ends on its first day or after it: \(start) to \(end)")
        self.start = start
        self.end = end
    }

    /// Whether a day is one of the stretch.
    ///
    /// - Parameter date: The day.
    public func contains(_ date: PantrixDate) -> Bool { date >= start && date <= end }

    /// The stretch as ISO 8601 writes it: `2026-10-01/2026-10-17`.
    public var description: String { "\(start)/\(end)" }
}

/// A time by the clock on the wall, with no day and no time zone: an alarm, an opening hour.
public struct PantrixTime: Hashable, Comparable, Sendable, CustomStringConvertible {
    /// The hour, 0 to 23.
    public let hour: Int
    /// The minute, 0 to 59.
    public let minute: Int
    /// The second, 0 to 59.
    public let second: Int

    /// - Parameters:
    ///   - hour: The hour, 0 to 23.
    ///   - minute: The minute, 0 to 59.
    ///   - second: The second, 0 to 59.
    public init(hour: Int, minute: Int, second: Int = 0) {
        precondition((0..<24).contains(hour), "An hour is one of 0 to 23, the one after midnight first: \(hour)")
        precondition((0..<60).contains(minute), "A minute is one of 0 to 59: \(minute)")
        precondition((0..<60).contains(second), "A second is one of 0 to 59: \(second)")
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    /// The time a number of seconds after midnight.
    ///
    /// - Parameter secondOfDay: The number of seconds, 0 to 86399.
    public init(secondOfDay: Int) {
        precondition((0..<86_400).contains(secondOfDay), "A day's seconds are 0 to 86399: \(secondOfDay)")
        self.init(hour: secondOfDay / 3600, minute: secondOfDay / 60 % 60, second: secondOfDay % 60)
    }

    /// The time a clock on the wall shows at a moment.
    ///
    /// - Parameters:
    ///   - moment: The moment.
    ///   - offset: How far the clock is ahead of UTC then, in seconds: the device's own unless given.
    public init(_ moment: Date, offset: TimeInterval? = nil) {
        let wall = moment.timeIntervalSince1970 + (offset ?? PantrixClock.systemUTCOffset(moment))
        self.init(secondOfDay: Int(wall.rounded(.down)).flooredRemainder(86_400))
    }

    /// The time now, by the device's own clock.
    public static func now() -> PantrixTime { PantrixTime(Date()) }

    /// The time an ISO 8601 text writes, `14:05` or `14:05:30`, or nil for a text that writes none.
    ///
    /// - Parameter text: The text.
    public static func parse(_ text: String) -> PantrixTime? {
        guard let match = text.wholeMatch(of: /([0-9]{2}):([0-9]{2})(?::([0-9]{2}))?/),
            let hour = Int(match.output.1), let minute = Int(match.output.2),
            let second = Int(match.output.3 ?? "0"), hour < 24, minute < 60, second < 60
        else { return nil }
        return PantrixTime(hour: hour, minute: minute, second: second)
    }

    /// How many seconds the time is after midnight.
    public var secondOfDay: Int { (hour * 60 + minute) * 60 + second }

    public static func < (lhs: PantrixTime, rhs: PantrixTime) -> Bool { lhs.secondOfDay < rhs.secondOfDay }

    /// The time as ISO 8601 writes it: `14:05`, with its second only where it has one.
    public var description: String {
        "\(twoDigits(hour)):\(twoDigits(minute))" + (second == 0 ? "" : ":\(twoDigits(second))")
    }
}

func twoDigits(_ number: Int) -> String { (number < 10 ? "0" : "") + String(number) }

extension Int {
    /// The quotient rounded down, and not towards nought: -1 by 12 is -1.
    func flooredQuotient(_ divisor: Int) -> Int { (self - flooredRemainder(divisor)) / divisor }

    /// The remainder that is never negative: -1 by 12 is 11.
    func flooredRemainder(_ divisor: Int) -> Int { ((self % divisor) + divisor) % divisor }
}
