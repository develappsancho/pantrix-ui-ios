import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Which of a chart's axes of values a series, or a mark at a value, is read by.
public enum PantrixChartYAxis: Hashable, Sendable, CaseIterable {
    /// The chart's axis of values, written where lines start: its `yAxis`.
    case first
    /// The chart's second axis of values, written at its other side: its `secondYAxis`.
    case second
}

/// An axis of a `PantrixChart`: what is written along it, the lines drawn from it, and, for an axis of values, how far
/// it goes.
///
/// A chart has an axis along which its series stand, the places their rows name, and an axis of the values they have
/// there; a chart whose series are of two kinds of value, an amount and a share of it, has a second axis of values at
/// its other side. Each takes what applies to it and leaves the rest: the places have no least and no most, the values
/// no `label`.
///
/// ```swift
/// PantrixChart(series: series, yAxis: PantrixChartAxis(title: "Visits", format: { theme.strings.compact($0) }))
/// ```
///
/// Nil in the place of an axis draws nothing of it: no labels, no line, no grid. The series are set out by it all the
/// same.
public struct PantrixChartAxis {
    /// What the axis measures, written beside it: under the places, and turned along the side of the values.
    public var title: String?
    /// Whether the places, or the values at the grid's lines, are written. Where the places do not all have room, every
    /// second, or third, is written, and the same ones as the chart's width changes little.
    public var labels: Bool
    /// Whether a line is drawn along the axis. Left out, the places have one, under them, and the values have none.
    public var line: Bool?
    /// Whether a line is drawn across the chart at each of the axis' marks. Left out, the values have them and the
    /// places do not; a second axis of values has them where the first axis is not drawn, at its own marks.
    public var grid: Bool?
    /// About how many values are marked along an axis of values. They stand at round numbers, and no nearer each other
    /// than that many would: there may be fewer. Nought marks as many as have room.
    public var ticks: Int
    /// The values marked along an axis of values, in the place of round steps: `[0, 6, 12, 18, 24]` for the hours of a
    /// day. Those that lie between the axis' ends are marked; an end that is not named goes as far as the farthest of
    /// them and of the values the axis shows. A `numeric` axis of places marks the places it is given in the same way.
    public var values: [Double]?
    /// The least value the axis shows. Left out, it is a round number under the least of the values, or nought where
    /// `startFromZero` says so.
    public var min: Double?
    /// The most the axis shows. Left out, it is a round number over the most of the values.
    public var max: Double?
    /// Whether an axis of values starts at nought though every value is far over it, or ends there though every value
    /// is under it. Left out, it does where a series is filled or has bars, since their height is read as an amount,
    /// and does not for lines alone, whose rise and fall is what is read.
    public var startFromZero: Bool?
    /// How a value of the axis is written: beside the axis, in the tooltip and to a screen reader. Left out, beside the
    /// axis a value is written short from ten thousand on, and everywhere else in full, in the theme's language.
    public var format: ((Double) -> String)?
    /// How a place is written, given what a series' `x` gave for it: under the chart, as the tooltip's heading and to a
    /// screen reader. Left out, it is written as it writes itself, and a whole number in the theme's digits. In a chart
    /// whose places are moments it says how a place is written in the tooltip and to a screen reader, and the axis'
    /// marks are `time`'s to write.
    public var label: ((AnyHashable) -> String)?
    /// For a chart whose places are moments, every one a `Date`: how they are written and by which clock. Left out, in
    /// the theme's language and by the screen's `pantrixClock`.
    public var time: PantrixChartTime?
    /// Whether an axis of places whose places are all numbers sets them out by their numbers: in their order, as far
    /// apart as they are, with the axis marked at round numbers; and a mark of the chart at any number between them.
    /// Left out, numbers are names like any other, at even steps in the order the rows name them: years, the numbers of
    /// the weeks.
    public var numeric: Bool
    /// How a place is written where its name is more than its words: a colour or a weight of its own, and a second line
    /// under it. It is read in the place of `label`. The tooltip's heading and a screen reader say both lines, and
    /// nothing of the colour.
    public var placeLabel: ((AnyHashable) -> PantrixChartPlaceLabel)?

    /// - Parameters:
    ///   - title: What the axis measures, written beside it.
    ///   - labels: Whether the places, or the values at the grid's lines, are written.
    ///   - line: Whether a line is drawn along the axis, or nil for the chart's way.
    ///   - grid: Whether a line is drawn across the chart at each of the axis' marks, or nil for the chart's way.
    ///   - ticks: About how many values are marked, or nought for as many as have room.
    ///   - values: The values marked, in the place of round steps.
    ///   - min: The least value the axis shows.
    ///   - max: The most the axis shows.
    ///   - startFromZero: Whether an axis of values takes nought in, or nil for the chart's way.
    ///   - format: How a value of the axis is written.
    ///   - label: How a place is written.
    ///   - time: How places that are moments are written, and by which clock.
    ///   - numeric: Whether places that are numbers stand where their numbers are.
    ///   - placeLabel: How a place is written where its name is more than its words.
    public init(
        title: String? = nil,
        labels: Bool = true,
        line: Bool? = nil,
        grid: Bool? = nil,
        ticks: Int = 0,
        values: [Double]? = nil,
        min: Double? = nil,
        max: Double? = nil,
        startFromZero: Bool? = nil,
        format: ((Double) -> String)? = nil,
        label: ((AnyHashable) -> String)? = nil,
        time: PantrixChartTime? = nil,
        numeric: Bool = false,
        placeLabel: ((AnyHashable) -> PantrixChartPlaceLabel)? = nil
    ) {
        precondition(ticks >= 0, "An axis marks no fewer values than none: \(ticks)")
        precondition([min, max].allSatisfy { $0?.isFinite ?? true }, "An axis ends at a number")
        if let min, let max { precondition(min < max, "An axis goes from its least up to its most: \(min) to \(max)") }
        precondition(
            values.map { !$0.isEmpty && $0.allSatisfy(\.isFinite) } ?? true,
            "An axis is marked at one number at the least, and at numbers"
        )
        self.title = title
        self.labels = labels
        self.line = line
        self.grid = grid
        self.ticks = ticks
        self.values = values
        self.min = min
        self.max = max
        self.startFromZero = startFromZero
        self.format = format
        self.label = label
        self.time = time
        self.numeric = numeric
        self.placeLabel = placeLabel
    }
}

/// How one place of a chart's axis of places is written, where its name is more than its words: what a
/// `PantrixChartAxis`' `placeLabel` gives for each place.
///
/// ```swift
/// // A day's number, its weekday under it, and the weekend in the colour of its bars.
/// PantrixChartAxis(placeLabel: { place in
///     let day = place as! Day
///     return PantrixChartPlaceLabel(day.number, secondLine: day.weekday, color: day.isWeekend ? weekendColor : nil)
/// })
/// ```
public struct PantrixChartPlaceLabel: Hashable, Sendable {
    /// The place's name, as the axis writes it: the line nearest the plot.
    public var text: String
    /// What is written under the name, in a smaller type: a day's number with the name of its weekday under it, a month
    /// with its year. Where the names are turned, or written beside a turned plot, it follows the name on its line.
    public var secondLine: String?
    /// What both lines are written in, or nil for the axis' own colour. A colour that reads on the chart's ground is
    /// the caller's to choose.
    public var color: Color?
    /// How heavy both lines are written, or nil for the axis' own weight. The axis makes room for a heavier name.
    public var weight: Font.Weight?

    /// - Parameters:
    ///   - text: The place's name, as the axis writes it.
    ///   - secondLine: What is written under the name, or nil for a name of one line.
    ///   - color: What both lines are written in, or nil for the axis' own colour.
    ///   - weight: How heavy both lines are written, or nil for the axis' own weight.
    public init(_ text: String, secondLine: String? = nil, color: Color? = nil, weight: Font.Weight? = nil) {
        self.text = text
        self.secondLine = secondLine
        self.color = color
        self.weight = weight
    }
}

/// What a chart's axis of time counts in, where it writes a moment: from the finest to the coarsest.
public enum PantrixChartTimeUnit: Hashable, Sendable, CaseIterable, Comparable {
    /// Seconds, the finest unit the axis counts in.
    case second
    /// Minutes.
    case minute
    /// Hours.
    case hour
    /// Days.
    case day
    /// Months.
    case month
    /// Years, the coarsest unit the axis counts in.
    case year
}

/// How a chart whose places are moments writes them, and by which clock: what its axis of places is given as its
/// `time`.
///
/// A chart's places are moments where every one of them is a `Date`. Such a chart sets its places out where their
/// moments are, in the order of time, whatever the order of its rows: two days apart are twice as far from each other
/// as one, and a day with no row is a gap. Its axis is marked at round moments, each hour, each day, each month, as
/// many as have room, and each mark is written by what it counts in.
///
/// ```swift
/// PantrixLineChart(
///     data: readings,
///     x: { $0.at },
///     values: [PantrixChartValue("temperature", "Temperature") { $0.degrees }],
///     xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 }))
/// )
/// ```
///
/// Nothing needs to be given: left out, moments are written in the theme's language and read by the screen's
/// `pantrixClock`, the device's unless a test or a preview gives another.
///
/// A market is open on some days and not on others, and a chart of its prices has gaps where it is closed. Places that
/// are `gapless` stand at even steps instead, one after another in the order of time as names would, and the axis is
/// marked at the first place of each round stretch of time, each day, each week, each month, as many as have room.
public struct PantrixChartTime {
    /// How a moment is written, given the moment and what it is written to: a mark of the axis to the unit its marks
    /// are apart by, and a place, in the tooltip and to a screen reader, to the finest unit the chart's places are told
    /// apart by. Left out, a mark is written short, an hour as `14:00`, a day as `Oct 13`, a month by its name and a
    /// January by its year, and a place in full, all in the theme's language.
    public var format: ((Date, PantrixChartTimeUnit) -> String)?
    /// How far the clock the chart is read by is ahead of UTC at a moment, in seconds: what says which day a moment
    /// belongs to, and where a day starts. Left out, it is the screen's clock. For rows that are days of UTC it is `{ _
    /// in 0 }`.
    public var offset: ((Date) -> TimeInterval)?
    /// Whether the places stand at even steps, with no gap for the time between two of them where the rows have none:
    /// the days a market is closed. A mark of the chart at a moment between two places stands between them; one before
    /// the first place or after the last is not drawn.
    public var gapless: Bool

    /// - Parameters:
    ///   - format: How a moment is written to a unit, or nil for the theme's way.
    ///   - offset: How far the chart's clock is ahead of UTC at a moment, in seconds, or nil for the screen's clock.
    ///   - gapless: Whether the places stand at even steps.
    public init(
        format: ((Date, PantrixChartTimeUnit) -> String)? = nil,
        offset: ((Date) -> TimeInterval)? = nil,
        gapless: Bool = false
    ) {
        self.format = format
        self.offset = offset
        self.gapless = gapless
    }
}

/// Which way the places of a chart go, and so which way its values do.
public enum PantrixChartOrientation: Hashable, Sendable, CaseIterable {
    /// The places along the chart's foot, from the side lines start at, and the values up its side: columns.
    case vertical
    /// The places down the chart's side, from its top, and the values along its foot, from the side lines start at:
    /// bars. Long names have the room of a line each, written across.
    case horizontal
}

/// How the series of a stack stand on one another in a `PantrixChart`: as their values, or as their shares of what the
/// stack comes to at each place.
public enum PantrixChartStacking: Hashable, Sendable, CaseIterable {
    /// As their values: a stack is as tall as its series' values come to.
    case normal
    /// As their shares: every stack is as tall as every other, a hundred percent, and each series takes its share of
    /// it. The axis the stacks are read by writes shares, where it writes nothing of its own; the tooltip writes a
    /// value with its share after it, and a label the share. A series in no stack is drawn as its values all the same:
    /// read it by the second axis.
    case percent
}
