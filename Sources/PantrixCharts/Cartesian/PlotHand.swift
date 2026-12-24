import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Where a chart's plot was last laid out: what a finger and the keys go by, and what a file of the chart is made of.
@MainActor
final class PlotHolder {
    var geometry: PlotGeometry?
    var size = CGSize.zero
}

/// What pointing at a chart does.
@MainActor
struct Pointing {
    let state: PantrixChartState
    let tooltip: PantrixChartTooltip?
    let zoom: PantrixChartZoom?
    let report: ChartReport
    let onSelect: ((PantrixChartPoint) -> Void)?

    /// Whether a place's series are pointed at together: they are where the chart has no tooltip.
    var isShared: Bool { tooltip?.shared ?? true }
    var pins: Bool { tooltip?.pin ?? false }
    /// Whether the values up the chart's side are looked at closer as well, as a scatter chart's are.
    var zoomsValues = false
}

/// What a pointer, a finger and the keys do to a plot: they point at a place, let go of it, and press it, and look
/// closer.
///
/// It goes by the chart as it is now and by where the plot was last laid out, so that what answers a finger is what is
/// on the screen.
@MainActor
final class PlotHand {
    var chart: ChartParts
    var pointing: Pointing
    let holder: PlotHolder
    /// What this hand last pointed at. It lets go only of what it pointed at itself: a place that another chart with
    /// the same state points at, or that the screen has set, is not this plot's to let go of.
    private var mine: PantrixChartSelection?
    private var isByKeys = false

    init(_ chart: ChartParts, _ pointing: Pointing, _ holder: PlotHolder) {
        self.chart = chart
        self.pointing = pointing
        self.holder = holder
    }

    private var state: PantrixChartState { pointing.state }

    private func point(at selection: PantrixChartSelection?, byKeys: Bool) {
        (mine, isByKeys) = (selection, byKeys)
        if state.selection != selection { state.selection = selection }
    }

    /// Points at the place under a point of the screen. A place held by a press stays where it is under a pointer that
    /// moves on.
    func hover(at place: CGPoint) {
        guard let geometry = holder.geometry, !state.holds(pin: pointing.pins) else { return }
        let now = selection(at: geometry.fromScreen(place), geometry)
        point(at: now, byKeys: false)
        state.hovered = now
    }

    /// The pointer has left the plot: what it pointed at is let go of, and what the keys went to is kept.
    func leave() {
        if !isByKeys, state.selection == mine, !state.holds(pin: pointing.pins) { state.selection = nil }
    }

    /// The keys have left the plot: what they went to is let go of.
    func leaveKeys() {
        if isByKeys, state.selection == mine { state.selection = nil }
    }

    /// A press on the screen: the place under it is pointed at, and its value handed to whoever asked for presses. A
    /// finger on the place it already points at lets go of it instead; a pointer is over what it presses either way.
    func press(_ place: CGPoint, isPointer: Bool) {
        guard let geometry = holder.geometry else { return }
        let at = geometry.fromScreen(place)
        guard let pressed = selection(at: at, geometry), let index = chart.model.index(of: pressed.x) else { return }
        if !isPointer, state.selection == pressed { return state.selection = nil }
        point(at: pressed, byKeys: false)
        state.hovered = nil
        hand(pressed, nearest: nearestSeries(index, at, geometry))
    }

    /// Hands the value at a selection to whoever asked for presses, and reports the press: the value of the series that
    /// is pointed at, or of the nearest where the place's series are pointed at together.
    private func hand(_ selection: PantrixChartSelection, nearest: String?) {
        guard let onSelect = pointing.onSelect, let index = chart.model.index(of: selection.x),
            let point = chart.points(at: index, series: selection.series ?? nearest).first
        else { return }
        onSelect(point)
        pointing.report.selected(point.series)
    }

    // MARK: What is under a point

    private func selection(at place: CGPoint, _ geometry: PlotGeometry) -> PantrixChartSelection? {
        geometry.nearest(to: place.x).map { index in
            PantrixChartSelection(
                x: chart.model.places[index],
                series: pointing.isShared ? nil : nearestSeries(index, place, geometry)
            )
        }
    }

    /// The key of the series whose value at a place is drawn nearest a point.
    ///
    /// A line is as far as its point is above or under the pointer, less what the mark on a pointed value covers; a
    /// band is as far as the nearer of its two lines, and a bar as far as its nearest edge. Of two that are as near, it
    /// is the one drawn later, which is on top.
    func nearestSeries(_ index: Int, _ place: CGPoint, _ geometry: PlotGeometry) -> String? {
        let stand = chart.stand
        let onTop =
            stand.levels.filter { !$0.run.standsBehind }.reversed() + stand.levels.filter(\.run.standsBehind).reversed()
        var nearest: (key: String, way: CGFloat)?
        for levels in onTop {
            guard let to = levels.to[index] else { continue }
            let key = levels.run.series.key
            let own = geometry.read(by: levels.run.series.axis)
            var way: CGFloat
            if let slot = stand.slots[key] {
                let bar = own.bar(index, slot, of: stand.slots.count, from: levels.from[index], to: to)
                way = hypot(
                    max(bar.minX - place.x, place.x - bar.maxX, 0),
                    max(bar.minY - place.y, place.y - bar.maxY, 0)
                )
            } else {
                let reached = own.y(to)
                let started = levels.run.bases == nil ? reached : own.y(levels.from[index])
                let outside = max(min(reached, started) - place.y, place.y - max(reached, started), 0)
                way = max(outside - own.metrics.reach / 2, 0)
            }
            if way < nearest?.way ?? .infinity { nearest = (key, way) }
        }
        return nearest?.key
    }

    // MARK: Keys

    /// A key: the arrows along the chart go to the next place and the one before, as the eye sees them, Home and End to
    /// the first and the last, the arrows up and down to the next higher and the next lower value where the series are
    /// told apart, Escape lets go, and Enter and Space press. Plus looks closer and minus further off, and nought shows
    /// all the places again. A chart whose places go down its side takes the arrows the other way about.
    func take(_ press: ChartKey, isRightToLeft: Bool) -> Bool {
        let last = chart.model.places.count - 1
        guard last >= 0 else { return false }
        let at = state.selection.flatMap { chart.model.index(of: $0.x) }
        func step(_ by: Int) -> Int { at.map { ($0 + by).clamped(to: 0...last) } ?? (by > 0 ? 0 : last) }
        let isTurned = holder.geometry?.turn != nil
        let onwards = isRightToLeft ? -1 : 1
        switch press.key {
        case .rightArrow: return isTurned ? otherSeries(-onwards) : go(to: step(onwards))
        case .leftArrow: return isTurned ? otherSeries(onwards) : go(to: step(-onwards))
        case .upArrow: return isTurned ? go(to: step(-1)) : otherSeries(-1)
        case .downArrow: return isTurned ? go(to: step(1)) : otherSeries(1)
        case .home: return go(to: 0)
        case .end: return go(to: last)
        case .escape:
            let had = state.selection != nil
            state.selection = nil
            return had
        case .return, .space:
            guard let selection = state.selection, let at else { return false }
            hand(selection, nearest: series(at: at, was: selection.series))
            return true
        default: return zoom(press, about: at)
        }
    }

    /// The series pointed at at a place: the one that was pointed at, where it has a value there, or the first that
    /// has.
    private func series(at index: Int, was: String?) -> String? {
        let there = chart.shown.filter { $0.values[index] != nil }.map(\.series.key)
        return was.flatMap { there.contains($0) ? $0 : nil } ?? there.first
    }

    private func go(to index: Int) -> Bool {
        let series = pointing.isShared ? nil : series(at: index, was: state.selection?.series)
        point(at: PantrixChartSelection(x: chart.model.places[index], series: series), byKeys: true)
        show(index)
        say()
        return true
    }

    /// From the highest down, as they stand in the plot, each by its own axis: up is the value next above, and down the
    /// one next under.
    private func otherSeries(_ by: Int) -> Bool {
        guard !pointing.isShared, var selection = state.selection, let index = chart.model.index(of: selection.x),
            let geometry = holder.geometry
        else { return false }
        func y(_ levels: RunLevels) -> CGFloat { geometry.read(by: levels.run.series.axis).y(levels.to[index] ?? 0) }
        let ordered = chart.stand.levels.filter { $0.to[index] != nil }.sorted { y($0) < y($1) }.map(\.run.series.key)
        let next = (ordered.firstIndex { $0 == selection.series } ?? -1) + by
        if ordered.indices.contains(next) {
            selection.series = ordered[next]
            point(at: selection, byKeys: true)
            say()
        }
        return true
    }

    /// A chart is one stop for the keys, so its description is all a reader hears of it, and what the arrows point at
    /// is otherwise only drawn.
    private func say() {
        if let said = state.selection.flatMap({ chart.said($0, isShared: pointing.isShared) }) {
            announce(said, isUrgent: false)
        }
    }

    // MARK: Looking closer

    /// Plus and minus look closer and further off, about a place where it is in view.
    func zoom(_ press: ChartKey, about index: Int? = nil) -> Bool {
        var share: Double?
        if let index, let geometry = holder.geometry, geometry.isInView(geometry.xs[index]) {
            share = geometry.share(at: geometry.xs[index])
        }
        return pointing.zoom(press, at: share.map { ($0, 0) })
    }

    /// Where a part of the places is in view, moves it as little as brings a place into it, with the half band at each
    /// of its sides.
    private func show(_ index: Int) {
        guard let geometry = holder.geometry, geometry.isWindowed else { return }
        let at = geometry.share(at: geometry.xs[index])
        let half = geometry.band / 2 / geometry.whole.width
        state.show(state.window.showing(max(at - half, 0)...min(at + half, 1)))
    }

    /// How far along all the places a point of the screen is, by the part that is in view at this moment: the layout is
    /// a frame behind the fingers, and the part in view is not.
    private func share(at place: CGPoint, _ geometry: PlotGeometry) -> Double {
        let (plot, x) = (geometry.plot, geometry.fromScreen(place).x)
        let along = plot.width <= 0 ? 0.5 : (geometry.isRightToLeft ? plot.maxX - x : x - plot.minX) / plot.width
        return state.window.lowerBound + along * state.window.share
    }
}

extension PlotHand: ChartHand {
    var canZoom: Bool { pointing.zoom != nil }
    var isZoomed: Bool { state.isZoomed }

    func pinch(by apart: CGFloat, about place: CGPoint) {
        guard let zoom = pointing.zoom, let geometry = holder.geometry else { return }
        leave()
        state.zoom(zoom, by: apart, at: share(at: place, geometry))
    }

    /// Dragged towards the side lines start at, the places go that way, and the later ones come into view. Down a
    /// turned plot they go as the screen goes down.
    func carry(by way: CGSize) {
        guard let geometry = holder.geometry, geometry.plot.width > 0, pointing.zoom != nil else { return }
        let along = geometry.turn == nil ? way.width : way.height
        let onwards = geometry.isRightToLeft ? along : -along
        state.show(state.window.moved(by: onwards / geometry.plot.width * state.window.share))
    }

    /// Whether a drag this way would move the places: a turn at an end of them, or across them, is left to the page.
    func carries(_ way: CGSize) -> Bool {
        guard isZoomed, let geometry = holder.geometry, geometry.plot.width > 0 else { return false }
        let (along, across) = geometry.turn == nil ? (way.width, way.height) : (way.height, way.width)
        guard abs(along) > abs(across) else { return false }
        let onwards = geometry.isRightToLeft ? along : -along
        return onwards > 0 ? state.window.upperBound < 1 : state.window.lowerBound > 0
    }

    func point(at place: CGPoint) {
        guard let geometry = holder.geometry else { return }
        point(at: selection(at: geometry.fromScreen(place), geometry), byKeys: false)
        state.hovered = nil
    }

    /// A finger drawn along the places points at them; down a turned plot it is the page's, which it scrolls.
    var pointsAlong: Bool { holder.geometry?.turn == nil }
}
