import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart's series set out along the places their rows name: every place any series names, once, in the order they are
/// first named, and for each series its value at each of them.
struct CartesianModel {
    /// The places, as the series' `x` gave them.
    let places: [AnyHashable]
    /// The series, each with a value or none for every place.
    let runs: [SeriesRun]
    /// When each place is, in seconds from the start of 1970, for a chart whose places are moments: they stand in the
    /// order of time then.
    let times: [Double]?
    /// What number each place is, for a chart whose places are numbers on a numeric axis: they stand in the order of
    /// their numbers then.
    let numbers: [Double]?
    private let positions: [AnyHashable: Int]

    /// Sets series out along the places they name.
    ///
    /// A place is one place for every series that names it, by being equal: the later of two rows of one series that
    /// name a place is the one that counts. Where every place is a moment they stand in the order of time, whatever the
    /// order of the rows; and on a numeric axis, where every one of them is a number, in the order of their numbers.
    init(_ series: [any PantrixChartSeries], isNumeric: Bool = false) {
        let series = series.compactMap { $0 as? any DrawnSeries }
        precondition(
            Set(series.map(\.key)).count == series.count,
            "The series of a chart are told apart by their keys, and two have the same: \(series.map(\.key))"
        )
        let read = series.map { $0.points() }
        var named: [AnyHashable] = []
        var seen: Set<AnyHashable> = []
        for points in read { for point in points where seen.insert(point.x).inserted { named.append(point.x) } }
        let moments = named.compactMap { $0.base as? Date }
        let numbers = isNumeric ? named.compactMap { number(in: $0) } : []
        if !named.isEmpty, moments.count == named.count {
            let sorted = moments.sorted()
            places = sorted.map { AnyHashable($0) }
            times = sorted.map(\.timeIntervalSince1970)
            self.numbers = nil
        } else if !named.isEmpty, numbers.count == named.count {
            let order = zip(named, numbers).sorted { $0.1 < $1.1 }
            places = order.map(\.0)
            self.numbers = order.map(\.1)
            times = nil
        } else {
            places = named
            times = nil
            self.numbers = nil
        }
        let positions = Dictionary(uniqueKeysWithValues: places.enumerated().map { ($1, $0) })
        self.positions = positions
        runs = series.enumerated().map { place, one in
            SeriesRun(one, place: place, points: read[place], positions: positions)
        }
    }

    /// Where a place stands among the places, counted from nought, or nil where no series names it.
    func index(of place: AnyHashable) -> Int? { positions[place] }

    /// The series that are drawn: all but those whose keys are hidden.
    func shown(without hidden: Set<String>) -> [SeriesRun] { runs.filter { !hidden.contains($0.series.key) } }
}

/// The number a place is, of whatever kind of number, or nil for one that is none.
func number(in place: AnyHashable) -> Double? {
    switch place.base {
    case let value as Double: value.drawn
    case let value as any BinaryInteger: Double(value)
    case let value as any BinaryFloatingPoint: Double(value).drawn
    case let value as Decimal: NSDecimalNumber(decimal: value).doubleValue.drawn
    default: nil
    }
}

/// What a place of a waterfall is.
enum Tally {
    /// A step: it starts where the count stands, and takes the count on by its value.
    case step
    /// A total with no value of its own: it stands on nought and shows what the count has come to.
    case sum
    /// A total with a value of its own: it stands on nought, and the count goes on from its value.
    case reset
}

/// A series along the places of its chart.
struct SeriesRun {
    let series: any PantrixChartSeries
    let drawing: SeriesKind
    /// Where it stands among its chart's series, counted from nought, the hidden ones among them: a series keeps its
    /// colour while another is out of sight.
    let place: Int
    /// Its value at each of the chart's places. For a range, the higher of its two; for a waterfall, what a step adds
    /// and what a total comes to; for a candle, its close.
    var values: [Double?]
    /// Where its mark starts at each place, for a series whose marks start where its rows say.
    var bases: [Double?]?
    /// What each place of a waterfall is.
    let tallies: [Tally]?
    /// The highest and the lowest each candle reached.
    var highs: [Double?]?
    var lows: [Double?]?
    /// The colour of each candle of its own.
    let colors: [Color?]?

    fileprivate init(
        _ series: any DrawnSeries,
        place: Int,
        points: [SeriesPoint],
        positions: [AnyHashable: Int]
    ) {
        self.series = series
        drawing = series.drawing
        self.place = place
        let count = positions.count
        var none: Double?
        if case .line(let look) = series.drawing, look.missing == .zero { none = 0 }
        var values = [Double?](repeating: none, count: count)
        var (bases, highs, lows) = (
            [Double?](repeating: nil, count: count), [Double?](repeating: nil, count: count),
            [Double?](repeating: nil, count: count)
        )
        var colors = [Color?](repeating: nil, count: count)
        var totals: Set<Int> = []
        for point in points {
            guard let index = positions[point.x] else { continue }
            values[index] = point.value ?? none
            bases[index] = point.from
            highs[index] = point.high
            lows[index] = point.low
            colors[index] = point.color
            if point.isTotal { totals.insert(index) } else { totals.remove(index) }
        }
        switch series.drawing {
        case .candles:
            (self.bases, self.highs, self.lows) = (bases, highs, lows)
            self.colors = colors.contains { $0 != nil } ? colors : nil
            tallies = nil
        case .range:
            (self.bases, self.highs, self.lows, self.colors) = (bases, nil, nil, nil)
            tallies = nil
        case .waterfall:
            (self.bases, self.highs, self.lows, self.colors) = (nil, nil, nil, nil)
            tallies = Self.tallied(&values, totals)
        case .line, .bar:
            (self.bases, self.highs, self.lows, self.colors) = (nil, nil, nil, nil)
            tallies = nil
        }
        self.values = values
    }

    /// What each place of a waterfall is. A total with no value of its own is given what the steps before it come to:
    /// from then on the place has a value, as every place with a bar has.
    private static func tallied(_ values: inout [Double?], _ totals: Set<Int>) -> [Tally] {
        var count = 0.0
        return values.indices.map { index in
            guard totals.contains(index) else {
                count += values[index] ?? 0
                return .step
            }
            if let value = values[index] {
                count = value
                return .reset
            }
            values[index] = count
            return .sum
        }
    }

    /// What the series stands on others with: its stack, of the axis it is read by. Nil for a series by itself.
    var pile: Pile? { series.stack.map { Pile(axis: series.axis, stack: $0) } }

    /// Whether the series is drawn as bars: a chart that has any gives each place a band of its width.
    var hasBars: Bool {
        switch drawing {
        case .line: false
        case .bar, .waterfall, .candles: true
        case .range(let look): look.kind == .bar
        }
    }

    /// Whether what the series draws stands on nought, so that its axis takes nought in where it says nothing else.
    var standsOnNought: Bool {
        switch drawing {
        case .line(let look): look.fill != .none
        case .bar, .waterfall: true
        case .range, .candles: false
        }
    }

    /// Whether the series' bars stand behind those of the others, as wide as all of them: drawn first, read last.
    var standsBehind: Bool { if case .bar(true, _) = drawing { true } else { false } }

    var isCandles: Bool { if case .candles = drawing { true } else { false } }
}

struct Pile: Hashable {
    let axis: PantrixChartYAxis
    let stack: String
}

/// The least and the most of the values a chart draws.
struct Extent: Equatable {
    var least: Double
    var most: Double

    init?(_ values: some Sequence<Double>) {
        var found: (Double, Double)?
        for value in values { found = found.map { (min($0.0, value), max($0.1, value)) } ?? (value, value) }
        guard let found else { return nil }
        (least, most) = found
    }

    /// The least and the most of the levels series reach in the plot, or nil where they have no value at all: for the
    /// series of a stack of what the stack comes to, for a range of its lower values too, and for candles of the ends
    /// of their wicks.
    ///
    /// - Parameters:
    ///   - runs: The series.
    ///   - more: What else is drawn against their axis.
    ///   - isPercent: Whether a stack stands as its shares.
    ///   - within: The places that are asked for, or nil for all of them.
    init?(_ runs: [SeriesRun], and more: [Double] = [], isPercent: Bool = false, within: Range<Int>? = nil) {
        var reached = more
        for levels in RunLevels.all(runs, isPercent: isPercent) {
            for index in levels.to.indices where within?.contains(index) ?? true {
                guard let to = levels.to[index] else { continue }
                reached.append(to)
                // Where a range starts is as much a level of the plot as where it ends.
                if levels.run.bases != nil { reached.append(levels.from[index]) }
                reached += [levels.run.highs?[index], levels.run.lows?[index]].compactMap(\.self)
            }
        }
        self.init(reached)
    }
}
