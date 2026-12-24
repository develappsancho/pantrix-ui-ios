import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A grid of cells: each cell in a shade that says how much its value is. It suits what has two names and a number: the
/// hours of the days of a week, the months of several years, one list set against another. What is much and what is
/// little is seen at a glance; a table of the same numbers has to be read.
///
/// The chart is given its data and three ways to read a datum: the column it stands in (`x`), its row (`y`) and its
/// value (`value`). The columns and the rows are those the data name, in the order they are first named. A datum with
/// no value fills no cell; a cell that no datum fills is drawn faint.
///
/// - **Scale.** `PantrixChartColorScale` says how a value becomes a shade: its two ends (`min`, `max`; left out, the
///   least and the most of the values), how many shades it has (`steps`; at nought each value has its own) and its
///   colour (`color`). With one colour, a shade is a share of the colour on what the chart stands on: it reads in a
///   light theme and a dark one. Given `low`, the scale goes from the least's colour `low` to `color`; the shades
///   between are the two colours mixed in Oklab, each step changing as much as the one before.
/// - **Bands.** `PantrixChartColorScale(bands:)` cuts the scale into bands with a name and a colour
///   (`PantrixChartColorBand`): a value takes the colour of the last band it reaches; the legend writes each band's
///   name beside its colour.
/// - **A plain column.** The cells of the columns in `plainColumns` are not shaded: they stand on the ground, their
///   values written, and are no part of the scale, as a cohort's size in a retention grid.
/// - **The value in a cell.** With `labels` each cell has its value written in it, in the one of black and white that
///   reads better on its shade; it is not written in a cell it has no room in.
/// - **Scale bar.** `legend` says where the scale of shades stands: the least and the most of the values are written at
///   its ends.
/// - **Names.** `xAxis` is the names of the columns and `yAxis` of the rows: whether they are written (`labels`) and
///   how (`label`). A name that has no room is left out by a rule.
/// - **The cell pointed at.** The cell that is touched, or that a pointer is over, is ringed, and the tooltip writes
///   its column, its row and its value. A second touch on the cell lets go of it.
/// - **Keyboard.** With a keyboard attached the chart is one stop: the arrows go from cell to cell, past the blank
///   cells; Home and End go to the first and the last cell, Escape lets go, Return and Space press the cell that is
///   pointed at.
/// - **State and pressing.** The cell that is pointed at is kept in `PantrixChartState`, as a selection whose `x` is
///   the datum's place in the list. `onSelect` gives the cell that is pressed: `label` is its column, `name` its row,
///   `value` its value.
/// - **VoiceOver.** The chart says its `accessibilityLabel`, then each cell, row after row, with its column, its row
///   and its value. A chart of more than two hundred cells is told by its label alone.
/// - **Direction.** In a language read from right to left the columns start from the right, and the rows' names are
///   written at the right.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the cell
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** `Heatmap_<tagKey>`; the cells are `.Plot`, a cell `.Cell_<number>`, the scale `.Legend`, the
///   tooltip `.Tooltip`.
enum HeatmapSamples: DemoSamples {
    static let api = [
        "PantrixHeatmap", "PantrixChartColorScale", "PantrixChartColorBand", "PantrixChartDataLabels",
        "PantrixChartAxis", "PantrixChartLegend"
    ]

    static let examples = [
        DemoExample("A week by the hour") { HeatmapPlainSample() },
        DemoExample("Five shades, with the values written") { HeatmapStepsSample() },
        DemoExample("A scale of two colours") { HeatmapTwoColoursSample() },
        DemoExample("Pressing a cell") { HeatmapPressedSample() },
        DemoExample("Export") { HeatmapExportedSample() },
        DemoExample("Threshold bands and a plain column") { HeatmapBandsSample() }
    ]
}

/// A part of a day: the day, the hour it starts at, and the visits in it.
private struct SlotVisits {
    let day: String
    let hour: String
    let visits: Double

    /// A week: seven days, six parts in each.
    static var week: [SlotVisits] {
        let hours = ["09", "11", "13", "15", "17", "19"]
        let days: [(name: String, visits: [Double])] = [
            (String(localized: "Mon"), [12, 18, 34, 22, 41, 30]),
            (String(localized: "Tue"), [10, 16, 31, 20, 38, 28]),
            (String(localized: "Wed"), [14, 21, 36, 25, 44, 33]),
            (String(localized: "Thu"), [11, 19, 35, 27, 47, 36]),
            (String(localized: "Fri"), [16, 24, 42, 31, 58, 52]),
            (String(localized: "Sat"), [28, 45, 61, 66, 72, 57]),
            (String(localized: "Sun"), [22, 39, 54, 60, 49, 26])
        ]
        return days.flatMap { day in
            zip(hours, day.visits).map { SlotVisits(day: day.name, hour: $0, visits: $1) }
        }
    }
}

/// A shop's visitors over a week, by the day and by the part of the day. A dark cell is a busy hour.
///
/// Touch a cell, or rest a pointer on it: the tooltip writes the visitors of that hour of that day.
private struct HeatmapPlainSample: View {
    var body: some View {
        PantrixHeatmap(
            data: SlotVisits.week,
            x: { $0.hour },
            y: { $0.day },
            value: { $0.visits },
            accessibilityLabel: String(localized: "Visits by day and hour"),
            tagKey: "plain"
        )
    }
}

/// Exam scores, out of a hundred. The scale has five shades (`steps`): each twenty points are a shade. The values are
/// written in the cells (`labels`), and the scale stands beside the chart. The cell of one who sat no exam is blank.
private struct HeatmapStepsSample: View {
    var body: some View {
        PantrixHeatmap(
            data: ExamScore.all,
            x: { $0.subject },
            y: { $0.student },
            value: { $0.score },
            scale: PantrixChartColorScale(min: 0, max: 100, steps: 5),
            labels: PantrixChartDataLabels(),
            legend: PantrixChartLegend(position: .end),
            accessibilityLabel: String(localized: "Students' scores by subject"),
            tagKey: "steps"
        )
    }
}

/// A student's score in a subject; nil where they sat no exam.
private struct ExamScore {
    let student: String
    let subject: String
    let score: Double?

    /// Four students, five subjects.
    static var all: [ExamScore] {
        let subjects = [
            String(localized: "Maths"), String(localized: "Physics"), String(localized: "Chemistry"),
            String(localized: "History"), String(localized: "Language")
        ]
        let students: [(name: String, scores: [Double?])] = [
            ("Ada", [92, 85, 78, 64, 88]),
            ("Lin", [71, 58, nil, 90, 95]),
            ("Can", [45, 62, 70, 81, 39]),
            ("Ece", [84, 97, 91, 55, 73])
        ]
        return students.flatMap { student in
            zip(subjects, student.scores).map { ExamScore(student: student.name, subject: $0, score: $1) }
        }
    }
}

/// A scale of two colours, like a temperature: the fewest visits in the `low` colour (the warning colour's container),
/// the most in `color` (the danger colour); the shades between are the two colours mixed in Oklab. The colours come
/// from the theme, so the scale reads in a light theme and a dark one.
private struct HeatmapTwoColoursSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixHeatmap(
            data: SlotVisits.week,
            x: { $0.hour },
            y: { $0.day },
            value: { $0.visits },
            scale: PantrixChartColorScale(color: colors.danger.color, low: colors.warning.container),
            labels: PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "Visits by day and hour"),
            tagKey: "two_colours"
        )
    }
}

/// `onSelect` gives the cell that is pressed: press a cell, or go to one with the arrows of a keyboard and press
/// Return, and the line under the chart writes what was pressed. The scale has a colour of its own
/// (`PantrixChartColorScale(color:)`), and there is no scale bar (`legend: nil`).
private struct HeatmapPressedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixHeatmap(
            data: SlotVisits.week,
            x: { $0.hour },
            y: { $0.day },
            value: { $0.visits },
            scale: PantrixChartColorScale(color: theme.colors.success.color),
            legend: nil,
            accessibilityLabel: String(localized: "Visits by day and hour"),
            tagKey: "pressed",
            onSelect: { cell in log("\(cell.name), \(cell.label): \(cell.text)") }
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the cells and the names at their sides; the scale of colours stands under the cells in the file,
/// wherever it stands on the screen.
private struct HeatmapExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixHeatmap(
            data: SlotVisits.week,
            x: { $0.hour },
            y: { $0.day },
            value: { $0.visits },
            export: PantrixChartExport(fileName: String(localized: "hours-of-the-week")) { file = $0 },
            accessibilityLabel: String(localized: "Visits by day and hour"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}

/// A retention grid: each row a month's cohort, the first column how large it was, the rest the share that came back
/// weeks later. `PantrixChartColorScale(bands:)` cuts the shares into three bands, each with a colour and a name of its
/// own: on target, watch, breach; the legend writes the bands by their names. `plainColumns` leaves the size column
/// unshaded: its cells stand on the chart's ground, their figures written, and they are left out of the scale's least
/// and most.
private struct HeatmapBandsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let (colors, strings) = (theme.colors, theme.strings)
        PantrixHeatmap(
            data: CohortWeek.retention,
            x: { $0.week },
            y: { $0.cohort },
            value: { $0.value },
            scale: PantrixChartColorScale(bands: [
                PantrixChartColorBand(from: 0, color: colors.danger.container, name: String(localized: "Breach")),
                PantrixChartColorBand(from: 0.3, color: colors.warning.container, name: String(localized: "Watch")),
                PantrixChartColorBand(from: 0.5, color: colors.success.container, name: String(localized: "On target"))
            ]),
            plainColumns: [CohortWeek.size],
            labels: PantrixChartDataLabels(format: { $0 > 1 ? strings.compact($0) : strings.percent($0) }),
            tooltip: PantrixChartTooltip(format: { $0 > 1 ? strings.decimal($0) : strings.percent($0) }),
            accessibilityLabel: String(localized: "The share of each month's cohort that came back weeks later"),
            tagKey: "bands"
        )
    }
}

/// A cell of a cohort: the cohort's month, the week (or the column of its size) and its value.
private struct CohortWeek {
    let cohort: String
    let week: String
    let value: Double

    /// The column of how large a cohort was.
    static var size: String { String(localized: "People") }

    /// Four months' cohorts: how large each was, and the share of it that came back over four weeks.
    static var retention: [CohortWeek] {
        let cohorts: [(month: String, values: [Double])] = [
            (String(localized: "Jan"), [1840, 0.62, 0.48, 0.41, 0.36]),
            (String(localized: "Feb"), [2210, 0.58, 0.44, 0.33, 0.27]),
            (String(localized: "Mar"), [1975, 0.66, 0.52, 0.45, 0.39]),
            (String(localized: "Apr"), [2430, 0.51, 0.36, 0.28, 0.22])
        ]
        return cohorts.flatMap { cohort in
            cohort.values.enumerated().map { week, value in
                CohortWeek(
                    cohort: cohort.month,
                    week: week == 0 ? size : String(localized: "W\(week)"),
                    value: value
                )
            }
        }
    }
}
