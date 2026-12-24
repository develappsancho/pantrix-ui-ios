import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Something a `PantrixChart` draws in its plot besides its series, for them to be read by: a line at a value or at a
/// place, or a band between two.
///
/// ```swift
/// PantrixChart(series: series, marks: [
///     .line(y: 500, label: "Target"),
///     .band(x1: "Jun", x2: "Aug", label: "Summer")
/// ])
/// ```
///
/// A mark at a value is drawn against the axis of values it names, and that axis goes far enough to show it. A mark at
/// a place that no series of the chart names is not drawn. A mark that has a label is said to a screen reader after the
/// chart's description, with the value or the place it stands at.
///
/// In a chart whose places are moments, each a `Date`, a mark at a place stands at any moment, whether a row names it
/// or not: the hour of a release, the days of a holiday. The axis of time goes as far as a mark that stands before the
/// rows or after them; one whose places stand at even steps does not, and a mark past its rows is not drawn. On a
/// numeric axis of places a mark stands at any number in the same way.
///
/// A scatter chart draws them too. Both of its axes are of values: a mark at a place stands there at a value of the
/// axis along the chart.
public protocol PantrixChartMark {
    /// What is written at the mark, and said of it to a screen reader. Nil, the mark has no words.
    var label: String? { get }
    /// The colour the mark is drawn in. Nil, it is the colour the axes are written in.
    var color: Color? { get }
    /// Which of the chart's axes of values the mark's values are read by. A mark at a place has no use for it.
    var axis: PantrixChartYAxis { get }
    /// Where the label is written along the mark.
    var labelPosition: PantrixChartMarkLabelPosition { get }
    /// Whether the mark is drawn over the series, and not behind them. Its label is written over the series either way,
    /// on a plate of the tooltip's colour.
    var inFront: Bool { get }
}

/// Where a `PantrixChartMark`'s label is written along it.
///
/// Along a line across the plot, and along any band, it goes as lines go: from the side lines start at to the side they
/// end at. Along a line up the plot it goes as values go, from the line's foot to its top.
public enum PantrixChartMarkLabelPosition: Hashable, Sendable, CaseIterable {
    /// At the side lines start at, or at the foot of a line up the plot.
    case start
    /// Half-way along.
    case center
    /// At the side lines end at, or at the top of a line up the plot.
    case end
}

/// A line through the plot: across it at a value, or up it at a place, one of the two.
///
/// ```swift
/// PantrixChartReferenceLine(y: 500, label: "Target")
/// PantrixChartReferenceLine(x: "Mar", label: "Launch", dash: .dotted)
/// ```
///
/// It is drawn over the series unless it says otherwise, as wide as the style's `markLineWidth`. Its label is written
/// over a line across the plot, or under it where it is too near the plot's top, and beside a line up the plot; at its
/// end unless it says otherwise.
public struct PantrixChartReferenceLine: PantrixChartMark, Hashable {
    /// The value the line stands at.
    public let y: Double?
    /// The place the line stands at: what a series' `x` gives for that place.
    public let x: AnyHashable?
    /// What is written at the mark, and said of it to a screen reader.
    public let label: String?
    /// The colour the mark is drawn in, or nil for the colour the axes are written in.
    public let color: Color?
    /// Whether the line is drawn whole, in dashes or in dots.
    public let dash: PantrixChartDash
    /// Which of the chart's axes of values the mark's values are read by.
    public let axis: PantrixChartYAxis
    /// Where the label is written along the mark.
    public let labelPosition: PantrixChartMarkLabelPosition
    /// Whether the mark is drawn over the series, and not behind them.
    public let inFront: Bool

    /// - Parameters:
    ///   - y: The value the line stands at, or nil for a line at a place.
    ///   - x: The place the line stands at, or nil for a line at a value.
    ///   - label: What is written at the line, or nil for no words.
    ///   - color: The colour of the line, or nil for the colour the axes are written in.
    ///   - dash: Whether the line is drawn whole, in dashes or in dots.
    ///   - axis: Which of the chart's axes of values the value is read by.
    ///   - labelPosition: Where the label is written along the line.
    ///   - inFront: Whether the line is drawn over the series.
    public init(
        y: Double? = nil,
        x: AnyHashable? = nil,
        label: String? = nil,
        color: Color? = nil,
        dash: PantrixChartDash = .dashed,
        axis: PantrixChartYAxis = .first,
        labelPosition: PantrixChartMarkLabelPosition = .end,
        inFront: Bool = true
    ) {
        precondition((x == nil) != (y == nil), "A reference line stands at a value or at a place, one of them")
        precondition(y?.isFinite ?? true, "A reference line stands at a number")
        self.y = y
        self.x = x
        self.label = label
        self.color = color
        self.dash = dash
        self.axis = axis
        self.labelPosition = labelPosition
        self.inFront = inFront
    }
}

/// A band of the plot, shaded: across it between two values, or up it between two places, one of the two.
///
/// ```swift
/// PantrixChartReferenceBand(y1: 300, y2: 450, label: "Usual")
/// PantrixChartReferenceBand(x1: "Jun", x2: "Aug", label: "Summer")
/// PantrixChartReferenceBand(y1: 900, label: "Too many")
/// ```
///
/// A band with one end goes from it to the end of the axis: `y1` alone up to the axis' top and `y2` alone from its
/// foot, `x1` alone on to the last place and `x2` alone from the first. Between two places of a chart with bars it
/// takes in the bars of both.
///
/// It is drawn behind the series unless it says otherwise, in a tint of its colour, as much of it as the style's
/// `markBandOpacity` says. Its label is written inside it at its top.
public struct PantrixChartReferenceBand: PantrixChartMark, Hashable {
    /// The value the band starts at.
    public let y1: Double?
    /// The value it ends at.
    public let y2: Double?
    /// The place the band starts at: what a series' `x` gives for that place.
    public let x1: AnyHashable?
    /// The place it ends at.
    public let x2: AnyHashable?
    /// What is written at the mark, and said of it to a screen reader.
    public let label: String?
    /// The colour the mark is drawn in, or nil for the colour the axes are written in.
    public let color: Color?
    /// Which of the chart's axes of values the mark's values are read by.
    public let axis: PantrixChartYAxis
    /// Where the label is written along the mark.
    public let labelPosition: PantrixChartMarkLabelPosition
    /// Whether the mark is drawn over the series, and not behind them.
    public let inFront: Bool

    /// - Parameters:
    ///   - y1: The value the band starts at, or nil for the axis' foot.
    ///   - y2: The value it ends at, or nil for the axis' top.
    ///   - x1: The place the band starts at, or nil for the first.
    ///   - x2: The place it ends at, or nil for the last.
    ///   - label: What is written in the band, or nil for no words.
    ///   - color: The colour the band is a tint of, or nil for the colour the axes are written in.
    ///   - axis: Which of the chart's axes of values the values are read by.
    ///   - labelPosition: Where the label is written along the band.
    ///   - inFront: Whether the band is drawn over the series.
    public init(
        y1: Double? = nil,
        y2: Double? = nil,
        x1: AnyHashable? = nil,
        x2: AnyHashable? = nil,
        label: String? = nil,
        color: Color? = nil,
        axis: PantrixChartYAxis = .first,
        labelPosition: PantrixChartMarkLabelPosition = .start,
        inFront: Bool = false
    ) {
        precondition(
            (x1 != nil || x2 != nil) != (y1 != nil || y2 != nil),
            "A reference band goes between values or between places, one of them"
        )
        precondition([y1, y2].allSatisfy { $0?.isFinite ?? true }, "A reference band ends at a number")
        self.y1 = y1
        self.y2 = y2
        self.x1 = x1
        self.x2 = x2
        self.label = label
        self.color = color
        self.axis = axis
        self.labelPosition = labelPosition
        self.inFront = inFront
    }
}

extension PantrixChartMark {
    /// The values the mark stands at, which its axis takes in.
    var levels: [Double] {
        switch self {
        case let line as PantrixChartReferenceLine: [line.y].compactMap(\.self)
        case let band as PantrixChartReferenceBand: [band.y1, band.y2].compactMap(\.self)
        default: []
        }
    }

    /// The places the mark stands at, which an axis of moments or numbers takes in.
    var places: [AnyHashable] {
        switch self {
        case let line as PantrixChartReferenceLine: [line.x].compactMap(\.self)
        case let band as PantrixChartReferenceBand: [band.x1, band.x2].compactMap(\.self)
        default: []
        }
    }
}

extension PantrixChartMark where Self == PantrixChartReferenceLine {
    /// A line through the plot: across it at a value, or up it at a place, one of the two.
    ///
    /// - Parameters:
    ///   - y: The value the line stands at, or nil for a line at a place.
    ///   - x: The place the line stands at, or nil for a line at a value.
    ///   - label: What is written at the line, or nil for no words.
    ///   - color: The colour of the line, or nil for the colour the axes are written in.
    ///   - dash: Whether the line is drawn whole, in dashes or in dots.
    public static func line(
        y: Double? = nil,
        x: AnyHashable? = nil,
        label: String? = nil,
        color: Color? = nil,
        dash: PantrixChartDash = .dashed
    ) -> PantrixChartReferenceLine {
        PantrixChartReferenceLine(y: y, x: x, label: label, color: color, dash: dash)
    }
}

extension PantrixChartMark where Self == PantrixChartReferenceBand {
    /// A band of the plot, shaded: across it between two values, or up it between two places, one of the two.
    ///
    /// - Parameters:
    ///   - y1: The value the band starts at, or nil for the axis' foot.
    ///   - y2: The value it ends at, or nil for the axis' top.
    ///   - x1: The place the band starts at, or nil for the first.
    ///   - x2: The place it ends at, or nil for the last.
    ///   - label: What is written in the band, or nil for no words.
    ///   - color: The colour the band is a tint of, or nil for the colour the axes are written in.
    public static func band(
        y1: Double? = nil,
        y2: Double? = nil,
        x1: AnyHashable? = nil,
        x2: AnyHashable? = nil,
        label: String? = nil,
        color: Color? = nil
    ) -> PantrixChartReferenceBand {
        PantrixChartReferenceBand(y1: y1, y2: y2, x1: x1, x2: x2, label: label, color: color)
    }
}
