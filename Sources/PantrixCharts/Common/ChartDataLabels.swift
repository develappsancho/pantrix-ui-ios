import Foundation
import PantrixComponents
import PantrixFoundation

/// The values of a series written in the chart, each at its mark: over a point of a line, at the end of a bar, and
/// inside a bar of a stack, in the one of black and white that reads better on the bar's colour.
///
/// ```swift
/// PantrixBarSeries(key: "revenue", name: "Revenue", data: months, x: { $0.name }, y: { $0.revenue },
///     labels: PantrixChartDataLabels(position: .insideEnd, total: true))
/// ```
///
/// A value has its label where the label has room. Placed by itself, one that would stand on another, or reach out of
/// the chart, is written under its point instead, or inside the end of its bar; where it has no room there either it is
/// left out, as is one that a bar is too small to hold. Placed where its `position` says, it has no other place. The
/// tooltip and the screen reader still have the value. A chart of more than two hundred places writes none.
///
/// A line the chart draws to read the values by, through a label, is covered where the label is.
///
/// Its `position`, its `total` and its `priority` are of a chart with axes: a pie and a heatmap write their labels
/// where they do.
public struct PantrixChartDataLabels {
    /// How a value is written. Left out, it is written as the axis the series is read by writes its values, and where
    /// that says nothing in the theme's language, short from ten thousand on. In a stack that stands as shares, it is
    /// given a value's share, and left out the share is written as a share of a hundred.
    public let format: ((Double) -> String)?
    /// Where on its bar a value is written. A point of a line has its label over it, or under it where it has no room
    /// over it, whatever this says.
    public let position: PantrixChartDataLabelPosition
    /// Whether what a stack of the series comes to at each place is written past its end: over the stack where it comes
    /// to nought or more, and under it where it comes to less. One series of the stack asking for it is enough.
    public let total: Bool
    /// Which of the series' values has its label first where two would stand on each other. What a stack comes to is
    /// written before the values of any series.
    public let priority: PantrixChartDataLabelPriority

    /// - Parameters:
    ///   - format: How a value is written, or nil for the axis' way.
    ///   - position: Where on its bar a value is written.
    ///   - total: Whether what a stack of the series comes to at each place is written past its end.
    ///   - priority: Which of the series' values has its label first where two would stand on each other.
    public init(
        format: ((Double) -> String)? = nil,
        position: PantrixChartDataLabelPosition = .auto,
        total: Bool = false,
        priority: PantrixChartDataLabelPriority = .inOrder
    ) {
        self.format = format
        self.position = position
        self.total = total
        self.priority = priority
    }
}

/// Which values of a series have their labels first where a chart has no room for all of them: what is written first
/// keeps its place, and what would stand on it goes elsewhere or is left out.
///
/// The series of a chart that ask for the largest are written together, whichever of them a value is of, then those
/// that ask for the latest, and after them the series that ask for neither, one after another as they are given.
public enum PantrixChartDataLabelPriority: Hashable, Sendable, CaseIterable {
    /// The values as they come: series by series, and in each from its first place to its last.
    case inOrder
    /// The value furthest from nought first: what a chart is read for where its peaks matter. Of two series that are
    /// read by different axes, the one that goes further along its own axis.
    case largest
    /// The value at the last place first: what a chart is read for where the present matters.
    case latest
}

/// Where on its bar a value's label is written. Along a bar, the end is where its value is, and the start where the bar
/// stands: on nought, on the bar of its stack before it, at the lower value of a range.
public enum PantrixChartDataLabelPosition: Hashable, Sendable, CaseIterable {
    /// Where it has room: past the end of a bar that stands by itself, or inside that end where it has none there; in
    /// the middle of a bar of a stack.
    case auto
    /// Past the end of the bar. In a stack, where the bar of the next value stands, it is written inside the end of its
    /// own bar instead.
    case outside
    /// Inside the bar, at its end.
    case insideEnd
    /// In the middle of the bar.
    case center
    /// Inside the bar, at its start.
    case insideStart
}

/// How a line with more points in view than its plot has room for is drawn through fewer of them.
public enum PantrixChartDecimationAlgorithm: Hashable, Sendable, CaseIterable {
    /// Of the values that stand in one column of the plot, a point wide, the first, the highest, the lowest and the
    /// last: the line goes as high and as low there as the whole line would, its peaks and its dips among them.
    case minMax
    /// As many values as the plot is points wide, each the one of its share of the values that makes the largest
    /// triangle with the one kept before it and the share after it (Largest-Triangle-Three-Buckets, Steinarsson,
    /// 2013): the line keeps its shape with a value to a point, though a peak between two kept ones is cut off.
    case lttb
}

/// What a chart does with a line, or with the band of a range, that has more points in view than it can draw apart:
/// given to a chart as its `decimation`, it draws the line, or both lines of the band, through some of them, straight
/// from one to the next, and the points have no marks. A chart given none draws every point, as many as there are.
///
/// ```swift
/// PantrixLineChart(data: readings, x: { $0.time }, values: levels,
///     decimation: PantrixChartDecimation(threshold: 2000))
/// ```
public struct PantrixChartDecimation: Hashable, Sendable {
    /// How many places of a line may be in view before it is thinned. Left out, twice as many as the plot is points
    /// wide.
    public let threshold: Int?
    /// Which of the points are kept.
    public let algorithm: PantrixChartDecimationAlgorithm

    /// - Parameters:
    ///   - threshold: How many places of a line may be in view before it is thinned, or nil for twice as many as the
    ///     plot is points wide.
    ///   - algorithm: Which of the points are kept.
    public init(threshold: Int? = nil, algorithm: PantrixChartDecimationAlgorithm = .minMax) {
        precondition(threshold ?? 0 >= 0, "A line is thinned past a count of its points: \(threshold ?? 0)")
        self.threshold = threshold
        self.algorithm = algorithm
    }
}
