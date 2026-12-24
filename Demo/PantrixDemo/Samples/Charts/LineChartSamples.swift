import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A line chart of rows that are given once: a line for each value read from the rows (`values`), along the places the
/// rows name (`x`).
///
/// It is the short way of writing a `PantrixChart` whose series are all lines and all read from the same rows. The
/// axes, the legend, the tooltip, the state, the keyboard and VoiceOver are as told on the "Chart" page.
///
/// - **Rows and values.** `data` gives the rows, `x` a row's place. Each `PantrixChartValue` is a series: its key, its
///   name and the closure that reads its value from a row.
/// - **How the line goes.** `curve` says how the line goes from one point to the next: straight, smooth or stepped. A
///   smooth line stays between two points; it shows no peak or dip that the values do not have.
/// - **More than colour.** A series' `dash` draws its line in dashes or in dots, and its `marker` puts a shape on its
///   points. Both show in the series' sample in the legend and in the tooltip.
/// - **Missing values.** `missing` says what the line does at a row that has no value: it breaks, connects, or counts
///   it as zero.
/// - **Numeric axis.** Where the places are numbers and `xAxis` is `PantrixChartAxis(numeric: true)`, the points stand
///   as far apart as their numbers and the axis is marked at round numbers; otherwise numbers are names too, set out at
///   even steps.
/// - **Value labels and marks.** `labels` writes the values over the points; where not all of them have room,
///   `priority` says which are written first. `marks` draws a target line or the band of a range.
/// - **When `PantrixChart`.** For a chart whose series come from different lists or are of different kinds: each series
///   takes its own `PantrixLineSeries`.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`.
enum LineChartSamples: DemoSamples {
    static let api = [
        "PantrixLineChart", "PantrixChartValue", "PantrixChartCurve", "PantrixChartDash", "PantrixChartMarker",
        "PantrixChartMissing", "PantrixChartDataLabels", "PantrixChartDataLabelPriority"
    ]

    static let examples = [
        DemoExample("Lines from the same rows") { LineChartPlainSample() },
        DemoExample("Numeric axis") { LineChartNumericSample() },
        DemoExample("How the line goes") { LineChartCurvesSample() },
        DemoExample("Series told apart by more than colour") { LineChartToldApartSample() },
        DemoExample("Which value is written first") { LineChartLabelPrioritySample() },
        DemoExample("A small line with no axes") { LineChartBareSample() }
    ]
}

/// A day's visits, by where they came from.
private struct Traffic {
    let day: String
    let search: Double
    let direct: Double
    let social: Double

    /// The seven days of a week.
    static var week: [Traffic] {
        [
            Traffic(day: String(localized: "Mon"), search: 420, direct: 240, social: 130),
            Traffic(day: String(localized: "Tue"), search: 480, direct: 260, social: 120),
            Traffic(day: String(localized: "Wed"), search: 455, direct: 300, social: 165),
            Traffic(day: String(localized: "Thu"), search: 530, direct: 280, social: 190),
            Traffic(day: String(localized: "Fri"), search: 510, direct: 330, social: 240),
            Traffic(day: String(localized: "Sat"), search: 360, direct: 210, social: 310),
            Traffic(day: String(localized: "Sun"), search: 330, direct: 180, social: 285)
        ]
    }
}

/// At its plainest: the rows, the `x` that gives a row's place, and a `PantrixChartValue` for each series. A series
/// takes its key and its name; the closure at the end reads its value from a row.
///
/// Three series take the theme's first three chart colours. Press a name in the legend: its series goes, and the ones
/// that stay keep their colours.
private struct LineChartPlainSample: View {
    var body: some View {
        PantrixLineChart(
            data: Traffic.week,
            x: { $0.day },
            values: [
                PantrixChartValue("search", String(localized: "Search")) { $0.search },
                PantrixChartValue("direct", String(localized: "Direct")) { $0.direct },
                PantrixChartValue("social", String(localized: "Social")) { $0.social }
            ],
            accessibilityLabel: String(localized: "Three sources of visits by day of the week"),
            tagKey: "plain"
        )
    }
}

/// The height of a hiking trail, measured at uneven points along the way: the places are numbers, in kilometres. With
/// `PantrixChartAxis(numeric: true)` as its `xAxis` the points stand as far apart as their numbers: 0.8 km and 1.2 km
/// close together, 7.5 km and 9.6 km far apart; the axis is marked at round kilometres, written as `format` says. A
/// line marks the summit, at 9.6 km (`marks`).
///
/// Turn the switch off: the numbers become names, set out at even steps, and the trail's steepness reads wrong.
private struct LineChartNumericSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isNumeric = true

    var body: some View {
        let strings = theme.strings
        PantrixSwitchButton(checked: $isNumeric, label: String(localized: "Numeric axis"), tagKey: "line_numeric")
        PantrixLineChart(
            data: TrailPoint.all,
            x: { $0.kilometre },
            values: [PantrixChartValue("height", String(localized: "Height (m)")) { $0.height }],
            curve: .smooth,
            xAxis: PantrixChartAxis(
                format: { String(localized: "\(strings.decimal($0)) km") },
                numeric: isNumeric
            ),
            marks: [.line(x: 9.6, label: String(localized: "Summit"))],
            accessibilityLabel: String(localized: "The height of a hiking trail, measured along the way"),
            tagKey: "numeric"
        )
    }
}

/// The height of a trail, in metres, so many kilometres along it.
private struct TrailPoint {
    let kilometre: Double
    let height: Double

    static let all = [
        TrailPoint(kilometre: 0, height: 420),
        TrailPoint(kilometre: 0.8, height: 455),
        TrailPoint(kilometre: 1.2, height: 470),
        TrailPoint(kilometre: 2.5, height: 560),
        TrailPoint(kilometre: 4, height: 610),
        TrailPoint(kilometre: 7.5, height: 820),
        TrailPoint(kilometre: 9.6, height: 1040),
        TrailPoint(kilometre: 11, height: 930),
        TrailPoint(kilometre: 12.4, height: 780)
    ]
}

/// `curve` says how the line goes from one point to the next. `.linear` goes straight. `.smooth` goes round through the
/// points but stays between them: it makes up no peak or dip. The stepped ones carry a value level from one point to
/// the next: `.stepAfter` holds until the value changes, like a stock or a price; `.stepBefore` goes to the next value
/// ahead of it; `.step` steps halfway between the two.
private struct LineChartCurvesSample: View {
    @State private var curve = PantrixChartCurve.smooth

    private var curves: [PantrixSegmentOption<PantrixChartCurve>] {
        [
            PantrixSegmentOption(value: .linear, label: String(localized: "Straight"), tagKey: "linear"),
            PantrixSegmentOption(value: .smooth, label: String(localized: "Smooth"), tagKey: "smooth"),
            PantrixSegmentOption(value: .step, label: String(localized: "Step"), tagKey: "step"),
            PantrixSegmentOption(value: .stepBefore, label: String(localized: "Before"), tagKey: "before"),
            PantrixSegmentOption(value: .stepAfter, label: String(localized: "After"), tagKey: "after")
        ]
    }

    var body: some View {
        PantrixSegmentButton(
            options: curves,
            selected: $curve,
            fullWidth: false,
            // Five words stand side by side on a phone with less room around each.
            style: PantrixSegmentButtonStyle(segmentPadding: 8),
            tagKey: "curve"
        )
        PantrixLineChart(
            data: Traffic.week,
            x: { $0.day },
            values: [PantrixChartValue("search", String(localized: "Search"), marker: .circle) { $0.search }],
            curve: curve,
            accessibilityLabel: String(localized: "Visits from search by day of the week"),
            tagKey: "curves"
        )
    }
}

/// Colour alone is not enough for every reader: for an eye that does not tell red from green, for a black and white
/// printout, for a chart of many series. Here each series is told apart by more than its colour too: one is a solid
/// line with circles, one a dashed line with squares, one a dotted line with triangles.
///
/// The same sample stands in the legend and in the tooltip: a series is known there too by its line and its shape.
private struct LineChartToldApartSample: View {
    var body: some View {
        PantrixLineChart(
            data: Traffic.week,
            x: { $0.day },
            values: [
                PantrixChartValue("search", String(localized: "Search"), marker: .circle) { $0.search },
                PantrixChartValue("direct", String(localized: "Direct"), dash: .dashed, marker: .square) { $0.direct },
                PantrixChartValue("social", String(localized: "Social"), dash: .dotted, marker: .triangle) { $0.social }
            ],
            accessibilityLabel: String(localized: "Three sources of visits by day of the week"),
            tagKey: "told_apart"
        )
    }
}

/// Two months of daily orders, with their values. Not every day has room for its label: the one written first takes its
/// place, and one that would stand on it is left out. Which are written first is for the labels' `priority` to say.
///
/// Choose one of the buttons: "In order" starts at the first day, and the values of the two peaks may be lost among
/// their neighbours; "Largest" goes down from the highest value, and the peaks are always read; "Latest" goes back from
/// the last day, and today's value is always there.
private struct LineChartLabelPrioritySample: View {
    @State private var priority = PantrixChartDataLabelPriority.largest

    private var priorities: [PantrixSegmentOption<PantrixChartDataLabelPriority>] {
        [
            PantrixSegmentOption(value: .inOrder, label: String(localized: "In order"), tagKey: "in_order"),
            PantrixSegmentOption(value: .largest, label: String(localized: "Largest"), tagKey: "largest"),
            PantrixSegmentOption(value: .latest, label: String(localized: "Latest"), tagKey: "latest")
        ]
    }

    var body: some View {
        PantrixSegmentButton(options: priorities, selected: $priority, fullWidth: false, tagKey: "label_priority")
        PantrixLineChart(
            data: DayOrders.sixtyDays,
            x: { $0.day },
            values: [PantrixChartValue("orders", String(localized: "Orders")) { $0.orders }],
            labels: PantrixChartDataLabels(priority: priority),
            xAxis: PantrixChartAxis(label: { String(localized: "Day \($0 as? Int ?? 0)") }),
            accessibilityLabel: String(localized: "The number of orders a day over the last sixty days"),
            tagKey: "priority"
        )
    }
}

/// A day's orders.
private struct DayOrders {
    let day: Int
    let orders: Double

    /// Sixty days: days near one another, and two days of a campaign.
    static let sixtyDays = (0..<60).map { day in
        let usual = 180 + day * 37 % 23
        return DayOrders(day: day + 1, orders: Double(day == 21 || day == 46 ? usual + 140 : usual))
    }
}

/// A small line in the corner of a card, sixty points tall: it has no axes (`nil`) and, being a chart of one series, no
/// legend. Its values are still in place: the value of the day pointed at with a pointer or a finger is read in the
/// tooltip, and VoiceOver says the days one by one.
///
/// A chart with no axis tells its tooltip how its values are written (`PantrixChartTooltip(format:)`): here what the
/// number counts is added after the number.
private struct LineChartBareSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixLineChart(
            data: Traffic.week,
            x: { $0.day },
            values: [PantrixChartValue("search", String(localized: "Search")) { $0.search }],
            curve: .smooth,
            xAxis: nil,
            yAxis: nil,
            tooltip: PantrixChartTooltip(format: { String(localized: "\(strings.decimal($0)) visits") }),
            accessibilityLabel: String(localized: "Visits from search by day of the week"),
            tagKey: "bare"
        )
        .frame(height: 60)
    }
}
