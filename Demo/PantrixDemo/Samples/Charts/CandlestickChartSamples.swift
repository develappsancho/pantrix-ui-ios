import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows, at each place, what something opened at, what it closed at, and the highest and the lowest it
/// reached between: a price's trading day, a temperature's day, a measurement's shift.
///
/// It is the short way to write a `PantrixChart` that has a single `PantrixCandlestickSeries`. The axes, the tooltip,
/// the state, the keyboard and VoiceOver are as the "Chart" page tells.
///
/// - **Candle.** Each place has a body from its opening to its close, and a thin wick through the body's middle from
///   the lowest to the highest. A candle that closes over its opening is drawn in the chart's `rising` colour and one
///   that closes under it in its `falling` colour: the theme's `success` and `danger`, unless `colors` says otherwise.
///   A candle that closes where it opened is a line across, in the series' own colour (`color`).
/// - **OHLC bar.** `kind: .ohlc` draws a line in place of the body: from the lowest to the highest, with a tick at the
///   opening on the side lines come from and one at the close on the side they go to. It stays apart where candles
///   would crowd.
/// - **Hollow candle.** `hollow: true` draws the body of a candle that closed higher as its outline alone, with the
///   wick outside the body: the way it went is read without its colour too. A candle that closed lower stays filled.
/// - **A candle's own colour.** `colorOf` gives a row's candle a colour of its own (a day of news); the candle of a row
///   it gives nil for stays in the colour of its way.
/// - **Legend.** In the legend of a `PantrixChart` a series of candles is a sample of two halves: the rising colour and
///   the falling one.
/// - **Volume.** A `PantrixBarSeries` with `behind: true` stands behind the candle at each place, as wide as it: the
///   day's trading volume. It is read by the second axis, and that axis' top keeps the bars low in the chart.
/// - **Four values.** A row has all four values, or it has no candle. The wick is no shorter than the body: a highest
///   given under the close is taken for the close.
/// - **Nought.** The axis of values does not take nought in by itself: what is read is how the value moves, not how
///   large it is.
/// - **Tooltip and VoiceOver.** A candle is written as its four values, each by its name in the theme's language: open,
///   high, low, close. A press is handed the close in the point's `value`, the opening in its `from`, and the two ends
///   of the wick in its `high` and `low`.
/// - **With other series.** Candles stand together with lines in a `PantrixChart`: a moving average, a target.
/// - **Time axis.** When the rows' `x` gives a moment, a `Date`, the candles stand where their moments are: a day with
///   no row is a gap, and the axis is marked at round dates, not at the days.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`. Its one series has the key
///   `candles`.
enum CandlestickChartSamples: DemoSamples {
    static let api = [
        "PantrixCandlestickChart", "PantrixCandlestickSeries", "PantrixCandleKind", "PantrixChartColors",
        "PantrixBarSeries"
    ]

    static let examples = [
        DemoExample("Three weeks of a price") { CandlestickChartPlainSample() },
        DemoExample("OHLC bars") { CandlestickChartOhlcSample() },
        DemoExample("Your own colours and a level") { CandlestickChartOwnColorsSample() },
        DemoExample("Candles and an average line") { CandlestickChartWithAverageSample() },
        DemoExample("Hollow candles and volume") { CandlestickChartWithVolumeSample() },
        DemoExample("Days on the calendar") { CandlestickChartInTimeSample() },
        DemoExample("Pressing a candle") { CandlestickChartPressSample() }
    ]
}

/// A trading day: which day of the month it is, and the price's opening, its highest, its lowest and its close, in
/// lira.
private struct PriceDay {
    let day: Int
    let open: Double
    let high: Double
    let low: Double
    let close: Double

    /// Three weeks of a share: fifteen trading days. The fourteenth closes where it opened.
    static let threeWeeks = [
        PriceDay(day: 1, open: 118.0, high: 121.5, low: 116.8, close: 120.4),
        PriceDay(day: 2, open: 120.4, high: 123.0, low: 119.6, close: 122.1),
        PriceDay(day: 3, open: 122.1, high: 122.9, low: 118.2, close: 119.0),
        PriceDay(day: 4, open: 119.0, high: 120.2, low: 116.9, close: 117.3),
        PriceDay(day: 5, open: 117.3, high: 119.8, low: 117.0, close: 119.5),
        PriceDay(day: 8, open: 119.5, high: 124.6, low: 119.1, close: 124.0),
        PriceDay(day: 9, open: 124.0, high: 126.3, low: 122.8, close: 123.2),
        PriceDay(day: 10, open: 123.2, high: 125.1, low: 121.7, close: 124.8),
        PriceDay(day: 11, open: 124.8, high: 128.9, low: 124.2, close: 128.1),
        PriceDay(day: 12, open: 128.1, high: 129.4, low: 125.6, close: 126.0),
        PriceDay(day: 15, open: 126.0, high: 127.2, low: 123.4, close: 123.9),
        PriceDay(day: 16, open: 123.9, high: 124.5, low: 120.8, close: 121.6),
        PriceDay(day: 17, open: 121.6, high: 123.7, low: 117.1, close: 123.7),
        PriceDay(day: 18, open: 123.7, high: 125.0, low: 122.5, close: 123.7),
        PriceDay(day: 19, open: 123.7, high: 127.8, low: 123.1, close: 127.0)
    ]
}

/// Three weeks of a share, trading day by trading day. The days that closed higher are in one colour and those that
/// closed lower in the other; the fourteenth day closed where it opened, and stands as a line.
///
/// Touch a candle, or rest a pointer on it: the tooltip writes the four values by their names.
private struct CandlestickChartPlainSample: View {
    var body: some View {
        PantrixCandlestickChart(
            data: PriceDay.threeWeeks,
            x: { $0.day },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price (TL)"),
            accessibilityLabel: String(localized: "A share's daily price over three weeks"),
            tagKey: "plain"
        )
    }
}

/// The same days as OHLC bars: a line from the lowest to the highest, with the opening's tick at its left and the
/// close's at its right. Turn the switch: the bars become candles.
private struct CandlestickChartOhlcSample: View {
    @State private var hasBars = true

    var body: some View {
        PantrixSwitchButton(checked: $hasBars, label: String(localized: "OHLC bars"), tagKey: "candlestick_ohlc")
        PantrixCandlestickChart(
            data: PriceDay.threeWeeks,
            x: { $0.day },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price (TL)"),
            kind: hasBars ? .ohlc : .candle,
            accessibilityLabel: String(localized: "A share's daily price over three weeks, as OHLC bars"),
            tagKey: "ohlc"
        )
    }
}

/// The colours of the two ways come from the chart's colours (the `rising` and `falling` of `PantrixChartColors`), and
/// the colour of a candle that closes where it opened from the series itself (`color`). And the level the price came
/// back to three times: a reference line.
///
/// Colour should not carry meaning alone: which way a candle went is read from the opening and the close in the tooltip
/// too.
private struct CandlestickChartOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixCandlestickChart(
            data: PriceDay.threeWeeks,
            x: { $0.day },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price (TL)"),
            color: colors.neutral.color,
            marks: [.line(y: 117, label: String(localized: "Support"))],
            accessibilityLabel: String(
                localized: "A share's daily price over three weeks, in its own colours and with a support level"
            ),
            colors: PantrixChartColors(rising: colors.info.color, falling: colors.warning.color),
            tagKey: "own_colors"
        )
    }
}

/// Candles are one of the series of a `PantrixChart`, and stand together with lines: here the three-day average of the
/// closes, as a dashed line. Since there are two series the legend comes by itself; the tooltip writes the two
/// together.
private struct CandlestickChartWithAverageSample: View {
    var body: some View {
        PantrixChart(
            series: [
                PantrixCandlestickSeries(
                    key: "price",
                    name: String(localized: "Price (TL)"),
                    data: PriceDay.threeWeeks,
                    x: { $0.day },
                    open: { $0.open },
                    high: { $0.high },
                    low: { $0.low },
                    close: { $0.close }
                ),
                PantrixLineSeries(
                    key: "average",
                    name: String(localized: "Three-day average"),
                    data: PriceDay.threeWeeks.averages(of: 3),
                    x: { $0.day },
                    y: { $0.average },
                    dash: .dashed
                )
            ],
            accessibilityLabel: String(localized: "A share's daily price and the three-day average of its closes"),
            tagKey: "average"
        )
    }
}

extension [PriceDay] {
    /// The average of each day's close and of those just before it, so many days in all; nil until there are as many.
    fileprivate func averages(of days: Int) -> [(day: Int, average: Double?)] {
        indices.map { place in
            guard place + 1 >= days else { return (self[place].day, nil) }
            let closes = self[(place + 1 - days)...place].map(\.close)
            return (self[place].day, closes.reduce(0, +) / Double(days))
        }
    }
}

/// The day's trading volume behind the candles: a `PantrixBarSeries` with `behind: true` stands behind the candle at
/// each place, as wide as it, though it is given after the candles. It is read by the second axis (`axis: .second`);
/// that axis goes up to three times the largest volume, and the bars stay in the lower third of the chart.
///
/// The candles are hollow (`hollow`): the body of a day that closed higher is its outline alone. The candle of the
/// 11th, a day of news, is in a colour of its own (`colorOf`). In the legend the series of candles is a sample of two
/// halves: the rising colour and the falling one.
private struct CandlestickChartWithVolumeSample: View {
    /// The lots that changed hands on each trading day, in thousands; on the 11th they leap with a piece of news.
    private static let volumes: [Double] = [
        820, 940, 1210, 1080, 760, 1430, 990, 870, 2650, 1320, 1040, 1180, 1510, 690, 1120
    ]
    private static let newsDay = 11

    @Environment(\.pantrixTheme) private var theme
    @State private var isHollow = true

    var body: some View {
        let colors = theme.colors
        PantrixSwitchButton(checked: $isHollow, label: String(localized: "Hollow candles"), tagKey: "candles_hollow")
        PantrixChart(
            series: [
                PantrixCandlestickSeries(
                    key: "price",
                    name: String(localized: "Price (TL)"),
                    data: PriceDay.threeWeeks,
                    x: { $0.day },
                    open: { $0.open },
                    high: { $0.high },
                    low: { $0.low },
                    close: { $0.close },
                    hollow: isHollow,
                    colorOf: { $0.day == Self.newsDay ? colors.warning.color : nil }
                ),
                PantrixBarSeries(
                    key: "volume",
                    name: String(localized: "Volume (thousand lots)"),
                    data: Array(zip(PriceDay.threeWeeks, Self.volumes)),
                    x: { $0.0.day },
                    y: { $0.1 },
                    color: colors.neutral.color.opacity(0.32),
                    behind: true,
                    axis: .second
                )
            ],
            secondYAxis: PantrixChartAxis(labels: false, max: (Self.volumes.max() ?? 1) * 3),
            accessibilityLabel: String(localized: "A share's daily price and trading volume over three weeks"),
            tagKey: "volume"
        )
    }
}

/// The same three weeks, this time with each day as a moment: the first three weeks of June 2026. The candles stand
/// where they are on the calendar, the two weekends show as gaps, and the axis is marked at round dates: where the
/// chart is as narrow as on a phone, at the start of each week.
///
/// Turn the switch on (`PantrixChartTime(gapless: true)`): the weekends, when the market is closed, close up, the
/// candles stand side by side at even steps, and the axis is still marked at days or weeks, at the first candle of
/// each.
///
/// The days are days of UTC, so the axis is read by UTC too (the `offset` of `PantrixChartTime`): whatever the device's
/// clock, a candle stands on its own day.
private struct CandlestickChartInTimeSample: View {
    @State private var isGapless = false

    var body: some View {
        PantrixSwitchButton(
            checked: $isGapless,
            label: String(localized: "Without weekends"),
            tagKey: "candles_gapless"
        )
        PantrixCandlestickChart(
            data: PriceDay.threeWeeks,
            x: { midnight(of: $0) },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price (TL)"),
            xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 }, gapless: isGapless)),
            accessibilityLabel: String(
                localized: "A share's daily price in the first three weeks of June 2026, on the days of the calendar"
            ),
            tagKey: "in_time"
        )
    }

    /// The moment of a trading day: the midnight, by UTC, of that day of June 2026. The first is a Monday.
    private func midnight(of price: PriceDay) -> Date {
        PantrixDate(year: 2026, month: 6, day: price.day)
            .at(PantrixTime(hour: 0, minute: 0), offsetAt: { _ in 0 })
    }
}

/// A press is handed the candle: the point's `value` is the close, its `from` the opening, and its `high` and `low` the
/// two ends of the wick. Press a candle: the line below writes how much the day moved and how it closed.
private struct CandlestickChartPressSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var pressed: String?

    var body: some View {
        PantrixCandlestickChart(
            data: PriceDay.threeWeeks,
            x: { $0.day },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price (TL)"),
            accessibilityLabel: String(localized: "A share's daily price over three weeks"),
            tagKey: "press",
            onSelect: { candle in
                let strings = theme.strings
                let swing = strings.decimal((candle.high ?? candle.value) - (candle.low ?? candle.value))
                let change = strings.decimal(candle.value - (candle.from ?? candle.value))
                pressed = String(localized: "Day \(candle.label): moved \(swing) TL, \(change) TL at the close")
            }
        )
        PantrixText(pressed ?? String(localized: "Press a candle"))
    }
}
