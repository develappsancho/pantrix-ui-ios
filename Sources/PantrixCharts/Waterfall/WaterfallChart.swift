import PantrixComponents
import PantrixFoundation
import SwiftUI

/// How an amount comes about: each bar starts where the one before it ended, up for what was added and down for what
/// was taken away, with totals that stand on nought.
///
/// ```swift
/// PantrixWaterfallChart(
///     data: moves,
///     x: { $0.name },
///     y: { $0.amount },
///     name: "Cash",
///     total: { $0.isTotal },
///     labels: PantrixChartDataLabels()
/// )
/// ```
///
/// It is a `PantrixChart` of one `PantrixWaterfallSeries`, which says how the steps are counted and what a total is.
public struct PantrixWaterfallChart: View {
    private let chart: PantrixChart

    /// - Parameters:
    ///   - data: The rows, in the order the chart has them.
    ///   - x: Where a row stands along the chart: a name, a day, anything that is equal to itself.
    ///   - y: What a row adds, or under nought what it takes away.
    ///   - name: What the values are, for the tooltip and a screen reader.
    ///   - total: Whether a row is a total, or nil for a chart that has none.
    ///   - connectors: Whether a line leads from the end of each bar to the next.
    ///   - color: The colour of the totals, or nil for the theme's.
    ///   - orientation: Which way the places go: along the chart's foot, or down its side.
    ///   - labels: The values written at their marks, or nil for none.
    ///   - xAxis: The axis of the places. Nil draws nothing of it.
    ///   - yAxis: The axis of the values. Nil draws nothing of it.
    ///   - marks: The lines and the bands drawn in the plot besides the series.
    ///   - tooltip: What is shown for the place that is pointed at. Nil shows none.
    ///   - zoom: What lets the reader look closer at a part of the places, or nil for all of them and no more.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader has hidden and what they point at: the chart's own where none is given.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, it is the names of
    ///     its series.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: it is a `PantrixChart`'s, `Chart_<tagKey>`.
    ///   - onSelect: Called with the value that is pressed.
    ///   - empty: What the chart shows in its plot while it has no value to draw, in the place of the theme's words for
    ///     it.
    public init<Row, Empty: View>(
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        name: String,
        total: ((Row) -> Bool)? = nil,
        connectors: Bool = true,
        color: Color? = nil,
        orientation: PantrixChartOrientation = .vertical,
        labels: PantrixChartDataLabels? = nil,
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        marks: [any PantrixChartMark] = [],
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
        let series = [
            PantrixWaterfallSeries(
                key: "steps",
                name: name,
                data: data,
                x: x,
                y: y,
                total: total,
                color: color,
                connectors: connectors,
                labels: labels
            )
        ]
        chart = PantrixChart(
            series: series,
            xAxis: xAxis,
            yAxis: yAxis,
            marks: marks,
            orientation: orientation,
            legend: nil,
            tooltip: tooltip,
            zoom: zoom,
            export: export,
            state: state,
            accessibilityLabel: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: empty
        )
    }

    public var body: some View { chart }
}
