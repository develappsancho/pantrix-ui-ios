import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Several amounts of one whole, side by side on one bar: what a storage is filled with, where a budget goes. The parts
/// are read against each other and against what is left.
///
/// The bar is as long as `max`. Each `PantrixMeterItem` takes as much of the bar as its value; the parts are set out in
/// order from the start of the line, each drawn in the theme's next chart colour unless it names its own. What no part
/// takes shows the bar's track.
///
/// - **Values.** A part's value is counted in what `max` is counted in. A part with no value, or one that is not over
///   nought, takes none of the bar, and its name stays in the legend. What the parts come to past `max` is cut off at
///   the bar's end.
/// - **Legend.** It writes each part's name, then its value, beside its colour. It stands above the bar or under it: a
///   legend at the start counts as above, one at the end as under. Its entries are no switches here: the bar shows what
///   it is given.
/// - **Writing.** `format` says how a value is written in the legend; left out, it is written as a number in the
///   theme's language.
/// - **Screen reader.** To VoiceOver the bar is a picture with its `accessibilityLabel`; the legend's entries say the
///   parts. A bar with no legend says its parts itself.
/// - **Direction.** In a language read from right to left the first part stands at the right.
/// - **Export.** `export` puts a button over the bar: the bar is made, as it is on the screen, into a PNG, an SVG or a
///   PDF file and handed to the app.
/// - **Automation.** `MeterGroup_<tagKey>`; the bar `.Bar`, the legend's entries `.Legend_<the part's key>`.
enum MeterGroupSamples: DemoSamples {
    static let api = ["PantrixMeterGroup", "PantrixMeterItem", "PantrixChartLegend", "PantrixChartStyle"]

    static let examples = [
        DemoExample("What fills a whole") { MeterGroupPlainSample() },
        DemoExample("The legend above") { MeterGroupLegendAboveSample() },
        DemoExample("The bar alone") { MeterGroupBarOnlySample() },
        DemoExample("Your own colours and sizes") { MeterGroupOwnLookSample() },
        DemoExample("Export") { MeterGroupExportedSample() }
    ]
}

/// At its plainest: four things that fill a storage of sixty-four gigabytes. The end of the bar that is not filled
/// shows the room that is left; the legend writes each part with its value.
private struct MeterGroupPlainSample: View {
    var body: some View {
        PantrixMeterGroup(
            items: .storageParts,
            max: 64,
            format: { "\(Int($0)) GB" },
            accessibilityLabel: String(localized: "Storage"),
            tagKey: "plain"
        )
    }
}

extension [PantrixMeterItem] {
    /// What fills a storage, in gigabytes.
    fileprivate static var storageParts: [PantrixMeterItem] {
        [
            PantrixMeterItem("apps", String(localized: "Apps"), 16),
            PantrixMeterItem("photos", String(localized: "Photos"), 24),
            PantrixMeterItem("messages", String(localized: "Messages"), 8),
            PantrixMeterItem("system", String(localized: "System"), 10)
        ]
    }
}

/// The legend is above the bar and at the start of the line (`PantrixChartLegend(position: .top, alignment: .start)`).
/// The values are written as shares of the whole, in the theme's language.
private struct MeterGroupLegendAboveSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixMeterGroup(
            items: [
                PantrixMeterItem("rent", String(localized: "Rent"), 40),
                PantrixMeterItem("food", String(localized: "Food"), 25),
                PantrixMeterItem("transport", String(localized: "Transport"), 15),
                PantrixMeterItem("savings", String(localized: "Savings"), 20)
            ],
            format: { theme.strings.percent($0 / 100) },
            legend: PantrixChartLegend(position: .top, alignment: .start),
            accessibilityLabel: String(localized: "How the budget is spent"),
            tagKey: "legend_above"
        )
    }
}

/// A bar with no legend (`legend: nil`): inside a row, where the words beside it already say what it shows. VoiceOver
/// hears the parts from the bar itself.
private struct MeterGroupBarOnlySample: View {
    var body: some View {
        PantrixMeterGroup(
            items: .storageParts,
            max: 64,
            format: { "\(Int($0)) GB" },
            legend: nil,
            accessibilityLabel: String(localized: "Storage"),
            tagKey: "bar_only"
        )
    }
}

/// A bar's own look: each part names its own colour, the bar is thicker (`meterHeight`), its ends are square
/// (`barRadius`) and there is no gap between the parts (`sliceGap`). A field that is not given stays the theme's.
private struct MeterGroupOwnLookSample: View {
    var body: some View {
        let violet = PantrixPalette.violet
        PantrixMeterGroup(
            items: [
                PantrixMeterItem("done", String(localized: "Done"), 18, color: violet.shade700),
                PantrixMeterItem("doing", String(localized: "In progress"), 9, color: violet.shade500),
                PantrixMeterItem("waiting", String(localized: "Waiting"), 13, color: violet.shade300)
            ],
            max: 40,
            accessibilityLabel: String(localized: "State of the work"),
            style: PantrixChartStyle(barRadius: 0, sliceGap: 0, meterHeight: 16),
            tagKey: "own_look"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the bar: press it and choose the kind (PNG, SVG or PDF).
/// The bar makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and "Save the
/// file" hands it over in the system's own window.
///
/// The file has the bar and the legend under it: each part's name and value.
private struct MeterGroupExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixMeterGroup(
            items: .storageParts,
            max: 64,
            format: { "\(Int($0)) GB" },
            export: PantrixChartExport(fileName: String(localized: "storage")) { file = $0 },
            accessibilityLabel: String(localized: "Storage"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
