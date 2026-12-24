import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The parts of a whole as the slices of a disc: each slice takes as much room as its value is of the total. With its
/// middle cut out (`hole`) it is a ring, and the hole has room for a total or a title.
///
/// The chart is given its slices: each `PantrixPieSlice` is a key, a name and a value. The slices lie in the order they
/// are given, clockwise from twelve o'clock; each is drawn in the theme's next chart colour unless it names its own.
/// The legend, the tooltip and the state are the same parts a chart with axes has, and are given as the "Chart" page
/// tells.
///
/// - **Angle.** `startAngle` is where the first slice begins, in degrees clockwise from twelve o'clock; `sweepAngle` is
///   how much of a turn the slices take together: 360 a whole pie, 180 a half pie. A half pie is as wide as its box
///   allows.
/// - **Order and small slices.** `sort` lays the slices out as given, largest first or smallest first. `others` gathers
///   the slices smaller than a share of the whole into one slice at the end; that slice's tooltip and what VoiceOver
///   hears of it name each one it holds.
/// - **Values.** A slice's value is an amount; the chart works out its share. A slice with no value, or one that is not
///   over nought, has no place in the pie, and its name stays in the legend.
/// - **Ring.** `hole` says how much of the radius is cut out: nought is a whole pie, six tenths a ring with room to
///   write in. `center` stands in the hole, in the largest box the hole holds; in a half ring, in the hole of the half
///   that is drawn.
/// - **The slice pointed at.** The slice that is tapped, or the one under the pointer, stands out past the pie's rim
///   and the tooltip writes its value and its share. With a finger, another tap on the slice that is pointed at lets go
///   of it.
/// - **Keyboard.** To an attached keyboard the pie is one stop: the arrows go from slice to slice, and after the last
///   slice back to the first; Home and End go to the first and the last slice, Escape lets go, Return and the space bar
///   press the slice that is pointed at. A click on the pie with a pointer gives it the focus: the arrows that follow
///   go round this pie.
/// - **Legend.** The names of the slices, each beside its colour. Pressing an entry takes the slice out of the pie; the
///   slices that are left share the whole anew.
/// - **Labels.** `labels` writes each slice's share on the slice, in black or white, whichever reads better on its
///   colour; its value, where `format` is given. A label that does not fit on its slice is written outside it with the
///   slice's name, and a line in the slice's colour links it to the slice. `position` changes this: `.outside` writes
///   all of them outside, `.center` only inside. The pie makes room at its two sides for the words outside it; where
///   that room would leave the pie less than half its size, the words stay inside only.
/// - **Screen reader.** VoiceOver hears the chart's `accessibilityLabel` first, then each slice with its name, its
///   value and its share. The legend's entries are switches.
/// - **Direction.** The pie turns clockwise in a language read from right to left too; its legend follows the reading
///   direction.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** The chart is `PieChart_<tagKey>`; the pie `.Plot`, the slices `.Slice_<number>`, the legend's
///   entries `.Legend_<the slice's key>`, the tooltip `.Tooltip`.
enum PieChartSamples: DemoSamples {
    static let api = [
        "PantrixPieChart", "PantrixPieSlice", "PantrixPieSort", "PantrixPieOthers", "PantrixChartLegend",
        "PantrixChartTooltip", "PantrixChartDataLabels", "PantrixChartState", "PantrixChartPoint"
    ]

    static let examples = [
        DemoExample("The shares of a whole") { PieChartPlainSample() },
        DemoExample("A ring with its total in the middle") { PieChartRingSample() },
        DemoExample("The shares on the slices") { PieChartLabelsSample() },
        DemoExample("Where the labels go") { PieChartLabelPlaceSample() },
        DemoExample("A half ring") { PieChartHalfSample() },
        DemoExample("Order and small slices") { PieChartGatheredSample() },
        DemoExample("Where the legend stands") { PieChartLegendPlaceSample() },
        DemoExample("Pressing a slice") { PieChartPressedSample() },
        DemoExample("Values that change") { PieChartChangingSample() },
        DemoExample("Your own colours and sizes") { PieChartOwnLookSample() },
        DemoExample("Export") { PieChartExportedSample() }
    ]
}

/// The visits that came from a source: this year's and last year's.
private struct VisitSource {
    let key: String
    let name: String
    let visits: Double
    let before: Double

    /// The visits of the examples: five sources, a thousand visits each year.
    static var all: [VisitSource] {
        [
            VisitSource(key: "direct", name: String(localized: "Direct"), visits: 420, before: 380),
            VisitSource(key: "search", name: String(localized: "Search"), visits: 310, before: 240),
            VisitSource(key: "social", name: String(localized: "Social"), visits: 150, before: 260),
            VisitSource(key: "mail", name: String(localized: "E-mail"), visits: 80, before: 90),
            VisitSource(key: "other", name: String(localized: "Other"), visits: 40, before: 30)
        ]
    }
}

/// At its plainest: the slices, each with its key, its name and its value. The first slice starts at twelve o'clock and
/// the others follow it clockwise; the legend stands under the chart.
///
/// Tap a slice, or move the pointer over it: the slice stands out and the tooltip writes the number of visits and its
/// share of the total. Press a name in the legend: the slice goes and the others share the whole anew.
private struct PieChartPlainSample: View {
    var body: some View {
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            accessibilityLabel: String(localized: "Visits by source"),
            tagKey: "plain"
        )
    }
}

/// A pie with its middle cut out is a ring: six tenths of the radius are cut out (`hole`) and the total is written in
/// the hole (`center`).
///
/// Take a slice out from the legend: the number in the middle becomes the total of the slices that are left. The screen
/// keeps the chart's state itself (`PantrixChartState`) and reads the hidden slices from it.
private struct PieChartRingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chart = PantrixChartState()

    var body: some View {
        let total = VisitSource.all.filter { !chart.hidden.contains($0.key) }.map(\.visits).reduce(0, +)
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            hole: 0.6,
            state: chart,
            accessibilityLabel: String(localized: "Visits by source, with their total in the middle"),
            tagKey: "ring",
            center: {
                VStack(spacing: 0) {
                    PantrixText(theme.strings.decimal(total), style: theme.typography.title)
                    PantrixText(String(localized: "visits"), color: theme.colors.textSecondary)
                }
            }
        )
    }
}

/// The shares are on the slices (`labels`): each slice has its share of the total written on it, in black or white,
/// whichever reads better on the slice's colour. Turn the switch: the labels write the value, not the share
/// (`PantrixChartDataLabels(format: …)`).
///
/// A label that does not fit on its slice is written outside it with the slice's name; a line links it to its slice.
private struct PieChartLabelsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasValues = false

    var body: some View {
        PantrixSwitchButton(
            checked: $hasValues,
            label: String(localized: "Write the values"),
            tagKey: "pie_labels_values"
        )
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            labels: hasValues
                ? PantrixChartDataLabels(format: { theme.strings.decimal($0) }) : PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "Visits by source, with their shares"),
            tagKey: "labels"
        )
    }
}

/// Where the labels go (`PantrixChartDataLabels(position: …)`). "Automatic" (`.auto`) writes each share on its slice
/// and the ones that do not fit outside; "Outside" (`.outside`) writes each slice's name and share beside the pie;
/// "Inside" (`.center`) leaves out the ones that do not fit. A line in the slice's colour links the words outside to
/// their slice, and the pie makes room for them at its two sides.
private struct PieChartLabelPlaceSample: View {
    @State private var place = PantrixChartDataLabelPosition.outside

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .auto, label: String(localized: "Automatic"), tagKey: "auto"),
                PantrixSegmentOption(value: .outside, label: String(localized: "Outside"), tagKey: "outside"),
                PantrixSegmentOption(value: .center, label: String(localized: "Inside"), tagKey: "inside")
            ],
            selected: $place,
            fullWidth: false,
            tagKey: "pie_label_place"
        )
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            labels: PantrixChartDataLabels(position: place),
            legend: nil,
            accessibilityLabel: String(localized: "Visits by source, with their shares"),
            tagKey: "label_place"
        )
    }
}

/// A half ring: the slices begin at nine o'clock (`startAngle: 270`) and take half a turn (`sweepAngle: 180`). The ring
/// is as wide as its box allows, and the total stands in the hole of the half that is drawn.
private struct PieChartHalfSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let total = VisitSource.all.map(\.visits).reduce(0, +)
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            hole: 0.6,
            startAngle: 270,
            sweepAngle: 180,
            accessibilityLabel: String(localized: "Visits by source, a half ring"),
            tagKey: "half",
            center: { PantrixText(theme.strings.decimal(total), style: theme.typography.title) }
        )
    }
}

/// Visits by browser, largest first (`sort: .descending`). The slices smaller than five hundredths of the whole are
/// gathered into one slice at the end (`others: PantrixPieOthers(share: 0.05)`); its name is the theme's word. Tap the
/// gathered slice, or move the pointer over it: the tooltip names each one it holds. Turn the switch off: every slice
/// shows.
private struct PieChartGatheredSample: View {
    @State private var isGathered = true

    var body: some View {
        PantrixSwitchButton(
            checked: $isGathered,
            label: String(localized: "Gather the small ones"),
            tagKey: "pie_gathered"
        )
        PantrixPieChart(
            slices: Browser.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            sort: .descending,
            others: isGathered ? PantrixPieOthers(share: 0.05) : nil,
            labels: PantrixChartDataLabels(),
            legend: PantrixChartLegend(position: .end),
            accessibilityLabel: String(localized: "Visits by browser"),
            tagKey: "gathered"
        )
    }
}

/// The visits that came from a browser.
private struct Browser {
    let key: String
    let name: String
    let visits: Double

    /// Eight browsers, a thousand visits: the order they are given in is not that of their sizes.
    static let all = [
        Browser(key: "safari", name: "Safari", visits: 198),
        Browser(key: "firefox", name: "Firefox", visits: 42),
        Browser(key: "chrome", name: "Chrome", visits: 612),
        Browser(key: "opera", name: "Opera", visits: 24),
        Browser(key: "edge", name: "Edge", visits: 54),
        Browser(key: "uc", name: "UC", visits: 17),
        Browser(key: "samsung", name: "Samsung", visits: 31),
        Browser(key: "yandex", name: "Yandex", visits: 22)
    ]
}

/// The legend stands on one of the chart's four sides. Above and under it the entries are set in a row, which goes on
/// to another line where they do not fit; at the sides they stand under one another and take no more than four tenths
/// of the width. The pie is the largest circle that fits in the middle of what the legend leaves.
private struct PieChartLegendPlaceSample: View {
    @State private var place = PantrixChartLegendPosition.end

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
                PantrixSegmentOption(value: .bottom, label: String(localized: "Bottom"), tagKey: "bottom"),
                PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
                PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
            ],
            selected: $place,
            fullWidth: false,
            tagKey: "pie_legend_place"
        )
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            hole: 0.6,
            legend: PantrixChartLegend(position: place),
            accessibilityLabel: String(localized: "Visits by source"),
            tagKey: "legend"
        )
    }
}

/// `onSelect` gives the slice that is pressed: its key, its name, its value and how the chart writes it. Press a slice,
/// or go to one with the keyboard and press Return: the line under the example writes what was pressed.
private struct PieChartPressedSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            accessibilityLabel: String(localized: "Visits by source"),
            tagKey: "pressed",
            onSelect: { log("\($0.name): \($0.text)") }
        )
    }
}

/// When the values change the slices go from where they were to where they are now. Turn the switch: the chart shows
/// last year's visits. The slices are matched by their keys: a slice whose name or value changes is the same slice, and
/// keeps its colour and its place in the legend.
private struct PieChartChangingSample: View {
    @State private var isLastYear = false

    var body: some View {
        PantrixSwitchButton(checked: $isLastYear, label: String(localized: "Last year"), tagKey: "pie_before")
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, isLastYear ? $0.before : $0.visits) },
            hole: 0.6,
            labels: PantrixChartDataLabels(),
            accessibilityLabel: isLastYear
                ? String(localized: "Visits by source last year") : String(localized: "Visits by source this year"),
            tagKey: "changing"
        )
    }
}

/// A chart's own look. Each slice names its own colour (`PantrixPieSlice(…, color: …)`): shades of one violet from the
/// palette in place of the theme's chart colours. `PantrixChartStyle` gives the sizes: no gap between the slices
/// (`sliceGap`) and a lower chart (`height`). A field that is not given stays the theme's.
private struct PieChartOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let violet = PantrixPalette.violet
        let tones =
            theme.isDark
            ? [violet.shade300, violet.shade400, violet.shade500, violet.shade600, violet.shade700]
            : [violet.shade800, violet.shade600, violet.shade500, violet.shade400, violet.shade300]
        PantrixPieChart(
            slices: zip(VisitSource.all, tones).map { source, tone in
                PantrixPieSlice(source.key, source.name, source.visits, color: tone)
            },
            labels: PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "Visits by source"),
            style: PantrixChartStyle(height: 180, sliceGap: 0),
            tagKey: "own_look"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the pie as it is on the screen, the legend under it; the slice that is pointed at and its tooltip are
/// not in it. What stands in the hole by `center` is not in the file either.
private struct PieChartExportedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixPieChart(
            slices: VisitSource.all.map { PantrixPieSlice($0.key, $0.name, $0.visits) },
            hole: 0.6,
            export: PantrixChartExport(fileName: String(localized: "visit-sources")) { file = $0 },
            accessibilityLabel: String(localized: "Visits by source"),
            tagKey: "exported",
            center: { PantrixText(String(localized: "Visits"), color: theme.colors.textSecondary) }
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
