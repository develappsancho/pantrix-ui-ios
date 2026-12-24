import Foundation
import PantrixComponents
import PantrixFoundation

/// What lets a reader look closer at a part of a chart: given to a chart as its `zoom`, it lets them bring a part of
/// the chart's places into view, as wide as the chart, and move along the rest.
///
/// The part in view is kept in the chart's `PantrixChartState`, as its `window`: a screen reads it there, and sets it
/// with `zoom(to:)` and `resetZoom()`. Two charts given one state show the same part of their places. A Gantt chart
/// given a zoom looks closer at its time the same way, and a scatter chart at its two values, the part up its side kept
/// as the state's `valueWindow`; neither has a navigator.
///
/// - With fingers: two moved apart look closer about the point between them, and two moved along the chart take the
///   places with them. One finger points at a place, as in any chart.
/// - With a pointer: a trackpad's pinch looks closer about the place under the pointer, and so does a wheel turned
///   while Command or Control is held; a wheel turned along the places moves along them, and so does a drag, while a
///   part of them is in view. Any other turn is left to the page.
/// - With the keyboard, on the chart: plus looks closer and minus further off, about the place that is pointed at,
///   nought shows all the places again, and the arrows bring the place they go to into view.
/// - With the `buttons`, for whoever has none of those, or would rather not drag: back and on along the places, further
///   off, closer, and all the places again.
/// - With the `navigator`, a strip under the chart, or beside one whose places go down its side, that all the places
///   lie on: the part in view is marked on it, dragged along it, and made wider and narrower by its two ends.
///
/// The axes of values stay as all the values have them, so that they hold still while the reader moves along the
/// places; where the chart is to fit its values, they are made again for the values in view as it is looked at closer.
///
/// ```swift
/// PantrixLineChart(data: days, x: { $0.day }, values: visits, zoom: PantrixChartZoom(navigator: true))
/// ```
public struct PantrixChartZoom: Hashable, Sendable {
    /// How many times closer than all its places the chart may be looked at, at the most: twenty shows a twentieth of
    /// them. One or more.
    public let closest: Double
    /// Whether the chart has its row of buttons, above its plot at the side lines end at.
    public let buttons: Bool
    /// Whether the chart has the strip under its plot, or beside it where its places go down its side. It is as tall,
    /// or as wide, as the chart's style says, its `navigatorHeight`.
    public let navigator: Bool
    /// Whether the axes of values are made for the values of the places in view, and the marks, while a part of the
    /// places is in view: as an axis is made for all of them, from nought where it takes nought in and between the ends
    /// it is given where it has them.
    public let fitValues: Bool

    /// - Parameters:
    ///   - closest: How many times closer than all its places the chart may be looked at, at the most.
    ///   - buttons: Whether the chart has its row of buttons.
    ///   - navigator: Whether the chart has the strip that all its places lie on.
    ///   - fitValues: Whether the axes of values are made for the places in view.
    public init(closest: Double = 20, buttons: Bool = true, navigator: Bool = false, fitValues: Bool = false) {
        precondition(closest >= 1, "A chart is looked at no further off than all its places: \(closest)")
        self.closest = closest
        self.buttons = buttons
        self.navigator = navigator
        self.fitValues = fitValues
    }

    /// The narrowest part of its places the chart shows.
    var least: Double { 1 / closest }
}

/// The part of a chart's places that is in view: from a share of the way along them to another, nought at the first
/// place and one at the last.
extension ClosedRange<Double> {
    /// What a chart that is not looked at closer shows.
    static var whole: ClosedRange<Double> { 0...1 }

    /// The narrowest part a chart shows: a thousandth of its places.
    static var leastWindow: Double { 0.001 }
    /// How much of the whole a part may lack and be the whole, and how near an end it is and is at it: what sums leave.
    private static var sliver: Double { 1e-4 }
    private static var hair: Double { 1e-6 }

    var share: Double { upperBound - lowerBound }
    var middle: Double { (lowerBound + upperBound) / 2 }

    /// The part between two shares as a chart can show it: within the whole, and no narrower than the least of it. A
    /// part too narrow is widened about its middle, and an end that is no number leaves the whole.
    static func window(_ start: Double, _ end: Double, least: Double = leastWindow) -> ClosedRange<Double> {
        guard !start.isNaN, !end.isNaN else { return whole }
        let from = Swift.min(start, end).clamped(to: whole)
        let to = Swift.max(start, end).clamped(to: whole)
        let least = least.clamped(to: whole)
        return to - from >= least ? (from...to).settled : part(from: (from + to - least) / 2, wide: least)
    }

    /// The part so wide that begins at a share, or as near it as the whole's ends let it. Where it reaches an end of
    /// the whole it ends there exactly: a sum that came a hair short of one would leave the last place a step away for
    /// ever.
    private static func part(from first: Double, wide: Double) -> ClosedRange<Double> {
        let room = 1 - wide
        if wide > 1 - sliver { return whole }
        let start = first.clamped(to: 0...Swift.max(room, 0))
        if start <= hair { return 0...wide }
        if start >= room - hair { return room...1 }
        return start...(start + wide)
    }

    /// This part looked at so many times closer, or under one that many times further off, about a place that stays
    /// where it is on the screen. A place outside the part is as good as the end of the part nearest it.
    func zoomed(by closer: Double, at place: Double, least: Double = leastWindow) -> ClosedRange<Double> {
        guard closer > 0, closer.isFinite, !place.isNaN else { return self }
        let wide = (share / closer).clamped(to: least.clamped(to: Self.whole)...1)
        let about = place.clamped(to: self)
        let along = share > 0 ? (about - lowerBound) / share : 0.5
        return Self.part(from: about - along * wide, wide: wide)
    }

    /// This part moved along by so much of the whole, onwards or, under nought, back: no further than the whole's ends.
    func moved(by step: Double) -> ClosedRange<Double> {
        step.isNaN ? self : Self.part(from: lowerBound + step, wide: share)
    }

    /// This part moved as little as brings a stretch of the whole into it: not at all where the stretch is in it
    /// already, and to the stretch's start where the stretch is longer than the part.
    func showing(_ stretch: ClosedRange<Double>) -> ClosedRange<Double> {
        if stretch.lowerBound < lowerBound || stretch.share > share {
            return moved(by: stretch.lowerBound - lowerBound)
        }
        return stretch.upperBound > upperBound ? moved(by: stretch.upperBound - upperBound) : self
    }

    /// This part with its start moved along by so much of the whole, its end where it is.
    func startMoved(by step: Double, least: Double = leastWindow) -> ClosedRange<Double> {
        guard !step.isNaN else { return self }
        let last = Swift.max(0, upperBound - least.clamped(to: Self.whole))
        return ((lowerBound + step).clamped(to: 0...last)...upperBound).settled
    }

    /// This part with its end moved along by so much of the whole, its start where it is.
    func endMoved(by step: Double, least: Double = leastWindow) -> ClosedRange<Double> {
        guard !step.isNaN else { return self }
        let first = Swift.min(1, lowerBound + least.clamped(to: Self.whole))
        return (lowerBound...(upperBound + step).clamped(to: first...1)).settled
    }

    /// This part moved to have its middle at a share of the whole, or as near it as the whole's ends let it.
    func centered(at place: Double) -> ClosedRange<Double> { moved(by: place - middle) }

    /// This part, or the whole where it is all of it but a hair.
    private var settled: ClosedRange<Double> { share > 1 - Self.sliver ? Self.whole : self }
}

extension Comparable {
    func clamped(to bounds: ClosedRange<Self>) -> Self { min(max(self, bounds.lowerBound), bounds.upperBound) }
}
