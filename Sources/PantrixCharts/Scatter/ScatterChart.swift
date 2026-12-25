import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A scatter chart: points set out by two values, one along the chart and one up it, to show how the two go together.
/// With a third value for the size of each point it is a bubble chart.
///
/// The chart is given its `series`, and each of them carries its own rows: where a row stands along the chart, where up
/// it, and, for bubbles, how large it is. Both of its axes are of values: each goes from a round number under the least
/// of its values to one over the most, and marks round values between. A chart with bubbles keeps room at the ends of
/// its axes for the largest of them, so that none is cut by the plot's edge.
///
/// ```swift
/// PantrixScatterChart(
///     series: [
///         PantrixScatterSeries(key: "europe", name: "Europe", data: europe, x: { $0.income }, y: { $0.years }),
///         PantrixScatterSeries(key: "asia", name: "Asia", data: asia, x: { $0.income }, y: { $0.years })
///     ],
///     xAxis: PantrixChartAxis(title: "Income"),
///     yAxis: PantrixChartAxis(title: "Life expectancy"),
///     accessibilityLabel: "Life expectancy by income",
///     tagKey: "countries"
/// )
/// .frame(height: 260)
/// ```
///
/// Around the points stand the parts a chart with places has, each given by what describes it and taken away by nil:
/// the two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the
/// `tooltip`, which shows the values of the point that is pointed at. A line at a value of either axis, and a band
/// between two, are drawn with the points for them to be read by; a mark's `x` is here a value of the axis along the
/// chart.
///
/// A pointer over a point, or near it, points at it; a finger does by a tap, and a tap on the point it points at lets
/// go of it. Where points lie on one another, the smallest under the pointer is the one pointed at. With the keyboard
/// the chart is one stop: the arrows along the chart go from point to point of a series, as they stand along the chart,
/// the arrows up and down go to the series before and after, Home and End to the series' first point and its last, and
/// Escape lets go. A press, Return or the space bar on a point calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each point with what it is called and its values,
/// series by series; the legend's entries are switches. A chart of more than two hundred points is told by its label
/// alone. Looked at closer, the chart says which part of it is in view, and what is out of view is not read.
///
/// The chart fills the room it is given, and in a page that scrolls its plot is as tall as the chart's style says, a
/// legend above or under it adding its own. In a language read from the right the values along the chart run from the
/// right, and those up it are written at the right.
public struct PantrixScatterChart: View {
    private let series: [PantrixScatterSeries]
    private let xAxis: PantrixChartAxis?
    private let yAxis: PantrixChartAxis?
    private let sizes: PantrixBubbleSizes?
    private let marks: [any PantrixChartMark]
    private let given: ChartGiven

    /// - Parameters:
    ///   - series: The series, in the order they are listed. Their keys tell them apart.
    ///   - xAxis: The axis of the values along the chart, under it. Its title is what those values are called in the
    ///     tooltip and to a screen reader. Nil draws nothing of it.
    ///   - yAxis: The axis of the values up the chart, beside it. Nil draws nothing of it.
    ///   - sizes: What the bubbles' sizes measure: what a size is called in the tooltip and to a screen reader, how one
    ///     is written, and which the largest bubble stands for. Nil leaves all three to the chart.
    ///   - marks: The lines and the bands drawn in the plot besides the points.
    ///   - legend: Where the names of the series stand. Nil shows none.
    ///   - tooltip: What is shown for the point that is pointed at: its heading is what the point is called, and under
    ///     it a row for each of its values. Its `crosshair` is a line across the plot and one up it through the point,
    ///     and its `format` writes the value up the chart; `shared` is not read. Nil shows none.
    ///   - zoom: What lets the reader look closer at a part of the chart's values, across it and up it alike, and move
    ///     what is in view every way. Both axes are marked anew for the values in view, and what lies past the plot's
    ///     edges is cut off. A scatter chart has no navigator: its `navigator` is not read, nor is its `fitValues`. Nil
    ///     shows all the chart's values and no more.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader has hidden, what they point at and the parts in view: the chart's own where none is
    ///     given. A point is pointed at by a selection whose `x` is its place among its series' rows, counted from
    ///     nought, and whose `series` is its series' key.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its series.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `ScatterChart_<tagKey>`, and inside it are its plot `Plot`,
    ///     a point `Point_<series' key>_<number>`, the number being its row's counted from one, the legend's entry of a
    ///     series `Legend_<series' key>` and the tooltip `Tooltip`.
    ///   - onSelect: Called with the point that is pressed: its `x` is its place among its series' rows, counted from
    ///     nought, its `label` what it is called, and its `value` its value up the chart.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        series: [PantrixScatterSeries],
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        sizes: PantrixBubbleSizes? = nil,
        marks: [any PantrixChartMark] = [],
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        zoom: PantrixChartZoom? = nil,
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        self.series = series
        self.xAxis = xAxis
        self.yAxis = yAxis
        self.sizes = sizes
        self.marks = marks
        given = ChartGiven(
            component: "ScatterChart",
            part: "series",
            legend: legend,
            tooltip: tooltip,
            zoom: zoom,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            let parts = ScatterParts(
                series,
                hidden: site.state.hidden,
                site.look,
                site.strings,
                xAxis: xAxis,
                yAxis: yAxis,
                sizes: sizes,
                format: given.tooltip?.format,
                marks: marks
            )
            var pointing = site.pointing
            let _ = pointing.zoomsValues = true
            MarksChart(
                look: site.look,
                label: parts.told(given.label ?? site.strings.saidOfChart(series.map(\.name))),
                pointing: pointing,
                writing: site.writing,
                frame: site.frame(entries: parts.entries, count: series.count),
                runs: parts.runsInMotion,
                places: parts.places
            ) { ScatterMarks(parts, in: $0, site) }
        }
    }
}
