import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// An area chart of rows that are given once: a line for each value read from the rows, and an area that fills the room
/// between the line and zero. It is for amounts read by their height: a revenue, a traffic, a stock.
///
/// It is the short way of writing a `PantrixChart` whose series are all filled lines and all read from the same rows.
/// The axes, the legend, the tooltip, the state, the keyboard and VoiceOver are as told on the "Chart" page.
///
/// - **Fill.** `fill` says what the room under the line is filled with: `.gradient` is the series' colour fading from
///   the line towards zero, `.solid` an even tint of the colour.
/// - **Zero.** An area chart's value axis starts at zero: an area's height is read as an amount, and an area cut off
///   above zero shows less than there is. The axis can say otherwise with `PantrixChartAxis(startFromZero: false)`.
///   Where values go below zero the area fills downwards from the zero line.
/// - **Areas over one another.** Each area is drawn over the one before it, and all from zero: a later series covers an
///   earlier one where it is larger. The fading fill shows the one underneath; give the larger series first.
/// - **Stacked areas.** With `stacking: .normal` each area stands on the one before it, and the topmost line is the
///   total: the parts of a whole are shown so. The tooltip writes each series' own value, and then the total. With
///   `stacking: .percent` each place's total counts as a hundred percent and the areas show the shares.
/// - **Line.** `curve`, `missing`, and a series' `dash` and `marker` are as in the line chart.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`.
enum AreaChartSamples: DemoSamples {
    static let api = ["PantrixAreaChart", "PantrixChartValue", "PantrixChartFill", "PantrixChartCurve"]

    static let examples = [
        DemoExample("A single amount") { AreaChartPlainSample() },
        DemoExample("Two amounts, two fills") { AreaChartFillsSample() },
        DemoExample("Values that go below zero") { AreaChartBelowZeroSample() },
        DemoExample("A stepped area") { AreaChartSteppedSample() },
        DemoExample("Stacked areas") { AreaChartStackedSample() }
    ]
}

/// A month's storage: the space used and the backups, in gigabytes.
private struct Storage {
    let month: String
    let used: Double
    let backups: Double

    /// The twelve months of a year.
    static var year: [Storage] {
        [
            Storage(month: String(localized: "Jan"), used: 120, backups: 40),
            Storage(month: String(localized: "Feb"), used: 138, backups: 46),
            Storage(month: String(localized: "Mar"), used: 151, backups: 52),
            Storage(month: String(localized: "Apr"), used: 149, backups: 61),
            Storage(month: String(localized: "May"), used: 176, backups: 64),
            Storage(month: String(localized: "Jun"), used: 203, backups: 72),
            Storage(month: String(localized: "Jul"), used: 221, backups: 85),
            Storage(month: String(localized: "Aug"), used: 214, backups: 91),
            Storage(month: String(localized: "Sep"), used: 252, backups: 96),
            Storage(month: String(localized: "Oct"), used: 281, backups: 110),
            Storage(month: String(localized: "Nov"), used: 305, backups: 124),
            Storage(month: String(localized: "Dec"), used: 342, backups: 131)
        ]
    }
}

/// A single amount over the months: the line goes through smoothly and the room under it is filled, its colour fading
/// towards zero. The value axis starts at zero by itself; its values are written with their unit (`format`).
///
/// A chart of one series has no legend: what the line is belongs to the words around the chart.
private struct AreaChartPlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixAreaChart(
            data: Storage.year,
            x: { $0.month },
            values: [PantrixChartValue("used", String(localized: "Space used")) { $0.used }],
            curve: .smooth,
            yAxis: PantrixChartAxis(format: { String(localized: "\(strings.decimal($0)) GB") }),
            accessibilityLabel: String(localized: "Storage space used by month"),
            tagKey: "plain"
        )
    }
}

/// Two amounts, the larger given first. With `.gradient` each area fades from its line towards zero, and the area
/// underneath shows through the one above; with `.solid` the fill is an even tint. Turn the switch and compare the two.
private struct AreaChartFillsSample: View {
    @State private var isSolid = false

    var body: some View {
        PantrixSwitchButton(checked: $isSolid, label: String(localized: "Solid fill"), tagKey: "area_solid")
        PantrixAreaChart(
            data: Storage.year,
            x: { $0.month },
            values: [
                PantrixChartValue("used", String(localized: "Space used")) { $0.used },
                PantrixChartValue("backups", String(localized: "Backups")) { $0.backups }
            ],
            curve: .smooth,
            fill: isSolid ? .solid : .gradient,
            accessibilityLabel: String(localized: "Space used and backups by month"),
            tagKey: "fills"
        )
    }
}

/// Values on both sides of zero: a month's profit or loss. An area always fills towards zero: downwards in profit,
/// upwards in loss. A line is drawn at zero, and on both sides of it the fading fill is stronger the farther it is from
/// zero.
private struct AreaChartBelowZeroSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixAreaChart(
            data: MonthProfit.year,
            x: { $0.month },
            values: [PantrixChartValue("profit", String(localized: "Profit")) { $0.profit }],
            yAxis: PantrixChartAxis(format: { strings.compact($0) }),
            accessibilityLabel: String(localized: "Profit and loss by month"),
            tagKey: "below_zero"
        )
    }
}

/// A month's profit, or under zero its loss.
private struct MonthProfit {
    let month: String
    let profit: Double

    /// The twelve months of a year, with a loss in the middle of it.
    static var year: [MonthProfit] {
        [
            MonthProfit(month: String(localized: "Jan"), profit: 84_000),
            MonthProfit(month: String(localized: "Feb"), profit: 52_000),
            MonthProfit(month: String(localized: "Mar"), profit: 21_000),
            MonthProfit(month: String(localized: "Apr"), profit: -18_000),
            MonthProfit(month: String(localized: "May"), profit: -46_000),
            MonthProfit(month: String(localized: "Jun"), profit: -31_000),
            MonthProfit(month: String(localized: "Jul"), profit: 9_000),
            MonthProfit(month: String(localized: "Aug"), profit: 38_000),
            MonthProfit(month: String(localized: "Sep"), profit: 67_000),
            MonthProfit(month: String(localized: "Oct"), profit: 95_000),
            MonthProfit(month: String(localized: "Nov"), profit: 112_000),
            MonthProfit(month: String(localized: "Dec"), profit: 140_000)
        ]
    }
}

/// A value that holds until it changes: a warehouse's stock. `.stepAfter` carries each value level until the next, and
/// the fill fills the room under the steps.
private struct AreaChartSteppedSample: View {
    var body: some View {
        PantrixAreaChart(
            data: WeekStock.eightWeeks,
            x: { String(localized: "Week \($0.week)") },
            values: [PantrixChartValue("stock", String(localized: "Stock")) { $0.stock }],
            curve: .stepAfter,
            fill: .solid,
            accessibilityLabel: String(localized: "Stock in the warehouse by week"),
            tagKey: "stepped"
        )
    }
}

/// What a warehouse has in a week.
private struct WeekStock {
    let week: Int
    let stock: Double

    static let eightWeeks = [
        WeekStock(week: 1, stock: 480),
        WeekStock(week: 2, stock: 480),
        WeekStock(week: 3, stock: 310),
        WeekStock(week: 4, stock: 310),
        WeekStock(week: 5, stock: 640),
        WeekStock(week: 6, stock: 520),
        WeekStock(week: 7, stock: 520),
        WeekStock(week: 8, stock: 270)
    ]
}

/// The parts of a whole: visits from three sources, stacked (`stacking`). Each area starts at the line of the one under
/// it, and the topmost line is all the visits. The fill is a flat tint: so it reads where each area of the stack ends.
/// The tooltip writes the month's total after the sources.
///
/// Turn the switch: each month counts as a hundred percent (`stacking: .percent`). The areas are now the sources'
/// shares and the axis writes percentages; the tooltip adds each value's share beside it.
///
/// Press a name in the legend: the source goes, and the ones over it come down into its place.
private struct AreaChartStackedSample: View {
    @State private var showsShares = false

    var body: some View {
        PantrixSwitchButton(checked: $showsShares, label: String(localized: "As shares"), tagKey: "area_shares")
        PantrixAreaChart(
            data: Sources.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("search", String(localized: "Search")) { $0.search },
                PantrixChartValue("direct", String(localized: "Direct")) { $0.direct },
                PantrixChartValue("social", String(localized: "Social")) { $0.social }
            ],
            fill: .solid,
            stacking: showsShares ? .percent : .normal,
            accessibilityLabel: String(localized: "Visits from three sources by month, stacked"),
            tagKey: "stacked"
        )
    }
}

/// A month's visits, by the source they came from.
private struct Sources {
    let month: String
    let search: Double
    let direct: Double
    let social: Double

    /// The six months of a half year.
    static var halfYear: [Sources] {
        [
            Sources(month: String(localized: "Jan"), search: 420, direct: 240, social: 130),
            Sources(month: String(localized: "Feb"), search: 480, direct: 260, social: 120),
            Sources(month: String(localized: "Mar"), search: 455, direct: 300, social: 165),
            Sources(month: String(localized: "Apr"), search: 530, direct: 280, social: 190),
            Sources(month: String(localized: "May"), search: 510, direct: 330, social: 240),
            Sources(month: String(localized: "Jun"), search: 560, direct: 310, social: 285)
        ]
    }
}
