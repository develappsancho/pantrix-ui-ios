import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// Lays the tasks of a Gantt chart out: a row for each of the chart's rows, one under another, a group's header over
/// its tasks' rows; each row a lane tall, and one whose tasks overlap in time a lane for each. In a task's lane its
/// bar, from the moment it starts to the moment it ends along the time the tasks cover. A task that is a moment is a
/// diamond at it; a group's header has a bar from the earliest of its tasks to the latest, with a point down at each
/// end.
///
/// Where lines start, the rows' names have a column as wide as the longest of them and no wider than a share of the
/// box, the names of a group's rows a gap in from its header's. The time keeps half a bar's thickness from the names
/// and from the box's far side. Under the rows stand the marks of the time, at round moments, as many as have room,
/// with a line up the rows at each. Where the chart is read at a moment of its time, a line is drawn over the bars
/// there, and the word for today over the rows, on a line of its own. An arrow leads from each task to each that
/// follows it.
struct GanttLayout {
    private let parts: GanttParts
    private let room: TileRoom
    private let model: GanttModel
    /// The part of the time in view, in seconds.
    private let seen: ClosedRange<Double>
    /// How wide the names' column is.
    private let column: CGFloat
    /// Where the bars stand: beside the names, under the word for today, and over the marks of the time.
    private let plot: CGRect
    /// How tall a lane is, and how thick a task's bar: half its lane, and no more than a line and a half of writing.
    private let tall: CGFloat
    private let thick: CGFloat

    init(parts: GanttParts, room: TileRoom, time: ClosedRange<Double>) {
        self.parts = parts
        self.room = room
        model = parts.model
        let line = room.line
        let top = parts.today == nil ? 0 : line + room.labelGap
        let foot = max(room.size.height - line - room.labelGap, top)
        tall = (foot - top) / CGFloat(parts.model.laneStarts.last ?? 1)
        thick = max(room.whole(min(tall / 2, line * 1.5)), 1)
        let widest = model.rows.map { room.wide($0.name) + ($0.isIndented ? room.labelGap : 0) }.max() ?? 0
        column = parts.writesNames ? min(widest, room.size.width * 0.4) + room.labelGap : 0
        // Half a bar of room at each end of the time: a diamond at its very start or end is drawn whole.
        let inset = room.whole(thick / 2)
        let start = (room.isRightToLeft ? 0 : column) + inset
        let end = max(room.size.width - inset - (room.isRightToLeft ? column : 0), start)
        plot = CGRect(left: start, top: top, right: end, bottom: foot)
        let length = time.upperBound - time.lowerBound
        let from = time.lowerBound + parts.window.lowerBound * length
        seen = from...max(from, time.lowerBound + parts.window.upperBound * length)
    }

    var geometry: TileGeometry {
        let words = parts.words
        let marks = words.marks(from: seen.lowerBound, to: seen.upperBound, places: parts.unit, fits: fit)
        // Its line and its word where today is in view; the line its word stands on is kept while it is out of view.
        let today = parts.today.flatMap { seen.contains($0) ? $0 : nil }
        let isCut = parts.window != .whole
        var geometry = TileGeometry()
        geometry.tiles = tiles
        geometry.words = names + labels(marks)
        geometry.rules = marks.map { rule($0.at) }
        geometry.marks = model.rows.indices.filter { model.rows[$0].isHeader }.map(summary)
        geometry.arrows = model.follows.map(arrow)
        if let today {
            let wide = room.wide(parts.strings.today)
            let x = (at(today) - wide / 2).clamped(to: 0...max(room.size.width - wide, 0))
            geometry.words.append(PlacedWords(PlaceName(parts.strings.today), x: x, y: 0))
            var line = rule(today)
            line.isOver = true
            geometry.rules.append(line)
        }
        if parts.shadesWeekends, room.size.width > 0, wide(ofSeconds: Double(ChartClock.day)) >= 2 {
            geometry.shades = words.clock.weekends(from: seen.lowerBound, to: seen.upperBound).map { stretch in
                let (one, other) = (at(stretch.lowerBound), at(stretch.upperBound))
                return CGRect(left: min(one, other), top: plot.minY, right: max(one, other), bottom: plot.maxY)
            }
        }
        geometry.isCut = isCut
        geometry.window = Viewport(
            box: plot,
            isRightToLeft: room.isRightToLeft,
            said: isCut
                ? parts.strings.range(
                    words.place(seen.lowerBound, parts.unit),
                    words.place(seen.upperBound, parts.unit)
                ) : nil
        )
        return geometry
    }

    // MARK: Along the time

    private func wide(ofSeconds seconds: Double) -> CGFloat {
        let length = seen.upperBound - seen.lowerBound
        return length > 0 ? seconds / length * plot.width : plot.width
    }

    /// Where a moment stands along the plot: a time with no length in it has its one moment in its middle.
    private func at(_ moment: Double) -> CGFloat {
        let length = seen.upperBound - seen.lowerBound
        let along = (length > 0 ? (moment - seen.lowerBound) / length : 0.5) * plot.width
        return room.isRightToLeft ? plot.maxX - along : plot.minX + along
    }

    private func rule(_ moment: Double) -> TileRule {
        TileRule(from: CGPoint(x: at(moment), y: plot.minY), to: CGPoint(x: at(moment), y: plot.maxY))
    }

    /// Whether some marks have room: the widest of them, and a gap, no wider than the way between two.
    private func fit(_ marks: [AxisMark]) -> Bool {
        let places = marks.map { at($0.at) }
        let nearest = zip(places, places.dropFirst()).map { abs($1 - $0) }.min() ?? plot.width
        return (marks.map { room.wide($0.text) }.max() ?? 0) + room.labelGap <= nearest
    }

    /// The marks as they are written under the rows: each with its middle under where it stands, moved into the box,
    /// and left out where it would then stand on the one before it.
    private func labels(_ marks: [AxisMark]) -> [PlacedWords] {
        var free = -CGFloat.infinity
        return marks.map { (at($0.at), $0.text) }.sorted { $0.0 < $1.0 }.compactMap { place, text in
            let wide = room.wide(text)
            let x = (place - wide / 2).clamped(to: 0...max(room.size.width - wide, 0))
            guard x >= free else { return nil }
            free = x + wide + room.labelGap
            return PlacedWords(PlaceName(text), x: x, y: plot.maxY + room.labelGap)
        }
    }

    // MARK: Down the rows

    /// Where a lane of a row starts, down from the box's top.
    private func top(_ row: Int, _ lane: Int) -> CGFloat {
        room.whole(plot.minY + CGFloat(model.laneStarts[row] + lane) * tall)
    }

    /// Where the bars of a lane are halfway through their thickness.
    private func middle(_ row: Int, _ lane: Int = 0) -> CGFloat {
        room.whole((top(row, lane) + top(row, lane + 1)) / 2 - thick / 2) + thick / 2
    }

    private func middle(ofTask task: Int) -> CGFloat { middle(model.rowOf[task], model.laneOf[task]) }

    /// Halfway down a row, all its lanes: where its name stands.
    private func halfway(_ row: Int) -> CGFloat {
        plot.minY + CGFloat(model.laneStarts[row] + model.laneStarts[row + 1]) / 2 * tall
    }

    /// The rows' names, each halfway down its row, at the side lines start at: cut short where one is longer than its
    /// column. In a box too low for a line to each row, a name that would stand on another is left out: the groups' are
    /// written before those of the rows between them.
    private var names: [PlacedWords] {
        guard parts.writesNames else { return [] }
        // Rows a line tall are summed a hair off it.
        func isApart(_ over: Int?, _ under: Int?) -> Bool {
            guard let over, let under else { return true }
            return halfway(under) - halfway(over) >= room.line - 0.5
        }
        var headers: [Int] = []
        for row in model.rows.indices where model.rows[row].isHeader && isApart(headers.last, row) {
            headers.append(row)
        }
        var written: [Int] = []
        for row in model.rows.indices {
            if headers.first == row {
                written.append(headers.removeFirst())
            } else if !model.rows[row].isHeader, isApart(written.last, row), isApart(row, headers.first) {
                written.append(row)
            }
        }
        return written.compactMap { place in
            let row = model.rows[place]
            let indent = row.isIndented ? room.labelGap : 0
            return room.shortened(row.name, to: column - room.labelGap - indent).map { name in
                PlacedWords(
                    PlaceName(name),
                    x: room.isRightToLeft ? room.size.width - indent - room.wide(name) : indent,
                    y: halfway(place) - room.line / 2
                )
            }
        }
    }

    // MARK: The tasks

    /// The tasks, each pointed at by its lane; the tasks of a lane share it, each from halfway between where the one
    /// before it ends and where it starts to halfway to the one after it, the first from the row's start and the last
    /// to its end.
    private var tiles: [Tile] {
        let spans = model.tasks.indices.map { index -> (left: CGFloat, right: CGFloat) in
            let (start, end) = (at(model.starts[index]), at(model.ends[index]))
            return (min(start, end), max(start, end))
        }
        return model.tasks.indices.map { index in
            let (row, lane) = (model.rowOf[index], model.laneOf[index])
            let mates = model.rows[row].tasks.filter { model.laneOf[$0] == lane && $0 != index }
            let before = mates.filter { (spans[$0].left, $0) < (spans[index].left, index) }.map { spans[$0].right }
                .max()
            let after = mates.filter { (spans[$0].left, $0) > (spans[index].left, index) }.map { spans[$0].left }.min()
            let left = before.map { ($0 + spans[index].left) / 2 } ?? 0
            let right = after.map { (spans[index].right + $0) / 2 } ?? room.size.width
            let strip = CGRect(
                left: left,
                top: top(row, lane),
                right: max(left, right),
                bottom: top(row, lane + 1)
            )
            return tile(index, strip, spans[index])
        }
    }

    /// A task: the bar it is drawn as, a pixel long at the least; or, for one that is a moment, a diamond as tall as a
    /// bar is thick.
    private func tile(_ index: Int, _ strip: CGRect, _ span: (left: CGFloat, right: CGFloat)) -> Tile {
        let look = parts.look
        var tile = Tile(
            index: index,
            rect: strip,
            tint: look.tint(look.paint.color(0, own: model.tasks[index].color))
        )
        let (left, middle, half) = (room.whole(span.left), middle(ofTask: index), thick / 2)
        if model.isMoment(index) {
            tile.outline = [
                CGPoint(x: left, y: middle - half), CGPoint(x: left + half, y: middle),
                CGPoint(x: left, y: middle + half), CGPoint(x: left - half, y: middle)
            ]
        } else {
            let right = max(room.whole(span.right), left + 1)
            tile.shape = CGRect(left: left, top: middle - half, right: right, bottom: middle + half)
            tile.share = model.done(index) ?? 1
        }
        return tile
    }

    /// The bar of the group whose header a row is: half as thick as a task's, with a point down at each end, in the
    /// colour the chart writes in.
    private func summary(_ row: Int) -> TileMark {
        let ends = model.rows[row].tasks.flatMap { [at(model.starts[$0]), at(model.ends[$0])] }
        let left = room.whole(ends.min() ?? 0)
        let right = max(room.whole(ends.max() ?? 0), left + 1)
        let thick = max(room.whole(self.thick / 2), 1)
        let point = min(thick, (right - left) / 2)
        let top = room.whole(middle(row) - (thick + point) / 2)
        return TileMark(
            outline: [
                CGPoint(x: left, y: top), CGPoint(x: right, y: top), CGPoint(x: right, y: top + thick + point),
                CGPoint(x: right - point, y: top + thick), CGPoint(x: left + point, y: top + thick),
                CGPoint(x: left, y: top + thick + point)
            ],
            tint: parts.look.tint(parts.look.paint.label)
        )
    }

    /// The arrow from a task to one that follows it: out of where the first ends, the way time runs, half a bar's
    /// thickness, then up or down to the other's row and on to where it starts. Where that is too soon for it, the
    /// arrow goes round: to the edge of the other's lane that faces the first, back to half a bar before where it
    /// starts, and in. A diamond's arrows go from its point and to its point.
    private func arrow(_ before: Int, _ after: Int) -> TileArrow {
        let way: CGFloat = room.isRightToLeft ? -1 : 1
        let half = thick / 2
        let out = model.isMoment(before) ? way * half : 0
        let into = model.isMoment(after) ? way * half : 0
        let from = CGPoint(x: room.whole(at(model.ends[before])) + out, y: middle(ofTask: before))
        let to = CGPoint(x: room.whole(at(model.starts[after])) - into, y: middle(ofTask: after))
        let turn = from.x + way * half
        if (to.x - turn) * way >= half {
            return TileArrow(points: [from, CGPoint(x: turn, y: from.y), CGPoint(x: turn, y: to.y), to], head: half)
        }
        let (row, lane) = (model.rowOf[after], model.laneOf[after])
        let side = top(row, to.y <= from.y ? lane + 1 : lane)
        let back = to.x - way * half
        return TileArrow(
            points: [
                from, CGPoint(x: turn, y: from.y), CGPoint(x: turn, y: side), CGPoint(x: back, y: side),
                CGPoint(x: back, y: to.y), to
            ],
            head: half
        )
    }
}
