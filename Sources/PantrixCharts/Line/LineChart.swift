import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Lines through the values of rows, each series named by what it reads from a row.
///
/// ```swift
/// PantrixLineChart(
///     data: months,
///     x: { $0.name },
///     values: [
///         PantrixChartValue("desktop", "Desktop") { $0.desktop },
///         PantrixChartValue("mobile", "Mobile", dash: .dashed) { $0.mobile }
///     ],
///     tagKey: "visits"
/// )
/// .frame(height: 240)
/// ```
///
/// It is a `PantrixChart` of lines, and is pointed at, read and looked at closer as that is. Lines read from other
/// rows, or a line over bars, are a `PantrixChart`'s.
public struct PantrixLineChart: View {
    private let chart: PantrixChart

    /// - Parameters:
    ///   - data: The rows, in the order the chart has them.
    ///   - x: Where a row stands along the chart: a name, a day, anything that is equal to itself.
    ///   - values: The series, each by what it reads from a row.
    ///   - curve: How the lines go from a point to the next.
    ///   - missing: What a line does where a row has no value.
    ///   - labels: The values written at their marks, or nil for none.
    ///   - xAxis: The axis of the places. Nil draws nothing of it.
    ///   - yAxis: The axis of the values. Nil draws nothing of it.
    ///   - secondYAxis: The second axis of the values, drawn where a value is read by it.
    ///   - marks: The lines and the bands drawn in the plot besides the series.
    ///   - legend: Where the names of the series stand. Nil shows none.
    ///   - tooltip: What is shown for the place that is pointed at. Nil shows none.
    ///   - zoom: What lets the reader look closer at a part of the places, or nil for all of them and no more.
    ///   - decimation: How a line with more points in view than the plot has room for is drawn through fewer of them.
    ///     Nil draws every point.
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
        curve: PantrixChartCurve = .linear,
        missing: PantrixChartMissing = .gap,
        labels: PantrixChartDataLabels? = nil,
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        secondYAxis: PantrixChartAxis? = PantrixChartAxis(),
        marks: [any PantrixChartMark] = [],
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        zoom: PantrixChartZoom? = nil,
        decimation: PantrixChartDecimation? = PantrixChartDecimation(),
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
            PantrixLineSeries(
                key: value.key,
                name: value.name,
                data: data,
                x: x,
                y: value.y,
                color: value.color,
                curve: curve,
                marker: value.marker,
                dash: value.dash,
                missing: missing,
                axis: value.axis,
                labels: labels
            )
        }
        chart = PantrixChart(
            series: series,
            xAxis: xAxis,
            yAxis: yAxis,
            secondYAxis: secondYAxis,
            marks: marks,
            legend: legend,
            tooltip: tooltip,
            zoom: zoom,
            decimation: decimation,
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
