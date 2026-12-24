import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Several measures of one thing are set out on spokes about a middle and joined into a web: its shape is read at a
/// glance, and two things are told apart by theirs. The skills of two people, a product and its rival, this year and
/// the last.
///
/// The chart is given its series; each `PantrixRadarSeries` carries its own rows: the spoke a row stands on (`x`) and
/// its value there (`y`). The spokes are set out in the order the series name them, clockwise from twelve o'clock. All
/// the spokes are read by one axis of values: out from the middle, from nought to a round number over the values.
///
/// - **Web.** Each series is a web: its line, its fill with a share of its colour (`filled`; the share is
///   `fillOpacity`, a fifth where left out) and a mark at each of its values (`marker`). The line can be dashed or
///   dotted (`dash`): to tell a target from what was measured. Every fill lies under every line.
/// - **Rings.** `grid` says whether the rings of the values are drawn straight from spoke to spoke (as a web) or round.
/// - **Axes.** `xAxis` is the spokes: whether their names are written (`labels`), how they are written (`label`),
///   whether the spokes are drawn (`line`). `yAxis` is the axis of values: its ends (`min`, `max`), about how many
///   values it marks (`ticks`), how they are written (`format`), whether the values are written (`labels`) and whether
///   the rings are drawn (`grid`). The axis of values starts at nought unless it is told otherwise.
/// - **The spoke pointed at.** The spoke that is tapped, or the one nearest the pointer, is pointed at: the spoke
///   stands out, the values on it grow, and the tooltip writes the values the series have there. With
///   `PantrixChartTooltip(shared: false)` the tooltip writes only the value of the series nearest the tap or the
///   pointer.
/// - **Keyboard.** To an attached keyboard the chart is one stop: the arrows go from spoke to spoke round the chart,
///   and after the last back to the first; Home and End go to the first and the last spoke, Escape lets go, Return and
///   the space bar press the value that is pointed at.
/// - **Screen reader.** VoiceOver hears the chart's `accessibilityLabel`, then each spoke with the values the series
///   have there.
/// - **Direction.** The chart turns the same way in a language read from right to left too.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** `RadarChart_<tagKey>`; the plot is `.Plot`, the spokes `.Point_<number>`, the legend's entries
///   `.Legend_<series>`, the tooltip `.Tooltip`.
enum RadarChartSamples: DemoSamples {
    static let api = [
        "PantrixRadarChart", "PantrixRadarSeries", "PantrixRadialGrid", "PantrixChartAxis", "PantrixChartTooltip"
    ]

    static let examples = [
        DemoExample("Two webs") { RadarChartPlainSample() },
        DemoExample("Against a target") { RadarChartTargetSample() },
        DemoExample("Telling the series apart") { RadarChartApartSample() },
        DemoExample("How dark the fill is") { RadarChartFillsSample() },
        DemoExample("Pressing a value") { RadarChartPressedSample() },
        DemoExample("Export") { RadarChartExportedSample() }
    ]
}

/// A skill: its name, two people's scores in it out of ten, and the target.
private struct TeamSkill {
    let name: String
    let ada: Double
    let lin: Double
    let target: Double

    /// Six skills.
    static var all: [TeamSkill] {
        [
            TeamSkill(name: String(localized: "Design"), ada: 8, lin: 5, target: 7),
            TeamSkill(name: String(localized: "Code"), ada: 6, lin: 9, target: 8),
            TeamSkill(name: String(localized: "Testing"), ada: 5, lin: 7, target: 7),
            TeamSkill(name: String(localized: "Writing"), ada: 9, lin: 4, target: 6),
            TeamSkill(name: String(localized: "Presenting"), ada: 7, lin: 6, target: 8),
            TeamSkill(name: String(localized: "Planning"), ada: 4, lin: 8, target: 7)
        ]
    }
}

/// Two people's scores in six skills, out of ten. The shapes of the two webs show who is strong where.
///
/// Tap a spoke, or move the pointer near it: the tooltip writes the two people's scores in that skill. A press on an
/// entry of the legend takes that person out of the chart.
private struct RadarChartPlainSample: View {
    var body: some View {
        let skills = TeamSkill.all
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.name }, y: { $0.ada }),
                PantrixRadarSeries(key: "lin", name: "Lin", data: skills, x: { $0.name }, y: { $0.lin })
            ],
            yAxis: PantrixChartAxis(max: 10),
            accessibilityLabel: String(localized: "The skills of Ada and Lin"),
            tagKey: "plain"
        )
    }
}

/// What was measured and the target: the measured is a filled web, the target a dashed line (`filled: false`, `dash`)
/// with no marks. The rings are round here (`grid: .circle`).
private struct RadarChartTargetSample: View {
    var body: some View {
        let skills = TeamSkill.all
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(
                    key: "now",
                    name: String(localized: "Now"),
                    data: skills,
                    x: { $0.name },
                    y: { $0.ada }
                ),
                PantrixRadarSeries(
                    key: "target",
                    name: String(localized: "Target"),
                    data: skills,
                    x: { $0.name },
                    y: { $0.target },
                    filled: false,
                    marker: .none,
                    dash: .dashed
                )
            ],
            yAxis: PantrixChartAxis(max: 10),
            grid: .circle,
            accessibilityLabel: String(localized: "Ada's skills, with the target"),
            tagKey: "target"
        )
    }
}

/// With `PantrixChartTooltip(shared: false)` the tooltip writes not all the series of the spoke but the one nearest the
/// tap or the pointer. On a keyboard the up and down arrows go from one series to the next on the same spoke.
private struct RadarChartApartSample: View {
    var body: some View {
        let skills = TeamSkill.all
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.name }, y: { $0.ada }),
                PantrixRadarSeries(
                    key: "lin",
                    name: "Lin",
                    data: skills,
                    x: { $0.name },
                    y: { $0.lin },
                    marker: .square
                )
            ],
            yAxis: PantrixChartAxis(max: 10),
            tooltip: PantrixChartTooltip(shared: false),
            accessibilityLabel: String(localized: "The skills of Ada and Lin"),
            tagKey: "apart"
        )
    }
}

/// Ada's web is filled darker (`fillOpacity: 0.5`), Lin's lighter (`0.08`): one stands out, the other stays behind.
/// Lin's line is still over Ada's fill.
private struct RadarChartFillsSample: View {
    var body: some View {
        let skills = TeamSkill.all
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(
                    key: "ada",
                    name: "Ada",
                    data: skills,
                    x: { $0.name },
                    y: { $0.ada },
                    fillOpacity: 0.5
                ),
                PantrixRadarSeries(
                    key: "lin",
                    name: "Lin",
                    data: skills,
                    x: { $0.name },
                    y: { $0.lin },
                    fillOpacity: 0.08
                )
            ],
            yAxis: PantrixChartAxis(max: 10),
            accessibilityLabel: String(localized: "The skills of Ada and Lin"),
            tagKey: "fills"
        )
    }
}

/// `onSelect` gives the value that is pressed: press a spoke, or go to one with the keyboard and press Return, and the
/// line under the example writes what was pressed.
private struct RadarChartPressedSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(key: "ada", name: "Ada", data: TeamSkill.all, x: { $0.name }, y: { $0.ada })
            ],
            yAxis: PantrixChartAxis(max: 10),
            accessibilityLabel: String(localized: "Ada's skills"),
            tagKey: "pressed",
            onSelect: { log("\($0.label): \($0.text)") }
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the rings, the names and the two webs; the legend is under them.
private struct RadarChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        let skills = TeamSkill.all
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.name }, y: { $0.ada }),
                PantrixRadarSeries(key: "lin", name: "Lin", data: skills, x: { $0.name }, y: { $0.lin })
            ],
            yAxis: PantrixChartAxis(max: 10),
            export: PantrixChartExport(fileName: String(localized: "skills")) { file = $0 },
            accessibilityLabel: String(localized: "The skills of Ada and Lin"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
