import Foundation
import PantrixComponents
import PantrixFoundation

/// A series as it stands in the plot: at each place the level it starts from and the level its value reaches, in the
/// values of the axis.
struct RunLevels {
    let run: SeriesRun
    /// Where the series starts at each place: nought, or as far as the series of its stack before it have gone on its
    /// side of nought. For a range, its own lower value; for a step of a waterfall, what the steps before it have come
    /// to.
    let from: [Double]
    /// Where its value reaches at each place, and nil where it has none.
    let to: [Double?]
    /// Whether its value is the last of its stack on its side of nought at each place: the end of the stack's bar there
    /// is this series' own. Nil, it is at every place.
    var outer: [Bool]?

    func isOuter(_ index: Int) -> Bool { outer?[index] ?? true }

    /// Whether the series' marks start somewhere of their own in the plot: a range, the steps of a waterfall.
    var floats: Bool { run.bases != nil || run.tallies != nil }

    /// Whether the value at a place goes down: a step that takes away, a candle that falls.
    func falls(_ index: Int) -> Bool {
        guard index < to.count, let to = to[index] else { return false }
        return (run.highs != nil || run.tallies?[index] == .step) && to < from[index]
    }

    /// Stands series in the plot, each with the values it has.
    ///
    /// A series stands by itself on nought, and a series of a stack on those of its stack that come before it. Over
    /// nought a stack goes up and under it down, each side by itself. In a chart that stacks by percent a series of a
    /// stack stands as its shares.
    static func all(_ runs: [SeriesRun], isPercent: Bool = false) -> [RunLevels] {
        let values = isPercent ? shares(runs) : runs.map(\.values)
        var (over, under) = ([Pile: [Double]](), [Pile: [Double]]())
        return runs.enumerated().map { place, run in
            let own = values[place]
            if let tallies = run.tallies { return counted(run, own, tallies) }
            if let bases = run.bases { return RunLevels(run: run, from: bases.map { $0 ?? 0 }, to: own) }
            guard let pile = run.pile else {
                return RunLevels(run: run, from: [Double](repeating: 0, count: own.count), to: own)
            }
            let nought = [Double](repeating: 0, count: own.count)
            let later = runs.indices.filter { $0 > place && runs[$0].pile == pile }.map { values[$0] }
            return stacked(run, own, later, &over[pile, default: nought], &under[pile, default: nought])
        }
    }

    /// Each value of a stack's series at a place as its share of what the values of the stack come to there, under
    /// nought as well as over it; the values of the others as they are.
    private static func shares(_ runs: [SeriesRun]) -> [[Double?]] {
        var totals: [Pile: [Double]] = [:]
        for run in runs {
            guard let pile = run.pile else { continue }
            var sums = totals[pile] ?? [Double](repeating: 0, count: run.values.count)
            for (index, value) in run.values.enumerated() { sums[index] += abs(value ?? 0) }
            totals[pile] = sums
        }
        return runs.map { run in
            guard let sums = run.pile.flatMap({ totals[$0] }) else { return run.values }
            return zip(run.values, sums).map { value, sum in value.map { sum > 0 ? $0 / sum : 0 } }
        }
    }

    /// A waterfall: a step starts where the count stands and takes it on by its value; a total stands on nought and
    /// reaches what the count has come to, or its own value, from which the count then goes on. What a total with no
    /// value of its own reaches is counted here from the steps as they are, so that it stays level with them while they
    /// are on their way.
    private static func counted(_ run: SeriesRun, _ own: [Double?], _ tallies: [Tally]) -> RunLevels {
        var (from, to, count) = ([Double](), [Double?](), 0.0)
        for (value, tally) in zip(own, tallies) {
            switch tally {
            case .step:
                from.append(count)
                count += value ?? 0
                to.append(value == nil ? nil : count)
            case .reset:
                from.append(0)
                count = value ?? count
                to.append(value)
            case .sum:
                from.append(0)
                to.append(count)
            }
        }
        return RunLevels(run: run, from: from, to: to)
    }

    /// One series of a stack, on what its stack has reached before it. The series that come later say whether a value
    /// of this one is the stack's last on its side.
    private static func stacked(
        _ run: SeriesRun,
        _ own: [Double?],
        _ later: [[Double?]],
        _ over: inout [Double],
        _ under: inout [Double]
    ) -> RunLevels {
        var (from, to, outer) = ([Double](), [Double?](), [Bool]())
        for (index, value) in own.enumerated() {
            let goesDown = value.map { $0 < 0 } ?? false
            from.append(goesDown ? under[index] : over[index])
            if let value {
                if goesDown { under[index] += value } else { over[index] += value }
            }
            to.append(value == nil ? nil : goesDown ? under[index] : over[index])
            // Nought itself takes a stack nowhere.
            outer.append(
                value == nil || !later.contains { ($0[index] ?? 0) != 0 && (($0[index] ?? 0) < 0) == goesDown }
            )
        }
        return RunLevels(run: run, from: from, to: to, outer: outer)
    }
}

/// The series of a chart as they stand in its plot: the levels each starts from and reaches, and the bars of a place
/// shared out among the series that have bars.
struct Stand {
    let levels: [RunLevels]
    let slots: BarSlots

    init(_ runs: [SeriesRun], isPercent: Bool = false) {
        levels = RunLevels.all(runs, isPercent: isPercent)
        slots = BarSlots(runs)
    }

    func levels(of key: String) -> RunLevels? { levels.first { $0.run.series.key == key } }

    /// Values of series in the order a stack shows them at a place: the series of a stack together, where the first of
    /// them is given, from the one that stands highest down; a series by itself where it is given. A tooltip and a
    /// screen reader read a stack so, as it is seen.
    func inStackOrder(_ points: [PantrixChartPoint], at index: Int) -> [PantrixChartPoint] {
        func pile(_ point: PantrixChartPoint) -> Pile? { levels(of: point.series)?.run.pile }
        func middle(_ point: PantrixChartPoint) -> Double {
            guard let levels = levels(of: point.series) else { return 0 }
            return (levels.from[index] + (levels.to[index] ?? levels.from[index])) / 2
        }
        var told: Set<Pile> = []
        return points.flatMap { point -> [PantrixChartPoint] in
            guard let own = pile(point) else { return [point] }
            guard told.insert(own).inserted else { return [] }
            return points.filter { pile($0) == own }.sorted { middle($0) > middle($1) }
        }
    }
}
