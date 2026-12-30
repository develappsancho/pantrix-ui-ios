import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A bar chart of rows that are given once: at each place the rows name, a bar for each value read from the rows. It is
/// for amounts compared place by place: the sales of the months, the shares of the channels.
///
/// It is the short way of writing a `PantrixChart` whose series are all bars and all read from the same rows. The axes,
/// the legend, the tooltip, the state, the keyboard and VoiceOver are as told on the "Chart" page.
///
/// - **Side by side or stacked.** A place's bars stand side by side; given a `stacking` they stand on one another, in
///   the order of `values`. Side by side suits a few values compared at each place; stacked suits the parts of a whole:
///   the whole reads as well. A stack's tooltip writes the total after the values. `PantrixChartStyle(stackGap:)`
///   leaves room between the parts: an eye that cannot tell their colours apart tells them apart by it.
/// - **Shares.** `stacking: .percent` counts every stack as a hundred percent: the parts' shares read, not the whole.
///   The axis writes percentages, the tooltip adds each value's share beside it, and a label writes the share.
/// - **Zero.** A bar chart's value axis starts at zero: a bar's length is read as an amount. A value below zero goes
///   down from zero; in a stack, under the others that go down.
/// - **Band.** Each place has a band of the chart's width, and its bars stand in the middle of that band. A bar is no
///   wider than a set width however much room it has (`PantrixChartStyle(barMaxWidth:)`); where there is little room
///   the bars get thinner.
/// - **Horizontal.** `orientation: .horizontal` sets the places down the side of the chart, and the bars go from the
///   left (from the right in a language read from the right): for a ranking, or for places with long names. Each name
///   is written across, on its own line; a name wider than a third of the box is cut short. The values are written
///   under the chart, a second axis over it. The arrows down and up go from place to place, and where the tooltip tells
///   the series apart right and left go from value to value. A horizontal chart that is looked at closer (`zoom`) goes
///   up and down its places; its navigator stands upright beside the chart, at the side lines end at.
/// - **The place pointed at.** The band of the place under the pointer or the finger is shaded, and the tooltip shows
///   the values of that place. Where the tooltip tells the series apart (`PantrixChartTooltip(shared: false)`) a ring
///   is drawn around the bar that is pointed at.
/// - **With a line.** A chart that wants a line over its bars is a `PantrixChart`: it takes a `PantrixBarSeries` for
///   each run of bars and a `PantrixLineSeries` for the line. Its example is on the "Chart" page.
/// - **Value labels.** `labels` writes the values at the ends of the bars, and inside stacked bars; `position` names
///   another place, and `total` writes a stack's total past its end. A label with no room is left out.
/// - **Marks.** `marks` draws a target line or the band of a range, as told on the "Chart" page.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`.
enum BarChartSamples: DemoSamples {
    static let api = [
        "PantrixBarChart", "PantrixChartValue", "PantrixBarSeries", "PantrixChartDataLabels",
        "PantrixChartDataLabelPosition", "PantrixChartStacking", "PantrixChartOrientation"
    ]

    static let examples = [
        DemoExample("A single amount") { BarChartPlainSample() },
        DemoExample("Side by side or stacked") { BarChartStackedSample() },
        DemoExample("Values that go below zero") { BarChartBelowZeroSample() },
        DemoExample("Bars read one at a time") { BarChartOneByOneSample() },
        DemoExample("Many places") { BarChartManyPlacesSample() },
        DemoExample("Long names") { BarChartLongNamesSample() },
        DemoExample("Horizontal bars") { BarChartHorizontalSample() },
        DemoExample("Horizontal and stacked") { BarChartHorizontalStackedSample() },
        DemoExample("A long ranking") { BarChartLongRankingSample() },
        DemoExample("Values over the bars") { BarChartLabelsSample() },
        DemoExample("Stacked as shares") { BarChartSharesSample() },
        DemoExample("Second axis") { BarChartSecondAxisSample() },
        DemoExample("Your own sizes") { BarChartOwnLookSample() }
    ]
}

/// A month's sales by channel, in thousands of lira.
private struct Sales {
    let month: String
    let online: Double
    let stores: Double
    let partners: Double

    /// The six months of a half year.
    static var halfYear: [Sales] {
        [
            Sales(month: String(localized: "Jan"), online: 42, stores: 58, partners: 21),
            Sales(month: String(localized: "Feb"), online: 51, stores: 49, partners: 18),
            Sales(month: String(localized: "Mar"), online: 48, stores: 61, partners: 26),
            Sales(month: String(localized: "Apr"), online: 63, stores: 55, partners: 24),
            Sales(month: String(localized: "May"), online: 70, stores: 52, partners: 31),
            Sales(month: String(localized: "Jun"), online: 66, stores: 64, partners: 29)
        ]
    }
}

/// A product and how many of it were sold this month.
private struct Product {
    let name: String
    let sold: Double

    /// A shop's eight best-selling products.
    static var bestSellers: [Product] {
        [
            Product(name: String(localized: "Wireless headphones"), sold: 412),
            Product(name: String(localized: "Smart watch"), sold: 356),
            Product(name: String(localized: "Portable charger"), sold: 298),
            Product(name: String(localized: "Bluetooth speaker"), sold: 251),
            Product(name: String(localized: "Gaming mouse"), sold: 214),
            Product(name: String(localized: "Mechanical keyboard"), sold: 187),
            Product(name: String(localized: "High-resolution webcam"), sold: 143),
            Product(name: String(localized: "USB-C hub"), sold: 121)
        ]
    }
}

/// At its plainest: the rows, the `x` that gives a row's place, and a single value. A chart of one series has no
/// legend.
///
/// Move the pointer over a month, or touch the month: its band is shaded and the tooltip writes that month's sales.
private struct BarChartPlainSample: View {
    var body: some View {
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [PantrixChartValue("online", String(localized: "Online")) { $0.online }],
            accessibilityLabel: String(localized: "Online sales by month"),
            tagKey: "plain"
        )
    }
}

/// Three sales channels, side by side each month: which of them leads in each month is read. Turn the switch: the bars
/// go on one another (`stacking`) and each month's total is read too; the channels' shares are seen from the colours.
/// The parts stand 2 points apart (`stackGap` of `PantrixChartStyle`): not given, they touch.
///
/// Press a name in the legend: the channel goes, and the bars that stay widen or the stack gets shorter.
private struct BarChartStackedSample: View {
    @State private var isStacked = false

    var body: some View {
        PantrixSwitchButton(checked: $isStacked, label: String(localized: "Stacked"), tagKey: "bar_stacked")
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores },
                PantrixChartValue("partners", String(localized: "Dealers")) { $0.partners }
            ],
            stacking: isStacked ? .normal : nil,
            accessibilityLabel: String(localized: "Sales of three channels by month"),
            style: PantrixChartStyle(stackGap: 2),
            tagKey: "stacked"
        )
    }
}

/// Values on both sides of zero: a month's profit or loss. A profit goes up from zero and a loss down from it; a line
/// is drawn at zero. The values are written short (`format`).
private struct BarChartBelowZeroSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixBarChart(
            data: Balance.halfYear,
            x: { $0.month },
            values: [PantrixChartValue("balance", String(localized: "Profit")) { $0.profit }],
            yAxis: PantrixChartAxis(format: { strings.compact($0) }),
            accessibilityLabel: String(localized: "Profit and loss by month"),
            tagKey: "below_zero"
        )
    }
}

/// A month's profit, or under zero its loss.
private struct Balance {
    let month: String
    let profit: Double

    /// The six months of a half year, two of them with a loss.
    static var halfYear: [Balance] {
        [
            Balance(month: String(localized: "Jan"), profit: 64_000),
            Balance(month: String(localized: "Feb"), profit: 31_000),
            Balance(month: String(localized: "Mar"), profit: -12_000),
            Balance(month: String(localized: "Apr"), profit: -38_000),
            Balance(month: String(localized: "May"), profit: 22_000),
            Balance(month: String(localized: "Jun"), profit: 87_000)
        ]
    }
}

/// The tooltip tells the series apart (`shared: false`): the bar that is pointed at is marked by a ring and the tooltip
/// writes its value alone. On a keyboard the arrows up and down go from one bar to the other. Press a bar: the card's
/// "Last event" line says what was pressed.
private struct BarChartOneByOneSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores }
            ],
            tooltip: PantrixChartTooltip(shared: false),
            accessibilityLabel: String(localized: "Online and store sales by month"),
            tagKey: "one_by_one",
            onSelect: { log("\($0.label), \($0.name): \($0.text)") }
        )
    }
}

/// Thirty days. Each day's band is narrow and the bars are thin to match; some of the days' names are left out by a
/// rule. All the values stay where they are: the value of every day is shown with a pointer or a finger.
private struct BarChartManyPlacesSample: View {
    var body: some View {
        PantrixBarChart(
            data: DayOrders.thirtyDays,
            x: { $0.day },
            values: [PantrixChartValue("orders", String(localized: "Orders")) { $0.orders }],
            xAxis: PantrixChartAxis(label: { String(localized: "Day \($0 as? Int ?? 0)") }),
            accessibilityLabel: String(localized: "Daily orders of the last thirty days"),
            tagKey: "many_places"
        )
    }
}

/// A day's orders.
private struct DayOrders {
    let day: Int
    let orders: Double

    /// Thirty days: fewer orders at the weekends, and more of them as the month goes on.
    static let thirtyDays = (0..<30).map { day in
        let weekend = day % 7 >= 5 ? 45 : 0
        return DayOrders(day: day + 1, orders: Double(120 + day * 4 - weekend + day * 37 % 23))
    }
}

/// Places with long names: a shop's eight best-selling products. Where the names do not fit side by side, and more of
/// them fit turned, they are written turned an eighth, each ending under its place; where they do not fit turned
/// either, every second or third is written. The first and the last name are always written. A very long name is cut
/// short so that it reaches no further down than a third of the chart's height, and a name at the box's edge so that it
/// stays inside. Short names stay flat.
private struct BarChartLongNamesSample: View {
    var body: some View {
        PantrixBarChart(
            data: Product.bestSellers,
            x: { $0.name },
            values: [PantrixChartValue("sold", String(localized: "Sold (units)")) { $0.sold }],
            accessibilityLabel: String(localized: "This month's sales of the eight best-selling products"),
            tagKey: "long_names"
        )
    }
}

/// The same eight products, as horizontal bars (`orientation: .horizontal`): the names stand beside the chart, each on
/// its own line, written across; the bars go from the left and their values are written at their ends (`labels`). The
/// target line (`marks`) stands on the axis of values, so it cuts the chart from top to bottom.
///
/// Move the pointer over a product or touch it: its row is shaded and the tooltip writes its value. With the keyboard,
/// on the chart, the down and up arrows go from product to product.
private struct BarChartHorizontalSample: View {
    var body: some View {
        PantrixBarChart(
            data: Product.bestSellers,
            x: { $0.name },
            values: [PantrixChartValue("sold", String(localized: "Sold (units)")) { $0.sold }],
            orientation: .horizontal,
            labels: PantrixChartDataLabels(),
            marks: [.line(y: 300, label: String(localized: "Target"))],
            accessibilityLabel: String(
                localized: "This month's sales of the eight best-selling products, as horizontal bars"
            ),
            tagKey: "horizontal"
        )
    }
}

/// Horizontal bars stand side by side or stacked too: here three channels' monthly sales, stacked. The legend takes a
/// channel out; each stack's total is written at the end of its bar (`total`).
private struct BarChartHorizontalStackedSample: View {
    var body: some View {
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores },
                PantrixChartValue("partners", String(localized: "Dealers")) { $0.partners }
            ],
            stacking: .normal,
            orientation: .horizontal,
            labels: PantrixChartDataLabels(total: true),
            accessibilityLabel: String(localized: "Sales of three channels by month, as horizontal stacked bars"),
            tagKey: "horizontal_stacked"
        )
    }
}

/// The number of stores in forty provinces, from the most to the fewest: this many rows do not fit in the chart's
/// height. In a horizontal chart that is looked at closer (`zoom`) the first ten provinces fill the plot
/// (`PantrixChartState.zoom(to:)`); the navigator (`navigator: true`) stands upright at the chart's right and shows all
/// the provinces, and the part in view is dragged along it or made larger by its ends.
///
/// Slide two fingers up and down the chart, or move them apart or together to look closer or further off; one finger
/// scrolls the page. A pointer drags the chart and a wheel moves it; with Control or Command held the wheel looks
/// closer or further off. The buttons go up and down, look further off and closer, and show all the provinces again.
/// With the keyboard the arrow down goes to the next province; reaching one that is out of view moves the part in view.
private struct BarChartLongRankingSample: View {
    @State private var chart = PantrixChartState()

    var body: some View {
        PantrixBarChart(
            data: Province.byStores,
            x: { $0.name },
            values: [PantrixChartValue("stores", String(localized: "Number of stores")) { $0.stores }],
            orientation: .horizontal,
            zoom: PantrixChartZoom(navigator: true),
            state: chart,
            accessibilityLabel: String(
                localized: "The number of stores in forty provinces, from the most to the fewest"
            ),
            tagKey: "long_ranking"
        )
        .frame(height: 360)
        .onAppear { chart.zoom(to: 0...0.25) }
    }
}

/// A province and how many stores it has.
private struct Province {
    let name: String
    let stores: Double

    /// Forty provinces, each with fewer stores than the one before it.
    static let byStores = """
        İstanbul Ankara İzmir Bursa Antalya Konya Adana Gaziantep Şanlıurfa Kocaeli \
        Mersin Diyarbakır Hatay Manisa Kayseri Samsun Balıkesir Kahramanmaraş Van Aydın \
        Tekirdağ Sakarya Denizli Muğla Eskişehir Mardin Trabzon Malatya Ordu Erzurum \
        Afyonkarahisar Sivas Tokat Zonguldak Adıyaman Elazığ Batman Çorum Kütahya Şırnak
        """
        .split(separator: " ").enumerated()
        .map { place, name in Province(name: String(name), stores: Double(2400 / (place + 3) + 5)) }
}

/// Values are written beside the bars (`labels`): over the end of a bar that stands by itself, under a bar that goes
/// below zero. Turn the switch: in stacked bars a value is written inside its bar, in the black or white that reads
/// better on the bar's colour, and the stack's total over its end (`total`). The line marks a target no month reaches
/// (`marks`); where it runs through a label, the label is written on a plate that covers the line there. The target's
/// words stand at the line's start (`labelPosition`): at its end they would take the place of the highest months'
/// labels.
///
/// Pick where the labels go with the buttons (`position`): "Auto" is wherever there is room; the others are past the
/// bar's end, inside its end, its middle and its base. Past the end of a stacked bar is the next bar: there the label
/// is written inside the end of its own bar.
///
/// A label is written where it has room: one that would stand on another label, reach out of the chart or not fit its
/// bar is left out; the value is still in the tooltip and with VoiceOver. `PantrixChartDataLabels(format:)` says how a
/// value is written; left out, the axis' way of writing is used.
private struct BarChartLabelsSample: View {
    @State private var isStacked = false
    @State private var position = PantrixChartDataLabelPosition.auto

    private var places: [PantrixSegmentOption<PantrixChartDataLabelPosition>] {
        [
            PantrixSegmentOption(value: .auto, label: String(localized: "Auto"), tagKey: "auto"),
            PantrixSegmentOption(value: .outside, label: String(localized: "Out"), tagKey: "outside"),
            PantrixSegmentOption(value: .insideEnd, label: String(localized: "End"), tagKey: "inside_end"),
            PantrixSegmentOption(value: .center, label: String(localized: "Middle"), tagKey: "center"),
            PantrixSegmentOption(value: .insideStart, label: String(localized: "Base"), tagKey: "inside_start")
        ]
    }

    var body: some View {
        PantrixSwitchButton(checked: $isStacked, label: String(localized: "Stacked"), tagKey: "bar_labels_stacked")
        PantrixSegmentButton(options: places, selected: $position, fullWidth: false, tagKey: "label_place")
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores }
            ],
            stacking: isStacked ? .normal : nil,
            labels: PantrixChartDataLabels(position: position, total: isStacked),
            marks: [
                PantrixChartReferenceLine(
                    y: isStacked ? 140 : 75,
                    label: String(localized: "Target"),
                    labelPosition: .start
                )
            ],
            accessibilityLabel: String(localized: "Online and store sales by month, with their values"),
            tagKey: "labels"
        )
    }
}

/// Each channel's share of every month: each month's bar is a hundred percent and the channels take their shares of it
/// (`stacking: .percent`). What reads is not the sales themselves but how they are shared: in which month the online
/// share grew. The axis writes percentages and the labels the shares; the tooltip writes each channel's sales with its
/// share, and then the month's total.
private struct BarChartSharesSample: View {
    var body: some View {
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores },
                PantrixChartValue("partners", String(localized: "Dealers")) { $0.partners }
            ],
            stacking: .percent,
            labels: PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "Each channel's share of sales by month"),
            tagKey: "shares"
        )
    }
}

/// Two kinds of value: sales in thousands of lira, the online share in percent. The share is read by the second axis
/// (`PantrixChartValue(axis: .second)`), which stands at the chart's other side and writes its values its own way
/// (`secondYAxis`). Both axes start at zero, and their zeros are on one line.
private struct BarChartSecondAxisSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("share", String(localized: "Online share"), axis: .second) {
                    $0.online / ($0.online + $0.stores)
                }
            ],
            secondYAxis: PantrixChartAxis(format: { strings.percent($0) }),
            accessibilityLabel: String(localized: "Online sales by month, and their share of all sales"),
            tagKey: "second_axis"
        )
    }
}

/// A chart's own sizes: the bars have square ends (`barRadius`), are no wider than twenty-four points (`barMaxWidth`),
/// stand further apart side by side (`barGap`) and take nine tenths of a month's band (`barBandShare`). A field that is
/// not given stays the theme's.
private struct BarChartOwnLookSample: View {
    var body: some View {
        PantrixBarChart(
            data: Sales.halfYear,
            x: { $0.month },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores")) { $0.stores }
            ],
            accessibilityLabel: String(localized: "Online and store sales by month"),
            style: PantrixChartStyle(barGap: 6, barMaxWidth: 24, barRadius: 0, barBandShare: 0.9),
            tagKey: "own_look"
        )
    }
}
