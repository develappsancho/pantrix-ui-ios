import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The parts of a chart that is pointed at part by part, as they lie in its box: the slices of a pie, the places of a
/// radar, the tiles of a treemap, the points of a scatter chart. It says what each is to a pointer, to the keys, to a
/// tooltip and to a screen reader, and draws them all.
protocol Marks {
    var look: ChartLook { get }
    /// Whether the chart has nothing to show.
    var isEmpty: Bool { get }
    /// The middle of what is drawn: where an empty chart says so.
    var center: CGPoint { get }
    /// The parts a screen reader finds one by one, in the order it goes through them.
    var stops: [MarkStop] { get }
    /// What the keys have to go to.
    var hasKeys: Bool { get }
    /// The box a part of the chart is in view in, for a chart that can be looked at closer.
    var viewport: Viewport? { get }
    /// The hole in the middle of the chart, where it has one.
    var hole: CGRect? { get }

    /// What is under a point of the box.
    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection?
    /// Where a key goes from what is pointed at, or from nothing. Nil for a key that is not the chart's.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection?
    /// The value that is handed to whoever asked for presses, of the one nearest a point where several are pointed at
    /// together.
    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint?
    /// What a press on a value is reported by.
    func reported(_ point: PantrixChartPoint, _ selection: PantrixChartSelection) -> String
    func said(_ selection: PantrixChartSelection) -> String?
    func card(of selection: PantrixChartSelection) -> MarkCard?
    /// Where the tooltip of what is pointed at stands, for a card of a size.
    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint
    /// Where what the keys go to is drawn.
    func box(of selection: PantrixChartSelection) -> CGRect?
    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?)
}

extension Marks {
    var hasKeys: Bool { !isEmpty }
    var viewport: Viewport? { nil }
    var hole: CGRect? { nil }
    func reported(_ point: PantrixChartPoint, _ selection: PantrixChartSelection) -> String { point.series }
    func box(of selection: PantrixChartSelection) -> CGRect? { nil }
}

/// How the parts of a chart are drawn at a moment.
struct MarksMoment {
    /// How much of the chart has come in: nought to one.
    var shown = 1.0
    /// The values on their way, or nil for a chart drawn as it is: a picture is of the chart, and not of a moment of
    /// its coming in.
    var motion: ValuesInMotion?

    /// The values kept under a key as they are drawn now.
    func values(_ key: String, _ values: [Double?]) -> [Double?] { motion?.values(key, values) ?? values }
}

/// A part of a chart as a screen reader finds it: a box on it, which says it.
struct MarkStop: Identifiable {
    /// What its box is tagged by, after the chart's own tag.
    let id: String
    let box: CGRect
    let said: String
    let selection: PantrixChartSelection
    /// Whether a screen reader is told that it is one of those that are meant.
    var isSelected = false
}

/// What a tooltip shows of a part of a chart.
struct MarkCard {
    var heading: String?
    let points: [PantrixChartPoint]
    let swatches: [Swatch]
}

/// The box a part of a chart is in view in: across, the part of the chart state's `window`, and, where the values up
/// the chart's side are looked at closer as well, up, the part of its `valueWindow`.
struct Viewport {
    let box: CGRect
    let isRightToLeft: Bool
    var goesUpToo = false
    /// The part in view as it is said, from its start to its end: nil while all of the chart is in view.
    var said: String?

    /// How far across the whole, and how far up it, a point is, by the parts in view: within them, or past them.
    @MainActor
    func share(at place: CGPoint, _ state: PantrixChartState, within: Bool = true) -> (across: Double, up: Double) {
        let along = box.width <= 0 ? 0.5 : (isRightToLeft ? box.maxX - place.x : place.x - box.minX) / box.width
        let up = box.height <= 0 ? 0.5 : (box.maxY - place.y) / box.height
        func part(_ share: Double, _ window: ClosedRange<Double>) -> Double {
            window.lowerBound + (within ? share.clamped(to: 0...1) : share) * window.share
        }
        return (part(along, state.window), part(up, state.valueWindow))
    }

    /// Moves the parts in view as takes what is drawn so far over the box, with what drags it: dragged towards the side
    /// lines start at, what is later comes into view, and dragged down, the higher values do.
    @MainActor
    func carry(_ state: PantrixChartState, by way: CGSize) {
        if box.width > 0 {
            let onwards = isRightToLeft ? way.width : -way.width
            state.show(state.window.moved(by: onwards / box.width * state.window.share))
        }
        if goesUpToo, box.height > 0 {
            state.showValues(state.valueWindow.moved(by: way.height / box.height * state.valueWindow.share))
        }
    }

    /// Whether a drag this way would move what is in view.
    @MainActor
    func carries(_ state: PantrixChartState, _ way: CGSize) -> Bool {
        func goes(_ onwards: CGFloat, _ window: ClosedRange<Double>) -> Bool {
            onwards > 0 ? window.upperBound < 1 : onwards < 0 && window.lowerBound > 0
        }
        if goesUpToo, abs(way.height) > abs(way.width) { return goes(way.height, state.valueWindow) }
        return abs(way.width) > abs(way.height) && goes(isRightToLeft ? way.width : -way.width, state.window)
    }

    /// Moves the parts in view as little as brings a box into them: the keys go to nothing that is out of sight.
    @MainActor
    func show(_ drawn: CGRect, _ state: PantrixChartState) {
        guard state.isZoomed, box.width > 0, box.height > 0 else { return }
        let one = share(at: CGPoint(x: drawn.minX, y: drawn.maxY), state, within: false)
        let other = share(at: CGPoint(x: drawn.maxX, y: drawn.minY), state, within: false)
        state.show(state.window.showing(min(one.across, other.across)...max(one.across, other.across)))
        if goesUpToo { state.showValues(state.valueWindow.showing(min(one.up, other.up)...max(one.up, other.up))) }
    }
}

extension Pointing {
    /// A key that looks closer: plus looks closer and minus further off, about a share of the whole where one is told,
    /// and else about the middle of what is in view; nought shows all again. A chart that shows all has nothing to show
    /// again.
    func zoom(_ press: ChartKey, at share: (across: Double, up: Double)?, goesUpToo: Bool = false) -> Bool {
        guard let zoom else { return false }
        func look(closer: Double) {
            state.zoom(zoom, by: closer, at: share?.across)
            if goesUpToo { state.zoomValues(zoom, by: closer, at: share?.up) }
        }
        switch press.characters {
        case "+", "=":
            look(closer: PantrixChartState.zoomStep)
            report.zoomed(.closer)
        case "-":
            look(closer: 1 / PantrixChartState.zoomStep)
            report.zoomed(.further)
        case "0" where state.isZoomed:
            state.resetZoom()
            report.zoomed(.all)
        default: return false
        }
        return true
    }
}

/// What a pointer, a finger and the keys do to a chart that is pointed at part by part: they point at a part, let go of
/// it, and press it, and look closer.
///
/// It goes by where the chart was last laid out, so that what answers a finger is what is on the screen.
@MainActor
final class MarksHand: ChartHand {
    var pointing: Pointing
    var marks: (any Marks)?
    /// What this hand last pointed at. It lets go only of what it pointed at itself: a part that another chart with
    /// the same state points at, or that the screen has set, is not this chart's to let go of.
    private var mine: PantrixChartSelection?
    private var isByKeys = false

    init(_ pointing: Pointing) { self.pointing = pointing }

    private var state: PantrixChartState { pointing.state }

    private func point(at selection: PantrixChartSelection, byKeys: Bool) {
        (mine, isByKeys) = (selection, byKeys)
        if state.selection != selection { state.selection = selection }
    }

    /// A pointer over a point: the part under it is pointed at, and off every part what it pointed at is let go of. A
    /// part held by a press stays where it is under a pointer that moves on.
    func hover(at place: CGPoint) {
        guard let marks, !state.holds(pin: pointing.pins) else { return }
        if let over = marks.mark(at: place, isPointer: true) {
            point(at: over, byKeys: false)
            state.hovered = over
        } else {
            leave()
        }
    }

    func leave() {
        if !isByKeys, mine != nil, state.selection == mine, !state.holds(pin: pointing.pins) { state.selection = nil }
    }

    func leaveKeys() {
        if isByKeys, state.selection == mine { state.selection = nil }
    }

    /// A press: the part under it is pointed at, and handed to whoever asked for presses. A finger on the part it
    /// already points at lets go of it instead, and so does a finger off every part.
    func press(_ place: CGPoint, isPointer: Bool) {
        guard let marks else { return }
        let pressed = marks.mark(at: place, isPointer: isPointer)
        if !isPointer, state.selection == pressed ?? mine {
            state.selection = nil
        } else if let pressed {
            point(at: pressed, byKeys: false)
            state.hovered = nil
            hand(pressed, near: place)
        }
    }

    private func hand(_ selection: PantrixChartSelection, near place: CGPoint? = nil) {
        guard let onSelect = pointing.onSelect, let marks, let point = marks.point(of: selection, near: place) else {
            return
        }
        onSelect(point)
        pointing.report.selected(marks.reported(point, selection))
    }

    /// A key: the arrows, Home and End go from part to part, Escape lets go, and Enter and Space press.
    func take(_ press: ChartKey, isRightToLeft: Bool) -> Bool {
        guard let marks else { return false }
        switch press.key {
        case .escape:
            let had = state.selection != nil
            state.selection = nil
            return had
        case .return, .space:
            guard let selection = state.selection, marks.said(selection) != nil else { return false }
            hand(selection)
            return true
        default: break
        }
        if let next = marks.next(from: state.selection, press.key) {
            point(at: next, byKeys: true)
            if let box = marks.box(of: next) { marks.viewport?.show(box, state) }
            // A chart is one stop for the keys, so its description is all a reader hears of it, and what the arrows
            // point at is otherwise only drawn.
            if let said = marks.said(next) { announce(said, isUrgent: false) }
            return true
        }
        let about = state.selection.flatMap(marks.box).flatMap { box in
            marks.viewport.map { $0.share(at: box.center, state) }
        }
        return pointing.zoom(press, at: about, goesUpToo: marks.viewport?.goesUpToo ?? false)
    }

    var canZoom: Bool { pointing.zoom != nil && marks?.viewport != nil }
    var isZoomed: Bool { canZoom && state.isZoomed }
    /// A finger drawn over the chart is the page's, which it scrolls: the parts are pressed one by one.
    var pointsAlong: Bool { false }
    func point(at place: CGPoint) {}

    func pinch(by apart: CGFloat, about place: CGPoint) {
        guard let zoom = pointing.zoom, let viewport = marks?.viewport else { return }
        leave()
        let share = viewport.share(at: place, state)
        state.zoom(zoom, by: apart, at: share.across)
        if viewport.goesUpToo { state.zoomValues(zoom, by: apart, at: share.up) }
    }

    func carry(by way: CGSize) { if canZoom { marks?.viewport?.carry(state, by: way) } }
    func carries(_ way: CGSize) -> Bool { isZoomed && marks?.viewport?.carries(state, way) == true }
}

extension CGRect {
    /// Keeps the corner of a card inside this box, on whole points.
    func holding(_ corner: CGPoint, of card: CGSize) -> CGPoint {
        CGPoint(
            x: corner.x.rounded().clamped(to: minX...max(maxX - card.width, minX)),
            y: corner.y.rounded().clamped(to: minY...max(maxY - card.height, minY))
        )
    }
}
