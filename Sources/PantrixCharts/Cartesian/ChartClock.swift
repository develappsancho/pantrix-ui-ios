import Foundation
import PantrixComponents
import PantrixFoundation

/// The clock a chart's moments are read by.
///
/// Moments are kept as seconds from the start of 1970, and what the clock shows as seconds from then on a clock that is
/// never put forward or back.
struct ChartClock {
    /// How far the clock is ahead of UTC at a moment, in seconds.
    let offset: (Date) -> TimeInterval

    static let day = 86_400

    private func ahead(_ moment: Int) -> Int { Int(offset(Date(timeIntervalSince1970: Double(moment)))) }

    /// What the clock shows at a moment.
    func shows(_ moment: Double) -> Int {
        let second = Int(moment.rounded(.down))
        return second + ahead(second)
    }

    /// The day and the time of day the clock shows at a moment.
    func civil(_ moment: Double) -> (date: PantrixDate, time: PantrixTime) { Self.civil(shows(moment)) }

    private static func civil(_ shown: Int) -> (date: PantrixDate, time: PantrixTime) {
        let days = shown.quotient(by: day)
        return (PantrixDate(epochDays: days), PantrixTime(secondOfDay: shown - days * day))
    }

    /// The moment at which the clock shows something. Where it shows it twice, as it does in the hour it is put back,
    /// or never, in the hour it is put forward, it is a moment the clock is right about on one side of the change.
    func moment(_ shown: Int) -> Double {
        // What the clock is ahead by is asked for a moment, and the moment is what is looked for: twice settles it.
        Double(shown - ahead(shown - ahead(shown)))
    }

    /// The marks of a step in a stretch of time, its two ends taken in: the moments at which the clock shows a round
    /// time of that step. None where there would be more than sixty: a step that fine is not tried.
    func marks(from: Double, to: Double, by step: TimeStep) -> [Double] {
        let most = 60
        guard to >= from, (to - from) / Double(step.seconds) <= Double(most) else { return [] }
        var marks: [Double] = []
        var shown = step.atOrBefore(shows(from))
        // One turn more than the marks that are let be, and one for the round time before the first: whatever the clock
        // says of a moment, the loop ends.
        for _ in 0..<(most + 2) {
            let moment = moment(shown)
            if moment > to { break }
            if moment >= from { marks.append(moment) }
            shown = step.after(shown)
        }
        return marks.count > most ? [] : marks
    }

    /// The weekends of a stretch of time by this clock: each from the midnight a Saturday starts at to the one the
    /// Monday after it starts at, cut to the stretch.
    func weekends(from: Double, to: Double) -> [ClosedRange<Double>] {
        let first = shows(from).quotient(by: Self.day)
        let last = shows(to).quotient(by: Self.day)
        return (first...max(first, last)).compactMap { day in
            let weekday = PantrixDate(epochDays: day).dayOfWeek
            let days = weekday == 6 ? 2 : weekday == 7 && day == first ? 1 : 0
            let start = max(from, moment(day * Self.day))
            let end = min(to, moment((day + days) * Self.day))
            return days > 0 && end > start ? start...end : nil
        }
    }
}

extension Int {
    /// This number divided by another, rounded down whichever sign it has.
    fileprivate func quotient(by other: Int) -> Int { (self - remainder(by: other)) / other }

    fileprivate func remainder(by other: Int) -> Int { ((self % other) + other) % other }
}

/// How far apart the marks of an axis of time are: so many of a unit.
struct TimeStep {
    let unit: PantrixChartTimeUnit
    let count: Int

    /// The steps an axis of time is marked by, from the finest to the coarsest: every one divides the unit above it
    /// evenly, so that marks stand at the hours of a day and at the months of a year, and a week starts on a Monday.
    static let all: [TimeStep] = [
        (.second, [1, 5, 15, 30]), (.minute, [1, 5, 15, 30]), (.hour, [1, 3, 6, 12]), (.day, [1, 2, 7, 14]),
        (.month, [1, 3, 6]),
        (.year, [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000])
    ].flatMap { (unit: PantrixChartTimeUnit, counts: [Int]) in counts.map { TimeStep(unit: unit, count: $0) } }

    /// About how long the step is: what a step is too fine or too coarse by.
    var seconds: Int {
        switch unit {
        case .second: count
        case .minute: count * 60
        case .hour: count * 3600
        case .day: count * ChartClock.day
        case .month: count * 30 * ChartClock.day
        case .year: count * 365 * ChartClock.day
        }
    }

    /// The round time of this step that the clock shows, or last showed.
    fileprivate func atOrBefore(_ shown: Int) -> Int {
        let day = shown.quotient(by: ChartClock.day)
        let date = PantrixDate(epochDays: day)
        switch unit {
        case .second, .minute, .hour:
            // Every step shorter than a day divides a day evenly, and 1970 began at a midnight.
            return shown.quotient(by: seconds) * seconds
        case .day:
            // The first of January 1970 was three days after a Monday.
            return (day - (day + 3).remainder(by: count)) * ChartClock.day
        case .month:
            let months = date.year * 12 + date.month - 1
            return Self.start(ofMonth: months - months.remainder(by: count))
        case .year: return Self.start(ofMonth: (date.year - date.year.remainder(by: count)) * 12)
        }
    }

    /// The round time of this step after another.
    fileprivate func after(_ shown: Int) -> Int {
        let date = PantrixDate(epochDays: shown.quotient(by: ChartClock.day))
        switch unit {
        case .second, .minute, .hour, .day: return shown + seconds
        case .month: return Self.start(ofMonth: date.year * 12 + date.month - 1 + count)
        case .year: return Self.start(ofMonth: (date.year + count) * 12)
        }
    }

    /// The midnight a month starts at, of the months counted from the year nought.
    private static func start(ofMonth months: Int) -> Int {
        let year = months.quotient(by: 12)
        return PantrixDate(year: year, month: months - year * 12 + 1, day: 1).epochDays * ChartClock.day
    }
}

/// How a chart writes its moments: a mark of its axis short, by what the marks count in, and a place in full, down to
/// the finest unit its places are told apart by. As its caller says, where they do, and in the theme's language
/// otherwise.
struct TimeWords {
    let clock: ChartClock
    let strings: PantrixStrings
    let format: ((Date, PantrixChartTimeUnit) -> String)?

    /// The mark at a moment of an axis whose marks count in a unit: an hour as the time of day but for midnight, which
    /// is written as its day; a day as its number and its month; a month by its name but for January, which is written
    /// as its year.
    func mark(_ moment: Double, _ unit: PantrixChartTimeUnit) -> String {
        if let format { return format(Date(timeIntervalSince1970: moment), unit) }
        let (date, time) = clock.civil(moment)
        let day = strings.dayMonth(day: date.day, month: date.month)
        switch unit {
        case .second: return strings.clock(hour: time.hour, minute: time.minute, second: time.second)
        case .minute, .hour:
            return time.hour == 0 && time.minute == 0 ? day : strings.clock(hour: time.hour, minute: time.minute)
        case .day: return day
        case .month: return date.month == 1 ? strings.number(date.year) : strings.month(date.month)
        case .year: return strings.number(date.year)
        }
    }

    /// The place at a moment in full, down to a unit.
    func place(_ moment: Double, _ unit: PantrixChartTimeUnit) -> String {
        if let format { return format(Date(timeIntervalSince1970: moment), unit) }
        let (date, time) = clock.civil(moment)
        let day = strings.date(day: date.day, month: date.month, year: date.year)
        switch unit {
        case .second: return "\(day) \(strings.clock(hour: time.hour, minute: time.minute, second: time.second))"
        case .minute, .hour: return "\(day) \(strings.clock(hour: time.hour, minute: time.minute))"
        case .day: return day
        case .month: return strings.monthYear(month: date.month, year: date.year)
        case .year: return strings.number(date.year)
        }
    }

    /// The finest unit moments are told apart by.
    func unit(of moments: [Double]) -> PantrixChartTimeUnit {
        var finest = PantrixChartTimeUnit.year
        for moment in moments {
            let (date, time) = clock.civil(moment)
            let own: PantrixChartTimeUnit =
                if time.second != 0 { .second } else if time.hour != 0 || time.minute != 0 {
                    .minute
                } else if date.day != 1 { .day } else if date.month != 1 { .month } else { .year }
            finest = min(finest, own)
            if finest == .second { break }
        }
        return finest
    }

    /// The marks of a stretch of time: of the finest step whose marks fit, and none where no step's do. A stretch with
    /// no time in it has one mark, at its one moment, written as a place is.
    func marks(
        from: Double,
        to: Double,
        places: PantrixChartTimeUnit,
        fits: ([AxisMark]) -> Bool
    ) -> [AxisMark] {
        guard to > from else { return [AxisMark(at: from, text: place(from, places))] }
        for step in TimeStep.all {
            let marks = clock.marks(from: from, to: to, by: step).map { AxisMark(at: $0, text: mark($0, step.unit)) }
            if !marks.isEmpty, fits(marks) { return marks }
        }
        return []
    }
}
