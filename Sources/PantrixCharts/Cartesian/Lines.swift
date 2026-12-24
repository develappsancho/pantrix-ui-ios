import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// How much of a series' colour the texture over its tint is drawn in: a tint is too light for grooves in what the
/// chart stands on to show, and is hatched in its colour instead.
let hatch = 0.5

extension Sheet {
    /// A series of a line: the room under it where that is filled, the line through its points, cut or joined where a
    /// value is missing, and the marks on its points.
    ///
    /// Only the points in sight are drawn. Where they are more than the chart's decimation lets be, the line goes
    /// through those of them the decimation keeps, straight from one to the next, and the points have no marks.
    ///
    /// - Parameters:
    ///   - geometry: Where the plot is.
    ///   - levels: The series.
    ///   - series: How it is drawn.
    ///   - floor: How the line of the series it stands on is drawn, for a series of a stack: the two meet with no gap
    ///     and no overlap.
    ///   - look: How the chart is drawn.
    func line(
        _ geometry: PlotGeometry,
        _ levels: RunLevels,
        _ series: LineLook,
        floor: PantrixChartCurve?,
        _ look: ChartLook
    ) {
        struct Stood {
            let index: Int
            let top: CGPoint
            let foot: CGPoint
        }
        let run = levels.run
        let tint = look.tint(look.paint.color(run.place, own: run.series.color))
        let stood = geometry.inSight.map { index in
            geometry.point(index, levels.to[index]).map {
                Stood(index: index, top: $0, foot: CGPoint(x: $0.x, y: geometry.yWithin(levels.from[index])))
            }
        }
        let (width, mark) = (look.lineWidth, look.markerSize)
        let isDense = look.decimation?.thins(stood.count, width: geometry.plot.width) ?? false
        let dash = look.dash(of: run)
        let isStacked = run.series.stack != nil
        for all in stretches(of: stood, connects: series.missing == .connect) {
            let stretch = look.decimation?.thinned(all, width: geometry.plot.width) { $0.top } ?? all
            let curve = isDense ? .linear : series.curve
            let under = isDense ? .linear : floor ?? series.curve
            let tops = stretch.map(\.top)
            // A point with none before it and none after: a line through it would be nothing at all.
            guard stretch.count > 1 else {
                fill(PantrixChartMarker.circle.path(about: tops[0], size: mark), tint)
                continue
            }
            if series.fill != .none {
                let feet =
                    isStacked
                    ? stretch.map(\.foot)
                    : [CGPoint(x: tops[0].x, y: geometry.base), CGPoint(x: tops[tops.count - 1].x, y: geometry.base)]
                let traced = CGMutablePath()
                if isStacked {
                    traced.trace(between: tops, feet, curve, under)
                } else {
                    traced.traceArea(tops, curve, base: geometry.base)
                }
                let area = (isDense ? denseRoom(tops, feet, width: width) : nil) ?? traced
                fill(area, geometry.areaFill(levels, all[0].index, series, tint, look))
                pattern(look.pattern(of: run), over: area, in: tint.opacity(hatch))
            }
            trace(tops, curve, tint, width: width, dash: dash, isDense: isDense)
        }
        let marker = look.marker(of: run)
        if marker != .none, !isDense {
            for point in stood.compactMap(\.self) { fill(marker.path(about: point.top, size: mark), tint) }
        }
    }

    /// A range drawn as a band from place to place, between the line through the values it reaches and the line through
    /// those it starts from, with the two lines and their marks as the series says.
    func band(_ geometry: PlotGeometry, _ levels: RunLevels, _ series: RangeLook, _ look: ChartLook) {
        let run = levels.run
        let tint = look.tint(look.paint.color(run.place, own: run.series.color))
        let (width, plot) = (look.lineWidth, geometry.plot.width)
        let (dash, marker, pattern) = (look.dash(of: run), look.marker(of: run), look.pattern(of: run))
        let ends = geometry.inSight.map { index in
            geometry.point(index, levels.to[index]).map { ($0, CGPoint(x: $0.x, y: geometry.y(levels.from[index]))) }
        }
        let isDense = look.decimation?.thins(ends.count, width: plot) ?? false
        for all in stretches(of: ends, connects: false) {
            var stretch = all
            if let decimation = look.decimation, decimation.thins(all.count, width: plot) {
                // The places kept of the one line, and those kept of the other.
                let places = Array(all.indices)
                let kept =
                    decimation.thinned(places, width: plot) { all[$0].0 }
                    + decimation.thinned(places, width: plot) { all[$0].1 }
                stretch = Set(kept).sorted().map { all[$0] }
            }
            let (reached, started) = (stretch.map(\.0), stretch.map(\.1))
            if stretch.count > 1 {
                let curve = isDense ? .linear : series.curve
                let traced = CGMutablePath()
                traced.trace(between: reached, started, curve, curve)
                let area = (isDense ? denseRoom(reached, started, width: width) : nil) ?? traced
                fill(area, tint.opacity(series.opacity))
                self.pattern(pattern, over: area, in: tint.opacity(hatch))
                if series.hasLines {
                    for line in [reached, started] {
                        trace(line, curve, tint, width: width, dash: dash, isDense: isDense)
                    }
                }
            } else {
                // A band through one place would be nothing at all: it is a line from the one value to the other.
                line(
                    from: started[0],
                    to: reached[0],
                    series.hasLines ? tint : tint.opacity(series.opacity),
                    width: width,
                    cap: .round,
                    dash: series.hasLines ? dash.lengths(for: width) : []
                )
            }
            if marker != .none, !isDense {
                for point in reached + started { fill(marker.path(about: point, size: look.markerSize), tint) }
            }
        }
    }
}

extension PlotGeometry {
    /// What the room under a stretch of a line is filled with: a tint of its colour, or its colour fading from the
    /// height of the point of the stretch that is furthest from what it stands on to the lowest of what it stands on,
    /// or the highest where the point is under it.
    ///
    /// It goes by all of the stretch, the places out of view too: a chart that is looked at closer and moved along has
    /// the same colours at the same heights all the way. It is mirrored past nought for a line that crosses it.
    fileprivate func areaFill(_ levels: RunLevels, _ index: Int, _ series: LineLook, _ tint: Tint, _ look: ChartLook)
        -> Fill
    {
        guard series.fill == .gradient else { return .tint(tint.opacity(fillTint)) }
        var stretch = index..<index
        let connects = series.missing == .connect
        if connects {
            stretch = levels.to.indices
        } else {
            var (first, last) = (index, index)
            while first > 0, levels.to[first - 1] != nil { first -= 1 }
            while last + 1 < levels.to.count, levels.to[last + 1] != nil { last += 1 }
            stretch = first..<(last + 1)
        }
        let places = stretch.filter { levels.to[$0] != nil }
        func reach(_ index: Int) -> Double { abs((levels.to[index] ?? 0) - levels.from[index]) }
        var furthest = places.first ?? index
        for place in places where reach(place) > reach(furthest) { furthest = place }
        let strong = y(levels.to[furthest] ?? 0)
        let goesUp = strong <= yWithin(levels.from[furthest])
        let feet = places.map { levels.from[$0] }
        let gone = yWithin((goesUp ? feet.min() : feet.max()) ?? 0)
        let full = tint.opacity(Double(look.style.areaOpacity ?? 0.32))
        let none = tint.opacity(0)
        guard strong != gone else { return .tint(full) }
        var stops: [(at: CGFloat, tint: Tint)] = [(0, full), (1, none)]
        var end = gone
        if levels.run.series.stack == nil {
            // As far past what it stands on as before it, the other way about.
            stops = [(0, full), (0.5, none), (1, full)]
            end = gone + (gone - strong)
        }
        return .gradient(from: CGPoint(x: 0, y: strong), to: CGPoint(x: 0, y: end), stops: stops)
    }
}
