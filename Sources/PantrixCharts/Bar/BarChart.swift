import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Bars from nought to the values of rows, each series named by what it reads from a row, side by side at a place or
/// stacked, up from the chart's foot or along from its side.
///
/// ```swift
/// PantrixBarChart(
///     data: months,
///     x: { $0.name },
///     values: [
///         PantrixChartValue("online", "Online") { $0.online },
///         PantrixChartValue("shops", "Shops") { $0.shops }
///     ],
///     stacking: .normal,
///     labels: PantrixChartDataLabels(total: true)
/// )
/// ```
///
/// Its axis of values takes nought in unless the axis says otherwise: a bar's length is read as an amount. It is a
/// `PantrixChart` of bars, and is pointed at, read and looked at closer as that is.
public struct PantrixBarChart: View {
    private let chart: PantrixChart

    /// - Parameters:
    ///   - data: The rows, in the order the chart has them.
    ///   - x: Where a row stands along the chart: a name, a day, anything that is equal to itself.
    ///   - values: The series, each by what it reads from a row.
    ///   - stacking: How the series stand on one another: as their values, or as their shares of what they come to.
    ///     Nil, each stands on nought by itself.
    ///   - orientation: Which way the places go: along the chart's foot, or down its side.
    ///   - labels: The values written at their marks, or nil for none.
    ///   - xAxis: The axis of the places. Nil draws nothing of it.
    ///   - yAxis: The axis of the values. Nil draws nothing of it.
    ///   - secondYAxis: The second axis of the values, drawn where a value is read by it.
    ///   - marks: The lines and the bands drawn in the plot besides the series.
    ///   - legend: Where the names of the series stand. Nil shows none.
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
        values: [PantrixChartValue<Row>],
        stacking: PantrixChartStacking? = nil,
        orientation: PantrixChartOrientation = .vertical,
        labels: PantrixChartDataLabels? = nil,
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        secondYAxis: PantrixChartAxis? = PantrixChartAxis(),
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
        let series = values.map { value in
            PantrixBarSeries(
                key: value.key,
                name: value.name,
                data: data,
                x: x,
                y: value.y,
                color: value.color,
                stack: stacking == nil ? nil : "all",
                axis: value.axis,
                labels: labels,
                pattern: value.pattern
            )
        }
        chart = PantrixChart(
            series: series,
            xAxis: xAxis,
            yAxis: yAxis,
            secondYAxis: secondYAxis,
            marks: marks,
            stacking: stacking ?? .normal,
            orientation: orientation,
            legend: legend,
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
