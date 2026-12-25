import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One series of bars in a polar chart: the rows it is read from, the sector each of them stands in and its value
/// there.
///
/// ```swift
/// PantrixPolarSeries(key: "north", name: "North", data: months, x: { $0.name }, y: { $0.north })
/// ```
///
/// `x` says which sector a row stands in: a name, a month, anything that is equal to itself; the chart writes it with
/// its axis' `label`, and as it writes itself where that is left out. `y` is the row's value, and nil where it has
/// none: a row with no value has no bar. A value that is no number, or has no end, is taken as none.
public struct PantrixPolarSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change: what the legend
    /// keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in
    /// small letters and digits.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// What the series is stacked with, or nil for a bar of its own beside the others'.
    public let stack: String?
    /// The texture its bars are drawn with besides its colour, or nil for the chart's way.
    public let pattern: PantrixChartPattern?
    /// How much of its colour its bars are filled with: nought to one.
    public let fillOpacity: Double
    let drawn: any PantrixChartSeries

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: The sector a row stands in.
    ///   - y: A row's value, or nil where it has none.
    ///   - color: The colour the series is drawn in, or nil for the theme's chart colour for its place.
    ///   - stack: What the series is stacked with. The series that name the same stack share one bar in each sector,
    ///     each further out than the one before it. Nil, a series has a bar of its own beside the others'.
    ///   - pattern: The texture its bars are drawn with besides its colour. Nil, none, and where the chart's patterns
    ///     are on, its turn by its place among the chart's series.
    ///   - fillOpacity: How much of its colour its bars are filled with, all of it unless told. Less lets the rings
    ///     behind its bars show through them; the legend and the tooltip keep the whole colour.
    public init<Row>(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        color: Color? = nil,
        stack: String? = nil,
        pattern: PantrixChartPattern? = nil,
        fillOpacity: Double = 1
    ) {
        precondition(
            (0...1).contains(fillOpacity),
            "A series' bars are filled with none of its colour to all of it: \(fillOpacity)"
        )
        self.key = key
        self.name = name
        self.color = color
        self.stack = stack
        self.pattern = pattern
        self.fillOpacity = fillOpacity
        drawn = PantrixBarSeries(
            key: key,
            name: name,
            data: data,
            x: x,
            y: y,
            color: color,
            stack: stack,
            pattern: pattern
        )
    }
}

/// A polar chart: bars set out round a middle, each as long from the middle out as its value: a rose. It suits what
/// comes round again, the hours of a day, the months of a year, the points of a compass, and what is to be compared at
/// a glance by how far each reaches.
///
/// The chart is given its `series`, and each of them carries its own rows: the sector a row stands in and its value
/// there. The chart sets out every sector any of them names, in the order they are first named, clockwise from twelve
/// o'clock, each an equal part of the turn. The bars of several series stand side by side in a sector, and the series
/// that name the same `stack` share one bar there. One axis of values goes out from the middle: from nought, unless the
/// axis says otherwise, to a round number over the most of the values. Its rings are round, as the ends of the bars are
/// that are read against them; with a `grid` of polygons they are straight from one sector's side to the next, and so
/// are the bars' ends. With a `hole` the bars start from a ring, and the shortest of them still shows.
///
/// ```swift
/// PantrixPolarChart(
///     series: [PantrixPolarSeries(key: "visits", name: "Visits", data: hours, x: { $0.hour }, y: { $0.visits })],
///     hole: 0.3,
///     accessibilityLabel: "Visits by the hour of the day",
///     tagKey: "hours"
/// )
/// .frame(height: 260)
/// ```
///
/// Around the bars stand the parts a chart with places has, each given by what describes it and taken away by nil: the
/// two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the
/// `tooltip`, which shows the values in the sector that is pointed at.
///
/// A pointer over a sector points at it; a finger does by a tap, and a tap on the sector it points at lets go of it.
/// With the keyboard the chart is one stop: the arrows go from sector to sector round the chart, and past the last to
/// the first again, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the series
/// apart, the arrows up and down go from one series' bar to the next. A press, Return or the space bar on a sector
/// calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each sector with the values the series have there;
/// the legend's entries are switches.
///
/// The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend
/// above or under it adding its own. The rose is the largest that has room in what the legend leaves, with the sectors'
/// names about it. It turns the same way in a language read from the right.
public struct PantrixPolarChart: View {
    private let series: [PantrixPolarSeries]
    private let hole: Double
    private let xAxis: PantrixChartAxis?
    private let yAxis: PantrixChartAxis?
    private let grid: PantrixRadialGrid
    private let given: ChartGiven

    /// - Parameters:
    ///   - series: The series, in the order they are drawn and listed. Their keys
    ///     tell them apart.
    ///   - hole: How much of the chart's radius is cut out of its middle: nought for bars that start at the middle. No
    ///     more than nine tenths.
    ///   - xAxis: The sectors: whether their names are written about the chart (`labels`), how a name is written
    ///     (`label`), and whether a line is drawn between one sector and the next (`line`). Nil draws nothing of them.
    ///   - yAxis: The axis of the values, out from the chart's middle: its ends, about how many values it marks, how a
    ///     value is written, whether the marked values are written (`labels`) and whether a ring is drawn at each
    ///     (`grid`). It starts at nought unless `startFromZero` or `min` says otherwise. Nil draws nothing of it.
    ///   - grid: How the rings are drawn: round, or straight from one side of a sector to the next, a web, whose bars
    ///     end straight on its lines and are read against them. A chart of fewer than three sectors has round rings
    ///     either way.
    ///   - legend: Where the names of the series stand. Nil shows none.
    ///   - tooltip: What is shown for the sector that is pointed at. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader has hidden and what they point at: the chart's own where none is given.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its series.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `PolarChart_<tagKey>`, and inside it are its plot `Plot`, a
    ///     sector of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and
    ///     the tooltip `Tooltip`.
    ///   - onSelect: Called with the value that is pressed: the one pointed at, or of the series nearest the press
    ///     where the sector's values are pointed at together.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        series: [PantrixPolarSeries],
        hole: Double = 0,
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        grid: PantrixRadialGrid = .circle,
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        precondition(
            (0...0.9).contains(hole),
            "A polar chart's hole is from nought to nine tenths of its radius: \(hole)"
        )
        self.hole = hole
        self.series = series
        self.xAxis = xAxis
        self.yAxis = yAxis
        self.grid = grid
        given = ChartGiven(
            component: "PolarChart",
            part: "series",
            legend: legend,
            tooltip: tooltip,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
    }

    public var body: some View {
        let opacities = series.map(\.fillOpacity)
        RadialChart(
            given: given,
            series: series.map(\.drawn),
            xAxis: xAxis,
            yAxis: yAxis,
            hole: hole,
            grid: grid
        ) { $0.roses($1, opacities) }
    }
}
