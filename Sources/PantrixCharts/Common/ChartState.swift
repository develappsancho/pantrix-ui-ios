import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a reader has done to a chart: the series they have put out of sight from its legend, and the place a pointer, a
/// finger or the keys are on.
///
/// A chart keeps one for itself. A screen that wants to know either, or to say them, makes its own and gives it to the
/// chart. Two charts given the same state are one to their reader: a series hidden in the one is hidden in the other,
/// and the place pointed at in the one is marked in both, where both have it.
///
/// ```swift
/// @State private var chart = PantrixChartState()
/// ```
///
/// A chart with axes that is given a `zoom` keeps the part of its places that is in view here too, as `window`: two
/// such charts given the same state are looked at closer together. A Gantt chart keeps the part of its time there, and
/// a scatter chart the part of its values across in `window` and up its side in `valueWindow`.
///
/// To a pie its slices are what its series are to a chart with axes: a slice is put out of sight by its key, and the
/// slice that is pointed at is the selection whose `x` is that key.
///
/// In a scatter chart the point that is pointed at is the selection whose `series` is the key of its series and whose
/// `x` is its place among that series' rows, counted from nought.
@MainActor
@Observable
public final class PantrixChartState {
    /// The keys of the series that are not drawn: what the legend's entries turn on and off.
    public var hidden: Set<String>

    /// The place that is pointed at, and the tooltip is shown for: nil while none is.
    ///
    /// A pointer over the chart, a finger on it and the arrow keys set it; a pointer that leaves, and Escape, clear it.
    /// Where the chart's tooltip pins (`PantrixChartTooltip.pin`), a place pressed, gone to by the keys or set here by
    /// the screen stays, its tooltip open, until the reader closes it or presses another.
    public var selection: PantrixChartSelection?

    /// What a pointer over the chart last pointed at by being over it. A selection that is not this one was pressed,
    /// gone to by the keys or set by the screen, and is held where the chart's tooltip pins.
    var hovered: PantrixChartSelection?

    /// The part of the chart's places that is in view, from a share of the way along them to another: `0...1`, the
    /// whole of them, unless the chart is looked at closer. A chart with axes that is given a `zoom` lets its reader
    /// change it; a screen changes it with `zoom(to:)` and `resetZoom()`.
    public private(set) var window: ClosedRange<Double> = .whole

    /// The part of the chart's values that is in view up its side, from a share of the way up them to another: `0...1`,
    /// all of them, unless the chart is looked at closer. Only a scatter chart given a `zoom` looks closer at its
    /// values up its side; a screen changes the part with `zoomValues(to:)` and `resetZoom()`.
    public private(set) var valueWindow: ClosedRange<Double> = .whole

    /// - Parameter hidden: The keys of the series that are out of sight to begin with.
    public init(hidden: Set<String> = []) { self.hidden = hidden }

    /// Whether a part of the chart's places, or of its values, is in view, and not all of them.
    public var isZoomed: Bool { window != .whole || valueWindow != .whole }

    /// Puts a series out of sight where it is drawn, and back where it is not.
    ///
    /// - Parameter series: The series' key.
    public func toggle(_ series: String) { hidden.formSymmetricDifference([series]) }

    /// Brings a part of the places into view: `zoom(to: 0.5...1)` shows the later half.
    ///
    /// - Parameter part: The part's two ends, each a share of the way along the places from nought to one. They are
    ///   kept within the whole, and a part narrower than a thousandth of it is widened to that.
    public func zoom(to part: ClosedRange<Double>) { window = .window(part.lowerBound, part.upperBound) }

    /// Brings a part of the values up the chart's side into view: `zoomValues(to: 0...0.5)` shows the lower half.
    ///
    /// - Parameter part: The part's two ends, each a share of the way up the values, taken as `zoom(to:)` takes its
    ///   two.
    public func zoomValues(to part: ClosedRange<Double>) { valueWindow = .window(part.lowerBound, part.upperBound) }

    /// Shows all the places, and all the values, again.
    public func resetZoom() {
        window = .whole
        valueWindow = .whole
    }

    /// Whether the selection is held where the tooltip pins, and is kept while a pointer moves and when it leaves.
    func holds(pin: Bool) -> Bool { pin && selection != nil && selection != hovered }

    /// Shows a part that is within the whole already.
    func show(_ part: ClosedRange<Double>) { if part != window { window = part } }

    func showValues(_ part: ClosedRange<Double>) { if part != valueWindow { valueWindow = part } }

    /// Looks so many times closer, or under one that many times further off, about a share of all the places, or about
    /// the middle of the part in view where none is told.
    func zoom(_ zoom: PantrixChartZoom, by closer: Double, at share: Double? = nil) {
        show(window.zoomed(by: closer, at: share ?? window.middle, least: zoom.least))
    }

    func zoomValues(_ zoom: PantrixChartZoom, by closer: Double, at share: Double? = nil) {
        showValues(valueWindow.zoomed(by: closer, at: share ?? valueWindow.middle, least: zoom.least))
    }

    /// Moves the part in view along the places by steps of a quarter of itself, onwards or, under nought, back.
    func move(steps: Double) { show(window.moved(by: steps * Self.moveStep * window.share)) }

    /// How many times closer a press of a key or of a button looks, and how many times further off.
    static let zoomStep = 1.5
    private static let moveStep = 0.25
}

/// A place on a chart that is pointed at.
public struct PantrixChartSelection: Hashable {
    /// The place, as the series' rows name it: what their `x` gave. In a pie, the key of the slice. In a scatter chart,
    /// the point's place among its series' rows, counted from nought. In a heatmap, the place among the chart's data of
    /// the datum that fills the cell, counted from nought. In a treemap, the key of the tile.
    public var x: AnyHashable
    /// The key of the series that is pointed at there, where the chart tells them apart, and nil where every series at
    /// the place is pointed at together, and in a pie.
    public var series: String?

    /// - Parameters:
    ///   - x: The place, as the series' rows name it.
    ///   - series: The key of the series that is pointed at there, or nil for every series together.
    public init(x: AnyHashable, series: String? = nil) {
        self.x = x
        self.series = series
    }
}

/// A value of a chart, as it is handed to what a screen does with one: a press on it, a tooltip of the screen's own.
///
/// A slice of a pie is handed over as one too: its key is its `series` and its `x`, its name its `name` and its
/// `label`, and its `text` its value with its share of the whole after it. So is a tile of a treemap.
///
/// So is a point of a scatter chart: its `x` is its place among its series' rows, counted from nought, its `label` what
/// the point is called, or its series' name where it is called nothing, and its `value` its value up the chart.
///
/// So is a cell of a heatmap: its `x` is its datum's place among the chart's data, counted from nought, its `label` its
/// column as the chart writes it and its `name` its row; it is of no series, and its `series` is empty.
///
/// A range is handed over as its higher value, with its lower as `from`, and its `text` is the two with a dash between
/// them. A step of a waterfall is what the step adds, with the level it starts from as `from`; its `text` has the
/// step's sign. A total of a waterfall is what it comes to. A candle is handed over as its close, with its opening as
/// `from` and the two ends of its wick as `high` and `low`; its `text` is the four, each called by what it is.
///
/// What a stack comes to at a place, which a tooltip of the place writes after the stack's values, is handed to the
/// tooltip's own content as one too: it is of no series, and its `series` is empty; its name is the theme's word for a
/// total, its `value` the sum of the stack's values and its colour nil. In a stack that stands as shares, a value's
/// `text` has its share after it.
public struct PantrixChartPoint: Hashable {
    /// The key of the series the value is of.
    public var series: String
    /// The name of that series.
    public var name: String
    /// Where the value stands, as the series' rows name it.
    public var x: AnyHashable
    /// That place as the chart writes it.
    public var label: String
    /// The value.
    public var value: Double
    /// The value as the chart writes it.
    public var text: String
    /// The colour the series is drawn in, and for a step of a waterfall the colour of the way it goes. Nil for what a
    /// stack comes to.
    public var color: Color?
    /// Where the value's mark starts, for a value that is drawn neither from nought nor on a stack: the lower value of
    /// a range, the level a step of a waterfall starts from, and the opening of a candle. Nil for any other value.
    public var from: Double?
    /// The highest a candle reached. Nil for any other value.
    public var high: Double?
    /// The lowest a candle reached. Nil for any other value.
    public var low: Double?

    /// - Parameters:
    ///   - series: The key of the series the value is of.
    ///   - name: The name of that series.
    ///   - x: Where the value stands, as the series' rows name it.
    ///   - label: That place as the chart writes it.
    ///   - value: The value.
    ///   - text: The value as the chart writes it.
    ///   - color: The colour the series is drawn in, or nil.
    ///   - from: Where the value's mark starts, or nil.
    ///   - high: The highest a candle reached, or nil.
    ///   - low: The lowest a candle reached, or nil.
    public init(
        series: String,
        name: String,
        x: AnyHashable,
        label: String,
        value: Double,
        text: String,
        color: Color?,
        from: Double? = nil,
        high: Double? = nil,
        low: Double? = nil
    ) {
        self.series = series
        self.name = name
        self.x = x
        self.label = label
        self.value = value
        self.text = text
        self.color = color
        self.from = from
        self.high = high
        self.low = low
    }
}
