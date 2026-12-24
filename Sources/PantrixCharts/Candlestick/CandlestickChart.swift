import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What something opened and closed at in each stretch of time, and the highest and the lowest it reached between the
/// two, as a price does in a day of trading.
///
/// ```swift
/// PantrixCandlestickChart(
///     data: days,
///     x: { $0.date },
///     open: { $0.open },
///     high: { $0.high },
///     low: { $0.low },
///     close: { $0.close },
///     name: "Share price",
///     xAxis: PantrixChartAxis(time: PantrixChartTime(gapless: true))
/// )
/// ```
///
/// It is a `PantrixChart` of one `PantrixCandlestickSeries`, which says how a candle is drawn. With a volume behind the
/// candles, or an average over them, it is a `PantrixChart`'s.
public struct PantrixCandlestickChart: View {
    private let chart: PantrixChart

    /// - Parameters:
    ///   - data: The rows, in the order the chart has them.
    ///   - x: Where a row stands along the chart: a name, a day, anything that is equal to itself.
    ///   - open: What a row opened at.
    ///   - high: The highest it reached.
    ///   - low: The lowest it reached.
    ///   - close: What it closed at.
    ///   - name: What the values are, for the tooltip and a screen reader.
    ///   - kind: Whether a place is drawn as a candle or as an OHLC bar.
    ///   - hollow: Whether the body of a candle that closes over its opening is its outline alone.
    ///   - color: The colour of a candle that closes where it opened, or nil for the theme's.
    ///   - colorOf: The colour of a row's candle, or nil for the colour of the way it went.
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
        open: @escaping (Row) -> Double?,
        high: @escaping (Row) -> Double?,
        low: @escaping (Row) -> Double?,
        close: @escaping (Row) -> Double?,
        name: String,
        kind: PantrixCandleKind = .candle,
        hollow: Bool = false,
        color: Color? = nil,
        colorOf: ((Row) -> Color?)? = nil,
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
            PantrixCandlestickSeries(
                key: "candles",
                name: name,
                data: data,
                x: x,
                open: open,
                high: high,
                low: low,
                close: close,
                color: color,
                kind: kind,
                hollow: hollow,
                colorOf: colorOf
            )
        ]
        chart = PantrixChart(
            series: series,
            xAxis: xAxis,
            yAxis: yAxis,
            marks: marks,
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
