import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows the tasks of a plan: each task in a row, a bar from the moment it starts to the moment it ends.
/// It shows what runs when, what overlaps, and how much of each task is done.
///
/// - **Tasks.** The chart takes its tasks (`PantrixGanttTask`) in the order of their rows; each task has a key, a name,
///   and the moments it starts and ends, each a `Date`.
/// - **Time.** Time runs along the chart, from the start of the first task to the end of the last. Its axis is marked
///   at round moments (day, week, month), as many as have room, and at each mark a line goes up through the rows.
///   Moments are read by the screen's clock (`pantrixClock`, the device's unless another is given) and written in the
///   theme's language, unless `time` (`PantrixChartTime`) says otherwise.
/// - **Progress.** A task that gives `progress` has that much of its bar in full colour and the rest faint.
/// - **Milestone.** A task that ends when it starts is a moment, and is drawn as a diamond.
/// - **Today.** Where `today` is given and lies in the chart's time, a line runs over the bars at it and "Today" is
///   written on a line of its own over the rows. The chart has no clock of its own to say it: the moment it is read at
///   is the caller's to give.
/// - **Groups.** Tasks that give a `group` gather under a row of the group's own: the group's bar runs from the start
///   of its first task to the end of its last, with its ends pointing down; the tasks' names stand a little in from the
///   group's. The group's name is the heading of its tasks' tooltip, and VoiceOver says it too.
/// - **Rows.** Tasks that give the same `row` share a row, side by side in time, and the row is called by that name: a
///   person's work in a row of their own. Tasks whose times overlap stand one under another in the row, and the row
///   grows by a row's height for each. Within the row a finger or a pointer goes to the task it is over; the tasks
///   share the row halfway between them.
/// - **Rings.** Tasks that follow one another cannot close a ring: a task that follows a task that follows it is
///   refused.
/// - **Dependencies.** `after` holds the keys of the tasks a task follows: from where each ends to where this one
///   starts an arrow is drawn, turning at right angles; where the task starts too soon the arrow goes round below or
///   above. A key the chart does not have, or the task's own, is refused.
/// - **Weekends.** `weekends: true` shades the Saturdays and Sundays faint by the chart's clock; where a day is
///   narrower than two points it shades none.
/// - **Names.** The tasks' names stand in a column at the start of the rows, no wider than two fifths of the chart; a
///   name that does not fit is cut short with three dots. `names: false` takes the column away.
/// - **The task pointed at.** The bar of the task whose row the finger or the pointer is in is ringed, and the tooltip
///   writes its name, the moments it starts and ends and, where it is said, how much of it is done. A second touch on
///   the task lets go of it. With a keyboard attached the arrows up and down go from task to task.
/// - **Size.** Given no height, the chart is as tall as its rows need, group headers among them: thirty-two points a
///   row, a line under them for the marks of time, and one more over them where "Today" is written.
/// - **VoiceOver.** First the chart's `accessibilityLabel`, then where the today line is drawn "Today" and its day,
///   then each task in the tasks' order: its group and row where it has them, its name, its start, its end and its
///   progress.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the task
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Zoom.** With `zoom` a part of the time is shown as wide as the chart: two fingers moved apart, the plus and
///   minus keys, the buttons, and a wheel with Command or Control look closer; two fingers moved together along the
///   chart, a drag with a pointer and the buttons move along the time.
/// - **Automation.** The chart is tagged `Gantt_<tagKey>` and a task `Gantt_<tagKey>.Task_<number>`. A press on a task
///   is reported as a `select` event with the task's key.
enum GanttChartSamples: DemoSamples {
    static let api = ["PantrixGanttChart", "PantrixGanttTask", "PantrixChartTime"]

    static let examples = [
        DemoExample("The plan of a release") { GanttChartPlainSample() },
        DemoExample("Your own colours and rows with no names") { GanttChartOwnColorsSample() },
        DemoExample("The hours of a day") { GanttChartHoursSample() },
        DemoExample("Pressing a task") { GanttChartPressSample() },
        DemoExample("Groups and dependencies") { GanttChartGroupsSample() },
        DemoExample("People's rows and weekends") { GanttChartRowsSample() },
        DemoExample("Export") { GanttChartExportedSample() },
        DemoExample("Looking closer at the time") { GanttChartZoomedSample() }
    ]
}

extension Date {
    /// The midnight, by UTC, that a day of 2026 starts at.
    fileprivate static func midnight(_ month: Int, _ day: Int) -> Date {
        PantrixDate(year: 2026, month: month, day: day)
            .at(PantrixTime(hour: 0, minute: 0), offsetAt: { _ in 0 })
    }
}

extension [PantrixGanttTask] {
    /// The plan of the spring release: four tasks and two milestones.
    fileprivate static var springRelease: [PantrixGanttTask] {
        [
            PantrixGanttTask(
                "research",
                String(localized: "Research"),
                start: .midnight(3, 2),
                end: .midnight(3, 14),
                progress: 1
            ),
            PantrixGanttTask(
                "design",
                String(localized: "Design"),
                start: .midnight(3, 9),
                end: .midnight(3, 28),
                progress: 1
            ),
            PantrixGanttTask(
                "build",
                String(localized: "Development"),
                start: .midnight(3, 23),
                end: .midnight(4, 25),
                progress: 0.55
            ),
            PantrixGanttTask(
                "test",
                String(localized: "Testing"),
                start: .midnight(4, 13),
                end: .midnight(5, 2),
                progress: 0.1
            ),
            PantrixGanttTask(
                "candidate",
                String(localized: "Release candidate"),
                start: .midnight(4, 27),
                end: .midnight(4, 27)
            ),
            PantrixGanttTask("release", String(localized: "Release"), start: .midnight(5, 4), end: .midnight(5, 4))
        ]
    }
}

/// The plan of a release: four tasks and two milestones. The tasks that are finished are in full colour; of those under
/// way the part that is done is in full colour and the rest faint. The upright line shows today (`today`): what is to
/// its left is past.
///
/// Touch a row, or rest a pointer on it: the bar is ringed and the tooltip writes the task's start, its end and how far
/// it is. The days are days of UTC, so the chart is read by UTC too (the `offset` of `PantrixChartTime`).
private struct GanttChartPlainSample: View {
    var body: some View {
        PantrixGanttChart(
            tasks: .springRelease,
            time: PantrixChartTime(offset: { _ in 0 }),
            today: .midnight(4, 14),
            accessibilityLabel: String(localized: "The plan of the spring release: from research to release"),
            tagKey: "plain"
        )
    }
}

/// Each task can carry a colour of its own (the `color` of `PantrixGanttTask`): here the design work is in one colour,
/// the software work in another and the milestones in a third. Turn the switch: the names' column goes away
/// (`names: false`) and the bars take the whole width; the names stay in the tooltip and for VoiceOver.
private struct GanttChartOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasNames = true

    var body: some View {
        PantrixSwitchButton(checked: $hasNames, label: String(localized: "Task names"), tagKey: "gantt_names")
        PantrixGanttChart(
            tasks: [PantrixGanttTask].springRelease.map(colored),
            time: PantrixChartTime(offset: { _ in 0 }),
            names: hasNames,
            accessibilityLabel: String(localized: "The plan of the spring release, in the teams' colours"),
            tagKey: "own_colors"
        )
    }

    /// The task in the colour of the team it is of, or in the milestones' own.
    private func colored(_ task: PantrixGanttTask) -> PantrixGanttTask {
        var task = task
        if task.start == task.end {
            task.color = theme.colors.warning.color
        } else if ["research", "design"].contains(task.key) {
            task.color = theme.colors.info.color
        } else {
            task.color = theme.colors.success.color
        }
        return task
    }
}

/// The hours of a day: the steps of a release day. Since the moments are within one day the axis is marked at hours,
/// and the tooltip writes the start and the end with their time of day. On a narrow screen the second task's name has
/// no room in its column and is cut short with three dots; the tooltip writes it whole.
private struct GanttChartHoursSample: View {
    private var steps: [PantrixGanttTask] {
        [
            PantrixGanttTask("freeze", String(localized: "Code freeze"), start: at(8), end: at(9), progress: 1),
            PantrixGanttTask(
                "checks",
                String(localized: "Final checks, approvals and release notes"),
                start: at(9),
                end: at(11, 30),
                progress: 0.9
            ),
            PantrixGanttTask("rollout", String(localized: "Staged rollout"), start: at(11, 30), end: at(15)),
            PantrixGanttTask("watch", String(localized: "Monitoring"), start: at(11, 30), end: at(18)),
            PantrixGanttTask("done", String(localized: "Done"), start: at(18), end: at(18))
        ]
    }

    var body: some View {
        PantrixGanttChart(
            tasks: steps,
            time: PantrixChartTime(offset: { _ in 0 }),
            today: at(11, 20),
            accessibilityLabel: String(localized: "The steps of the release day, hour by hour"),
            tagKey: "hours"
        )
    }

    /// The moment of a time of the release day, the 4th of May 2026, by UTC.
    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        PantrixDate(year: 2026, month: 5, day: 4)
            .at(PantrixTime(hour: hour, minute: minute), offsetAt: { _ in 0 })
    }
}

/// A press is handed the task: its key is in its `series`, its name in its `name`, how many days it takes in its
/// `value`, and what the chart writes in its `text`. Press a row: the line below writes what was pressed.
private struct GanttChartPressSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var pressed: String?

    var body: some View {
        PantrixGanttChart(
            tasks: .springRelease,
            time: PantrixChartTime(offset: { _ in 0 }),
            accessibilityLabel: String(localized: "The plan of the spring release"),
            tagKey: "press",
            onSelect: { task in
                pressed = String(localized: "\(task.name): \(theme.strings.decimal(task.value)) days")
            }
        )
        PantrixText(pressed ?? String(localized: "Press a task"))
    }
}

/// The tasks in their teams' groups (`group`): each group has a row of its own and a bar that sums its tasks up from
/// start to end. The arrows show which task follows which (`after`): Development starts once Design ends. Testing
/// starts before Development ends, so its arrow goes round below.
private struct GanttChartGroupsSample: View {
    private var tasks: [PantrixGanttTask] {
        let (product, software) = (String(localized: "Product"), String(localized: "Software"))
        return [
            PantrixGanttTask(
                "research",
                String(localized: "Research"),
                start: .midnight(3, 2),
                end: .midnight(3, 14),
                progress: 1,
                group: product
            ),
            PantrixGanttTask(
                "design",
                String(localized: "Design"),
                start: .midnight(3, 16),
                end: .midnight(3, 28),
                progress: 1,
                after: ["research"],
                group: product
            ),
            PantrixGanttTask(
                "build",
                String(localized: "Development"),
                start: .midnight(3, 30),
                end: .midnight(4, 25),
                progress: 0.55,
                after: ["design"],
                group: software
            ),
            PantrixGanttTask(
                "test",
                String(localized: "Testing"),
                start: .midnight(4, 13),
                end: .midnight(5, 2),
                progress: 0.1,
                after: ["build"],
                group: software
            ),
            PantrixGanttTask(
                "release",
                String(localized: "Release"),
                start: .midnight(5, 4),
                end: .midnight(5, 4),
                after: ["test"]
            )
        ]
    }

    var body: some View {
        PantrixGanttChart(
            tasks: tasks,
            time: PantrixChartTime(offset: { _ in 0 }),
            today: .midnight(4, 14),
            accessibilityLabel: String(localized: "The plan of the spring release, by team"),
            tagKey: "groups"
        )
    }
}

/// People's rows (`row`): each person's tasks in a row of their own, side by side. Ada's hotfix falls on the same days
/// as the profile, so it stands under it in Ada's row. The weekends are faint (`weekends`). Touch the tasks of a row
/// one after another, or move a pointer along it: the task it is over is shown.
private struct GanttChartRowsSample: View {
    /// A two-week sprint: the work of three people. The 2nd of March 2026 is a Monday.
    private var sprint: [PantrixGanttTask] {
        [
            PantrixGanttTask(
                "login",
                String(localized: "Sign-in screen"),
                start: .midnight(3, 2),
                end: .midnight(3, 5),
                progress: 1,
                row: "Ada"
            ),
            PantrixGanttTask(
                "profile",
                String(localized: "Profile"),
                start: .midnight(3, 5),
                end: .midnight(3, 11),
                progress: 0.5,
                row: "Ada"
            ),
            PantrixGanttTask(
                "hotfix",
                String(localized: "Hotfix"),
                start: .midnight(3, 6),
                end: .midnight(3, 10),
                progress: 0.3,
                row: "Ada"
            ),
            PantrixGanttTask("api", "API", start: .midnight(3, 2), end: .midnight(3, 7), progress: 1, row: "Lin"),
            PantrixGanttTask(
                "sync",
                String(localized: "Sync"),
                start: .midnight(3, 9),
                end: .midnight(3, 14),
                after: ["api"],
                row: "Lin"
            ),
            PantrixGanttTask(
                "review",
                String(localized: "Review"),
                start: .midnight(3, 11),
                end: .midnight(3, 14),
                after: ["profile"],
                row: "Can"
            ),
            PantrixGanttTask(
                "demo",
                String(localized: "Demo"),
                start: .midnight(3, 16),
                end: .midnight(3, 16),
                after: ["review", "sync"],
                row: "Can"
            )
        ]
    }

    var body: some View {
        PantrixGanttChart(
            tasks: sprint,
            time: PantrixChartTime(offset: { _ in 0 }),
            weekends: true,
            accessibilityLabel: String(localized: "Who does what in a two-week sprint"),
            tagKey: "rows"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the rows, the bars, the marks of time and the line of today with its name.
private struct GanttChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixGanttChart(
            tasks: .springRelease,
            time: PantrixChartTime(offset: { _ in 0 }),
            today: .midnight(4, 14),
            export: PantrixChartExport(fileName: String(localized: "spring-release")) { file = $0 },
            accessibilityLabel: String(localized: "The plan of the spring release: from research to release"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}

/// `zoom: PantrixChartZoom()` lets the reader look closer at the time: two fingers moved apart, the buttons over the
/// chart, plus and minus on a keyboard, and a wheel with Command or Control show a part of the time as wide as the
/// chart. Two fingers moved together along the chart, a drag with a pointer and the buttons move along it; the task the
/// arrows go to comes into view.
///
/// What lies past the part in view is cut off at the time's two ends, and the names stay. The part is kept in the state
/// (`window`): this chart opens on the first half of the plan, and the nought key or the last button shows all of it
/// again.
private struct GanttChartZoomedSample: View {
    @State private var chart = PantrixChartState()

    var body: some View {
        PantrixGanttChart(
            tasks: .springRelease,
            time: PantrixChartTime(offset: { _ in 0 }),
            today: .midnight(4, 14),
            zoom: PantrixChartZoom(),
            state: chart,
            accessibilityLabel: String(localized: "The plan of the spring release: from research to release"),
            tagKey: "zoomed"
        )
        // The chart opens on the first half of the plan.
        .onAppear { chart.zoom(to: 0...0.5) }
    }
}
