import PantrixFoundation
import SwiftUI

/// A range an elastic date picker's quick menu offers by its name: "Today", "This week". A range the picker shows that
/// is one of these is called by the name too.
public struct PantrixQuickRange: Hashable, Sendable, CustomStringConvertible {
    /// The range's name, in the reader's language.
    public let label: String
    /// The range.
    public let range: PantrixTimeRange

    /// - Parameters:
    ///   - label: The range's name, in the reader's language.
    ///   - range: The range.
    public init(label: String, range: PantrixTimeRange) {
        self.label = label
        self.range = range
    }

    /// Elastic UI's eight, by name: today, this week, this month and this year, from the start of each to its end;
    /// yesterday; and the week, the month and the year to now.
    ///
    /// - Parameter strings: The words they are named in, `theme.strings`.
    public static func commonlyUsed(_ strings: PantrixStrings) -> [PantrixQuickRange] {
        func start(of unit: PantrixTimeUnit) -> PantrixTimePoint { .relative(0, unit, roundTo: unit) }
        func whole(_ point: PantrixTimePoint) -> PantrixTimeRange { PantrixTimeRange(start: point, end: point) }
        func toNow(_ unit: PantrixTimeUnit) -> PantrixTimeRange { PantrixTimeRange(start: start(of: unit), end: .now) }
        return [
            PantrixQuickRange(label: strings.today, range: whole(start(of: .days))),
            PantrixQuickRange(label: strings.thisWeek, range: whole(start(of: .weeks))),
            PantrixQuickRange(label: strings.thisMonth, range: whole(start(of: .months))),
            PantrixQuickRange(label: strings.thisYear, range: whole(start(of: .years))),
            PantrixQuickRange(label: strings.yesterday, range: whole(.relative(-1, .days, roundTo: .days))),
            PantrixQuickRange(label: strings.weekToDate, range: toNow(.weeks)),
            PantrixQuickRange(label: strings.monthToDate, range: toNow(.months)),
            PantrixQuickRange(label: strings.yearToDate, range: toNow(.years))
        ]
    }

    public var description: String { "\(label) (\(range))" }
}

/// The ranges a person chose lately, the latest first: what an elastic date picker that is given these lists under its
/// quick menu's "Recently used", and records each range the person applies in. A range the app sets is not recorded.
///
/// ```swift
/// @State private var recent = PantrixRecentRanges()
///
/// PantrixElasticDatePicker(range: $range, recentlyUsed: recent)
/// ```
@Observable
@MainActor
public final class PantrixRecentRanges {
    /// The ranges, the latest first.
    public private(set) var ranges: [PantrixTimeRange]
    /// How many are kept.
    public let max: Int

    /// - Parameters:
    ///   - initial: The ranges it starts with, the latest first.
    ///   - max: How many are kept.
    public init(initial: [PantrixTimeRange] = [], max: Int = 10) {
        precondition(max > 0, "Recently used ranges are one at the least: \(max)")
        self.max = max
        var seen: Set<PantrixTimeRange> = []
        ranges = Array(initial.filter { seen.insert($0).inserted }.prefix(max))
    }

    /// Puts a range first, and drops it where it was before, and the oldest past `max`.
    ///
    /// - Parameter range: The range.
    public func record(_ range: PantrixTimeRange) {
        ranges = Array(([range] + ranges.filter { $0 != range }).prefix(max))
    }

    /// Forgets every range.
    public func clear() { ranges = [] }
}
