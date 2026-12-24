import CoreGraphics
import PantrixComponents
import PantrixFoundation

extension Sheet {
    /// The rectangles of a chart, each in its colour with its corners rounded, or in the shape it has of its own, the
    /// blank ones faint, with the shapes that stand for no value; under them the faint stretches, the bands that lead
    /// from one to another and the chart's lines; over them the arrows from one to another; what is written in them and
    /// about them; the lines that lie over them; and a ring inside the one that is pointed at.
    ///
    /// The rectangles come in by growing clearer, and what is written in them is written once the chart is in. Each is
    /// drawn opaque, its colour laid on the theme's surface whatever the chart stands on, and what is written in it in
    /// black or in white, whichever reads better on that; the ring is drawn in the same.
    func draw(_ chart: TileMarks, pointed: Int?, shown: Double) {
        let (geometry, look) = (chart.geometry, chart.look)
        let radius = look.style.barRadius ?? 0
        let ground = look.tint(look.paint.ground)
        cut(at: geometry) {
            under(geometry, pointed: pointed, shown: shown, radius: radius, look)
            for tile in geometry.tiles {
                self.tile(tile, ground, shown: shown, radius: radius, chart.room.isRightToLeft)
                pattern(chart.parts.pattern(of: tile.index), over: tile.path(radius: radius), in: ground)
            }
            guard shown >= 1 else { return }
            for arrow in geometry.arrows { self.arrow(arrow, look) }
            for tile in geometry.tiles { lines(of: tile, chart, ground, radius: radius) }
        }
        words(of: chart)
        cut(at: geometry) {
            for one in geometry.rules where one.isOver || one.isAxis {
                rule(one, look.tint(one.isAxis ? look.paint.axis : look.paint.crosshair), look)
            }
            if let tile = geometry.tile(of: pointed) { ring(in: tile, ground, radius: radius) }
        }
    }

    /// Cuts what is drawn at the two sides of the box a part of the chart is in view in, from the top of the chart to
    /// its foot: what is written beside the box is drawn outside it.
    private func cut(at geometry: TileGeometry, _ draw: () -> Void) {
        guard geometry.isCut, let box = geometry.window?.box else { return draw() }
        clipped(to: CGRect(x: box.minX, y: 0, width: box.width, height: size.height), draw)
    }

    private func under(
        _ geometry: TileGeometry,
        pointed: Int?,
        shown: Double,
        radius: CGFloat,
        _ look: ChartLook
    ) {
        let grid = look.tint(look.paint.grid)
        let blank = grid.opacity(0.5)
        for shade in geometry.shades { fill(shade, blank) }
        // Fainter than the rectangles; while a value is pointed at, the bands of that value are drawn stronger and
        // every other one fainter still.
        for ribbon in geometry.ribbons {
            let share =
                pointed.map { [ribbon.from, ribbon.to, ribbon.index].contains($0) ? 0.6 : 0.15 } ?? 0.35
            fill(ribbon.path, ribbon.tint.opacity(share * shown))
        }
        for rule in geometry.rules where !rule.isOver && !rule.isAxis { self.rule(rule, grid, look) }
        for box in geometry.blanks { fill(box, radius: radius, blank) }
        for mark in geometry.marks { self.mark(mark, shown: shown, radius: radius) }
    }

    /// A line of the chart, as wide as the grid's lines and on whole pixels.
    private func rule(_ rule: TileRule, _ tint: Tint, _ look: ChartLook) {
        let width = look.gridWidth
        let (from, to) = (rule.from, rule.to)
        if from.x == to.x {
            let x = (from.x - width / 2).rounded() + width / 2
            line(from: CGPoint(x: x, y: from.y), to: CGPoint(x: x, y: to.y), tint, width: width)
        } else {
            let y = (from.y - width / 2).rounded() + width / 2
            line(from: CGPoint(x: from.x, y: y), to: CGPoint(x: to.x, y: y), tint, width: width)
        }
    }

    /// One rectangle. One of which a share is drawn in full colour is drawn faint, and that share of it, from where
    /// lines start, in its colour over that.
    private func tile(_ tile: Tile, _ ground: Tint, shown: Double, radius: CGFloat, _ isRightToLeft: Bool) {
        let path = tile.path(radius: radius)
        let whole = tile.tint.composited(over: ground).opacity(shown)
        guard tile.share < 1 else { return fill(path, whole) }
        fill(path, tile.tint.opacity(Self.undone).composited(over: ground).opacity(shown))
        let box = tile.drawn
        let done = box.width * max(tile.share, 0)
        clipped(
            to: CGRect(x: isRightToLeft ? box.maxX - done : box.minX, y: box.minY, width: done, height: box.height)
        ) { fill(path, whole) }
    }

    /// How much of its colour the part of a rectangle that is not drawn in full has: what of a task is not done.
    static let undone = 0.35

    private func mark(_ mark: TileMark, shown: Double, radius: CGFloat) {
        guard !mark.outline.isEmpty else { return }
        let box = CGRect.around(mark.outline)
        let isBox = mark.outline.count == 4
        let shape: CGPath =
            isBox && mark.foot != nil ? .rounded(box, radius: radius, mark.foot) : .closed(mark.outline)
        fill(shape, mark.tint.opacity(shown))
        guard let border = mark.border else { return }
        // Inside the shape: an edge half outside it would stand over what is next to it.
        let width: CGFloat = 1
        let inside = box.insetBy(dx: width / 2, dy: width / 2)
        let edge: CGPath =
            !isBox
            ? .closed(mark.outline)
            : mark.foot == nil
                ? CGPath(rect: inside, transform: nil)
                : .rounded(inside, radius: max(radius - width / 2, 0), mark.foot)
        stroke(edge, border.opacity(shown), width: width, cap: .butt, join: .miter, dash: mark.dash)
    }

    /// A line as wide as the chart's grid lines along an arrow's points to the foot of its head, and the head a filled
    /// triangle that points the way the line's last stretch goes.
    private func arrow(_ arrow: TileArrow, _ look: ChartLook) {
        guard arrow.points.count > 1, let tip = arrow.points.last else { return }
        let before = arrow.points[arrow.points.count - 2]
        let far = max(hypot(tip.x - before.x, tip.y - before.y), 0.001)
        let way = CGPoint(x: (tip.x - before.x) / far, y: (tip.y - before.y) / far)
        let foot = CGPoint(x: tip.x - way.x * arrow.head, y: tip.y - way.y * arrow.head)
        let tint = look.tint(look.paint.label)
        let line = CGMutablePath()
        line.addLines(between: arrow.points.dropLast() + [foot])
        stroke(line, tint, width: max(look.gridWidth, 1), cap: .butt, join: .miter)
        let half = arrow.head / 2
        fill(
            .closed([
                tip, CGPoint(x: foot.x - way.y * half, y: foot.y + way.x * half),
                CGPoint(x: foot.x + way.y * half, y: foot.y - way.x * half)
            ]),
            tint
        )
    }

    /// The ring inside the rectangle that is pointed at, in the one of black and white that reads on it. In a shape of
    /// its own the ring is the shape's outline drawn twice as wide and cut to the shape, so that it lies inside it.
    private func ring(in tile: Tile, _ ground: Tint, radius: CGFloat) {
        let width: CGFloat = 2
        let ink = tile.tint.composited(over: ground).ink
        guard tile.outline.isEmpty else {
            let path = tile.path(radius: radius)
            return clipped(to: path) { stroke(path, ink, width: width * 2) }
        }
        let inside = tile.drawn.insetBy(dx: width / 2, dy: width / 2)
        if !inside.isNull, inside.width > 0, inside.height > 0 {
            stroke(.rounded(inside, radius: radius), ink, width: width)
        }
    }

    /// What is written in a rectangle: its lines under each other, in the middle of what is drawn of it or at its top
    /// where lines start. Where the rectangle is cut with a texture, each line stands on a patch of its colour.
    private func lines(of tile: Tile, _ chart: TileMarks, _ ground: Tint, radius: CGFloat) {
        guard !tile.lines.isEmpty else { return }
        let room = chart.room
        let laid = tile.lines.map { room.writing.words($0) }
        let isCentred = chart.geometry.isCentred
        let box = tile.drawn
        let fill = tile.tint.composited(over: ground)
        let isPlain = chart.parts.pattern(of: tile.index) == .none
        var y = isCentred ? box.midY - laid.map(\.size.height).reduce(0, +) / 2 : box.minY + TileRoom.pad
        for line in laid {
            let x =
                isCentred
                ? box.midX - line.size.width / 2
                : room.isRightToLeft ? box.maxX - TileRoom.pad - line.size.width : box.minX + TileRoom.pad
            let corner = CGPoint(x: room.whole(x), y: room.whole(y))
            if isPlain {
                write(line, at: corner, fill.ink)
            } else {
                write(line, onPatch: fill, of: tile.path(radius: radius), at: corner, fill.ink)
            }
            y += line.size.height
        }
    }

    private func words(of chart: TileMarks) {
        let look = chart.look
        for words in chart.geometry.words {
            let laid = chart.room.writing.words(words.name.text, weight: words.name.weight)
            let corner = CGPoint(x: chart.room.whole(words.x), y: chart.room.whole(words.y))
            let ink = look.tint(words.name.color ?? look.paint.label)
            if chart.geometry.isPlated {
                write(laid, onPlate: look.tint(look.paint.tooltipContainer), at: corner, ink)
            } else {
                write(laid, at: corner, ink)
            }
        }
    }
}
