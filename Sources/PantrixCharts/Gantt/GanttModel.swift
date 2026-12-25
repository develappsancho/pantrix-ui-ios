import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One task of a Gantt chart: something that takes from a moment to another, and how much of it is done.
///
/// ```swift
/// PantrixGanttTask("design", "Design", start: kickoff, end: kickoff + 14 * 86_400, progress: 0.6)
/// ```
public struct PantrixGanttTask: Hashable, Sendable {
    /// What tells the task from the others of its chart, and stays the same while its moments change: what a selection
    /// names, and what an event reports. Written as a test tag's key is, in small letters and digits.
    public var key: String
    /// What the task is called: beside its row, in the tooltip and to a screen reader.
    public var name: String
    /// The moment the task starts.
    public var start: Date
    /// The moment it ends: for a task that takes the whole of its last day, the midnight after it. A task that ends
    /// when it starts is a moment, a milestone, and is drawn as a diamond. One that ends before it starts is taken the
    /// other way about.
    public var end: Date
    /// How much of the task is done, from nought to one: that much of its bar, from where it starts, is drawn in full
    /// colour and the rest fainter. Left out, the whole bar is in full colour and nothing is said of how far it is.
    public var progress: Double?
    /// The colour the task is drawn in. Left out, it is the first of the chart's colours: the tasks of a chart are one
    /// series, and a colour of its own is what sets a task or a group of them apart.
    public var color: Color?
    /// The texture the task is drawn with besides its colour. Left out, none, and where the chart's patterns are on
    /// (`PantrixChartStyle.patterns`), the turn of its colour among the colours of the chart's tasks: a group set apart
    /// by a colour is set apart by a texture too.
    public var pattern: PantrixChartPattern?
    /// The keys of the tasks this one follows: each is drawn with an arrow from where it ends to where this one starts.
    /// Tasks that follow one another round are refused.
    public var after: [String]
    /// The name of the group the task lies in. The tasks that name the same group stand together under a row of the
    /// group's own, in the place of the first of them, with a bar from the start of the earliest of them to the end of
    /// the latest.
    public var group: String?
    /// The name of the row the task stands in. The tasks that name the same row share it, side by side along its time,
    /// and the row is called by it: a person's tasks in a row of their own. Those whose times overlap stand one under
    /// another in it. Left out, the task has a row of its own, called by the task's name.
    public var row: String?

    /// - Parameters:
    ///   - key: What tells the task from the others of its chart.
    ///   - name: What the task is called.
    ///   - start: The moment the task starts.
    ///   - end: The moment it ends.
    ///   - progress: How much of the task is done, from nought to one, or nil where nothing says.
    ///   - color: The colour the task is drawn in, or nil for the first of the chart's colours.
    ///   - pattern: The texture the task is drawn with besides its colour, or nil for the chart's way.
    ///   - after: The keys of the tasks this one follows.
    ///   - group: The name of the group the task lies in, or nil for none.
    ///   - row: The name of the row the task stands in, or nil for one of its own.
    public init(
        _ key: String,
        _ name: String,
        start: Date,
        end: Date,
        progress: Double? = nil,
        color: Color? = nil,
        pattern: PantrixChartPattern? = nil,
        after: [String] = [],
        group: String? = nil,
        row: String? = nil
    ) {
        self.key = key
        self.name = name
        self.start = start
        self.end = end
        self.progress = progress
        self.color = color
        self.pattern = pattern
        self.after = after
        self.group = group
        self.row = row
    }
}

/// The tasks of a Gantt chart as they are counted: each from its earlier moment to its later, in seconds from the start
/// of 1970, and the rows they stand in.
struct GanttModel {
    /// A row of the chart.
    struct Row {
        /// What is written beside it: the group's name, the row's own, or its one task's.
        let name: String
        /// Those of the group a header sums up, or those that stand in the row.
        let tasks: [Int]
        /// Whether it is the header of a group, whose bar runs from the earliest of its tasks to the latest.
        var isHeader = false
        /// Whether it lies in a group, under its header: its name stands a gap in.
        var isIndented = false
    }

    let tasks: [PantrixGanttTask]
    let starts: [Double]
    let ends: [Double]
    /// The stretch of time that holds all the tasks, or nil for a chart with none.
    let time: ClosedRange<Double>?
    /// The rows of the chart, from the top down: a group's header over its tasks' rows, and the rows of tasks.
    let rows: [Row]
    /// The row each task stands in, and its lane among those of the row: the tasks that share a row and whose times
    /// overlap stand one under another, each in the first lane that is free when it starts.
    let rowOf: [Int]
    let laneOf: [Int]
    /// Where each row starts, in lanes down from the top; and last, how many lanes there are.
    let laneStarts: [Int]
    /// The tasks each task follows: the arrows from one to the other.
    let follows: [(before: Int, after: Int)]
    private let places: [String: Int]

    init(_ tasks: [PantrixGanttTask]) {
        let places = Dictionary(tasks.enumerated().map { ($1.key, $0) }) { first, _ in
            preconditionFailure("Each task of a Gantt chart has a key of its own, and two have \(tasks[first].key)")
        }
        let follows = tasks.enumerated().flatMap { after, task in
            task.after.map { key -> (before: Int, after: Int) in
                guard let before = places[key], before != after else {
                    preconditionFailure("A task of a Gantt chart follows other tasks of it: \(task.key) after \(key)")
                }
                return (before, after)
            }
        }
        precondition(
            !Self.goesRound(tasks.count, follows),
            "No task of a Gantt chart follows what follows it: \(tasks.filter { !$0.after.isEmpty }.map(\.key))"
        )
        let starts = tasks.map { min($0.start, $0.end).timeIntervalSince1970 }
        let ends = tasks.map { max($0.start, $0.end).timeIntervalSince1970 }
        let rows = Self.rows(tasks)
        var (rowOf, laneOf) = ([Int](repeating: 0, count: tasks.count), [Int](repeating: 0, count: tasks.count))
        var laneStarts = [0]
        for (place, row) in rows.enumerated() {
            var lanes: [(until: Double, isMoment: Bool)] = []
            if !row.isHeader {
                for task in row.tasks.sorted(by: { starts[$0] == starts[$1] ? $0 < $1 : starts[$0] < starts[$1] }) {
                    let isMoment = starts[task] == ends[task]
                    // Two moments at one moment overlap; a task that starts when another ends does not.
                    let free = lanes.firstIndex { lane in
                        lane.until < starts[task] || (lane.until == starts[task] && !(lane.isMoment && isMoment))
                    }
                    if let free { lanes[free] = (ends[task], isMoment) } else { lanes.append((ends[task], isMoment)) }
                    (rowOf[task], laneOf[task]) = (place, free ?? lanes.count - 1)
                }
            }
            laneStarts.append(laneStarts[place] + max(lanes.count, 1))
        }
        self.tasks = tasks
        self.places = places
        self.follows = follows
        self.starts = starts
        self.ends = ends
        self.rows = rows
        (self.rowOf, self.laneOf, self.laneStarts) = (rowOf, laneOf, laneStarts)
        time = starts.min().map { $0...max(ends.max() ?? $0, $0) }
    }

    func index(of key: AnyHashable) -> Int? { (key.base as? String).flatMap { places[$0] } }
    func isMoment(_ index: Int) -> Bool { starts[index] == ends[index] }

    /// How much of a task is done, or nil where it is not said or is no number.
    func done(_ index: Int) -> Double? {
        tasks[index].progress.flatMap { $0.isNaN ? nil : $0.clamped(to: 0...1) }
    }

    /// Whether tasks follow one another round: those that follow nothing, or only what is already counted, are counted
    /// off one after another, and any that are left wait on one another round a ring.
    private static func goesRound(_ count: Int, _ follows: [(before: Int, after: Int)]) -> Bool {
        var waiting = [Int](repeating: 0, count: count)
        for one in follows { waiting[one.after] += 1 }
        let followers = Dictionary(grouping: follows, by: \.before)
        var free = waiting.indices.filter { waiting[$0] == 0 }
        var next = 0
        while next < free.count {
            for one in followers[free[next]] ?? [] {
                waiting[one.after] -= 1
                if waiting[one.after] == 0 { free.append(one.after) }
            }
            next += 1
        }
        return free.count < count
    }

    /// The rows the tasks stand in, from the top down. A group's header comes in the place of its first task, and its
    /// tasks' rows under it, in their order; the tasks that name the same row share it, in the place of the first of
    /// them, among the tasks of their group or among those of none.
    private static func rows(_ tasks: [PantrixGanttTask]) -> [Row] {
        var rows: [Row] = []
        var placed: Set<Int> = []
        for index in tasks.indices where !placed.contains(index) {
            let group = tasks[index].group
            let members = tasks.indices.filter { tasks[$0].group == group }
            if let group { rows.append(Row(name: group, tasks: members, isHeader: true)) }
            // A task of no group comes alone, with those that share its row; a group comes whole, under its header.
            for member in group == nil ? [index] : members where !placed.contains(member) {
                let named = tasks[member].row
                let same = named == nil ? [member] : members.filter { tasks[$0].row == named }
                rows.append(Row(name: named ?? tasks[member].name, tasks: same, isIndented: group != nil))
                placed.formUnion(same)
            }
        }
        return rows
    }
}

/// What a Gantt chart is drawn from, once its tasks are counted and its words are known.
struct GanttParts: TileParts {
    let model: GanttModel
    let look: ChartLook
    let strings: PantrixStrings
    let words: TimeWords
    /// The finest unit the chart's moments are told apart by: what a task's start and end are written down to.
    let unit: PantrixChartTimeUnit
    let writesNames: Bool
    /// The moment the chart is read at, where it lies in the chart's time.
    let today: Double?
    let shadesWeekends: Bool
    /// The part of the chart's time in view.
    let window: ClosedRange<Double>

    var part: String { "Task" }
    var indexes: [Int] { Array(model.tasks.indices) }

    private func color(_ index: Int) -> Color { look.paint.color(0, own: model.tasks[index].color) }

    /// The task's own texture, or the turn of its colour among the tasks' in the order they first come.
    func pattern(of index: Int) -> PantrixChartPattern {
        let task = model.tasks[index]
        var colors: [Color?] = []
        for color in model.tasks.map(\.color) where !colors.contains(color) { colors.append(color) }
        return .at(colors.firstIndex(of: task.color) ?? 0, own: task.pattern, isOn: look.hasPatterns)
    }

    /// The task's length in days, and when it is: its start and its end with a dash between them, or its one moment,
    /// and after it how much of it is done, where that is said.
    func point(_ index: Int) -> PantrixChartPoint? {
        guard model.tasks.indices.contains(index) else { return nil }
        let task = model.tasks[index]
        let start = words.place(model.starts[index], unit)
        let whole =
            model.isMoment(index) ? start : strings.valueRange(start, words.place(model.ends[index], unit))
        return PantrixChartPoint(
            series: task.key,
            name: task.name,
            x: task.key,
            label: task.name,
            value: (model.ends[index] - model.starts[index]) / Double(ChartClock.day),
            text: model.done(index).map { "\(whole) (\(strings.percent($0)))" } ?? whole,
            color: color(index)
        )
    }

    /// What a task lies in: its group, and the row it shares with other tasks, called by its own name.
    func heading(of index: Int) -> String? {
        let own = [model.tasks[index].group, model.tasks[index].row].compactMap(\.self)
        return own.isEmpty ? nil : own.joined(separator: strings.listSeparator)
    }

    func said(_ index: Int) -> String? {
        point(index).map { point in
            strings.named(
                [heading(of: index), point.name].compactMap(\.self).joined(separator: strings.listSeparator),
                point.text
            )
        }
    }

    func reported(_ index: Int) -> String { model.tasks[index].key }
    func selection(_ index: Int) -> PantrixChartSelection { PantrixChartSelection(x: model.tasks[index].key) }
    func index(of selection: PantrixChartSelection) -> Int? { model.index(of: selection.x) }

    func lay(in room: TileRoom) -> TileGeometry {
        guard let time = model.time, room.size.width > 0, room.size.height > 0 else { return TileGeometry() }
        return GanttLayout(parts: self, room: room, time: time).geometry
    }
}
