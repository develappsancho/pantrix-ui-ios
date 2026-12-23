import Foundation
import PantrixFoundation

/// A range of time put into words, in the order Elastic UI takes: by its name, "Today"; or, where it ends or starts
/// now, as "Last 15 minutes" or "Next 2 hours"; or by its two ends, each in its own words.
struct TimeWording {
    let strings: PantrixStrings
    let now: Date
    let offsetAt: PantrixUTCOffset
    let firstDayOfWeek: Int
    /// Whether an end that is an amount from now is put in the unit that reads best, "~ 2 hours ago" for 90 minutes, or
    /// keeps its own.
    let roundsUnits: Bool
    let is24Hour: Bool

    var moments: MomentText { MomentText(strings: strings, offsetAt: offsetAt, is24Hour: is24Hour) }

    func range(_ range: PantrixTimeRange, named: [PantrixQuickRange]) -> String {
        name(of: range, among: named)
            ?? strings.timeWords.range(end(range.start, asEnd: false), end(range.end, asEnd: true))
    }

    /// The name of a range, or nil for one that is said by its two ends.
    func name(of range: PantrixTimeRange, among named: [PantrixQuickRange]) -> String? {
        if let named = named.first(where: { $0.range == range }) { return named.label }
        let words = strings.timeWords
        func rounded(_ phrase: String, _ unit: PantrixTimeUnit?) -> String {
            unit.map { words.rounded(phrase, to: $0) } ?? phrase
        }
        return switch (range.start, range.end) {
        case (.relative(let amount, let unit, let roundTo), .now) where amount < 0:
            rounded(words.last(-amount, unit), roundTo)
        case (.now, .relative(let amount, let unit, let roundTo)) where amount > 0:
            rounded(words.next(amount, unit), roundTo)
        default: nil
        }
    }

    /// One end in words: a moment, now, or a distance from now.
    ///
    /// - Parameters:
    ///   - point: The end.
    ///   - asEnd: Whether it ends the range.
    func end(_ point: PantrixTimePoint, asEnd: Bool) -> String {
        guard case .relative(let amount, let unit, let roundTo) = point else {
            if case .absolute(let moment) = point { return moments.written(moment) }
            return strings.timeWords.now
        }
        let moment = point.resolve(now: now, asEnd: asEnd, firstDayOfWeek: firstDayOfWeek, offsetAt: offsetAt)
        let seconds = Int(moment.timeIntervalSince(now))
        // No distance is now, rounded or not: "~ 0 seconds ago" says nothing more.
        guard seconds != 0 else { return strings.timeWords.now }
        func distance(_ count: Int, _ unit: PantrixTimeUnit, isRough: Bool) -> String {
            seconds < 0
                ? strings.timeWords.ago(count, unit, approximate: isRough)
                : strings.timeWords.fromNow(count, unit, approximate: isRough)
        }
        if roundsUnits {
            let best = TimeDistance(seconds: abs(seconds))
            return distance(best.count, best.unit, isRough: true)
        }
        return roundTo == nil
            ? distance(abs(amount), unit, isRough: false)
            : distance(TimeDistance.count(of: unit, in: abs(seconds)), unit, isRough: true)
    }
}

/// How far a moment is from another, in the largest unit it reads well in: under 45 seconds in seconds, under 45
/// minutes in minutes, under 22 hours in hours, under 26 days in days, under 11 months in months, and years after.
struct TimeDistance: Equatable {
    let count: Int
    let unit: PantrixTimeUnit

    init(seconds: Int) {
        let bounds: [(PantrixTimeUnit, Int)] = [
            (.seconds, 45), (.minutes, 45), (.hours, 22), (.days, 26), (.months, 11)
        ]
        unit = bounds.first { Self.count(of: $0.0, in: seconds) < $0.1 }?.0 ?? .years
        count = max(unit == .seconds ? 0 : 1, Self.count(of: unit, in: seconds))
    }

    /// How many of a unit some seconds are, to the nearest: a month taken as 30 days and a year as 365.
    static func count(of unit: PantrixTimeUnit, in seconds: Int) -> Int {
        let length =
            switch unit {
            case .seconds: 1
            case .minutes: 60
            case .hours: 3600
            case .days: 86_400
            case .weeks: 86_400 * 7
            case .months: 86_400 * 30
            case .years: 86_400 * 365
            }
        return (seconds + length / 2) / length
    }
}
