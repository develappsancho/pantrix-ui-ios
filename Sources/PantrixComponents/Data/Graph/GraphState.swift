import PantrixFoundation
import SwiftUI

/// How close a `PantrixGraph` is looked at and where it is moved to, and the way to look closer, further off, at all of
/// it or at one card.
///
/// ```swift
/// @State private var graph = PantrixGraphState(initialZoom: 0.7)
///
/// PantrixGraph(nodes: cards, links: links, state: graph) { Card($0) }
///     .onChange(of: chosen) { graph.bringIntoView(chosen) }
/// PantrixGraphZoom(graph)
/// ```
///
/// One state is one graph's.
@Observable
@MainActor
public final class PantrixGraphState {
    /// How close the graph is looked at: one is its own size, a half half of it.
    public private(set) var zoom: CGFloat
    /// How far off and how close the graph can be looked at.
    public let zoomRange: ClosedRange<CGFloat>
    /// Where the corner of the graph's ground stands in its view, or nil until the graph is first laid out.
    private(set) var pan: CGPoint?
    /// How large the view is.
    private(set) var view = CGSize.zero
    /// The part of the ground whose cards are made: a little more than is in view, so that a drag does not show them
    /// coming, and another only once the view has left it.
    private(set) var near = CGRect.zero
    /// The move of the cards from one layout to the next.
    let motion = GraphMotion()
    @ObservationIgnored private var plan: GraphPlan?
    /// The room around the cards, and how much of the view's foot the graph's own zoom buttons take.
    @ObservationIgnored private var padding: CGFloat = 0
    @ObservationIgnored private var foot: CGFloat = 0
    @ObservationIgnored private var isFromTheRight = false
    /// How long a move into view takes: nought where the system asks for less motion.
    @ObservationIgnored var seconds: TimeInterval = 0
    /// What was asked for before the graph was laid out, to be done once it is.
    @ObservationIgnored private var isFitAsked = false
    /// Whether the graph stands as a fit left it: one whose zoom buttons are drawn after it is fitted over them.
    @ObservationIgnored private var isFitted = false
    @ObservationIgnored private var askedKey: String?
    @ObservationIgnored private var glide: Glide?

    /// - Parameters:
    ///   - initialZoom: How close the graph is looked at when it is first shown: one is its own size.
    ///   - zoomRange: How far off and how close it can be looked at.
    public init(initialZoom: CGFloat = 1, zoomRange: ClosedRange<CGFloat> = 0.25...2) {
        self.zoomRange = zoomRange
        zoom = min(max(initialZoom, zoomRange.lowerBound), zoomRange.upperBound)
    }

    /// Whether the graph can be looked at closer than it is.
    public var canZoomIn: Bool { zoom < zoomRange.upperBound * 0.999 }
    /// Whether it can be looked at from further off than it is.
    public var canZoomOut: Bool { zoom > zoomRange.lowerBound * 1.001 }

    /// Looks a step closer, about the middle of the view.
    public func zoomIn() { zoom(by: 1.2) }
    /// Looks a step further off, about the middle of the view.
    public func zoomOut() { zoom(by: 1 / 1.2) }

    /// Looks at the graph so many times its size, about the middle of the view, within `zoomRange`.
    ///
    /// - Parameter zoom: How close: one is the graph's own size.
    public func zoomTo(_ zoom: CGFloat) { self.zoom(by: zoom / self.zoom) }

    /// Fits the shown cards to the view, with the room around them, and sets them in its middle. A graph smaller than
    /// its view is looked at at its own size. Asked before the graph is laid out, it is done once it is.
    public func fit() {
        guard let plan, view.width > 0, view.height > 0 else {
            isFitAsked = true
            return
        }
        isFitAsked = false
        halt()
        let (width, height) = (view.width - padding * 2, open - padding * 2)
        let fits = min(width / max(1, plan.size.width), height / max(1, plan.size.height), 1)
        zoom = min(max(fits, zoomRange.lowerBound), zoomRange.upperBound)
        let middle = CGPoint(
            x: (view.width - plan.size.width * zoom) / 2,
            y: (open - plan.size.height * zoom) / 2
        )
        moved(to: bounded(middle))
        isFitted = true
    }

    /// Brings a card into view, with the room around the cards, by the shorter way and no further than it has to go.
    ///
    /// A card larger than the view shows its start. Nothing happens for a node that is not shown. Asked before the
    /// graph is laid out, or with a card that is opened to in the same moment, it is done once the graph shows it.
    ///
    /// - Parameter key: The node's key.
    public func bringIntoView(_ key: String) {
        askedKey = key
        Task { showAsked() }
    }

    // MARK: Inside

    /// How much of the view's height is the cards': what the zoom buttons leave, in a view that is not all buttons.
    private var open: CGFloat { view.height - foot > padding * 2 ? view.height - foot : view.height }

    private func showAsked() {
        guard let key = askedKey, let box = plan?.box(of: key), pan != nil else { return }
        askedKey = nil
        show(box)
    }

    /// Moves the view as little as shows a box of the ground, gliding there.
    func show(_ box: CGRect) {
        guard let pan else { return }
        let shown = CGRect(
            x: box.minX * zoom + pan.x,
            y: box.minY * zoom + pan.y,
            width: box.width * zoom,
            height: box.height * zoom
        )
        func move(_ start: CGFloat, _ end: CGFloat, _ size: CGFloat, fromTheEnd: Bool) -> CGFloat {
            if end - start > size - padding * 2 { return fromTheEnd ? size - padding - end : padding - start }
            if start < padding { return padding - start }
            return end > size - padding ? size - padding - end : 0
        }
        // Laid out from the right, a card larger than the view shows its right side, where it starts.
        let x = move(shown.minX, shown.maxX, view.width, fromTheEnd: isFromTheRight)
        glide(to: CGPoint(x: pan.x + x, y: pan.y + move(shown.minY, shown.maxY, open, fromTheEnd: false)))
    }

    private func glide(to target: CGPoint) {
        halt()
        guard let from = pan, from != target else { return }
        guard seconds > 0 else { return moved(to: bounded(target)) }
        glide = Glide { [weak self, seconds] time, _ in
            guard let self else { return false }
            let share = GraphMotion.eased(min(1, time / seconds))
            self.moved(to: self.bounded(from.towards(target, share)))
            return share < 1
        } done: { [weak self] in
            self?.halt()
        }
    }

    /// Stops the ground where it is.
    func halt() {
        glide?.stop()
        glide = nil
        isFitted = false
    }

    /// Looks so many times closer, keeping a point of the view where it is: its middle where none is told.
    func zoom(by share: CGFloat, about point: CGPoint? = nil) {
        halt()
        let next = min(max(zoom * share, zoomRange.lowerBound), zoomRange.upperBound)
        let ratio = next / zoom
        zoom = next
        guard let pan else { return }
        let pivot = point ?? CGPoint(x: view.width / 2, y: view.height / 2)
        moved(to: bounded(CGPoint(x: pivot.x - (pivot.x - pan.x) * ratio, y: pivot.y - (pivot.y - pan.y) * ratio)))
    }

    /// Moves the ground, as far as its bounds allow: one larger than its view along a way moves until its edge, with
    /// the room around it, reaches the view's, and one that fits does not move along it.
    @discardableResult
    func move(by delta: CGSize) -> CGSize {
        guard let pan else { return .zero }
        let to = bounded(CGPoint(x: pan.x + delta.width, y: pan.y + delta.height), isMoving: true)
        moved(to: to)
        return CGSize(width: to.x - pan.x, height: to.y - pan.y)
    }

    /// Lets the ground run on after a finger that threw it, slowing as iOS's own lists do.
    func fling(at speed: CGSize) {
        halt()
        guard hypot(speed.width, speed.height) > 30 else { return }
        let kept = UIScrollView.DecelerationRate.normal.rawValue
        glide = Glide { [weak self] time, step in
            guard let self else { return false }
            let share = pow(kept, time * 1000)
            let went = self.move(by: CGSize(width: speed.width * share * step, height: speed.height * share * step))
            return went != .zero && hypot(speed.width, speed.height) * share > 10
        } done: { [weak self] in
            self?.halt()
        }
    }

    /// Whether the ground can go on the way a drag starts.
    func canMove(by delta: CGSize) -> Bool {
        guard let pan else { return false }
        let to = bounded(CGPoint(x: pan.x + delta.width, y: pan.y + delta.height), isMoving: true)
        return abs(delta.width) > abs(delta.height) ? to.x != pan.x : to.y != pan.y
    }

    /// A place kept within the ground's bounds.
    private func bounded(_ to: CGPoint, isMoving: Bool = false) -> CGPoint {
        guard let plan else { return to }
        func along(_ at: CGFloat, _ size: CGFloat, _ room: CGFloat, _ was: CGFloat?) -> CGFloat {
            let end = room - size - padding
            if size + padding * 2 > room { return min(max(at, end), padding) }
            return min(max(was ?? at, min(padding, end)), max(padding, end))
        }
        return CGPoint(
            x: along(to.x, plan.size.width * zoom, view.width, isMoving ? pan?.x : nil),
            y: along(to.y, plan.size.height * zoom, open, isMoving ? pan?.y : nil)
        )
    }

    private func moved(to place: CGPoint) {
        if pan != place { pan = place }
        let shown = shownGround
        let isFar = near.width > shown.width * 4
        if !near.contains(shown) || isFar { near = shown.insetBy(dx: -shown.width / 2, dy: -shown.height / 2) }
    }

    /// The part of the ground the view shows.
    var shownGround: CGRect {
        let pan = pan ?? .zero
        return CGRect(x: -pan.x / zoom, y: -pan.y / zoom, width: view.width / zoom, height: view.height / zoom)
    }

    /// Takes the graph as it is laid out now, in a view of a size, and puts the ground at the view's start the first
    /// time, or fits it where that was asked for before.
    ///
    /// - Parameter anchor: The card that stays where it is on the screen while the others move to their new places.
    func laidOut(
        _ plan: GraphPlan,
        in view: CGSize,
        padding: CGFloat,
        foot: CGFloat,
        isFromTheRight: Bool,
        anchor: String?
    ) {
        guard view.width > 0, view.height > 0 else { return }
        let before = self.plan
        self.plan = plan
        self.view = view
        self.padding = padding
        self.foot = foot
        self.isFromTheRight = isFromTheRight
        if isFitAsked {
            motion.show(plan)
            pan = .zero
            fit()
        } else if let pan {
            var to = pan
            if let anchor, let was = before?.box(of: anchor), let now = plan.box(of: anchor) {
                to.x += (was.minX - now.minX) * zoom
                to.y += (was.minY - now.minY) * zoom
            }
            let target = bounded(to)
            motion.move(to: plan, in: seconds) { [weak self] share in self?.moved(to: pan.towards(target, share)) }
        } else {
            motion.show(plan)
            let start = isFromTheRight ? view.width - plan.size.width * zoom - padding : padding
            moved(to: bounded(CGPoint(x: start, y: padding)))
        }
        showAsked()
    }

    /// Takes a view that changed its size, or whose foot did.
    func resized(to view: CGSize, foot: CGFloat) {
        guard view != self.view || foot != self.foot, let pan, plan != nil else { return }
        let isFittedAnew = isFitted && foot != self.foot
        self.view = view
        self.foot = foot
        if isFittedAnew { fit() } else { moved(to: bounded(pan)) }
    }
}

/// The move of a graph's cards from where one layout put them to where the next does: a card that is in both glides
/// from its old box to its new one, one that is new comes in as the move goes on, and one that went away is gone at
/// once.
@Observable
@MainActor
final class GraphMotion {
    /// The layout the cards move from, or nil where they stand where `plan` puts them.
    private var from: GraphPlan?
    private(set) var plan: GraphPlan?
    /// How far along the move is.
    private var share: CGFloat = 1
    @ObservationIgnored private var glide: Glide?

    /// The theme's own way of starting and coming to rest, near enough for a quarter of a second.
    static func eased(_ time: CGFloat) -> CGFloat { time * time * (3 - 2 * time) }

    func show(_ plan: GraphPlan) {
        glide?.stop()
        glide = nil
        from = nil
        share = 1
        self.plan = plan
    }

    func move(to next: GraphPlan, in seconds: TimeInterval, _ moved: @escaping (CGFloat) -> Void) {
        let before = plan
        show(next)
        guard let before, seconds > 0 else { return moved(1) }
        from = before
        share = 0
        glide = Glide { [weak self] time, _ in
            guard let self else { return false }
            self.share = Self.eased(min(1, time / seconds))
            moved(self.share)
            return self.share < 1
        } done: { [weak self] in
            guard let self, let plan = self.plan else { return }
            self.show(plan)
        }
    }

    /// Where a card stands on the ground at this point of the move, and how much of it is drawn.
    func card(_ node: Int) -> (box: CGRect, opacity: CGFloat)? {
        guard let plan, let box = plan.boxes[node] else { return nil }
        guard let from else { return (box, 1) }
        guard let old = from.box(of: plan.shape.nodes[node].key) else { return (box, share) }
        let origin = old.origin.towards(box.origin, share)
        let size = CGSize(
            width: old.width + (box.width - old.width) * share,
            height: old.height + (box.height - old.height) * share
        )
        return (CGRect(origin: origin, size: size), 1)
    }

    /// The way of a link at this point of the move, and how much of it is drawn.
    func way(_ link: Int) -> (points: [CGPoint], opacity: CGFloat)? {
        guard let plan, let way = plan.ways[link] else { return nil }
        guard let from else { return (way, 1) }
        // A link is the same link in both where the caller gave the same links.
        guard from.shape.links == plan.shape.links, let old = from.ways[link], old.count == way.count else {
            return (way, share)
        }
        return (zip(old, way).map { $0.towards($1, share) }, 1)
    }
}

extension CGPoint {
    /// The point a share of the way from this one to another.
    func towards(_ other: CGPoint, _ share: CGFloat) -> CGPoint {
        CGPoint(x: x + (other.x - x) * share, y: y + (other.y - y) * share)
    }
}
