import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One run of values in a `PantrixChart`: what is drawn for it, and the rows it is read from.
///
/// A series carries its own rows. Two series of one chart may be read from one list or from two, and need not stand at
/// the same places: the chart sets out every place any of them names, in the order they are first named, and a series
/// has no value where it names none.
///
/// The kinds of series are the kinds of mark a chart draws: a `PantrixLineSeries`, which is an area too where it is
/// filled, a `PantrixBarSeries`, a `PantrixRangeSeries` of two values at a place, a `PantrixWaterfallSeries` of steps,
/// and a `PantrixCandlestickSeries` of four values at a place. Kinds mix in one chart. A chart draws these alone: a
/// type of an app's own is none of them.
public protocol PantrixChartSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change: what the legend
    /// keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in
    /// small letters and digits.
    var key: String { get }
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    var name: String { get }
    /// The colour the series is drawn in. Nil, it is the theme's chart colour for its place among the series of the
    /// chart.
    var color: Color? { get }
    /// What the series is stacked with. The series of a chart that name the same stack stand on one another at each
    /// place, in the order they are given. A value under nought goes down from nought. Nil, a series stands on nought
    /// by itself. A stack is of the series of one axis.
    var stack: String? { get }
    /// Which of the chart's axes of values the series is read by. A series on the second is set out by a scale of its
    /// own, written at the chart's other side: for values of another kind than the first axis', a share beside an
    /// amount.
    var axis: PantrixChartYAxis { get }
    /// The series' values written at its marks, or nil for none.
    var labels: PantrixChartDataLabels? { get }
}

/// A series as a chart draws it: what the library's own kinds have and no other type can.
protocol DrawnSeries: PantrixChartSeries {
    var drawing: SeriesKind { get }

    /// The series as it is read from its rows.
    func points() -> [SeriesPoint]
}

/// What a series is drawn as.
enum SeriesKind {
    case line(LineLook)
    case bar(isBehind: Bool, pattern: PantrixChartPattern?)
    case range(RangeLook)
    case waterfall(connects: Bool)
    case candles(PantrixCandleKind, isHollow: Bool)
}

struct LineLook {
    var curve: PantrixChartCurve
    var fill: PantrixChartFill
    var marker: PantrixChartMarker
    var dash: PantrixChartDash?
    var missing: PantrixChartMissing
    var pattern: PantrixChartPattern?
}

struct RangeLook {
    var kind: PantrixRangeKind
    var curve: PantrixChartCurve
    var hasLines: Bool
    var dash: PantrixChartDash?
    var marker: PantrixChartMarker
    var opacity: Double
    var pattern: PantrixChartPattern?
}

/// How much of its colour a tint has where nothing says: about a sixth.
let fillTint = 0.16

/// A point of a series: where it stands, and its value, or nil where the row has none.
struct SeriesPoint {
    var x: AnyHashable
    var value: Double?
    /// Where the value's mark starts, for a series whose marks start where its rows say: the lower value of a range,
    /// the opening of a candle.
    var from: Double?
    /// Whether the row is a total of a waterfall.
    var isTotal = false
    /// The highest and the lowest a candle reached.
    var high: Double?
    var low: Double?
    /// The colour of the point's own mark, a candle's, or nil for the colour its series gives.
    var color: Color?
}

extension Double {
    /// This value, or nil where it is no number or has no end.
    var drawn: Double? { isFinite ? self : nil }
}

/// A series drawn as a line through its points, and as an area where the room under the line is filled.
///
/// ```swift
/// PantrixLineSeries(key: "visits", name: "Visits", data: days, x: { $0.day }, y: { $0.visits })
/// ```
///
/// `x` says where a row stands along the chart: a name, a day, anything that is equal to itself; the chart writes it
/// with its axis' `label`, and as it writes itself where that is left out. Where every row of the chart gives a moment,
/// a `Date`, the places are set out by time: see `PantrixChartTime`. `y` is the row's value, and nil where it has none:
/// what the line does there is `missing`'s to say. A value that is no number, or has no end, is taken as none.
public struct PantrixLineSeries<Row>: PantrixChartSeries, DrawnSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The rows, in the order the line goes through them.
    public let data: [Row]
    /// Where a row stands along the chart.
    public let x: (Row) -> AnyHashable
    /// A row's value, or nil where it has none.
    public let y: (Row) -> Double?
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// How the line goes from a point to the next.
    public let curve: PantrixChartCurve
    /// What the room between the line and nought is filled with: nothing, for a line.
    public let fill: PantrixChartFill
    /// What marks each point. A point with none before it and none after is always marked: a line through one point has
    /// nothing to show. Where the chart's patterns are on, a line that marks its points with none has a mark in turn
    /// from the fourth line of its chart on.
    public let marker: PantrixChartMarker
    /// Whether the line is drawn whole, in dashes or in dots: a way to tell a series by more than its colour, and what
    /// a forecast or a target is told from what was measured by. Nil, it is drawn whole, and where the chart's patterns
    /// are on, as its place among the chart's series says.
    public let dash: PantrixChartDash?
    /// What the line does where a row has no value.
    public let missing: PantrixChartMissing
    /// What the series is stacked with, or nil for a series that stands by itself.
    public let stack: String?
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis
    /// The values written at the series' marks, or nil for none.
    public let labels: PantrixChartDataLabels?
    /// The texture the room between the line and nought is filled with besides its colour, where it is filled. Nil,
    /// none, and where the chart's patterns are on, its turn by its place among the chart's series.
    public let pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows, in the order the line goes through them.
    ///   - x: Where a row stands along the chart.
    ///   - y: A row's value, or nil where it has none.
    ///   - color: The colour the series is drawn in, or nil for the theme's.
    ///   - curve: How the line goes from a point to the next.
    ///   - fill: What the room between the line and nought is filled with.
    ///   - marker: What marks each point.
    ///   - dash: Whether the line is drawn whole, in dashes or in dots, or nil for the chart's way.
    ///   - missing: What the line does where a row has no value.
    ///   - stack: What the series is stacked with, or nil for a series by itself.
    ///   - axis: Which of the chart's axes of values the series is read by.
    ///   - labels: The series' values written over its points, or nil for none.
    ///   - pattern: The texture its fill is drawn with, or nil for the chart's way.
    public init(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        color: Color? = nil,
        curve: PantrixChartCurve = .linear,
        fill: PantrixChartFill = .none,
        marker: PantrixChartMarker = .none,
        dash: PantrixChartDash? = nil,
        missing: PantrixChartMissing = .gap,
        stack: String? = nil,
        axis: PantrixChartYAxis = .first,
        labels: PantrixChartDataLabels? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        self.key = key
        self.name = name
        self.data = data
        self.x = x
        self.y = y
        self.color = color
        self.curve = curve
        self.fill = fill
        self.marker = marker
        self.dash = dash
        self.missing = missing
        self.stack = stack
        self.axis = axis
        self.labels = labels
        self.pattern = pattern
    }

    var drawing: SeriesKind {
        .line(LineLook(curve: curve, fill: fill, marker: marker, dash: dash, missing: missing, pattern: pattern))
    }

    func points() -> [SeriesPoint] { data.map { SeriesPoint(x: x($0), value: y($0)?.drawn) } }
}

/// A series drawn as a bar at each of its places, from nought to its value.
///
/// ```swift
/// PantrixBarSeries(key: "revenue", name: "Revenue", data: months, x: { $0.name }, y: { $0.revenue })
/// ```
///
/// The bars of a chart's series stand side by side at a place, each in its series' colour, and the series that name the
/// same `stack` share one bar there, each on top of the one before it. A bar goes up from nought for a value over it
/// and down for one under it; a row with no value has no bar.
///
/// A chart that has bars gives each place a band of its width, and a line of the same chart goes through the middles of
/// the bands. Its axis of values starts at nought unless the axis says otherwise: a bar's length is read as an amount.
///
/// A series `behind` the others takes no bar of its own at a place: its bar is as wide as all of the place's bars side
/// by side, and is drawn before every series that is not behind, the volume of a day under its candle.
public struct PantrixBarSeries<Row>: PantrixChartSeries, DrawnSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The rows.
    public let data: [Row]
    /// Where a row stands along the chart: a name, a day, anything that is equal to itself.
    public let x: (Row) -> AnyHashable
    /// A row's value, or nil where it has none.
    public let y: (Row) -> Double?
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// What the series is stacked with, or nil for a series that stands by itself.
    public let stack: String?
    /// Whether the series' bars stand behind those of the other series, as wide as all of them, rather than beside
    /// them. A series behind is in no `stack`.
    public let behind: Bool
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis
    /// The values written at the series' marks, or nil for none.
    public let labels: PantrixChartDataLabels?
    /// The texture the bars are drawn with besides their colour. Nil, none, and where the chart's patterns are on, its
    /// turn by its place among the chart's series.
    public let pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: Where a row stands along the chart.
    ///   - y: A row's value, or nil where it has none.
    ///   - color: The colour the series is drawn in, or nil for the theme's.
    ///   - stack: What the series is stacked with, or nil for a series by itself.
    ///   - behind: Whether the series' bars stand behind those of the other series, as wide as all of them.
    ///   - axis: Which of the chart's axes of values the series is read by.
    ///   - labels: The series' values written at the ends of its bars, and inside the bars of a stack, or nil for none.
    ///   - pattern: The texture the bars are drawn with, or nil for the chart's way.
    public init(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        color: Color? = nil,
        stack: String? = nil,
        behind: Bool = false,
        axis: PantrixChartYAxis = .first,
        labels: PantrixChartDataLabels? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        precondition(!behind || stack == nil, "A series of bars behind the others stands in no stack: \(key)")
        self.key = key
        self.name = name
        self.data = data
        self.x = x
        self.y = y
        self.color = color
        self.stack = stack
        self.behind = behind
        self.axis = axis
        self.labels = labels
        self.pattern = pattern
    }

    var drawing: SeriesKind { .bar(isBehind: behind, pattern: pattern) }

    func points() -> [SeriesPoint] { data.map { SeriesPoint(x: x($0), value: y($0)?.drawn) } }
}

/// What a `PantrixRangeSeries` draws between the two values it has at a place.
public enum PantrixRangeKind: Hashable, Sendable, CaseIterable {
    /// A band from place to place, between the line through the lower values and the line through the higher.
    case area
    /// A bar at each place, from its lower value to its higher: a bar that stands on no axis.
    case bar
}

/// A series of two values at each place, drawn as what lies between them: the least and the most of a day, the bounds a
/// forecast is trusted within, the hours a shift starts and ends at.
///
/// ```swift
/// PantrixRangeSeries(key: "temperature", name: "Temperature", data: days, x: { $0.name }, low: { $0.coldest },
///     high: { $0.warmest })
/// ```
///
/// As an `area` it is a band between two lines, tinted in the series' colour; as a `bar` a bar at each place that
/// starts at the one value and ends at the other, round at both of its ends. A line over a band, a forecast within its
/// bounds, is a `PantrixLineSeries` given after it in the same chart.
///
/// Nothing of a range stands on nought, so its axis does not take nought in for it, and a range does not stack. A row
/// that has no `low` or no `high` has neither: the band stops before it and starts again after it. Which of the two is
/// the greater does not matter to what is drawn.
///
/// The tooltip and a screen reader are given both values with a dash between them, and a press is handed the higher as
/// the point's `value` and the lower as its `from`.
public struct PantrixRangeSeries<Row>: PantrixChartSeries, DrawnSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The rows.
    public let data: [Row]
    /// Where a row stands along the chart: a name, a day, anything that is equal to itself.
    public let x: (Row) -> AnyHashable
    /// A row's lower value, or nil where it has none.
    public let low: (Row) -> Double?
    /// A row's higher value, or nil where it has none.
    public let high: (Row) -> Double?
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// Whether the range is a band from place to place or a bar at each place.
    public let kind: PantrixRangeKind
    /// How the two lines of a band go from a point to the next. A bar has no line.
    public let curve: PantrixChartCurve
    /// Whether the two lines of a band are drawn, or the tint between them alone.
    public let lines: Bool
    /// Whether the two lines are drawn whole, in dashes or in dots, or nil for the chart's way.
    public let dash: PantrixChartDash?
    /// The mark drawn on each point of the two lines, where they are drawn or not.
    public let marker: PantrixChartMarker
    /// How much of the series' colour the tint between the lines has: from none, a band of its lines alone, to all of
    /// it.
    public let fillOpacity: Double
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis
    /// The values written at the series' marks, or nil for none.
    public let labels: PantrixChartDataLabels?
    /// The texture the band or the bars are drawn with besides their colour, or nil for the chart's way.
    public let pattern: PantrixChartPattern?

    /// A range stands on nothing, and nothing stands on it.
    public var stack: String? { nil }

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: Where a row stands along the chart.
    ///   - low: A row's lower value, or nil where it has none.
    ///   - high: A row's higher value, or nil where it has none.
    ///   - color: The colour the series is drawn in, or nil for the theme's.
    ///   - kind: Whether the range is a band from place to place or a bar at each place.
    ///   - curve: How the two lines of a band go from a point to the next.
    ///   - lines: Whether the two lines of a band are drawn, or the tint between them alone.
    ///   - dash: Whether the two lines are drawn whole, in dashes or in dots, or nil for the chart's way.
    ///   - marker: The mark drawn on each point of the two lines.
    ///   - fillOpacity: How much of the series' colour the tint between the lines has, from nought to one.
    ///   - axis: Which of the chart's axes of values the series is read by.
    ///   - labels: The two values written at the range's ends, or nil for none.
    ///   - pattern: The texture the band or the bars are drawn with, or nil for the chart's way.
    public init(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        low: @escaping (Row) -> Double?,
        high: @escaping (Row) -> Double?,
        color: Color? = nil,
        kind: PantrixRangeKind = .area,
        curve: PantrixChartCurve = .linear,
        lines: Bool = true,
        dash: PantrixChartDash? = nil,
        marker: PantrixChartMarker = .none,
        fillOpacity: Double = 0.16,
        axis: PantrixChartYAxis = .first,
        labels: PantrixChartDataLabels? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        precondition((0...1).contains(fillOpacity), "A tint is a share of a colour, none to all of it: \(fillOpacity)")
        self.key = key
        self.name = name
        self.data = data
        self.x = x
        self.low = low
        self.high = high
        self.color = color
        self.kind = kind
        self.curve = curve
        self.lines = lines
        self.dash = dash
        self.marker = marker
        self.fillOpacity = fillOpacity
        self.axis = axis
        self.labels = labels
        self.pattern = pattern
    }

    var drawing: SeriesKind {
        .range(
            RangeLook(
                kind: kind,
                curve: curve,
                hasLines: lines,
                dash: dash,
                marker: marker,
                opacity: fillOpacity,
                pattern: pattern
            )
        )
    }

    func points() -> [SeriesPoint] {
        data.map { row in
            // A range of one value is no range: the row has both, or it has none.
            guard let from = low(row)?.drawn, let to = high(row)?.drawn else { return SeriesPoint(x: x(row)) }
            return SeriesPoint(x: x(row), value: to, from: from)
        }
    }
}

/// A series whose values are steps: each bar starts where the one before it ended, so that the chart shows how an
/// amount comes about, what was added to it and what was taken from it on the way.
///
/// ```swift
/// PantrixWaterfallSeries(key: "cash", name: "Cash", data: moves, x: { $0.name }, y: { $0.amount },
///     total: { $0.isTotal })
/// ```
///
/// A row's value is what the row adds, and under nought what it takes away. A step that adds is drawn in the chart's
/// `rising` colour and one that takes away in its `falling` colour, which a chart's `colors` say; a thin line leads
/// from the end of each bar to where the next begins.
///
/// A row that `total` says is a total stands on nought and shows what the steps before it come to: its own value is not
/// asked for. A total that does have a value is where the count starts again: an opening amount before the first step,
/// or a count taken up again from a known figure. Totals are drawn in the series' own `color`.
///
/// A row with no value is a step of nothing, and has no bar. A waterfall does not stack, and its axis takes nought in.
///
/// In the tooltip and to a screen reader a step is what it adds, with its sign, and a total what it comes to. A press
/// is handed the step as the point's `value` and the level it starts from as its `from`.
public struct PantrixWaterfallSeries<Row>: PantrixChartSeries, DrawnSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The rows, in the order their steps are counted.
    public let data: [Row]
    /// Where a row stands along the chart: a name, a day, anything that is equal to itself.
    public let x: (Row) -> AnyHashable
    /// What a row adds, under nought what it takes away, or nil where it has no value. For a total, the amount the
    /// count starts again from, or nil for what the steps before it come to.
    public let y: (Row) -> Double?
    /// Whether a row is a total. Nil, the series has none.
    public let total: ((Row) -> Bool)?
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// Whether a line leads from the end of each bar to the next.
    public let connectors: Bool
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis
    /// The values written at the series' marks, or nil for none.
    public let labels: PantrixChartDataLabels?

    /// The steps of a waterfall stand on one another along the chart, and on nothing at a place.
    public var stack: String? { nil }

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows, in the order their steps are counted.
    ///   - x: Where a row stands along the chart.
    ///   - y: What a row adds, or under nought what it takes away.
    ///   - total: Whether a row is a total, or nil for a series that has none.
    ///   - color: The colour of the totals, or nil for the theme's.
    ///   - connectors: Whether a line leads from the end of each bar to the next.
    ///   - axis: Which of the chart's axes of values the series is read by.
    ///   - labels: What each bar stands for written at its end, or nil for none.
    public init(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        total: ((Row) -> Bool)? = nil,
        color: Color? = nil,
        connectors: Bool = true,
        axis: PantrixChartYAxis = .first,
        labels: PantrixChartDataLabels? = nil
    ) {
        self.key = key
        self.name = name
        self.data = data
        self.x = x
        self.y = y
        self.total = total
        self.color = color
        self.connectors = connectors
        self.axis = axis
        self.labels = labels
    }

    var drawing: SeriesKind { .waterfall(connects: connectors) }

    func points() -> [SeriesPoint] {
        data.map { SeriesPoint(x: x($0), value: y($0)?.drawn, isTotal: total?($0) ?? false) }
    }
}

/// How a `PantrixCandlestickSeries` draws the four values of a place.
public enum PantrixCandleKind: Hashable, Sendable, CaseIterable {
    /// A body from the opening to the close, with a wick through its middle from the lowest to the highest.
    case candle
    /// A line from the lowest to the highest, with a tick before it at the opening and one after it at the close: an
    /// OHLC bar, which stays apart from its neighbours where candles would crowd.
    case ohlc
}

/// A series of four values at a place: what something opened at there and closed at, and the highest and the lowest it
/// reached between the two, as a price does in a day of trading.
///
/// ```swift
/// PantrixCandlestickSeries(key: "price", name: "Price", data: days, x: { $0.day }, open: { $0.open },
///     high: { $0.high }, low: { $0.low }, close: { $0.close })
/// ```
///
/// A candle that closes over its opening is drawn in the chart's `rising` colour and one that closes under it in its
/// `falling` colour, which a chart's `colors` say; one that closes where it opened is a line across, in the series' own
/// `color`. A `hollow` series draws the body of a candle that closes over its opening as its outline alone, which tells
/// the two ways apart without their colours. `colorOf` gives a candle a colour of its own, a day of news in another.
///
/// A row has all four values or none: where one is missing, or is no number, the place has no candle. The wick reaches
/// at least as far as the body does.
///
/// In the tooltip a candle has a row for each of its four values, called by what it is in the theme's language, and a
/// screen reader is told the same. A press is handed the close as the point's `value`, the opening as its `from`, and
/// the two ends of the wick as its `high` and its `low`.
///
/// A chart that has candles gives each place a band of its width, as a chart with bars does. Its axis of values does
/// not take nought in by itself: what is read is how the values move, not how large they are. The series is of no
/// stack, and writes no values at its marks.
public struct PantrixCandlestickSeries<Row>: PantrixChartSeries, DrawnSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The rows.
    public let data: [Row]
    /// Where a row stands along the chart: a moment, a day's name, anything that is equal to itself.
    public let x: (Row) -> AnyHashable
    /// What the row opened at.
    public let open: (Row) -> Double?
    /// The highest it reached.
    public let high: (Row) -> Double?
    /// The lowest it reached.
    public let low: (Row) -> Double?
    /// What it closed at.
    public let close: (Row) -> Double?
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// Whether a place is drawn as a candle or as an OHLC bar.
    public let kind: PantrixCandleKind
    /// Whether the body of a candle that closes over its opening is its outline alone. An OHLC bar has no body, and is
    /// drawn the same either way.
    public let hollow: Bool
    /// The colour of a row's candle, or nil for the colour of the way it went.
    public let colorOf: ((Row) -> Color?)?
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis

    /// A candle stands where its own opening is: it is of no stack.
    public var stack: String? { nil }
    /// A candle has four values and no one place for a label: none is written.
    public var labels: PantrixChartDataLabels? { nil }

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: Where a row stands along the chart.
    ///   - open: What the row opened at.
    ///   - high: The highest it reached.
    ///   - low: The lowest it reached.
    ///   - close: What it closed at.
    ///   - color: The colour of a candle that closes where it opened, or nil for the theme's.
    ///   - kind: Whether a place is drawn as a candle or as an OHLC bar.
    ///   - hollow: Whether the body of a candle that closes over its opening is its outline alone.
    ///   - colorOf: The colour of a row's candle, or nil for the colour of the way it went.
    ///   - axis: Which of the chart's axes of values the series is read by.
    public init(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        open: @escaping (Row) -> Double?,
        high: @escaping (Row) -> Double?,
        low: @escaping (Row) -> Double?,
        close: @escaping (Row) -> Double?,
        color: Color? = nil,
        kind: PantrixCandleKind = .candle,
        hollow: Bool = false,
        colorOf: ((Row) -> Color?)? = nil,
        axis: PantrixChartYAxis = .first
    ) {
        self.key = key
        self.name = name
        self.data = data
        self.x = x
        self.open = open
        self.high = high
        self.low = low
        self.close = close
        self.color = color
        self.kind = kind
        self.hollow = hollow
        self.colorOf = colorOf
        self.axis = axis
    }

    var drawing: SeriesKind { .candles(kind, isHollow: hollow) }

    func points() -> [SeriesPoint] {
        data.map { row in
            guard let open = open(row)?.drawn, let high = high(row)?.drawn, let low = low(row)?.drawn,
                let close = close(row)?.drawn
            else { return SeriesPoint(x: x(row)) }
            // The wick goes from the least of the four to the most: no shorter than the body.
            return SeriesPoint(
                x: x(row),
                value: close,
                from: open,
                high: max(open, high, low, close),
                low: min(open, high, low, close),
                color: colorOf?(row)
            )
        }
    }
}

/// One value of the rows a chart is read from, as a series of it: for the charts that take their rows once and name
/// each series by what it reads from a row.
///
/// ```swift
/// PantrixChartValue("desktop", "Desktop") { $0.desktop }
/// ```
public struct PantrixChartValue<Row> {
    /// What tells the series from the others of its chart, and stays the same while its values change.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place among the chart's series.
    public let color: Color?
    /// Whether its line is drawn whole, in dashes or in dots, or nil for the chart's way. A bar has no line.
    public let dash: PantrixChartDash?
    /// What marks each of its points. A bar has none.
    public let marker: PantrixChartMarker
    /// Which of the chart's axes of values the series is read by.
    public let axis: PantrixChartYAxis
    /// The texture its bars, or the room under its line where that is filled, are drawn with, or nil for the chart's
    /// way.
    public let pattern: PantrixChartPattern?
    /// A row's value, or nil where it has none.
    public let y: (Row) -> Double?

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - color: The colour the series is drawn in, or nil for the theme's.
    ///   - dash: Whether its line is drawn whole, in dashes or in dots, or nil for the chart's way.
    ///   - marker: What marks each of its points.
    ///   - axis: Which of the chart's axes of values the series is read by.
    ///   - pattern: The texture its fills are drawn with, or nil for the chart's way.
    ///   - y: A row's value, or nil where it has none.
    public init(
        _ key: String,
        _ name: String,
        color: Color? = nil,
        dash: PantrixChartDash? = nil,
        marker: PantrixChartMarker = .none,
        axis: PantrixChartYAxis = .first,
        pattern: PantrixChartPattern? = nil,
        y: @escaping (Row) -> Double?
    ) {
        self.key = key
        self.name = name
        self.color = color
        self.dash = dash
        self.marker = marker
        self.axis = axis
        self.pattern = pattern
        self.y = y
    }
}
