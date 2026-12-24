import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// What is written about a round plot.
struct RadialWords {
    /// The places as they are written, in their order about the plot.
    var places: [PlaceName]
    /// Whether they are written, each past the rim where it stands, and the marked values up from the plot's middle.
    var writesPlaces = true
    var writesValues = true
    /// About how many values are marked, or nought for as many as have room.
    var marks = 0
    /// Whether each place has a sector of the turn and stands in its middle, as a chart of bars gives it. Otherwise the
    /// places are spokes, the first at twelve o'clock.
    var isBanded = false
    /// Whether its rings are round, and not straight from one spoke to the next.
    var isRound = true
}

/// Where everything of a round chart with places is, in the box it has under or beside its legend.
struct RadialGeometry {
    /// The plot's middle, the radius of its rim, where the most of its axis stands, and of its hole, where the least of
    /// it does: nought for a plot with none.
    let center: CGPoint
    let outer: CGFloat
    let inner: CGFloat
    /// The axis of values, from the middle out.
    let scale: ValueScale
    let count: Int
    let isBanded: Bool
    let isRound: Bool
    let metrics: PlotMetrics
    /// How far past the rim the places' names reach, the widest of them and its gap.
    let named: CGFloat
    private(set) var placeLabels: [PlacedWords] = []
    private(set) var valueLabels: [PlacedWords] = []

    /// The fewest places a web has corners for: with two, a ring from one to the other would be a line.
    static let fewestCorners = 3

    /// Whether its rings are straight from one spoke to the next: a web, where it has places enough for one.
    var isWeb: Bool { !isRound && count >= Self.fewestCorners }

    /// Lays a round plot out in a box: in the middle of it, as large as leaves room for the places' names about it, the
    /// widest of them at each side and a line of writing over it and under it. A name takes a quarter of the box's
    /// width at the most, cut short past it, and a name that would stand on one before it is left out.
    ///
    /// What is left of the radius decides how many values are marked. The rings stand half as far apart as the lines of
    /// a chart with axes do, and there are no fewer than four of them: a radius is short, and with few steps to it an
    /// axis ends far past its values. Where they stand nearer each other than a line of writing is tall, the value of
    /// every second is written, or of every third, counted in from the outermost.
    ///
    /// - Parameters:
    ///   - size: The box.
    ///   - words: What is written about the plot.
    ///   - metrics: The measures it is laid out by.
    ///   - hole: How much of its radius is cut out of its middle.
    ///   - scale: Makes the axis for about so many steps.
    ///   - write: A marked value as it is written.
    ///   - measure: How much room a name takes.
    init(
        size: CGSize,
        _ words: RadialWords,
        _ metrics: PlotMetrics,
        hole: Double,
        scale: (_ steps: Int) -> ValueScale,
        write: (ValueScale, Double) -> String,
        measure: (PlaceName) -> CGSize
    ) {
        let line = measure("0").height
        let names = words.places.map { name -> PlaceName in
            var short = name
            short.text = shortened(name.text, to: size.width / 4) { measure(PlaceName($0)).width } ?? ""
            return short
        }
        let sizes = names.map(measure)
        named = words.writesPlaces ? (sizes.map(\.width).max() ?? 0) + metrics.labelGap : 0
        let aside = words.writesPlaces ? named : metrics.reach
        let above = words.writesPlaces ? line + metrics.labelGap : metrics.reach
        outer = max(min(size.width / 2 - aside, size.height / 2 - above), 0)
        inner = outer * hole
        center = CGPoint(x: size.width / 2, y: size.height / 2)
        let steps =
            words.marks > 0
            ? words.marks : max(ValueScale.steps(along: outer - inner, apart: metrics.tickSpacing / 2), 4)
        self.scale = scale(steps)
        count = words.places.count
        isBanded = words.isBanded
        isRound = words.isRound
        self.metrics = metrics
        if words.writesPlaces {
            var kept: [CGRect] = []
            for (index, name) in names.enumerated() where !name.text.isEmpty {
                let box = nameBox(sizes[index], at: turn(index))
                if kept.contains(where: { $0.intersects(box) }) { continue }
                kept.append(box)
                placeLabels.append(PlacedWords(name, x: box.minX, y: box.minY))
            }
        }
        guard words.writesValues else { return }
        // The least of the axis is the plot's middle, or the edge of its hole: a point, with no ring to write at.
        // Beside a spoke a value is written a gap from it, clear of a mark that stands on the spoke at that value.
        let rings = self.scale.marks.filter { far($0) > inner }
        let apart = zip(rings, rings.dropFirst()).map { far($1) - far($0) }.min()
        let every = apart.map { $0 > 0 ? max(Int((line / $0).rounded(.up)), 1) : rings.count } ?? 1
        for (index, mark) in rings.enumerated() where (rings.count - 1 - index).isMultiple(of: every) {
            let name = PlaceName(write(self.scale, mark))
            let x = isBanded ? center.x - measure(name).width / 2 : center.x + metrics.labelGap
            valueLabels.append(PlacedWords(name, x: x, y: center.y - far(mark) - line / 2))
        }
    }

    /// Where a name is written for a place at a turn: a gap past the rim, on the side of the rim it stands at. Over the
    /// plot's middle it has its own middle over the rim's point, beside the plot it begins or ends there, and in
    /// between it is as far along as the turn is.
    private func nameBox(_ size: CGSize, at turn: CGFloat) -> CGRect {
        let at = center.out(outer + metrics.labelGap, at: turn)
        // One at the right of the plot, nought over and under it, minus one at its left; and the same down the plot.
        let (across, down) = (sin(turn.radians), -cos(turn.radians))
        return CGRect(
            origin: CGPoint(x: at.x - size.width * (1 - across) / 2, y: at.y - size.height * (1 - down) / 2),
            size: size
        )
    }

    /// How many degrees of the turn each place has.
    var step: CGFloat { wholeTurn / CGFloat(max(count, 1)) }

    /// The turn at which a place stands: on its spoke, or in the middle of its sector.
    func turn(_ index: Int) -> CGFloat { step * (CGFloat(index) + (isBanded ? 0.5 : 0)) }

    /// How far from the middle a value stands: no nearer than the hole and no further than the rim.
    func far(_ value: Double) -> CGFloat { inner + scale.share(value).clamped(to: 0...1) * (outer - inner) }

    /// How far from the middle a ring lies at a turn. On a web it is its own radius at each spoke, where its corners
    /// are, and nearer the middle between two spokes, where its line runs straight from one corner to the next.
    func ring(_ far: CGFloat, at turn: CGFloat) -> CGFloat {
        guard isWeb else { return far }
        let half = step / 2
        return far * cos(half.radians) / cos((turn.truncatingRemainder(dividingBy: step) - half).radians)
    }

    /// The place a point is at, or nil where it is at none: in the hole, past what the rim reaches, or in a plot with
    /// no places. It is the spoke nearest the point's turn, or the sector the point is in.
    func place(at point: CGPoint) -> Int? {
        let place = center.polar(of: point)
        guard count > 0, place.far >= ring(inner, at: place.turn),
            place.far <= ring(outer, at: place.turn) + metrics.reach
        else { return nil }
        let along = place.turn / step
        return isBanded ? min(Int(along), count - 1) : Int(along.rounded()) % count
    }

    /// How far out the heart of a place is: where one place is far enough from the next, and short of the rim.
    private var heart: CGFloat { inner + (outer - inner) * 0.62 }

    /// The middle of a place: where its box for a screen reader stands, and what its tooltip stands by.
    func heart(of index: Int) -> CGPoint { center.out(heart, at: turn(index)) }

    /// The box of a place: as large as it is far from one place to the next where their hearts are, and no smaller than
    /// a finger that feels for the place can find.
    func box(_ index: Int) -> CGRect {
        let apart = 2 * heart * sin(.pi / CGFloat(max(count, 2)))
        let side = max(min(apart, heart), 24)
        return CGRect(about: heart(of: index), size: CGSize(width: side, height: side))
    }
}

extension Sheet {
    /// The rings, the spokes and the places' names of a round plot. Every marked value has its ring but one at the
    /// plot's very middle, which is a point. With a hole the least of the axis has its ring at the hole's edge: what
    /// the bars start from.
    func frame(_ geometry: RadialGeometry, rings: Bool, spokes: Bool, _ look: ChartLook, _ writing: Writing) {
        let width = look.gridWidth
        let grid = look.tint(look.paint.grid)
        if width > 0 {
            for far in geometry.scale.marks.map(geometry.far) where rings && far > 0 {
                let ring = CGMutablePath()
                if geometry.isWeb {
                    ring.addLines(
                        between: (0..<geometry.count).map { geometry.center.out(far, at: geometry.step * CGFloat($0)) }
                    )
                    ring.closeSubpath()
                } else {
                    ring.addPath(.disc(geometry.center, radius: far))
                }
                stroke(ring, grid, width: width, join: .miter)
            }
            for index in 0..<(spokes ? geometry.count : 0) {
                let turn = geometry.step * CGFloat(index)
                line(
                    from: geometry.center.out(geometry.inner, at: turn),
                    to: geometry.center.out(geometry.outer, at: turn),
                    grid,
                    width: width
                )
            }
        }
        for words in geometry.placeLabels { write(words, look, writing, geometry.metrics) }
    }

    /// The marked values of a round plot, over the series, each at its ring, beside the first spoke or, where the
    /// plot's places have sectors, on the line between the last sector and the first. Each is written on a plate of the
    /// tooltip's fill, so that it reads on a bar of any colour and with a web's line under it.
    func values(_ geometry: RadialGeometry, _ look: ChartLook, _ writing: Writing) {
        for words in geometry.valueLabels {
            write(
                writing.words(words.name.text),
                onPlate: look.tint(look.paint.tooltipContainer),
                at: CGPoint(x: words.x.rounded(), y: words.y.rounded()),
                look.tint(look.paint.label)
            )
        }
    }
}
