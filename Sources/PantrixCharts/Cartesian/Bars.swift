import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// Which bar of a place's band each series of bars has: every stack one bar, and every series that is in no stack one
/// of its own, in the order the chart has them. A range drawn as bars and a waterfall are series of bars too.
struct BarSlots {
    enum Slot: Equatable {
        /// The bar at a place among a place's bars, counted from nought.
        case one(Int)
        /// All of a place's bars side by side: the bar of a series that stands behind the others.
        case whole
    }

    private var slots: [String: Slot] = [:]
    /// How many bars stand side by side at a place, none of them behind the others.
    private(set) var count = 0

    init(_ runs: [SeriesRun]) {
        var stacks: [Pile: Slot] = [:]
        func next() -> Slot {
            count += 1
            return .one(count - 1)
        }
        for run in runs where run.hasBars {
            let key = run.series.key
            if run.standsBehind {
                slots[key] = .whole
            } else if let pile = run.pile {
                let slot = stacks[pile] ?? next()
                stacks[pile] = slot
                slots[key] = slot
            } else {
                slots[key] = next()
            }
        }
    }

    /// The bar of a series, or nil for one that has no bars.
    subscript(series: String) -> Slot? { slots[series] }

    /// Which bar of a place's bars a series has, counted from nought, or nil for one that has none of its own.
    func place(of series: String) -> Int? {
        if case .one(let place) = slots[series] { place } else { nil }
    }
}

extension PlotGeometry {
    /// A bar at a place, between two levels of the axis.
    ///
    /// The bars of a place share the middle of its band, which keeps room for the next place at its sides. They stand a
    /// gap apart, and closer where they are thin. In a language read from the right the first bar is at the right. A
    /// level past an end of the axis stops at that end.
    ///
    /// A bar is laid on whole pixels, its sides and its ends: an edge between two pixels is a blurred edge, and of a
    /// bar a pixel wide nothing would be left.
    func bar(_ index: Int, _ slot: BarSlots.Slot, of count: Int, from: Double, to: Double) -> CGRect {
        let beside = CGFloat(max(count, 1))
        let wanted = beside * metrics.barMaxWidth + (beside - 1) * metrics.barGap
        let group = min(band * metrics.barBandShare, wanted)
        let gap = metrics.wholeBefore(min(metrics.barGap, group / beside * 0.25))
        let width = max(metrics.whole((group - gap * (beside - 1)) / beside), metrics.pixel)
        let across = beside * width + (beside - 1) * gap
        let first = metrics.whole(xs[index] - across / 2)
        let left: CGFloat =
            switch slot {
            case .whole: first
            case .one(let place) where isRightToLeft: first + across - CGFloat(place + 1) * width - CGFloat(place) * gap
            case .one(let place): first + CGFloat(place) * (width + gap)
            }
        let (start, end) = (metrics.whole(yWithin(from)), metrics.whole(yWithin(to)))
        return CGRect(
            left: left,
            top: min(start, end),
            right: left + (slot == .whole ? across : width),
            bottom: max(start, end)
        )
    }

    /// The bar of a series at a place, up or down to a level.
    ///
    /// The part of a stack that stands on another leaves the style's gap over it, and less where it is thin: a value
    /// shows, however small it is. It gives the gap up where it starts, so that the stack ends at what it comes to.
    func bar(_ levels: RunLevels, _ index: Int, _ slot: BarSlots.Slot, of count: Int, to: Double) -> CGRect {
        let from = levels.from[index]
        let bar = bar(index, slot, of: count, from: from, to: to)
        guard levels.run.pile != nil, from != 0 else { return bar }
        let gap = metrics.wholeBefore(min(metrics.stackGap, bar.height * 0.25))
        return CGRect(
            left: bar.minX,
            top: to >= from ? bar.minY : bar.minY + gap,
            right: bar.maxX,
            bottom: to >= from ? bar.maxY - gap : bar.maxY
        )
    }

    /// Whether two places of this plot may be drawn in the same column of pixels.
    var isCrowded: Bool { band * metrics.scale < 1.5 }
}

/// A bar as it stands in the plot.
private struct StandingBar {
    let index: Int
    let box: CGRect
    /// Whether it goes up from where it starts.
    let goesUp: Bool
    /// How round the corners of its end are.
    let radius: CGFloat

    init?(
        _ geometry: PlotGeometry,
        _ levels: RunLevels,
        _ index: Int,
        _ slot: BarSlots.Slot,
        of count: Int,
        floats: Bool
    ) {
        let from = levels.from[index]
        guard let to = levels.to[index], to != from || floats else { return nil }
        self.index = index
        goesUp = to > from
        var bar = geometry.bar(levels, index, slot, of: count, to: to)
        // A value that is not nought shows, however small it is beside the others: a bar is a pixel long at the least.
        let pixel = geometry.metrics.pixel
        if bar.height < pixel {
            bar = CGRect(x: bar.minX, y: goesUp ? bar.maxY - pixel : bar.minY, width: bar.width, height: pixel)
        }
        box = bar
        // The end of a stack is round, and what is in the middle of one is not. Two round ends share a bar's length
        // between them.
        let long = floats ? bar.height / 2 : bar.height
        radius = levels.isOuter(index) ? min(geometry.metrics.barRadius, bar.width / 2, long) : 0
    }

    func shape(bothEnds: Bool) -> CGPath {
        .bar(box, top: goesUp || bothEnds ? radius : 0, foot: goesUp && !bothEnds ? 0 : radius)
    }
}

extension CGPath {
    /// A box with corners of a radius at its top and of another at its foot.
    static func bar(_ box: CGRect, top: CGFloat, foot: CGFloat) -> CGPath {
        if top == foot { return .rounded(box, radius: top) }
        let path = CGMutablePath()
        path.move(to: CGPoint(x: box.minX, y: box.maxY - foot))
        path.addLine(to: CGPoint(x: box.minX, y: box.minY + top))
        func corner(_ corner: CGPoint, _ end: CGPoint, _ radius: CGFloat) {
            if radius > 0 {
                path.addArc(tangent1End: corner, tangent2End: end, radius: radius)
            } else {
                path.addLine(to: corner)
            }
        }
        corner(CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.maxX, y: box.minY), top)
        corner(CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.maxX, y: box.maxY), top)
        corner(CGPoint(x: box.maxX, y: box.maxY), CGPoint(x: box.minX, y: box.maxY), foot)
        corner(CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.minX, y: box.minY), foot)
        path.closeSubpath()
        return path
    }
}

extension Sheet {
    /// The bars of a series: at each place it has a value, from the level it starts from to the level it reaches.
    ///
    /// Where several places share a column of pixels, the bars that lie whole under others are left out: the picture is
    /// the one it would be with them.
    ///
    /// - Parameters:
    ///   - geometry: Where the plot is.
    ///   - levels: The series.
    ///   - slots: The bars of a place.
    ///   - floats: Whether a bar stands on nothing, as the bars of a range do: both of its ends are round, and it is
    ///     drawn where it starts and ends at the same level too.
    ///   - texture: What the bars are cut with.
    ///   - isAlike: Whether they are all of one colour.
    ///   - tint: The colour at a place.
    func bars(
        _ geometry: PlotGeometry,
        _ levels: RunLevels,
        _ slots: BarSlots,
        floats: Bool = false,
        texture: Texture = .none,
        isAlike: Bool = true,
        tint: (Int) -> Tint
    ) {
        guard let slot = slots[levels.run.series.key] else { return }
        var bars = geometry.inSight.compactMap { index in
            StandingBar(geometry, levels, index, slot, of: slots.count, floats: floats)
        }
        if geometry.isCrowded {
            let marks = bars.map { bar in
                // The corners let what is under them show, a pixel of soft edge with them.
                let corners = bar.radius.rounded(.up)
                return ColumnMark(
                    index: bar.index,
                    box: bar.box,
                    hides: tint(bar.index).alpha == 1,
                    roundTop: bar.goesUp || floats ? corners : 0,
                    roundFoot: bar.goesUp && !floats ? 0 : corners
                )
            }
            let seen = Set(ColumnMark.seen(marks, isAlike: isAlike))
            bars = bars.filter { seen.contains($0.index) }
        }
        for bar in bars {
            let shape = bar.shape(bothEnds: floats)
            fill(shape, tint(bar.index))
            pattern(texture.at(bar.index), over: shape, in: texture.ink)
        }
    }
}

/// The mark of a value where a chart has more places than its plot has columns of pixels, and several of them are drawn
/// in one column: a bar, a step, a candle.
struct ColumnMark {
    let index: Int
    /// All that is drawn of it: two that start at the same pixel and are as wide lie on each other.
    let box: CGRect
    /// Whether nothing shows through it: one of a colour that is not whole hides nothing.
    let hides: Bool
    /// How far in from its top and its foot its corners are round: what is under it shows at them.
    var roundTop: CGFloat = 0
    var roundFoot: CGFloat = 0

    /// The places whose marks are seen, of marks that are drawn one after the other, the later over the earlier: all
    /// but those that lie whole under what is drawn after them. Marks that are alike leave the same picture in whatever
    /// order they are drawn: the longest of a column stands for all that it covers.
    static func seen(_ marks: [ColumnMark], isAlike: Bool) -> [Int] {
        var (seen, from) = ([Int](), 0)
        while from < marks.count {
            var to = from + 1
            while to < marks.count, marks[to].box.minX == marks[from].box.minX,
                marks[to].box.width == marks[from].box.width
            {
                to += 1
            }
            let column = marks[from..<to]
            let order = isAlike ? column.sorted { $0.box.height > $1.box.height } : column.reversed()
            var (covered, kept) = ([ClosedRange<CGFloat>](), [Int]())
            for mark in order {
                if covered.contains(where: { mark.box.minY >= $0.lowerBound && mark.box.maxY <= $0.upperBound }) {
                    continue
                }
                kept.append(mark.index)
                let (top, foot) = (mark.box.minY + mark.roundTop, mark.box.maxY - mark.roundFoot)
                guard mark.hides, foot > top else { continue }
                let touched = covered.filter { $0.lowerBound <= foot && $0.upperBound >= top }
                covered.removeAll { $0.lowerBound <= foot && $0.upperBound >= top }
                covered.append(
                    min(
                        top,
                        touched.map(\.lowerBound).min() ?? top
                    )...max(foot, touched.map(\.upperBound).max() ?? foot)
                )
            }
            seen += kept.sorted()
            from = to
        }
        return seen
    }
}

// MARK: Waterfalls

extension Sheet {
    /// A waterfall: the lines that lead from the end of each bar to where the next begins, where the series has them,
    /// and over them its bars.
    func waterfall(_ geometry: PlotGeometry, _ levels: RunLevels, _ slots: BarSlots, connects: Bool, _ look: ChartLook)
    {
        let width = look.gridWidth
        if connects, width > 0, let slot = slots[levels.run.series.key] {
            for (from, to) in geometry.connectors(levels, slot, of: slots.count) {
                let level = geometry.metrics.crisp(from.y, width: width)
                line(
                    from: CGPoint(x: from.x, y: level),
                    to: CGPoint(x: to.x, y: level),
                    look.tint(look.paint.axis),
                    width: width
                )
            }
        }
        let texture = Texture(ink: look.tint(look.paint.ground)) { levels.falls($0) ? look.fallingPattern : .none }
        bars(geometry, levels, slots, texture: texture, isAlike: false) {
            look.tint(look.paint.color(of: levels, at: $0))
        }
    }
}

extension PlotGeometry {
    /// The lines between the bars of a waterfall: each from the side of a bar that faces the next bar to the side of
    /// that bar which faces it, at the level the first has reached.
    ///
    /// Only a bar that is drawn has a line to it or from it: a step of nothing is passed over. No line leads to a total
    /// that names its own value, since the count does not go on to it; one leads on from it. Bars that stand in one
    /// column of pixels have none between them.
    func connectors(_ levels: RunLevels, _ slot: BarSlots.Slot, of count: Int) -> [(CGPoint, CGPoint)] {
        func isDrawn(_ index: Int) -> Bool { levels.to[index].map { $0 != levels.from[index] } ?? false }
        let sight = inSight
        let before = (0..<sight.lowerBound).last(where: isDrawn)
        let after = xs.indices.dropFirst(sight.upperBound).first(where: { index in isDrawn(index) })
        let drawn = [before].compactMap(\.self) + sight.filter(isDrawn) + [after].compactMap(\.self)
        return zip(drawn, drawn.dropFirst()).compactMap { one, next in
            guard levels.run.tallies?[next] != .reset, let reached = levels.to[one], let toNext = levels.to[next] else {
                return nil
            }
            let first = bar(one, slot, of: count, from: levels.from[one], to: reached)
            let second = bar(next, slot, of: count, from: levels.from[next], to: toNext)
            let level = yWithin(reached)
            let from = isRightToLeft ? first.minX : first.maxX
            let to = isRightToLeft ? second.maxX : second.minX
            guard isRightToLeft ? from > to : from < to else { return nil }
            return (CGPoint(x: from, y: level), CGPoint(x: to, y: level))
        }
    }
}

// MARK: Candles

/// A candle as it is laid out, on whole pixels.
struct Candle {
    /// From its opening to its close, as wide as a bar of its place, and a pixel tall at the least.
    let body: CGRect
    /// Where its wick ends at the highest and at the lowest.
    let top: CGFloat
    let foot: CGFloat
    let opens: CGFloat
    let closes: CGFloat
}

extension PlotGeometry {
    func candle(_ index: Int, _ slot: BarSlots.Slot, of count: Int, _ levels: RunLevels, close: Double) -> Candle {
        let open = levels.from[index]
        var body = bar(index, slot, of: count, from: open, to: close)
        body.size.height = max(body.height, metrics.pixel)
        return Candle(
            body: body,
            top: min(metrics.whole(yWithin(levels.run.highs?[index] ?? close)), body.minY),
            foot: max(metrics.whole(yWithin(levels.run.lows?[index] ?? close)), body.maxY),
            opens: metrics.whole(yWithin(open)),
            closes: metrics.whole(yWithin(close))
        )
    }
}

extension Sheet {
    /// A series of candles: at each place that has one, its wick and over it its body, or the line and the two ticks of
    /// an OHLC bar. The body of a rising candle of a hollow series is its outline.
    ///
    /// Where several places share a column of pixels, the candles that lie whole under those after them are left out.
    func candles(
        _ geometry: PlotGeometry,
        _ levels: RunLevels,
        _ slots: BarSlots,
        _ kind: PantrixCandleKind,
        isHollow: Bool,
        _ look: ChartLook
    ) {
        guard let slot = slots[levels.run.series.key] else { return }
        var candles = geometry.inSight.compactMap { index in
            levels.to[index].map { (index, geometry.candle(index, slot, of: slots.count, levels, close: $0)) }
        }
        func tint(_ index: Int) -> Tint { look.tint(look.paint.color(of: levels, at: index)) }
        let thin = kind == .candle ? look.gridWidth : look.lineWidth
        if geometry.isCrowded, candles.allSatisfy({ $0.1.body.width <= thin }) {
            let marks = candles.map { index, candle in
                // The ticks of an OHLC bar reach half the line past its ends where it opened or closed there.
                let top = min(candle.top, min(candle.opens, candle.closes) - thin / 2)
                let foot = max(candle.foot, max(candle.opens, candle.closes) + thin / 2)
                return ColumnMark(
                    index: index,
                    box: CGRect(left: candle.body.minX, top: top, right: candle.body.maxX, bottom: foot),
                    hides: tint(index).alpha == 1,
                    roundTop: thin / 2,
                    roundFoot: thin / 2
                )
            }
            let seen = Set(ColumnMark.seen(marks, isAlike: false))
            candles = candles.filter { seen.contains($0.0) }
        }
        for (index, candle) in candles {
            switch kind {
            case .candle:
                draw(
                    candle,
                    tint(index),
                    thin: thin,
                    isHollow: isHollow && levels.to[index] ?? 0 > levels.from[index],
                    pattern: levels.falls(index) ? look.fallingPattern : .none,
                    ground: look.tint(look.paint.ground),
                    geometry.metrics
                )
            case .ohlc:
                drawOHLC(candle, tint(index), width: thin, isRightToLeft: geometry.isRightToLeft, geometry.metrics)
            }
        }
    }

    private func draw(
        _ candle: Candle,
        _ tint: Tint,
        thin: CGFloat,
        isHollow: Bool,
        pattern: PantrixChartPattern,
        ground: Tint,
        _ metrics: PlotMetrics
    ) {
        let edge = max(thin, metrics.pixel)
        var body = candle.body
        // One thinner than the wick, a candle that closed where it opened, is a line across as thick as the wick.
        if body.height < edge {
            body = CGRect(x: body.minX, y: metrics.whole(body.midY - edge / 2), width: body.width, height: edge)
        }
        let isOutline = isHollow && body.width > edge * 2 && body.height > edge * 2
        if thin > 0 {
            let x = metrics.crisp(body.midX, width: thin)
            let stretches =
                isOutline ? [(candle.top, body.minY), (body.maxY, candle.foot)] : [(candle.top, candle.foot)]
            for (top, foot) in stretches {
                line(from: CGPoint(x: x, y: top), to: CGPoint(x: x, y: foot), tint, width: thin)
            }
        }
        if isOutline {
            let within = CGPath(rect: body.insetBy(dx: edge / 2, dy: edge / 2), transform: nil)
            stroke(within, tint, width: edge, cap: .butt, join: .miter)
        } else {
            fill(body, tint)
            self.pattern(pattern, over: body, in: ground)
        }
    }

    /// An OHLC bar: a line from the highest to the lowest, a tick at the opening on the side lines come from, and a
    /// tick at the close on the side they go to.
    private func drawOHLC(_ candle: Candle, _ tint: Tint, width: CGFloat, isRightToLeft: Bool, _ metrics: PlotMetrics) {
        guard width > 0 else { return }
        let x = metrics.crisp(candle.body.midX, width: width)
        let (before, after) =
            isRightToLeft ? (candle.body.maxX, candle.body.minX) : (candle.body.minX, candle.body.maxX)
        let (opens, closes) = (metrics.crisp(candle.opens, width: width), metrics.crisp(candle.closes, width: width))
        line(from: CGPoint(x: x, y: candle.top), to: CGPoint(x: x, y: candle.foot), tint, width: width)
        line(from: CGPoint(x: before, y: opens), to: CGPoint(x: x, y: opens), tint, width: width)
        line(from: CGPoint(x: x, y: closes), to: CGPoint(x: after, y: closes), tint, width: width)
    }
}
