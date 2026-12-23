import Foundation

/// A moment as a person says it: now, an amount of time from now, or a day and a time.
///
/// An end of a range that is said from now moves with now: "the last 15 minutes" is another stretch each time it is
/// read. Date math writes it in one word, `now-15m`, as a server's query takes it.
public enum PantrixTimePoint: Hashable, Sendable {
    /// This moment.
    case now
    /// An amount of time from now, behind it where negative, rounded to the start of a unit where one is given.
    case relative(Int, PantrixTimeUnit, roundTo: PantrixTimeUnit? = nil)
    /// A moment that does not move.
    case absolute(Date)

    /// The moment it is.
    ///
    /// - Parameters:
    ///   - now: The moment that is now: the device's own unless given.
    ///   - asEnd: Whether it ends a range: a moment that is rounded is then the last of its unit, and not the first.
    ///   - firstDayOfWeek: The day a week starts on, 1 for Monday to 7 for Sunday.
    ///   - offsetAt: How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
    public func resolve(
        now: Date = Date(),
        asEnd: Bool = false,
        firstDayOfWeek: Int = 1,
        offsetAt: @escaping PantrixUTCOffset = PantrixClock.systemUTCOffset
    ) -> Date {
        precondition((1...7).contains(firstDayOfWeek), "A week starts on one of its days, 1 to 7: \(firstDayOfWeek)")
        switch self {
        case .now: return now
        case .absolute(let moment): return moment
        case .relative(let amount, let unit, let roundTo):
            let calendar = WallCalendar(offsetAt: offsetAt, firstDayOfWeek: firstDayOfWeek)
            let moved = calendar.moved(now, by: amount, unit)
            guard let roundTo else { return moved }
            let start = calendar.start(of: roundTo, at: moved)
            return asEnd ? calendar.moved(start, by: 1, roundTo) - 0.001 : start
        }
    }

    /// The moment in date math: `now-15m`, `now/d`, or the moment in ISO 8601.
    ///
    /// - Parameter offsetAt: How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
    public func toDateMath(offsetAt: PantrixUTCOffset = PantrixClock.systemUTCOffset) -> String {
        switch self {
        case .now: return "now"
        case .absolute(let moment): return Self.iso(moment, offset: offsetAt(moment))
        case .relative(let amount, let unit, let roundTo):
            let moved = amount == 0 ? "" : "\(amount < 0 ? "-" : "+")\(abs(amount))\(unit.letter)"
            return "now" + moved + (roundTo.map { "/\($0.letter)" } ?? "")
        }
    }

    /// The moment a text in date math says, or nil for a text that says none.
    ///
    /// A moment that is written with no offset from UTC, `2026-10-17T14:15:00`, is one on the clock on the wall, and a
    /// day alone its first moment there. A search server reads both in UTC: give `{ _ in 0 }` for a text it wrote.
    ///
    /// - Parameters:
    ///   - text: The text: `now`, `now-15m`, `now-1d/d`, or a moment in ISO 8601.
    ///   - offsetAt: How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
    public static func parseDateMath(
        _ text: String,
        offsetAt: PantrixUTCOffset = PantrixClock.systemUTCOffset
    ) -> PantrixTimePoint? {
        guard let match = text.wholeMatch(of: /now(?:([+-])([0-9]*)([yMwdhHms]))?(?:\/1?([yMwdhHms]))?/) else {
            return (moment(of: text) ?? momentOnTheWall(text, offsetAt)).map(PantrixTimePoint.absolute)
        }
        let unit = match.output.3.flatMap { Self.unit($0) }
        let roundTo = match.output.4.flatMap { Self.unit($0) }
        switch (unit, roundTo) {
        case (nil, nil): return .now
        case (nil, let roundTo?): return .relative(0, roundTo, roundTo: roundTo)
        case (let unit?, _):
            let digits = match.output.2 ?? ""
            guard let count = digits.isEmpty ? 1 : Int32(digits).map(Int.init) else { return nil }
            return .relative(match.output.1 == "-" ? -count : count, unit, roundTo: roundTo)
        }
    }

    private static func unit(_ letter: Substring) -> PantrixTimeUnit? {
        let wanted: Character = letter == "H" ? "h" : letter.first ?? " "
        return PantrixTimeUnit.allCases.first { $0.letter == wanted }
    }

    private static func moment(of text: String) -> Date? {
        let plain = Date.ISO8601FormatStyle(includingFractionalSeconds: false)
        let fractional = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        return (try? plain.parse(text)) ?? (try? fractional.parse(text))
    }

    /// The moment a day, or a time of a day to the minute, the second or a fraction of one, is with no offset after it.
    private static func momentOnTheWall(_ text: String, _ offsetAt: PantrixUTCOffset) -> Date? {
        let pattern = /([0-9]{4,}-[0-9]{2}-[0-9]{2})(?:T([0-9]{2}:[0-9]{2}(?::[0-9]{2})?)(\.[0-9]{1,9})?)?/
        guard let match = text.wholeMatch(of: pattern), let day = PantrixDate.parse(String(match.output.1)),
            // A fraction is one of a second.
            match.output.3 == nil || match.output.2?.count == 8
        else { return nil }
        let midnight = PantrixTime(hour: 0, minute: 0)
        guard let time = match.output.2.map({ PantrixTime.parse(String($0)) }) ?? midnight else { return nil }
        return day.at(time, offsetAt: offsetAt) + (match.output.3.flatMap { Double("0\($0)") } ?? 0)
    }

    private static func iso(_ moment: Date, offset: TimeInterval) -> String {
        // To the thousandth of a second: a `Date` this far from its start holds no finer one that can be trusted.
        let thousandths = Int((moment.timeIntervalSince1970 * 1000).rounded())
        let whole = Date(timeIntervalSince1970: TimeInterval(thousandths.flooredQuotient(1000)))
        let day = PantrixDate(whole, offset: offset)
        let time = PantrixTime(whole, offset: offset)
        let rest = thousandths.flooredRemainder(1000)
        let fraction = rest == 0 ? "" : "." + (rest < 100 ? "0" : "") + (rest < 10 ? "0" : "") + String(rest)
        let minutes = Int(offset / 60)
        let zone = "\(minutes < 0 ? "-" : "+")\(twoDigits(abs(minutes) / 60)):\(twoDigits(abs(minutes) % 60))"
        let clock = "\(twoDigits(time.hour)):\(twoDigits(time.minute)):\(twoDigits(time.second))"
        return "\(day)T\(clock)\(fraction)\(zone)"
    }
}

/// A stretch of time between two moments, each said as a person says it: from an hour ago to now.
public struct PantrixTimeRange: Hashable, Sendable {
    /// What it starts at.
    public var start: PantrixTimePoint
    /// What it ends at.
    public var end: PantrixTimePoint

    /// - Parameters:
    ///   - start: What it starts at.
    ///   - end: What it ends at.
    public init(start: PantrixTimePoint, end: PantrixTimePoint) {
        self.start = start
        self.end = end
    }

    /// The two moments, or nil where the end falls before the start.
    ///
    /// - Parameters:
    ///   - now: The moment that is now: the device's own unless given.
    ///   - firstDayOfWeek: The day a week starts on, 1 for Monday to 7 for Sunday.
    ///   - offsetAt: How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
    public func resolve(
        now: Date = Date(),
        firstDayOfWeek: Int = 1,
        offsetAt: @escaping PantrixUTCOffset = PantrixClock.systemUTCOffset
    ) -> ClosedRange<Date>? {
        let from = start.resolve(now: now, asEnd: false, firstDayOfWeek: firstDayOfWeek, offsetAt: offsetAt)
        let to = end.resolve(now: now, asEnd: true, firstDayOfWeek: firstDayOfWeek, offsetAt: offsetAt)
        return to >= from ? from...to : nil
    }

    /// The two ends in date math: `now-15m` and `now`.
    ///
    /// - Parameter offsetAt: How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
    public func toDateMath(
        offsetAt: PantrixUTCOffset = PantrixClock.systemUTCOffset
    ) -> (start: String, end: String) {
        (start.toDateMath(offsetAt: offsetAt), end.toDateMath(offsetAt: offsetAt))
    }
}

/// Moves and rounds moments by the clock on the wall: a day is a day of the calendar, also on the ones of 23 and 25
/// hours.
private struct WallCalendar {
    let offsetAt: PantrixUTCOffset
    let firstDayOfWeek: Int

    func moved(_ moment: Date, by amount: Int, _ unit: PantrixTimeUnit) -> Date {
        switch unit {
        case .seconds: moment + TimeInterval(amount)
        case .minutes: moment + TimeInterval(amount) * 60
        case .hours: moment + TimeInterval(amount) * 3600
        case .days: onTheCalendar(moment) { $0.adding(days: amount) }
        case .weeks: onTheCalendar(moment) { $0.adding(days: amount * 7) }
        case .months: onTheCalendar(moment) { $0.adding(months: amount) }
        case .years: onTheCalendar(moment) { $0.adding(years: amount) }
        }
    }

    func start(of unit: PantrixTimeUnit, at moment: Date) -> Date {
        let offset = offsetAt(moment)
        let day = PantrixDate(moment, offset: offset)
        let seconds = Int(moment.timeIntervalSince1970.rounded(.down))
        let wall = seconds + Int(offset)
        let midnight = PantrixTime(hour: 0, minute: 0)
        func at(_ seconds: Int) -> Date { Date(timeIntervalSince1970: TimeInterval(seconds)) }
        switch unit {
        case .seconds: return at(seconds)
        case .minutes: return at(seconds - wall.flooredRemainder(60))
        case .hours: return at(seconds - wall.flooredRemainder(3600))
        case .days: return day.at(midnight, offsetAt: offsetAt)
        case .weeks:
            let past = (day.dayOfWeek - firstDayOfWeek).flooredRemainder(7)
            return day.adding(days: -past).at(midnight, offsetAt: offsetAt)
        case .months: return PantrixDate(year: day.year, month: day.month, day: 1).at(midnight, offsetAt: offsetAt)
        case .years: return PantrixDate(year: day.year, month: 1, day: 1).at(midnight, offsetAt: offsetAt)
        }
    }

    /// A moment moved to another day at the time it had, with the part of its second it had.
    private func onTheCalendar(_ moment: Date, _ move: (PantrixDate) -> PantrixDate) -> Date {
        let offset = offsetAt(moment)
        let since = moment.timeIntervalSince1970
        let time = PantrixTime(moment, offset: offset)
        return move(PantrixDate(moment, offset: offset)).at(time, offsetAt: offsetAt) + (since - since.rounded(.down))
    }
}
