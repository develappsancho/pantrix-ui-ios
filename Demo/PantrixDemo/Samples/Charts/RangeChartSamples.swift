import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows what lies between two values at each place: the lowest and the highest temperature of a day, the
/// least and the most a price went to, the hour a shift starts and ends at.
///
/// It is the short way of writing a `PantrixChart` with a single `PantrixRangeSeries`. The axes, the tooltip, the
/// state, the keyboard and VoiceOver are as told on the "Chart" page.
///
/// - **A band or bars.** `kind: .area` draws the range as a band that goes from place to place: two lines, and a tint
///   of the series' colour between them. `kind: .bar` puts a bar at each place, from the lower value to the higher;
///   both ends of the bar are round, because it stands on nothing.
/// - **The band's look.** `lines: false` does not draw the two lines, and the band stays as its tint alone; `dash`
///   draws the lines dashed or dotted, `marker` puts a mark on each point, and `fillOpacity` says how much of the
///   series' colour the tint between them takes (about a sixth where it is not given). A bar reads none of these.
/// - **Zero.** Nothing of a range stands on zero: the value axis does not start at zero unless the axis says so, and is
///   set out around the range's values. What is read is how far apart the two values are and where they lie.
/// - **A missing value.** A row with no lower or no higher value has neither: the band stops before it and starts again
///   after it. A place left by itself is a line from its lower value to its higher.
/// - **Tooltip and VoiceOver.** The two values are written with a dash between them: "9 – 17". A press is handed the
///   higher value as the point's `value` and the lower as its `from`.
/// - **Value labels.** `labels` writes the two values at the two ends of the range: the higher over it, the lower under
///   it.
/// - **Horizontal.** `orientation: .horizontal` sets the places down the side of the chart, and the ranges go along it:
///   like the shifts of a timetable. The values are written under the chart.
/// - **With other series.** A chart that wants a line over the band (a forecast within its bounds), or two ranges in
///   one chart, is a `PantrixChart`: it takes a `PantrixRangeSeries` for the range and a `PantrixLineSeries` for the
///   line.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`. Its one series has the key
///   `range`.
enum RangeChartSamples: DemoSamples {
    static let api = [
        "PantrixRangeChart", "PantrixRangeSeries", "PantrixRangeKind", "PantrixChartDataLabels", "PantrixChartDash",
        "PantrixChartMarker"
    ]

    static let examples = [
        DemoExample("The lowest and the highest of the day") { RangeChartPlainSample() },
        DemoExample("A band or bars") { RangeChartKindsSample() },
        DemoExample("The values at its two ends") { RangeChartLabelsSample() },
        DemoExample("Shifts across") { RangeChartHorizontalSample() },
        DemoExample("Dashed lines and marks") { RangeChartLookSample() },
        DemoExample("A forecast and its bounds") { RangeChartWithLineSample() },
        DemoExample("Pressing a range") { RangeChartPressSample() },
        DemoExample("Missing values") { RangeChartMissingSample() }
    ]
}

/// A day's lowest and highest temperature, in degrees.
private struct Weather {
    let day: String
    let coldest: Double
    let warmest: Double

    /// The seven days of a week.
    static var week: [Weather] {
        [
            Weather(day: String(localized: "Mon"), coldest: 9, warmest: 17),
            Weather(day: String(localized: "Tue"), coldest: 11, warmest: 19),
            Weather(day: String(localized: "Wed"), coldest: 8, warmest: 15),
            Weather(day: String(localized: "Thu"), coldest: 6, warmest: 14),
            Weather(day: String(localized: "Fri"), coldest: 10, warmest: 21),
            Weather(day: String(localized: "Sat"), coldest: 13, warmest: 24),
            Weather(day: String(localized: "Sun"), coldest: 12, warmest: 22)
        ]
    }
}

/// The hours a team's shift starts and ends at.
private struct ShiftHours {
    let team: String
    let start: Double
    let end: Double

    /// The shifts of four teams.
    static var all: [ShiftHours] {
        [
            ShiftHours(team: String(localized: "Warehouse"), start: 6, end: 14),
            ShiftHours(team: String(localized: "Store"), start: 9, end: 21),
            ShiftHours(team: String(localized: "Support"), start: 8, end: 18),
            ShiftHours(team: String(localized: "Evening"), start: 14, end: 22)
        ]
    }
}

/// A month's order forecast: the number that is expected, and the least and the most it may be.
private struct Outlook {
    let month: String
    let expected: Double
    let least: Double
    let most: Double

    /// Six months, whose bounds open as they go further ahead.
    static var halfYear: [Outlook] {
        [
            Outlook(month: String(localized: "Jul"), expected: 420, least: 400, most: 440),
            Outlook(month: String(localized: "Aug"), expected: 450, least: 415, most: 485),
            Outlook(month: String(localized: "Sep"), expected: 470, least: 420, most: 520),
            Outlook(month: String(localized: "Oct"), expected: 510, least: 440, most: 580),
            Outlook(month: String(localized: "Nov"), expected: 540, least: 450, most: 630),
            Outlook(month: String(localized: "Dec"), expected: 600, least: 480, most: 720)
        ]
    }
}

/// At its plainest: the rows, the `x` that gives a row's place, the lower value (`low`), the higher value (`high`) and
/// the range's name. The band's two lines go smoothly (`curve`).
///
/// Move the pointer over a day, or touch the day: the band's two ends are marked and the tooltip writes the two values
/// together. The axis does not start at zero: nothing of a range stands on zero.
private struct RangeChartPlainSample: View {
    var body: some View {
        PantrixRangeChart(
            data: Weather.week,
            x: { $0.day },
            low: { $0.coldest },
            high: { $0.warmest },
            name: String(localized: "Temperature"),
            curve: .smooth,
            yAxis: PantrixChartAxis(format: { "\(Int($0))°" }),
            accessibilityLabel: String(localized: "The lowest and the highest temperature by day of the week"),
            tagKey: "plain"
        )
    }
}

/// The same range is drawn two ways. Turn the switch: the band becomes a bar for each day, from the lower value to the
/// higher (`kind: .bar`). Both ends of a bar are round, and each day has a band of the chart's width.
///
/// A band suits what goes on from place to place: a temperature that changes day by day. Bars suit ranges that are read
/// one by one.
private struct RangeChartKindsSample: View {
    @State private var showsBars = false

    var body: some View {
        PantrixSwitchButton(checked: $showsBars, label: String(localized: "As bars"), tagKey: "range_bars")
        PantrixRangeChart(
            data: Weather.week,
            x: { $0.day },
            low: { $0.coldest },
            high: { $0.warmest },
            name: String(localized: "Temperature"),
            kind: showsBars ? .bar : .area,
            yAxis: PantrixChartAxis(format: { "\(Int($0))°" }),
            accessibilityLabel: String(localized: "The lowest and the highest temperature by day of the week"),
            tagKey: "kinds"
        )
    }
}

/// The hours each team's shift starts and ends, a bar for each team. The two values are written at the bar's two ends
/// (`labels`): the end over it, the start under it. The hours are written the same way on the axis and in the labels
/// (`format`). The axis is marked every six hours of the day (`values`): round steps would have marked it every five.
///
/// The line shows the lunch break (`marks`): which shift takes it in is read.
private struct RangeChartLabelsSample: View {
    var body: some View {
        let hour: (Double) -> String = { "\(Int($0)):00" }
        PantrixRangeChart(
            data: ShiftHours.all,
            x: { $0.team },
            low: { $0.start },
            high: { $0.end },
            name: String(localized: "Shift"),
            kind: .bar,
            labels: PantrixChartDataLabels(format: hour),
            yAxis: PantrixChartAxis(values: [0, 6, 12, 18, 24], format: hour),
            marks: [.line(y: 12, label: String(localized: "Lunch break"))],
            accessibilityLabel: String(localized: "The hour each team's shift starts and ends at"),
            tagKey: "labels"
        )
    }
}

/// The same shifts, horizontal (`orientation: .horizontal`): the teams are set down the side of the chart, and each
/// shift goes from the left, from the hour it starts at to the hour it ends at, as on a timetable. The hours are
/// written under the chart; the lunch break's line cuts the chart from top to bottom.
private struct RangeChartHorizontalSample: View {
    var body: some View {
        let hour: (Double) -> String = { "\(Int($0)):00" }
        PantrixRangeChart(
            data: ShiftHours.all,
            x: { $0.team },
            low: { $0.start },
            high: { $0.end },
            name: String(localized: "Shift"),
            kind: .bar,
            orientation: .horizontal,
            labels: PantrixChartDataLabels(format: hour),
            yAxis: PantrixChartAxis(values: [0, 6, 12, 18, 24], format: hour),
            marks: [.line(y: 12, label: String(localized: "Lunch break"))],
            accessibilityLabel: String(localized: "The hours each team's shift starts and ends at, across"),
            tagKey: "horizontal_shifts"
        )
    }
}

/// The band's look comes from the series itself: its two lines dashed (`dash`), a mark on each of its points
/// (`marker`), the tint between them darker than usual (`fillOpacity`). Turn the switch off (`lines: false`): the lines
/// go, and the band stays with its tint and its marks.
private struct RangeChartLookSample: View {
    @State private var hasLines = true

    var body: some View {
        PantrixSwitchButton(checked: $hasLines, label: String(localized: "The band's lines"), tagKey: "range_lines")
        PantrixRangeChart(
            data: Outlook.halfYear,
            x: { $0.month },
            low: { $0.least },
            high: { $0.most },
            name: String(localized: "Expected range"),
            lines: hasLines,
            dash: .dashed,
            marker: .circle,
            fillOpacity: 0.28,
            accessibilityLabel: String(
                localized: "The expected range of orders by month, with dashed lines and marks"
            ),
            tagKey: "look"
        )
    }
}

/// A chart that wants a line over the band is a `PantrixChart`: the bounds the forecast is trusted within are a
/// `PantrixRangeSeries`, and the forecast itself a `PantrixLineSeries` given after it. A series given later is drawn
/// over the one before it.
///
/// The tooltip writes the two series together: the bounds as a range, the forecast as a single value. In the legend the
/// range is a patch and the forecast a dashed line.
private struct RangeChartWithLineSample: View {
    var body: some View {
        PantrixChart(
            series: [
                PantrixRangeSeries(
                    key: "bounds",
                    name: String(localized: "Expected range"),
                    data: Outlook.halfYear,
                    x: { $0.month },
                    low: { $0.least },
                    high: { $0.most },
                    curve: .smooth
                ),
                PantrixLineSeries(
                    key: "expected",
                    name: String(localized: "Forecast"),
                    data: Outlook.halfYear,
                    x: { $0.month },
                    y: { $0.expected },
                    curve: .smooth,
                    dash: .dashed
                )
            ],
            accessibilityLabel: String(localized: "Order forecast and its expected range by month"),
            tagKey: "with_line"
        )
    }
}

/// A press is handed both values of the range: the point's `value` is the higher and its `from` the lower; `text`
/// carries the two as the chart writes them. Press a day: the card's "Last event" line says that day's range and how
/// wide it is.
private struct RangeChartPressSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixRangeChart(
            data: Weather.week,
            x: { $0.day },
            low: { $0.coldest },
            high: { $0.warmest },
            name: String(localized: "Temperature"),
            kind: .bar,
            accessibilityLabel: String(localized: "The lowest and the highest temperature by day of the week"),
            tagKey: "press",
            onSelect: { point in
                let degrees = Int(point.value - (point.from ?? point.value))
                log(String(localized: "\(point.label): \(point.text), \(degrees) degrees apart"))
            }
        )
    }
}

/// Days with no values: Wednesday and Saturday were not measured. The band stops before a day with no values and starts
/// again after it; a day with no neighbour on either side is a line from its lower value to its higher.
private struct RangeChartMissingSample: View {
    var body: some View {
        let unmeasured: Set = [String(localized: "Wed"), String(localized: "Sat")]
        PantrixRangeChart(
            data: Weather.week,
            x: { $0.day },
            low: { unmeasured.contains($0.day) ? nil : $0.coldest },
            high: { unmeasured.contains($0.day) ? nil : $0.warmest },
            name: String(localized: "Temperature"),
            accessibilityLabel: String(localized: "Temperature by day of the week, with two days not measured"),
            tagKey: "missing"
        )
    }
}
