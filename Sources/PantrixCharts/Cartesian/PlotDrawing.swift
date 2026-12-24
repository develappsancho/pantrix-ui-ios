import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// The place that is pointed at, as the plot marks it.
struct Pointed: Equatable {
    /// The place, counted from nought.
    let index: Int
    /// The key of the one series that is pointed at there, or nil for every series.
    let series: String?
    /// Whether a line is drawn through the plot at the place.
    let hasCrosshair: Bool
}

/// A chart's values as they are drawn at a moment: on their way where they are changing.
struct Moment {
    /// How much of the plot is drawn, from where the places start: nought to one, as the chart comes in.
    var shown = 1.0
    /// The series with the values they have at the moment, or nil where none is on its way.
    var runs: [SeriesRun]?
}

extension Sheet {
    /// Everything a chart's plot draws: the grid, the axes and what is written beside them, and in the plot the series,
    /// the marks and the place that is pointed at. On a screen and, with no place pointed at, in a file the chart is
    /// exported as.
    func draw(
        _ chart: ChartParts,
        _ geometry: PlotGeometry,
        _ writing: Writing,
        _ moment: Moment = Moment(),
        pointed: Pointed? = nil,
        saysNoData: Bool = true
    ) {
        let look = chart.look
        inFrame(of: geometry) { frameLines(geometry, chart.lines, look) }
        frameWords(geometry, look, writing)
        inFrame(of: geometry) {
            guard geometry.isWindowed else { return plot(chart, geometry, writing, moment, pointed) }
            // A part of the places is in view: what stands before it and after it is cut at the plot's sides, and
            // nothing else of the box is.
            let box = geometry.fromScreen(bounds)
            clipped(to: CGRect(x: geometry.plot.minX, y: box.minY, width: geometry.plot.width, height: box.height)) {
                plot(chart, geometry, writing, moment, pointed)
            }
        }
        if chart.isEmpty, saysNoData {
            writeNoData(
                writing.words(chart.reading.noData),
                about: geometry.onScreen.center,
                look.tint(look.paint.label)
            )
        }
    }

    private func plot(
        _ chart: ChartParts,
        _ geometry: PlotGeometry,
        _ writing: Writing,
        _ moment: Moment,
        _ pointed: Pointed?
    ) {
        let look = chart.look
        let stand = moment.runs.map { Stand($0, isPercent: chart.isPercent) } ?? chart.stand
        let marks = chart.marks.compactMap { geometry.lay($0, chart.model) }
        self.marks(marks, inFront: false, geometry, look)
        if let pointed { pointedBand(geometry, pointed, look) }
        asFarAsShown(geometry, look, moment.shown) { series(geometry, stand, look) }
        self.marks(marks, inFront: true, geometry, look)
        words(of: marks, geometry, look, writing)
        if chart.isLabelled {
            asFarAsShown(geometry, look, moment.shown) {
                var pen = LabelPen(self, geometry, look, writing, LabelsKeepOff(geometry, marks, look, writing))
                pen.write(stand, of: chart.shown, chart.labelWords)
            }
        }
        if let pointed { self.pointed(geometry, stand, pointed, look) }
    }

    /// The bars behind the others first, and each series after those before it: what is later is on top.
    private func series(_ geometry: PlotGeometry, _ stand: Stand, _ look: ChartLook) {
        let levels = stand.levels
        let order =
            levels.indices.filter { levels[$0].run.standsBehind }
            + levels.indices.filter { !levels[$0].run.standsBehind }
        for place in order {
            let one = levels[place]
            let own = geometry.read(by: one.run.series.axis)
            func color() -> Tint { look.tint(look.paint.color(one.run.place, own: one.run.series.color)) }
            switch one.run.drawing {
            case .line(let series):
                // How the line is drawn that the series stands on: that of the series of its stack drawn before it,
                // straight where that is no line.
                let under = one.run.pile.flatMap { pile in levels[..<place].last { $0.run.pile == pile } }
                let floor = under.map { under in
                    if case .line(let look) = under.run.drawing { look.curve } else { PantrixChartCurve.linear }
                }
                line(own, one, series, floor: floor, look)
            case .bar:
                let tint = color()
                bars(own, one, stand.slots, texture: .all(look.pattern(of: one.run), in: look.tint(look.paint.ground)))
                { _ in tint }
            case .range(let series):
                if series.kind == .bar {
                    let tint = color()
                    let texture = Texture.all(look.pattern(of: one.run), in: look.tint(look.paint.ground))
                    bars(own, one, stand.slots, floats: true, texture: texture) { _ in tint }
                } else {
                    band(own, one, series, look)
                }
            case .waterfall(let connects): waterfall(own, one, stand.slots, connects: connects, look)
            case .candles(let kind, let isHollow): candles(own, one, stand.slots, kind, isHollow: isHollow, look)
            }
        }
    }

    /// Draws in as much of the plot as has come in. What is drawn on a point reaches past the plot, and is cut only by
    /// how much of the chart has come in.
    private func asFarAsShown(_ geometry: PlotGeometry, _ look: ChartLook, _ shown: Double, _ draw: () -> Void) {
        guard shown > 0, !geometry.xs.isEmpty else { return }
        let (plot, reach) = (geometry.plot, look.selectedMarkerSize)
        let across = (plot.width + reach * 2) * shown
        let box = geometry.fromScreen(bounds)
        let start = geometry.isRightToLeft ? plot.maxX + reach - across : plot.minX - reach
        clipped(to: CGRect(x: start, y: box.minY, width: across, height: box.height), draw)
    }

    // MARK: The frame

    /// The lines of the frame: the grid, and over it the lines along the axes. The line of the values stands at the
    /// side they are written at: in a turned plot, under it, which is the far end of its places.
    func frameLines(_ geometry: PlotGeometry, _ lines: PlotLines, _ look: ChartLook) {
        let (plot, width) = (geometry.plot, look.gridWidth)
        guard width > 0 else { return }
        let grid = look.tint(look.paint.grid)
        let axis = look.tint(look.paint.axis)
        let dash = look.style.gridDash.map { [$0.dash, $0.gap] } ?? []
        func across(_ level: CGFloat, _ tint: Tint, _ dash: [CGFloat] = []) {
            let y = geometry.metrics.crisp(level, width: width)
            line(from: CGPoint(x: plot.minX, y: y), to: CGPoint(x: plot.maxX, y: y), tint, width: width, dash: dash)
        }
        func up(_ place: CGFloat, _ tint: Tint, _ dash: [CGFloat] = []) {
            let x = geometry.metrics.crisp(place, width: width)
            line(from: CGPoint(x: x, y: plot.minY), to: CGPoint(x: x, y: plot.maxY), tint, width: width, dash: dash)
        }
        let second = geometry.second == nil ? nil : geometry.read(by: .second)
        if lines.valueGrid { for mark in geometry.scale.marks { across(geometry.y(mark), grid, dash) } }
        if lines.secondGrid, let second { for mark in second.scale.marks { across(second.y(mark), grid, dash) } }
        if lines.placeGrid { for mark in geometry.placeMarks { up(mark, grid, dash) } }
        if lines.placeLine { across(plot.maxY, axis) }
        let isFar = geometry.isRightToLeft != (geometry.turn != nil)
        if lines.valueLine { up(isFar ? plot.maxX : plot.minX, axis) }
        if lines.secondLine { up(isFar ? plot.minX : plot.maxX, axis) }
        // An axis with values on both sides of nought has a line at nought, where its bars and filled areas stand.
        for own in [geometry, second].compactMap(\.self) where own.scale.least < 0 && own.scale.most > 0 {
            across(own.base, axis)
        }
    }

    /// What is written beside the axes: the places, the marked values and the titles, where they stand on the screen.
    func frameWords(_ geometry: PlotGeometry, _ look: ChartLook, _ writing: Writing) {
        let ink = look.tint(look.paint.label)
        let along =
            geometry.valueLabels + geometry.secondLabels + geometry.placeLabels
            + [geometry.placeTitle].compactMap(\.self)
        for words in along { write(words, look, writing, geometry.metrics) }
        for title in [geometry.valueTitle, geometry.secondTitle].compactMap(\.self) {
            // Turned a quarter to read up the side: about the middle of the box it has there.
            let laid = writing.words(title.name.text)
            let middle = CGPoint(x: title.x + laid.size.height / 2, y: title.y + laid.size.width / 2)
            turned(by: -90, about: middle) {
                write(laid, at: CGPoint(x: middle.x - laid.size.width / 2, y: middle.y - laid.size.height / 2), ink)
            }
        }
    }

    /// A name where it stands, each of its lines with its middle under the middle of the widest.
    func write(_ words: PlacedWords, _ look: ChartLook, _ writing: Writing, _ metrics: PlotMetrics) {
        let ink = look.tint(words.name.color ?? look.paint.label)
        let lines = writing.lines(words.name)
        let size = writing.size(words.name)
        turned(by: words.turn, about: CGPoint(x: words.x, y: words.y)) {
            var corner = words.corner(of: size)
            if words.turn == 0 { corner.x = metrics.whole(corner.x) }
            for line in lines {
                write(
                    line,
                    at: CGPoint(x: corner.x + metrics.whole((size.width - line.size.width) / 2), y: corner.y),
                    ink
                )
                corner.y += line.size.height
            }
        }
    }

    // MARK: The place that is pointed at

    /// How much of a series' colour the ring around the value that is pointed at has.
    private static let ring = 0.24

    /// Behind the series: the band of the place that is pointed at, shaded, in a chart whose places have bands.
    private func pointedBand(_ geometry: PlotGeometry, _ pointed: Pointed, _ look: ChartLook) {
        guard pointed.hasCrosshair, geometry.isBanded, geometry.xs.indices.contains(pointed.index) else { return }
        fill(geometry.bandBox(pointed.index), look.tint(look.paint.crosshair).opacity(0.16))
    }

    /// Over the series, the place that is pointed at: the line through it where its places are points, and on each of
    /// its values that is pointed at a larger mark with a soft ring around it, at both ends of a band. A bar that is
    /// pointed at by itself has the ring around it.
    private func pointed(_ geometry: PlotGeometry, _ stand: Stand, _ pointed: Pointed, _ look: ChartLook) {
        let index = pointed.index
        guard geometry.xs.indices.contains(index) else { return }
        let width = look.gridWidth
        if pointed.hasCrosshair, width > 0, !geometry.isBanded {
            let x = geometry.metrics.crisp(geometry.xs[index], width: width)
            line(
                from: CGPoint(x: x, y: geometry.plot.minY),
                to: CGPoint(x: x, y: geometry.plot.maxY),
                look.tint(look.paint.crosshair),
                width: width
            )
        }
        let mark = look.selectedMarkerSize
        for levels in stand.levels where pointed.series == nil || levels.run.series.key == pointed.series {
            guard let to = levels.to[index] else { continue }
            let run = levels.run
            // Where the value stands goes by the axis its series is read by.
            let own = geometry.read(by: run.series.axis)
            guard let slot = stand.slots[run.series.key] else {
                let tint = look.tint(look.paint.color(run.place, own: run.series.color))
                for value in [to] + (run.bases == nil ? [] : [levels.from[index]]) {
                    let point = CGPoint(x: own.xs[index], y: own.y(value))
                    fill(PantrixChartMarker.circle.path(about: point, size: mark * 2), tint.opacity(Self.ring))
                    fill(look.marker(of: run).path(about: point, size: mark), tint)
                }
                continue
            }
            // Every bar of a place that is pointed at stands in its shaded band; one that is pointed at by itself is
            // told from its neighbours by a ring.
            guard pointed.series != nil else { continue }
            let bar = own.bar(index, slot, of: stand.slots.count, from: levels.from[index], to: to)
            var kept = bar.insetBy(dx: -mark / 2, dy: -mark / 2)
            let around = kept
            // A bar that stands on nought stands on the axis: its ring stops there, and the places' names under it stay
            // clear.
            if levels.from[index] == 0 {
                kept =
                    to >= 0
                    ? CGRect(left: around.minX, top: around.minY, right: around.maxX, bottom: bar.maxY)
                    : CGRect(left: around.minX, top: bar.minY, right: around.maxX, bottom: around.maxY)
            }
            clipped(to: kept) {
                fill(around, radius: mark / 2, look.tint(look.paint.color(of: levels, at: index)).opacity(Self.ring))
            }
        }
    }
}
