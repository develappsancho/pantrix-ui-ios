import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What lies between two values at each place: the least and the most of a day, the bounds a forecast is trusted
/// within, the hours a shift starts and ends at.
///
/// ```swift
/// PantrixRangeChart(
///     data: days,
///     x: { $0.name },
///     low: { $0.coldest },
///     high: { $0.warmest },
///     name: "Temperature",
///     curve: .smooth
/// )
/// ```
///
/// It is a `PantrixChart` of one `PantrixRangeSeries`, which says how a range is drawn. A line over a band, a forecast
/// within its bounds, is a `PantrixChart`'s.
public struct PantrixRangeChart: View {
    private let chart: PantrixChart

    /// - Parameters:
    ///   - data: The rows, in the order the chart has them.
    ///   - x: Where a row stands along the chart: a name, a day, anything that is equal to itself.
    ///   - low: A row's lower value, or nil where it has none.
    ///   - high: A row's higher value, or nil where it has none.
    ///   - name: What the values are, for the tooltip and a screen reader.
    ///   - kind: Whether the range is a band from place to place or a bar at each place.
    ///   - curve: How the two lines of a band go from a point to the next.
    ///   - lines: Whether the two lines of a band are drawn, or the tint between them alone.
    ///   - dash: Whether the two lines are drawn whole, in dashes or in dots, or nil for the chart's way.
    ///   - marker: The mark drawn on each point of the two lines.
    ///   - fillOpacity: How much of its colour the tint between the lines has, from nought to one.
    ///   - pattern: The texture the band or the bars are drawn with, or nil for the chart's way.
    ///   - color: The colour the range is drawn in, or nil for the theme's.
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
        low: @escaping (Row) -> Double?,
        high: @escaping (Row) -> Double?,
        name: String,
        kind: PantrixRangeKind = .area,
        curve: PantrixChartCurve = .linear,
        lines: Bool = true,
        dash: PantrixChartDash? = nil,
        marker: PantrixChartMarker = .none,
        fillOpacity: Double = 0.16,
        pattern: PantrixChartPattern? = nil,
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
            PantrixRangeSeries(
                key: "range",
                name: name,
                data: data,
                x: x,
                low: low,
                high: high,
                color: color,
                kind: kind,
                curve: curve,
                lines: lines,
                dash: dash,
                marker: marker,
                fillOpacity: fillOpacity,
                labels: labels,
                pattern: pattern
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
