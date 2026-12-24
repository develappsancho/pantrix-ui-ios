import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Bars set out round a middle: each as long from the middle out as its value. It suits what comes round again: the
/// hours of a day, the months of a year, the points of a compass; and what is to be compared at a glance by how far
/// each reaches.
///
/// The chart is given its series; each `PantrixPolarSeries` carries its own rows: the sector a row stands in (`x`) and
/// its value there (`y`). The sectors are set out in the order the series name them, clockwise from twelve o'clock,
/// each an equal part of the turn. The axis of values goes out from the middle: from nought to a round number over the
/// values.
///
/// - **Side by side and stacked.** The bars of several series stand side by side in a sector; the series that name the
///   same `stack` share one bar there, each further out than the one before it.
/// - **The hole in the middle.** With `hole` the bars start from a ring: the shortest shows too. No more than nine
///   tenths of the radius.
/// - **Rings.** The value rings are round: so are the bars' ends, which are read against them. With `grid: .polygon`
///   the rings are drawn straight from one side of a sector to the other, and the bars' ends are straight too. The
///   marked values are written over the line at the start of the first sector, over the bars.
/// - **Fill.** `fillOpacity` says how much of its colour a series' bars are filled with: under one, the rings behind
///   show. The legend and the tooltip show the whole colour.
/// - **Axes.** `xAxis` is the sectors: their names (`labels`, `label`) and the lines between them (`line`). `yAxis` is
///   the axis of values: its ends (`min`, `max`), about how many values it marks (`ticks`), how they are written
///   (`format`), the values (`labels`) and the rings (`grid`).
/// - **The sector pointed at.** The sector that is tapped, or the one the pointer is over, is shaded, and the tooltip
///   writes the values the series have there.
/// - **Keyboard.** To an attached keyboard the chart is one stop: the arrows go from sector to sector round the chart,
///   and after the last back to the first; Home and End go to the first and the last sector, Escape lets go, Return and
///   the space bar press the value that is pointed at.
/// - **Screen reader.** VoiceOver hears the chart's `accessibilityLabel`, then each sector with the values the series
///   have there.
/// - **Direction.** The chart turns the same way in a language read from right to left too.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** `PolarChart_<tagKey>`; the plot is `.Plot`, the sectors `.Point_<number>`, the legend's entries
///   `.Legend_<series>`, the tooltip `.Tooltip`.
enum PolarChartSamples: DemoSamples {
    static let api = [
        "PantrixPolarChart", "PantrixPolarSeries", "PantrixRadialGrid", "PantrixChartAxis", "PantrixChartStyle"
    ]

    static let examples = [
        DemoExample("The hours of a day") { PolarChartPlainSample() },
        DemoExample("Two series side by side") { PolarChartGroupedSample() },
        DemoExample("Stacked") { PolarChartStackedSample() },
        DemoExample("Straight rings") { PolarChartPolygonSample() },
        DemoExample("A look of its own") { PolarChartOwnLookSample() },
        DemoExample("Export") { PolarChartExportedSample() }
    ]
}

/// Two hours of a day: their name and the visits in them.
private struct ShopHours {
    let hours: String
    let weekday: Double
    let weekend: Double
    let online: Double

    /// The twelve parts of a day.
    static let all = [
        ShopHours(hours: "00", weekday: 4, weekend: 9, online: 12),
        ShopHours(hours: "02", weekday: 2, weekend: 5, online: 7),
        ShopHours(hours: "04", weekday: 2, weekend: 3, online: 4),
        ShopHours(hours: "06", weekday: 8, weekend: 4, online: 6),
        ShopHours(hours: "08", weekday: 26, weekend: 12, online: 14),
        ShopHours(hours: "10", weekday: 41, weekend: 30, online: 22),
        ShopHours(hours: "12", weekday: 58, weekend: 47, online: 27),
        ShopHours(hours: "14", weekday: 46, weekend: 62, online: 25),
        ShopHours(hours: "16", weekday: 52, weekend: 70, online: 29),
        ShopHours(hours: "18", weekday: 63, weekend: 55, online: 38),
        ShopHours(hours: "20", weekday: 35, weekend: 41, online: 44),
        ShopHours(hours: "22", weekday: 14, weekend: 24, online: 30)
    ]
}

/// A shop's visitors by the hour of the day, in parts of two hours. There is a hole in the middle (`hole`): the short
/// bars of the night hours show too.
///
/// Tap a sector, or move the pointer over it: the sector is shaded and the tooltip writes the visitors of those hours.
private struct PolarChartPlainSample: View {
    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "visits",
                    name: String(localized: "Visits"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekday }
                )
            ],
            hole: 0.25,
            accessibilityLabel: String(localized: "Visits by the hour"),
            tagKey: "plain"
        )
    }
}

/// Weekdays and the weekend, side by side in each sector: the difference between the two at the same hours is read.
private struct PolarChartGroupedSample: View {
    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "weekday",
                    name: String(localized: "Weekdays"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekday }
                ),
                PantrixPolarSeries(
                    key: "weekend",
                    name: String(localized: "Weekend"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekend }
                )
            ],
            hole: 0.25,
            accessibilityLabel: String(localized: "Visits by the hour, on weekdays and at the weekend"),
            tagKey: "grouped"
        )
    }
}

/// Two series that name the same `stack` share one bar in each sector: the whole bar shows the total, and its parts
/// where it came from.
private struct PolarChartStackedSample: View {
    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "store",
                    name: String(localized: "Shop"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekday },
                    stack: "all"
                ),
                PantrixPolarSeries(
                    key: "online",
                    name: String(localized: "Online"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.online },
                    stack: "all"
                )
            ],
            accessibilityLabel: String(localized: "Visits by the hour, in the shop and online"),
            tagKey: "stacked"
        )
    }
}

/// Straight rings (`grid: .polygon`): each ring is straight from one side of a sector to the other, and the bars' ends
/// are straight too and sit on their ring's line. The bars are filled with sixty per cent of their colour
/// (`fillOpacity`): the rings behind them show.
private struct PolarChartPolygonSample: View {
    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "visits",
                    name: String(localized: "Visits"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekday },
                    fillOpacity: 0.6
                )
            ],
            hole: 0.25,
            grid: .polygon,
            accessibilityLabel: String(localized: "Visits by the hour"),
            tagKey: "polygon"
        )
    }
}

/// A chart's own look: more room between the bars (`sliceGap`), no lines between the sectors (the `line` of `xAxis`),
/// and an axis that marks about four values (the `ticks` of `yAxis`). A field that is not given stays the theme's.
private struct PolarChartOwnLookSample: View {
    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "visits",
                    name: String(localized: "Visits"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekend }
                )
            ],
            xAxis: PantrixChartAxis(line: false),
            yAxis: PantrixChartAxis(ticks: 4),
            accessibilityLabel: String(localized: "Visits by the hour at the weekend"),
            style: PantrixChartStyle(sliceGap: 6),
            tagKey: "own_look"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the rings, the hours and the bars.
private struct PolarChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "visits",
                    name: String(localized: "Visits"),
                    data: ShopHours.all,
                    x: { $0.hours },
                    y: { $0.weekday }
                )
            ],
            hole: 0.25,
            export: PantrixChartExport(fileName: String(localized: "hours")) { file = $0 },
            accessibilityLabel: String(localized: "Visits by the hour"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
