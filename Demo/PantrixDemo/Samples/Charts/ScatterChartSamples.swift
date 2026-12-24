import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Points set out by two values: one along the chart, the other up it. It shows how two things go together: do sales
/// rise with the temperature, does what costs more rate higher too. Give each point a size by a third value and it is a
/// bubble chart.
///
/// The chart is given its series; each `PantrixScatterSeries` carries its own rows: where a row stands along the chart
/// (`x`), where up it (`y`) and, for bubbles, how large it is (`size`). Both axes are of values: each goes from a round
/// number under its values to one over them, and marks the round values between.
///
/// - **Bubbles.** The points of a series that is given `size` are bubbles. A bubble's area is as much as its size is of
///   the largest size in the chart: twice the value, twice the area. How large the smallest and the largest bubble are
///   is in the chart's style (`bubbleMinSize`, `bubbleMaxSize`). A chart with bubbles keeps room for the largest at the
///   ends of its axes.
/// - **A point's name.** `label` says what a point is called: a country, a product. It is the tooltip's heading and
///   what VoiceOver says.
/// - **Axes.** `xAxis` and `yAxis` are the `PantrixChartAxis` of a chart with places: title, format, ends, grid lines.
///   The titles are what the values are called in the tooltip. `sizes` (`PantrixBubbleSizes`) says what the size is
///   called (`title`), how it is written (`format`) and the value the largest bubble stands for (`max`).
/// - **Marks.** `marks` draws a line at a value or a band between two; here a mark's `x` is a value of the axis along
///   the chart.
/// - **The point pointed at.** The point that a finger touches, or that a pointer is over or near, is pointed at: a
///   ring about it, two lines through it and the tooltip that writes its values. Of points that lie on one another, the
///   smallest is pointed at. A second touch on the point lets go of it.
/// - **Keyboard.** With a keyboard attached the chart is one stop: the right and left arrows go along the chart between
///   the points of a series, the up and down arrows to the series before and after, Home and End to the series' first
///   and last point, Escape lets go, Return and Space press the point that is pointed at.
/// - **State and pressing.** The point that is pointed at is kept in `PantrixChartState`, as a selection whose `x` is
///   the row's place in its series and whose `series` is the series' key. `onSelect` gives the pressed point with the
///   same place.
/// - **VoiceOver.** The chart says its `accessibilityLabel`, then each point, series by series, with its name and its
///   values. A chart of more than two hundred points is told by its label alone.
/// - **Direction.** In a language read from right to left the values along the chart start from the right, and those up
///   it are written at the right.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the point
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Zoom.** With `zoom` the reader looks closer at both values at once: two fingers moved apart, the plus and minus
///   keys, the buttons, and a wheel with Command or Control look closer; two fingers moved together along the chart, or
///   a drag with a pointer, move what is in view every way.
/// - **Automation.** `ScatterChart_<tagKey>`; the plot is `.Plot`, the points `.Point_<series>_<number>`, the legend's
///   entries `.Legend_<series>`, the tooltip `.Tooltip`.
enum ScatterChartSamples: DemoSamples {
    static let api = [
        "PantrixScatterChart", "PantrixScatterSeries", "PantrixBubbleSizes", "PantrixChartAxis",
        "PantrixChartReferenceLine", "PantrixChartReferenceBand", "PantrixChartStyle"
    ]

    static let examples = [
        DemoExample("Two values, two groups") { ScatterChartPlainSample() },
        DemoExample("Bubbles") { ScatterChartBubblesSample() },
        DemoExample("Lines and bands") { ScatterChartMarksSample() },
        DemoExample("Telling series apart by shape") { ScatterChartMarkersSample() },
        DemoExample("Pressing a point") { ScatterChartPressedSample() },
        DemoExample("Export") { ScatterChartExportedSample() },
        DemoExample("Looking closer") { ScatterChartZoomedSample() }
    ]
}

/// A day of a café: the temperature, and how much of each thing was sold that day.
private struct CafeDay {
    let heat: Double
    let cold: Double
    let hot: Double
    let food: Double

    /// The weekdays of fifty days, or their weekends. The numbers come from a rule and not from chance: the example
    /// looks the same every time it opens.
    static func days(onWeekends: Bool) -> [CafeDay] {
        (0..<50).filter { ($0 % 7 >= 5) == onWeekends }.map { day in
            let heat = 12 + Double(day * 7 % 19) + Double(day % 4) * 0.5
            let wobble = Double(day * 37 % 29) - 14
            let busy: Double = onWeekends ? 45 : 0
            return CafeDay(
                heat: heat,
                cold: sales(heat * 6.5 - 40 + wobble + busy),
                hot: sales(190 - heat * 4.5 + wobble),
                food: 85 + wobble + busy / 3
            )
        }
    }

    /// Whole sales, and four at the least.
    private static func sales(_ count: Double) -> Double { max(count.rounded(.towardZero), 4) }
}

/// A product of a shop: its name, its price, its rating out of five and how many were sold in the month.
private struct ShopProduct {
    let name: String
    let price: Double
    let rating: Double
    let sold: Int

    static var all: [ShopProduct] {
        [
            ShopProduct(name: String(localized: "Headset"), price: 1450, rating: 4.6, sold: 820),
            ShopProduct(name: String(localized: "Keyboard"), price: 980, rating: 4.3, sold: 540),
            ShopProduct(name: String(localized: "Mouse"), price: 420, rating: 4.4, sold: 1260),
            ShopProduct(name: String(localized: "Monitor"), price: 5200, rating: 4.7, sold: 310),
            ShopProduct(name: String(localized: "Webcam"), price: 760, rating: 3.9, sold: 280),
            ShopProduct(name: String(localized: "Speaker"), price: 1890, rating: 4.1, sold: 190),
            ShopProduct(name: String(localized: "Microphone"), price: 2350, rating: 4.5, sold: 150),
            ShopProduct(name: String(localized: "Charger"), price: 310, rating: 4.0, sold: 1640),
            ShopProduct(name: String(localized: "Cable"), price: 120, rating: 3.6, sold: 2100),
            ShopProduct(name: String(localized: "Tablet pen"), price: 1150, rating: 4.2, sold: 95),
            ShopProduct(name: String(localized: "Laptop stand"), price: 640, rating: 4.8, sold: 470),
            ShopProduct(name: String(localized: "External disk"), price: 2780, rating: 4.4, sold: 360)
        ]
    }
}

/// Fifty days of a café: the day's temperature and the cold drinks sold that day. Weekdays and weekends are separate
/// series; the points go up with the temperature, and the weekends higher still.
///
/// Touch a point, or bring a pointer near it: the tooltip writes the day's two values under the titles of the axes.
/// Pressing an entry of the legend takes that series out of the chart.
private struct ScatterChartPlainSample: View {
    var body: some View {
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "weekdays",
                    name: String(localized: "Weekdays"),
                    data: CafeDay.days(onWeekends: false),
                    x: { $0.heat },
                    y: { $0.cold }
                ),
                PantrixScatterSeries(
                    key: "weekend",
                    name: String(localized: "Weekend"),
                    data: CafeDay.days(onWeekends: true),
                    x: { $0.heat },
                    y: { $0.cold }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Temperature (°C)")),
            yAxis: PantrixChartAxis(title: String(localized: "Cold drinks")),
            accessibilityLabel: String(localized: "Cold drinks sold by temperature"),
            tagKey: "plain"
        )
    }
}

/// The products of a shop: price, rating and, as the bubble's size, how many were sold in the month. Each point goes by
/// the product's name (`label`); `sizes` says what the size is.
///
/// The area grows with the value: the bubble of a product that sold twice as many takes twice the area, not twice the
/// width. Bubbles are drawn half transparent, so that one under another shows through.
private struct ScatterChartBubblesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "products",
                    name: String(localized: "Products"),
                    data: ShopProduct.all,
                    x: { $0.price },
                    y: { $0.rating },
                    size: { Double($0.sold) },
                    label: { $0.name }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Price"), format: { "\(strings.decimal($0)) ₺" }),
            yAxis: PantrixChartAxis(title: String(localized: "Rating"), min: 3, max: 5),
            sizes: PantrixBubbleSizes(
                title: String(localized: "Sales"),
                format: { String(localized: "\(strings.decimal($0)) sold") }
            ),
            accessibilityLabel: String(localized: "Price, rating and sales of the products"),
            tagKey: "bubbles"
        )
    }
}

/// Marks that help read the points: a line at the average temperature (`.line(x:)`), a line at the day's target
/// (`.line(y:)`), and a band over the hottest days (`.band(x1:)`). A mark's `x` is here not the name of a place but a
/// value of the axis along the chart.
private struct ScatterChartMarksSample: View {
    var body: some View {
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "days",
                    name: String(localized: "Days"),
                    data: CafeDay.days(onWeekends: false),
                    x: { $0.heat },
                    y: { $0.cold }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Temperature (°C)")),
            yAxis: PantrixChartAxis(title: String(localized: "Cold drinks")),
            marks: [
                .band(x1: 28, label: String(localized: "Hot days")),
                .line(y: 150, label: String(localized: "Target")),
                .line(x: 21, label: String(localized: "Average"))
            ],
            accessibilityLabel: String(localized: "Cold drinks sold by temperature, with the target"),
            tagKey: "marks"
        )
    }
}

/// Series are told apart by shape as well as by colour: each is drawn with its own mark (`marker`). It reads for
/// someone who cannot tell the colours apart, and on a black and white print.
private struct ScatterChartMarkersSample: View {
    var body: some View {
        let days = CafeDay.days(onWeekends: false)
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "cold",
                    name: String(localized: "Cold drinks"),
                    data: days,
                    x: { $0.heat },
                    y: { $0.cold }
                ),
                PantrixScatterSeries(
                    key: "hot",
                    name: String(localized: "Hot drinks"),
                    data: days,
                    x: { $0.heat },
                    y: { $0.hot },
                    marker: .square
                ),
                PantrixScatterSeries(
                    key: "food",
                    name: String(localized: "Food"),
                    data: days,
                    x: { $0.heat },
                    y: { $0.food },
                    marker: .triangle
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Temperature (°C)")),
            yAxis: PantrixChartAxis(title: String(localized: "Sales")),
            accessibilityLabel: String(localized: "Sales of three groups of products by temperature"),
            tagKey: "markers"
        )
    }
}

/// `onSelect` gives the point that is pressed: its `x` is the row's place in its series, its `label` the point's name.
/// Press a bubble, or go to one with the arrows of a keyboard and press Return, and the line under the chart writes the
/// product that was pressed.
private struct ScatterChartPressedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let products = ShopProduct.all
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "products",
                    name: String(localized: "Products"),
                    data: products,
                    x: { $0.price },
                    y: { $0.rating },
                    size: { Double($0.sold) },
                    label: { $0.name }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Price")),
            yAxis: PantrixChartAxis(title: String(localized: "Rating"), min: 3, max: 5),
            sizes: PantrixBubbleSizes(title: String(localized: "Sales")),
            accessibilityLabel: String(localized: "Price, rating and sales of the products"),
            tagKey: "pressed",
            onSelect: { point in
                guard let row = point.x as? Int else { return }
                let sold = theme.strings.number(products[row].sold)
                log(String(localized: "\(point.label): \(sold) sold"))
            }
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the axes, the points and the legend under them; the point that is pointed at and its tooltip are not in
/// it.
private struct ScatterChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "weekdays",
                    name: String(localized: "Weekdays"),
                    data: CafeDay.days(onWeekends: false),
                    x: { $0.heat },
                    y: { $0.cold }
                ),
                PantrixScatterSeries(
                    key: "weekend",
                    name: String(localized: "Weekend"),
                    data: CafeDay.days(onWeekends: true),
                    x: { $0.heat },
                    y: { $0.cold }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Temperature (°C)")),
            yAxis: PantrixChartAxis(title: String(localized: "Cold drinks")),
            export: PantrixChartExport(fileName: String(localized: "cold-drinks")) { file = $0 },
            accessibilityLabel: String(localized: "Cold drinks sold by temperature"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}

/// `zoom: PantrixChartZoom()` lets the reader look closer at both values at once: two fingers moved apart look closer
/// about the point between them, the buttons about the middle, and with a keyboard plus and minus about the point that
/// is pointed at; a trackpad's pinch and a wheel with Command or Control look closer about the pointer. Two fingers
/// moved together along the chart, or a drag with a pointer, move what is in view every way; the point the arrows go to
/// comes into view.
///
/// Both axes are marked anew for the values in view, and what lies past the plot's edges is cut off. The part across is
/// the state's `window`, the part up its `valueWindow`.
private struct ScatterChartZoomedSample: View {
    var body: some View {
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "weekdays",
                    name: String(localized: "Weekdays"),
                    data: CafeDay.days(onWeekends: false),
                    x: { $0.heat },
                    y: { $0.cold }
                ),
                PantrixScatterSeries(
                    key: "weekend",
                    name: String(localized: "Weekend"),
                    data: CafeDay.days(onWeekends: true),
                    x: { $0.heat },
                    y: { $0.cold }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Temperature (°C)")),
            yAxis: PantrixChartAxis(title: String(localized: "Cold drinks")),
            zoom: PantrixChartZoom(),
            accessibilityLabel: String(localized: "Cold drinks sold by temperature"),
            tagKey: "zoomed"
        )
    }
}
