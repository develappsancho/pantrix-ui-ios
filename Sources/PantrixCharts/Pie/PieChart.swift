import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A pie chart: the parts of a whole as the slices of a disc, each as much of the turn as its value is of their sum.
/// With a `hole` in its middle it is a ring, a donut, which has room in the hole for a total or a title.
///
/// The pie is given its `slices`, each with a key, a name and a value. They lie in the order they are given, or the
/// order `sort` says, clockwise from `startAngle`, and take a whole turn or the `sweepAngle` it is given: half of one
/// for a half pie. Each is in the theme's chart colour for its place unless it names its own. A slice whose value is no
/// number, or is not over nought, has no part of the pie, and keeps its place in the legend. Where the pie is given
/// `others`, its smallest slices are gathered into one, last.
///
/// ```swift
/// PantrixPieChart(
///     slices: [
///         PantrixPieSlice("direct", "Direct", 420), PantrixPieSlice("search", "Search", 310),
///         PantrixPieSlice("social", "Social", 150)
///     ],
///     hole: 0.6,
///     accessibilityLabel: "Visits by where they came from",
///     tagKey: "sources"
/// )
/// .frame(height: 220)
/// ```
///
/// Around the pie stand the parts a chart with axes has, each given by what describes it and taken away by nil: the
/// `legend`, which lists the slices and takes one out of the pie when its entry is pressed, and the `tooltip`, which
/// shows the value of the slice that is pointed at and its share of the whole.
///
/// A pointer over a slice points at it; a finger does by a tap, and a tap on the slice it points at lets go of it. With
/// the keyboard the pie is one stop: the arrows go from slice to slice round the pie, and past the last to the first
/// again, Home and End to the first and the last, and Escape lets go. The slice stands out past the pie's rim. A press,
/// Return or the space bar on it calls `onSelect`.
///
/// To a screen reader the pie is its `accessibilityLabel`, then each slice with its value and its share, in the slices'
/// order; the legend's entries are switches.
///
/// The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend
/// above or under it adding its own. The pie is the largest that has room in what the legend leaves, in the middle of
/// it: of a half pie, the half that is drawn. Where its labels are written outside it, it keeps room for them at its
/// sides, and where that room would leave it less than half as large, it writes on its slices only. The pie turns the
/// same way in a language read from the right; its legend and its tooltip follow the reading direction.
public struct PantrixPieChart: View {
    private let slices: [PantrixPieSlice]
    private let hole: Double
    private let turn: PieTurn
    private let sort: PantrixPieSort
    private let others: PantrixPieOthers?
    private let labels: PantrixChartDataLabels?
    private let given: ChartGiven
    private let center: (() -> AnyView)?

    /// - Parameters:
    ///   - slices: The slices, in the order they lie in the pie where `sort` keeps it. Their keys tell them apart.
    ///   - hole: How much of the pie's radius is cut out of its middle: nought for a whole pie, and six tenths for a
    ///     ring with room to write in. No more than nine tenths.
    ///   - startAngle: Where the first slice begins, in degrees clockwise from twelve o'clock: 270 begins at nine
    ///     o'clock.
    ///   - sweepAngle: How many degrees the slices take together: a whole turn, 360, or 180 for a half pie, from over
    ///     nought up to a whole turn.
    ///   - sort: The order the slices lie in: as given, the largest first or the smallest first.
    ///   - others: How the smallest slices are gathered into one. Nil gathers none.
    ///   - labels: What is written about the slices: each slice's share of the whole, or its value as the labels'
    ///     `format` writes it. On a slice it is written in black or white, whichever reads on the slice; outside it,
    ///     the slice's name comes before it, with a line in the slice's colour leading to it. Their `position` says
    ///     where: `outside` outside every slice, `auto` on each slice that holds its words and outside the others, and
    ///     any other on the slices only, where a slice too small to hold its words has none. Nil writes nothing.
    ///   - legend: Where the names of the slices stand. Nil shows none.
    ///   - tooltip: What is shown for the slice that is pointed at: its value, as the tooltip's `format` writes it or
    ///     in the theme's language, and its share of the whole. Nil shows none. Whether it is `shared` and whether it
    ///     has a `crosshair` say nothing to a pie.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. What stands
    ///     in the hole is not in the file.
    ///   - state: What the reader has hidden and what they point at: the chart's own where none is given. A slice is
    ///     hidden by its key, and pointed at by a selection whose `x` is its key.
    ///   - accessibilityLabel: What the pie shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its slices.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `PieChart_<tagKey>`, and inside it are the pie `Plot`, a
    ///     slice `Slice_<number>` counted from one, the legend's entry of a slice `Legend_<slice's key>` and the
    ///     tooltip `Tooltip`.
    ///   - onSelect: Called with the slice that is pressed: its key as the point's `series` and its `x`, its name, its
    ///     value, and what the pie writes for it.
    ///   - center: What stands in the hole of a ring: a total, a title. It has the largest box the hole holds, of a
    ///     half ring in the half that is drawn. A whole pie has no place for it.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Center: View, Empty: View>(
        slices: [PantrixPieSlice],
        hole: Double = 0,
        startAngle: Double = 0,
        sweepAngle: Double = 360,
        sort: PantrixPieSort = .given,
        others: PantrixPieOthers? = nil,
        labels: PantrixChartDataLabels? = nil,
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder center: @escaping () -> Center = { EmptyView() },
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        precondition((0...0.9).contains(hole), "A pie's hole is from nought to nine tenths of its radius: \(hole)")
        precondition(
            sweepAngle > 0 && sweepAngle <= 360,
            "A pie takes some of a turn, and no more: \(sweepAngle)"
        )
        self.slices = slices
        self.hole = hole
        turn = PieTurn(start: startAngle, sweep: sweepAngle)
        self.sort = sort
        self.others = others
        self.labels = labels
        given = ChartGiven(
            component: "PieChart",
            part: "slice",
            legend: legend,
            tooltip: tooltip,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
        self.center = hole > 0 ? slot(center) : nil
    }

    public var body: some View {
        ChartHost(given) { site in
            let parts = PieParts(
                PieModel(slices, sort, others, othersName: site.strings.others),
                hidden: site.state.hidden,
                site.look,
                site.strings,
                format: given.tooltip?.format,
                labels: labels,
                turn: turn
            )
            var frame = site.frame(entries: parts.entries, count: slices.count)
            let _ = frame.center = center
            MarksChart(
                look: site.look,
                label: given.label ?? site.strings.saidOfChart(slices.map(\.name)),
                pointing: site.pointing,
                writing: site.writing,
                frame: frame,
                runs: [PieMarks.run: parts.amounts],
                places: parts.model.slices.map(\.key)
            ) { PieMarks(parts, hole: hole, site.writing, in: $0) }
        }
    }
}
