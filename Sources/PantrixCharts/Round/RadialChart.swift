import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A round plot as its series are drawn in it at a moment.
struct RadialDrawn {
    let geometry: RadialGeometry
    /// The series with the values they have now, on their way or arrived, as they stand.
    let stand: Stand
    let pointed: Pointed?
    let look: ChartLook
    /// How much of the chart has come in: nought to one.
    let shown: Double

    /// How far from the plot's middle a value is drawn now: as far as it stands, by as much as the chart has come in
    /// from the edge of its hole.
    func far(_ value: Double) -> CGFloat { geometry.inner + (geometry.far(value) - geometry.inner) * shown }

    func color(_ run: SeriesRun) -> Tint { look.tint(look.paint.color(run.place, own: run.series.color)) }
}

/// A round chart with places, as it lies in its box: a radar's webs, a polar chart's bars.
struct RadialMarks: Marks {
    let chart: ChartParts
    let geometry: RadialGeometry
    let size: CGSize
    let writing: Writing
    /// Whether the series of a place are pointed at together, and whether the place is marked.
    let isShared: Bool
    let hasCrosshair: Bool
    /// Draws the chart's series.
    let series: (Sheet, RadialDrawn) -> Void

    var look: ChartLook { chart.look }
    var isEmpty: Bool { chart.isEmpty }
    var hasKeys: Bool { geometry.count > 0 }
    var center: CGPoint { geometry.center }

    private func selection(_ index: Int, _ series: String?) -> PantrixChartSelection {
        PantrixChartSelection(x: chart.model.places[index], series: isShared ? nil : series)
    }

    var stops: [MarkStop] {
        guard geometry.count <= mostStops else { return [] }
        return (0..<geometry.count).map { index in
            MarkStop(
                id: "Point_\(index + 1)",
                box: geometry.box(index),
                said: chart.said(at: index),
                selection: PantrixChartSelection(x: chart.model.places[index])
            )
        }
    }

    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection? {
        geometry.place(at: place).map { selection($0, nearest($0, place)) }
    }

    /// The series whose value at a place is drawn nearest a point. A corner of a web is as far as it is nearer the
    /// middle or further from it than the point; a bar is no way at all from a point that is on it, and as far as its
    /// nearer end from one that is in its part of the sector. Of two that are as near, it is the one drawn later, which
    /// is on top.
    func nearest(_ index: Int, _ point: CGPoint) -> String? {
        let place = geometry.center.polar(of: point)
        var nearest: (key: String, way: CGFloat)?
        for levels in chart.stand.levels.reversed() {
            guard let to = levels.to[index] else { continue }
            let key = levels.run.series.key
            var way = abs(geometry.far(to) - place.far)
            if let slot = chart.stand.slots.place(of: key) {
                // The bars of a place share its sector, each a part of its sweep: a bar in another part is a turn away.
                let part = geometry.step / CGFloat(chart.stand.slots.count)
                let ends = [levels.from[index], to].map { geometry.ring(geometry.far($0), at: place.turn) }
                let isInItsPart = Int((place.turn - geometry.step * CGFloat(index)) / part) == slot
                way =
                    max((ends.min() ?? 0) - place.far, place.far - (ends.max() ?? 0), 0)
                    + (isInItsPart ? 0 : geometry.outer)
            }
            if way < nearest?.way ?? .infinity { nearest = (key, way) }
        }
        return nearest?.key
    }

    /// The arrows go to the next place round the plot and to the one before; where the series are told apart the arrows
    /// up and down go from one series to the next at the place.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection? {
        let at = selection.flatMap { chart.model.index(of: $0.x) }
        func go(_ index: Int?) -> PantrixChartSelection? {
            index.map { index in
                let there = chart.shown.filter { $0.values[index] != nil }.map(\.series.key)
                let was = selection?.series.flatMap { there.contains($0) ? $0 : nil }
                return self.selection(index, was ?? there.first)
            }
        }
        func other(_ step: Int) -> PantrixChartSelection? {
            if isShared { return go(placeRound(at, by: step, of: geometry.count)) }
            guard var selection, let at else { return nil }
            let there = chart.shown.filter { $0.values[at] != nil }.map(\.series.key)
            let next = (there.firstIndex { $0 == selection.series } ?? -1) + step
            // The key is the chart's while a place is pointed at, at the first series and the last too.
            if there.indices.contains(next) { selection.series = there[next] }
            return selection
        }
        switch key {
        case .rightArrow: return go(placeRound(at, by: 1, of: geometry.count))
        case .leftArrow: return go(placeRound(at, by: -1, of: geometry.count))
        case .downArrow: return other(1)
        case .upArrow: return other(-1)
        case .home: return go(geometry.count > 0 ? 0 : nil)
        case .end: return go(geometry.count > 0 ? geometry.count - 1 : nil)
        default: return nil
        }
    }

    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint? {
        guard let index = chart.model.index(of: selection.x) else { return nil }
        return chart.points(at: index, series: selection.series ?? place.flatMap { nearest(index, $0) }).first
    }

    func said(_ selection: PantrixChartSelection) -> String? { chart.said(selection, isShared: isShared) }

    func card(of selection: PantrixChartSelection) -> MarkCard? {
        guard let index = chart.model.index(of: selection.x) else { return nil }
        let points = chart.rows(at: index, series: isShared ? nil : selection.series)
        guard !points.isEmpty else { return nil }
        return MarkCard(
            heading: chart.reading.places[index],
            points: points,
            swatches: points.map { chart.swatch(of: $0, at: index) }
        )
    }

    /// Beside the plot where the box has room, a gap past its rim and the names written about it, and otherwise across
    /// the plot's middle from the place, where it covers nothing of the place's spoke or sector.
    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint {
        guard let index = chart.model.index(of: selection.x) else { return .zero }
        let gap = look.style.tooltipGap ?? 0
        return RoundTooltip(
            by: geometry.heart(of: index),
            center: geometry.center,
            past: geometry.outer + geometry.named + gap,
            gap: gap,
            size: size
        ).corner(of: card)
    }

    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?) {
        let axes = chart.axes
        sheet.frame(
            geometry,
            rings: axes.values != nil && axes.values?.grid ?? true,
            spokes: axes.places != nil && axes.places?.line ?? true,
            look,
            writing
        )
        let runs = moment.motion.flatMap(chart.runs)
        let place = pointed.flatMap { selection in
            chart.model.index(of: selection.x).map {
                Pointed(index: $0, series: selection.series, hasCrosshair: hasCrosshair)
            }
        }
        // A chart that has not begun to come in draws none of its series: they are points in the plot's middle, and the
        // round ends of a line with no length would show there as a dot.
        if moment.shown > 0 {
            series(
                sheet,
                RadialDrawn(
                    geometry: geometry,
                    stand: runs.map { Stand($0) } ?? chart.stand,
                    pointed: place,
                    look: look,
                    shown: moment.shown
                )
            )
        }
        sheet.values(geometry, look, writing)
    }
}

/// A round chart with places: its legend, its plot, and what points at it.
struct RadialChart: View {
    let given: ChartGiven
    /// Its series, as a chart with axes has them.
    let series: [any PantrixChartSeries]
    let xAxis: PantrixChartAxis?
    let yAxis: PantrixChartAxis?
    var hole = 0.0
    let grid: PantrixRadialGrid
    /// Draws the series.
    let draw: (Sheet, RadialDrawn) -> Void

    var body: some View {
        ChartHost(given) { site in
            let model = CartesianModel(series, isNumeric: false)
            let axes = ChartAxes(places: xAxis, values: yAxis, second: nil, orientation: .vertical)
            let reading = ChartReading(
                model,
                axes,
                tooltip: given.tooltip?.format,
                site.strings,
                isPercent: false,
                clock: site.environment.pantrixClock
            )
            let chart = ChartParts(
                model,
                hidden: site.state.hidden,
                reading,
                axes,
                site.look,
                marks: [],
                isPercent: false
            )
            MarksChart(
                look: site.look,
                label: given.label ?? site.strings.saidOfChart(series.map(\.name)),
                pointing: site.pointing,
                writing: site.writing,
                frame: site.frame(
                    entries: model.entries(without: site.state.hidden, site.look),
                    count: series.count
                ),
                runs: chart.runsInMotion,
                places: model.places
            ) { lay(chart, in: $0, site) }
        }
    }

    private func lay(_ chart: ChartParts, in size: CGSize, _ site: ChartSite) -> RadialMarks {
        var words = RadialWords(places: chart.reading.placeNames.all)
        words.writesPlaces = xAxis?.labels ?? false
        words.writesValues = yAxis?.labels ?? false
        words.marks = yAxis?.ticks ?? 0
        words.isBanded = chart.isBanded
        words.isRound = grid == .circle
        let extent = Extent(chart.shown)
        let geometry = RadialGeometry(
            size: size,
            words,
            PlotMetrics(site.look.style, scale: site.environment.displayScale),
            hole: hole,
            // From nought unless the axis says otherwise: how far out a value stands is read as an amount.
            scale: { .fitted(to: extent, yAxis, steps: $0, fromNought: yAxis?.startFromZero ?? true) },
            write: { chart.reading.mark($0, $1) },
            measure: site.writing.size
        )
        return RadialMarks(
            chart: chart,
            geometry: geometry,
            size: size,
            writing: site.writing,
            isShared: given.tooltip?.shared ?? true,
            hasCrosshair: given.tooltip?.crosshair ?? true,
            series: draw
        )
    }
}
