import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A Gantt chart: the tasks of a plan, a row each, every one a bar from the moment it starts to the moment it ends
/// along one axis of time. It shows what runs when, what overlaps, and how far each task is.
///
/// The chart is given its `tasks`, in the order of their rows. Time runs from the start of the first task to the end of
/// the last, along the chart, and its axis is marked at round moments, days, weeks, months, as many as have room, with
/// a line up the rows at each. The tasks' names stand in a column where lines start, no wider than two fifths of the
/// chart; a name too long for it is cut short, and the tooltip and a screen reader have it whole.
///
/// ```swift
/// PantrixGanttChart(
///     tasks: [
///         PantrixGanttTask("design", "Design", start: monday, end: friday, progress: 1),
///         PantrixGanttTask("build", "Build", start: friday, end: release, progress: 0.4, after: ["design"]),
///         PantrixGanttTask("launch", "Launch", start: release, end: release)
///     ],
///     today: .now,
///     accessibilityLabel: "The plan of the spring release",
///     tagKey: "release"
/// )
/// ```
///
/// A task that says how much of it is done has that much of its bar in full colour and the rest fainter. A task that
/// ends when it starts is a milestone, a diamond at its moment. Where `today` is given and lies in the chart's time, a
/// line is drawn over the bars at it, and the word for today is written over it, on a line of its own over the rows.
///
/// Tasks that name a `group` stand together under a row of the group's own, whose bar runs from the earliest of them to
/// the latest, with a point down at each end. Tasks that name a `row` share it, side by side along its time; those
/// whose times overlap stand one under another. A task that names others in `after` follows them: an arrow leads from
/// where each ends to where it starts. With `weekends` the Saturdays and Sundays are shaded faint under all, where a
/// day is wide enough to show.
///
/// Moments are read by the screen's clock (`pantrixClock`) and written in the theme's language, unless `time` says
/// otherwise. The chart takes no clock of its own: the moment it is read at is the caller's to give.
///
/// A pointer over a task's row points at it, its name's part of the row too; a finger does by a tap, and a tap on the
/// task it points at lets go of it. With the keyboard the chart is one stop: the arrows up and down go from task to
/// task, Home and End to the first and the last, and Escape lets go. The task's bar is ringed. A press, Return or the
/// space bar on it calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, and where the line at `today` is drawn, the word for today
/// and its day; then each task with its group and its row where it has them, its name, when it starts and ends, and how
/// much of it is done. Looked at closer, the chart says which part of it is in view, and what is out of view is not
/// read.
///
/// The chart fills the room it is given. In a page that scrolls, which gives it no height, it is as tall as its rows
/// need: thirty-two points a lane, a group's header among them, under them a line of writing for the marks of time, and
/// over them one for the word for today where it is written.
public struct PantrixGanttChart: View {
    private let tasks: [PantrixGanttTask]
    private let time: PantrixChartTime?
    private let today: Date?
    private let weekends: Bool
    private let names: Bool
    private let given: ChartGiven

    /// - Parameters:
    ///   - tasks: The tasks, in the order of their rows. Their keys tell them apart.
    ///   - time: How the chart's moments are written and by which clock. Left out, in the theme's language and by the
    ///     screen's clock.
    ///   - today: The moment the chart is read at: a line is drawn at it where it lies between the start of the first
    ///     task and the end of the last. Nil draws none.
    ///   - weekends: Whether the Saturdays and Sundays of the chart's time, by its clock, are shaded. None are where a
    ///     day is narrower than two points.
    ///   - names: Whether the tasks' names are written beside their rows. Without them the bars have the whole width,
    ///     and the names stay in the tooltip and for a screen reader.
    ///   - tooltip: What is shown for the task that is pointed at: its group and its row as the heading, where it has
    ///     them, and under it its name, when it starts and ends, and how much of it is done. `shared`, `crosshair` and
    ///     `format` are not read. Nil shows none.
    ///   - zoom: What lets the reader look closer at a part of the chart's time, and move along the rest. The arrows
    ///     bring the task they go to into view, what lies past the part in view is cut off at the time's two ends, and
    ///     the names stay. A Gantt chart has no navigator: its `navigator` is not read, nor is its `fitValues`. Nil
    ///     shows all the chart's time and no more.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader points at, and the part in view: the chart's own where none is given. A task is
    ///     pointed at by a selection whose `x` is its key.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its tasks.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`. A bar's corners are as round as
    ///     `barRadius` says, and the lines at the marks of time as wide as `gridWidth`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `Gantt_<tagKey>`, and inside it are its rows together
    ///     `Plot`, a task `Task_<number>`, counted from one, and the tooltip `Tooltip`.
    ///   - onSelect: Called with the task that is pressed: its key is its `series` and its `x`, its name its `name` and
    ///     its `label`, its `value` how many days it takes, and its `text` when it starts and ends.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        tasks: [PantrixGanttTask],
        time: PantrixChartTime? = nil,
        today: Date? = nil,
        weekends: Bool = false,
        names: Bool = true,
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        zoom: PantrixChartZoom? = nil,
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        self.tasks = tasks
        self.time = time
        self.today = today
        self.weekends = weekends
        self.names = names
        given = ChartGiven(
            component: "Gantt",
            part: "task",
            tooltip: tooltip,
            zoom: zoom,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
    }

    /// How tall a task's row is where the chart is not told its height.
    private static let lane: CGFloat = 32

    public var body: some View {
        ChartHost(given) { site in
            let (strings, model) = (site.strings, GanttModel(tasks))
            let words = TimeWords(
                clock: ChartClock(offset: time?.offset ?? site.environment.pantrixClock.utcOffset),
                strings: strings,
                format: time?.format
            )
            let unit = words.unit(of: model.starts + model.ends)
            let now = today.map(\.timeIntervalSince1970).flatMap { model.time?.contains($0) == true ? $0 : nil }
            let said = [
                given.label ?? strings.saidOfChart(tasks.map(\.name)),
                now.map { strings.named(strings.today, words.place($0, unit)) }
            ]
            // The marks of time under the rows, and the word for today over them, take a line of writing each.
            let line = site.writing.size("0").height + (site.look.style.labelGap ?? 0)
            let tall =
                Self.lane * CGFloat(model.laneStarts.last ?? 0) + line * (now == nil ? 1 : 2)
            MarksChart(
                look: site.look,
                label: said.compactMap(\.self).joined(separator: strings.sentenceSeparator),
                pointing: site.pointing,
                writing: site.writing,
                frame: MarksFrame(
                    export: given.export,
                    empty: given.empty,
                    height: ChartHeight { _ in tall }
                )
            ) { size in
                TileMarks(
                    GanttParts(
                        model: model,
                        look: site.look,
                        strings: strings,
                        words: words,
                        unit: unit,
                        writesNames: names,
                        today: now,
                        shadesWeekends: weekends,
                        window: site.state.window
                    ),
                    in: size,
                    site
                )
            }
        }
    }
}
