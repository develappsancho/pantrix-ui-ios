import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// The side a rectangle stands on.
enum TileFoot {
    case bottom
    case leftSide
    case rightSide
}

/// One rectangle of a chart that is made of rectangles: a cell of a heatmap, a tile of a treemap, a stage of a funnel,
/// a node of a sankey, a task of a Gantt chart.
struct Tile {
    /// Which of the chart's values it is of, as the chart counts them.
    let index: Int
    /// Where it is: what a pointer is on, and what an arrow goes by.
    let rect: CGRect
    /// What it is filled with, laid on the chart's ground.
    let tint: Tint
    /// What is written in it, a line each, where it has room for any.
    var lines: [String] = []
    /// The corners of the shape it is drawn as, one after another around it, where that is another than its rectangle:
    /// the stage of a funnel, which narrows.
    var outline: [CGPoint] = []
    /// The rectangle it is drawn as, where that is smaller than what it is pointed at by: a task of a Gantt chart is
    /// pointed at by its whole row, and drawn as a bar in it.
    var shape: CGRect?
    /// How much of it, from where lines start, is drawn in its full colour, the rest fainter: the part of a task that
    /// is done.
    var share = 1.0
    /// The side it stands on, whose corners are square while the others are rounded: a funnel's standing bar.
    var foot: TileFoot?
    /// Whether its corners are rounded at all: a standing bar with a mark standing on it is square, and the mark is
    /// rounded in its place.
    var isRound = true

    /// What is drawn of it, and what its ring lies in and its tooltip stands by.
    var drawn: CGRect { shape ?? (outline.isEmpty ? rect : .around(outline)) }

    /// The shape it is drawn in: its texture is cut to it, and what is written in it stands on a patch no larger.
    func path(radius: CGFloat) -> CGPath {
        outline.isEmpty ? .rounded(shape ?? rect, radius: isRound ? radius : 0, foot) : .closed(outline)
    }
}

extension CGRect {
    /// The rectangle around some points.
    static func around(_ points: [CGPoint]) -> CGRect {
        CGRect(
            left: points.map(\.x).min() ?? 0,
            top: points.map(\.y).min() ?? 0,
            right: points.map(\.x).max() ?? 0,
            bottom: points.map(\.y).max() ?? 0
        )
    }

    /// This rectangle as it lies in a box that is laid out from the right.
    func flipped(in width: CGFloat, _ isRightToLeft: Bool) -> CGRect {
        isRightToLeft ? CGRect(x: width - maxX, y: minY, width: self.width, height: height) : self
    }
}

extension CGPath {
    static func closed(_ corners: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: corners)
        path.closeSubpath()
        return path
    }

    /// A box with round corners, no rounder than it is large, square where it stands on its foot.
    static func rounded(_ box: CGRect, radius: CGFloat, _ foot: TileFoot?) -> CGPath {
        guard let foot else { return .rounded(box, radius: radius) }
        let corner = max(min(radius, box.width / 2, box.height / 2), 0)
        func round(_ squares: TileFoot...) -> CGFloat { squares.contains(foot) ? 0 : corner }
        let path = CGMutablePath()
        path.move(to: CGPoint(x: box.midX, y: box.minY))
        for (tip, next, radius) in [
            (CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.maxX, y: box.maxY), round(.rightSide)),
            (CGPoint(x: box.maxX, y: box.maxY), CGPoint(x: box.minX, y: box.maxY), round(.bottom, .rightSide)),
            (CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.minX, y: box.minY), round(.bottom, .leftSide)),
            (CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.midX, y: box.minY), round(.leftSide))
        ] {
            path.addArc(tangent1End: tip, tangent2End: next, radius: radius)
        }
        path.closeSubpath()
        return path
    }
}

/// A line of a chart of rectangles: a mark of a Gantt chart's time, drawn up the chart.
struct TileRule {
    let from: CGPoint
    let to: CGPoint
    /// Whether it is drawn over the rectangles, stronger than the lines under them: the moment a Gantt chart is read
    /// at.
    var isOver = false
    /// Whether it is the line the rectangles stand on, drawn over them in the axis' colour: a funnel's standing bars'.
    var isAxis = false
}

/// A shape of a chart of rectangles that stands for no value of its own and is not pointed at: the bar of a Gantt
/// chart's group, which sums its tasks up, and what a funnel's stage lost against the one before it.
struct TileMark {
    let outline: [CGPoint]
    let tint: Tint
    /// The line around it, a hairline wide, or nil for none, and how it is broken into dashes.
    var border: Tint?
    var dash: [CGFloat] = []
    /// The side a rectangle of a mark stands on, where it is rounded at its other end as a bar is.
    var foot: TileFoot?
}

/// An arrow of a chart of rectangles, from one of them to another: a Gantt chart's task to the one that follows it.
struct TileArrow {
    /// Where it runs, turn after turn, from where it starts to the point of its head.
    let points: [CGPoint]
    /// How long its head is, and as wide.
    let head: CGFloat
}

/// A band that leads from one rectangle of a chart to another: a flow of a sankey.
struct Ribbon {
    /// The values whose rectangles it leaves and reaches.
    let from: Int
    let to: Int
    /// The top of its end where it leaves, and of the one where it arrives.
    let start: CGPoint
    let end: CGPoint
    /// How wide it is, from its top to its foot.
    let width: CGFloat
    let tint: Tint
    /// The value it stands for, as the chart counts its values, where a pointer points at it by itself.
    var index: Int?
    /// The columns it goes past on its way, each as the stretch of its top across that column: it lies level there,
    /// beside the column's rectangles, and bends between.
    var by: [(enters: CGPoint, leaves: CGPoint)] = []

    /// A bend: its top from one point to another, a curve that leaves the one level and arrives at the other, halfway
    /// between them.
    struct Bend {
        let start: CGPoint
        let end: CGPoint

        /// The point of its top so much of the way from its start to its end.
        func top(_ along: CGFloat) -> CGPoint {
            let back = 1 - along
            let halfway = (start.x + end.x) / 2
            let (first, second) = (3 * back * back * along, 3 * back * along * along)
            let (whole, last) = (back * back * back, along * along * along)
            return CGPoint(
                x: whole * start.x + (first + second) * halfway + last * end.x,
                y: (whole + first) * start.y + (second + last) * end.y
            )
        }

        /// How far down its top is at a place across, or nil where it does not reach there.
        func top(over x: CGFloat) -> CGFloat? {
            guard x >= min(start.x, end.x), x <= max(start.x, end.x), start.x != end.x else { return nil }
            // The top's way across only goes one way: the place along it is found by halving.
            var (low, high): (CGFloat, CGFloat) = (0, 1)
            for _ in 0..<20 {
                let middle = (low + high) / 2
                if (top(middle).x - x) * (end.x - start.x) > 0 { high = middle } else { low = middle }
            }
            return top((low + high) / 2).y
        }
    }

    /// Its bends, one after another: from its start, or the end of a level stretch, to the next of those or its end.
    var bends: [Bend] {
        let starts = [start] + by.map(\.leaves)
        let ends = by.map(\.enters) + [end]
        return zip(starts, ends).map { Bend(start: $0, end: $1) }
    }

    /// Halfway between its two ends, counted in the columns it crosses: the top of it there.
    var middle: CGPoint {
        if by.count.isMultiple(of: 2) { return bends[by.count / 2].top(0.5) }
        let (enters, leaves) = by[by.count / 2]
        return CGPoint(x: (enters.x + leaves.x) / 2, y: (enters.y + leaves.y) / 2)
    }

    func holds(_ place: CGPoint) -> Bool {
        let level = by.first { place.x >= min($0.enters.x, $0.leaves.x) && place.x <= max($0.enters.x, $0.leaves.x) }
        guard let top = level?.enters.y ?? bends.lazy.compactMap({ $0.top(over: place.x) }).first else { return false }
        return place.y >= top && place.y <= top + width
    }

    var path: CGPath {
        let path = CGMutablePath()
        let bends = bends
        func curve(_ from: CGPoint, _ to: CGPoint, down: CGFloat) {
            let halfway = (from.x + to.x) / 2
            path.addCurve(
                to: CGPoint(x: to.x, y: to.y + down),
                control1: CGPoint(x: halfway, y: from.y + down),
                control2: CGPoint(x: halfway, y: to.y + down)
            )
        }
        for (place, bend) in bends.enumerated() {
            if place == 0 { path.move(to: bend.start) } else { path.addLine(to: bend.start) }
            curve(bend.start, bend.end, down: 0)
        }
        for bend in bends.reversed() {
            path.addLine(to: CGPoint(x: bend.end.x, y: bend.end.y + width))
            curve(bend.end, bend.start, down: width)
        }
        path.closeSubpath()
        return path
    }
}

/// The room a chart of rectangles is laid out in, and the measures it is laid out by.
struct TileRoom {
    let size: CGSize
    let writing: Writing
    /// Between two rectangles.
    let gap: CGFloat
    /// Between the rectangles and what is written beside them and under them.
    let labelGap: CGFloat
    let isRightToLeft: Bool
    /// How many pixels a point is.
    let scale: CGFloat

    /// Between a rectangle's sides and what is written in it.
    static let pad: CGFloat = 6

    /// How tall a line of the chart's writing is.
    var line: CGFloat { writing.size("0").height }

    func wide(_ text: String) -> CGFloat { writing.size(text).width }

    /// A text as it is written across a room. A tooltip and a screen reader have the whole of it.
    func shortened(_ text: String, to room: CGFloat) -> String? {
        PantrixCharts.shortened(text, to: room, width: wide)
    }

    /// The whole pixel nearest a place.
    func whole(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }

    /// A rectangle with its sides on whole pixels.
    func whole(_ box: CGRect) -> CGRect {
        CGRect(left: whole(box.minX), top: whole(box.minY), right: whole(box.maxX), bottom: whole(box.maxY))
    }

    /// Where a number of bands stand in a stretch: each as long as the next, a gap apart, on whole pixels. The gap is
    /// no more than a quarter of a band's share of the stretch, so that very many bands keep most of each.
    ///
    /// - Parameters:
    ///   - start: Where the stretch begins.
    ///   - length: How long it is.
    ///   - count: How many bands stand in it.
    ///   - gap: How far apart they are.
    ///   - isReversed: Whether the first band is the last along the stretch.
    func bands(
        from start: CGFloat,
        length: CGFloat,
        count: Int,
        gap: CGFloat,
        isReversed: Bool = false
    ) -> [(start: CGFloat, end: CGFloat)] {
        guard count > 0 else { return [] }
        let between = min(gap, length / CGFloat(count) / 4)
        let band = (length - between * CGFloat(count - 1)) / CGFloat(count)
        return (0..<count).map { index in
            let from = start + CGFloat(isReversed ? count - 1 - index : index) * (band + between)
            return (whole(from), whole(from + band))
        }
    }
}

/// Where everything of a chart of rectangles is, in the box it has under or beside its legend.
struct TileGeometry {
    /// The rectangles a reader points at, in the order the chart goes through them: Home is the first of them and End
    /// the last.
    var tiles: [Tile] = []
    /// The rectangles that stand for no value: the cells of a heatmap that nothing fills.
    var blanks: [CGRect] = []
    /// What is written about the rectangles: the names along a heatmap's sides, a group's name over its tiles.
    var words: [PlacedWords] = []
    /// Whether what is written about the rectangles is written on a plate of the tooltip's fill: words that can lie
    /// over a band of any colour, as a sankey's names do.
    var isPlated = false
    /// Whether what is written in a rectangle stands in its middle, and not at its top where lines start.
    var isCentred = true
    /// The bands that lead from one rectangle to another, drawn under them.
    var ribbons: [Ribbon] = []
    var rules: [TileRule] = []
    /// The stretches of the chart drawn faint under everything else: a Gantt chart's weekends.
    var shades: [CGRect] = []
    var marks: [TileMark] = []
    var arrows: [TileArrow] = []
    /// The box a part of the chart is in view in, where the chart can be looked at closer: a Gantt chart's time. What
    /// is drawn is cut at its two sides while a part is in view.
    var window: Viewport?
    var isCut = false

    func tile(of index: Int?) -> Tile? { index.flatMap { index in tiles.first { $0.index == index } } }

    /// The value a pointer at a point points at: the rectangle it is on, and off them all the band it is on, of those
    /// that stand for a value of their own; the one drawn last of two that lie over each other.
    func value(at place: CGPoint) -> Int? {
        tiles.first { $0.rect.contains(place) }?.index ?? ribbons.last { $0.index != nil && $0.holds(place) }?.index
    }

    /// What the tooltip of a value stands by: its rectangle, or for a band that stands for a value of its own, a
    /// rectangle a point wide across the band's middle.
    func anchor(of index: Int) -> Tile? {
        tile(of: index)
            ?? ribbons.first { $0.index == index }.map { ribbon in
                let middle = ribbon.middle
                let box = CGRect(x: middle.x - 0.5, y: middle.y, width: 1, height: ribbon.width)
                return Tile(index: index, rect: box, tint: ribbon.tint)
            }
    }

    /// Whether anything of a rectangle is in view.
    func shows(_ tile: Tile) -> Bool {
        guard isCut, let window else { return true }
        return tile.drawn.minX <= window.box.maxX && tile.drawn.maxX >= window.box.minX
    }

    /// The value an arrow goes to: the nearest rectangle that way of those that lie beside the one it comes from, and
    /// of two as near the one that lies beside more of it; where there is none that way, the arrow stays. From no
    /// value, an arrow to the right or down goes to the first and one to the left or up to the last.
    func next(from index: Int?, across: Int, down: Int) -> Int? {
        guard let from = tile(of: index)?.rect else {
            return (across + down > 0 ? tiles.first : tiles.last)?.index
        }
        func gap(_ other: CGRect) -> CGFloat {
            if across != 0 { return across > 0 ? other.minX - from.maxX : from.minX - other.maxX }
            return down > 0 ? other.minY - from.maxY : from.minY - other.maxY
        }
        func beside(_ other: CGRect) -> CGFloat {
            across != 0
                ? min(from.maxY, other.maxY) - max(from.minY, other.minY)
                : min(from.maxX, other.maxX) - max(from.minX, other.minX)
        }
        var nearest: (index: Int, gap: CGFloat, beside: CGFloat)?
        for tile in tiles where tile.index != index {
            let (gap, beside) = (gap(tile.rect), beside(tile.rect))
            // Two rectangles that touch may lie on one another by what rounding to pixels leaves.
            guard gap >= -0.5, beside > 0 else { continue }
            if let nearest, (nearest.gap, -nearest.beside) <= (gap, -beside) { continue }
            nearest = (tile.index, gap, beside)
        }
        return nearest?.index ?? index
    }
}

extension Tile {
    /// Where the tooltip of the rectangle stands, for a card of a size: over it, a gap above it with its middle over
    /// the rectangle's, or a gap under it where the box has no room above. A rectangle that leaves no room over it or
    /// under it has the card on itself, a gap over its foot: what a rectangle has written in it is at its top, and
    /// stays in sight.
    ///
    /// Two kinds have it beside them instead, halfway up. One is drawn in a shape narrower than its rectangle: beside a
    /// stage of a funnel the card covers no other stage. The other is narrower than the card and leaves it no room over
    /// it or under it, as a tall node of a sankey does. Beside is at the side lines go on to, or at the other where
    /// that side has no room; with room at neither, the card stands as it does by a rectangle.
    func corner(of card: CGSize, gap: CGFloat, in size: CGSize, isRightToLeft: Bool) -> CGPoint {
        let box = drawn
        let (above, under) = (box.minY - gap - card.height, box.maxY + gap)
        let isClear = above >= 0 || under + card.height <= size.height
        let isAside = (!outline.isEmpty && box.width < rect.width) || (!isClear && box.width < card.width)
        let sides = [box.maxX + gap, box.minX - gap - card.width]
        let beside = (isRightToLeft ? sides.reversed() : sides).first { $0 >= 0 && $0 + card.width <= size.width }
        var corner = CGPoint(x: box.midX - card.width / 2, y: 0)
        if isAside, let beside {
            corner = CGPoint(x: beside, y: box.midY - card.height / 2)
        } else if above >= 0 {
            corner.y = above
        } else if under + card.height <= size.height {
            corner.y = under
        } else {
            corner.y = max(box.maxY - gap - card.height, box.minY + gap)
        }
        return CGRect(origin: .zero, size: size).holding(corner, of: card)
    }
}
