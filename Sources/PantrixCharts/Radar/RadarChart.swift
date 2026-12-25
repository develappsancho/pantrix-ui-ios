import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One web of a radar chart: the rows it is read from, the spoke each of them stands on and its value there.
///
/// ```swift
/// PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.skill }, y: { $0.ada })
/// ```
///
/// `x` says which spoke a row stands on: a name, or anything else that is equal to itself; the chart writes it with its
/// axis' `label`, and as it writes itself where that is left out. `y` is the row's value there, and nil where it has
/// none: the web goes from the value before it straight to the one after. A value that is no number, or has no end, is
/// taken as none.
public struct PantrixRadarSeries {
    /// What tells the series from the others of its chart, and stays the same while its values change: what the legend
    /// keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in
    /// small letters and digits.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// Whether the web is filled with a share of its colour, or is its outline alone.
    public let filled: Bool
    /// What marks each of its values.
    public let marker: PantrixChartMarker
    /// Whether its outline is drawn whole, in dashes or in dots, or nil for the chart's way.
    public let dash: PantrixChartDash?
    /// The texture its fill is hatched with besides its colour, or nil for the chart's way.
    public let pattern: PantrixChartPattern?
    /// How much of its colour the web is filled with, where it is filled: nought to one.
    public let fillOpacity: Double
    let drawn: any PantrixChartSeries

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: The spoke a row stands on.
    ///   - y: A row's value, or nil where it has none.
    ///   - color: The colour the series is drawn in, or nil for the theme's chart colour for its place.
    ///   - filled: Whether the web is filled with a share of its colour, or is its outline alone.
    ///   - marker: What marks each of its values. Shapes tell series apart where colours alone would not.
    ///   - dash: Whether its outline is drawn whole, in dashes or in dots: what a target is told from what was measured
    ///     by. Nil, whole, and where the chart's patterns are on, its turn among the chart's series.
    ///   - pattern: The texture its fill is hatched with besides its colour, where it is filled. Nil, none, and where
    ///     the chart's patterns are on, its turn among the chart's series.
    ///   - fillOpacity: How much of its colour the web is filled with, where it is filled. At a fifth, webs that lie
    ///     over each other show through each other; more sets a web apart from the rest. Every fill still lies under
    ///     every outline.
    public init<Row>(
        key: String,
        name: String,
        data: [Row],
        x: @escaping (Row) -> AnyHashable,
        y: @escaping (Row) -> Double?,
        color: Color? = nil,
        filled: Bool = true,
        marker: PantrixChartMarker = .circle,
        dash: PantrixChartDash? = nil,
        pattern: PantrixChartPattern? = nil,
        fillOpacity: Double = 0.2
    ) {
        precondition(
            (0...1).contains(fillOpacity),
            "A web is filled with none of its colour to all of it: \(fillOpacity)"
        )
        self.key = key
        self.name = name
        self.color = color
        self.filled = filled
        self.marker = marker
        self.dash = dash
        self.pattern = pattern
        self.fillOpacity = fillOpacity
        drawn = PantrixLineSeries(
            key: key,
            name: name,
            data: data,
            x: x,
            y: y,
            color: color,
            fill: filled ? .solid : .none,
            marker: marker,
            dash: dash,
            pattern: pattern
        )
    }
}

/// A radar chart: several measures of one thing set out on spokes about a middle, and joined into a web, so that its
/// shape is read at a glance and two things are told apart by theirs. The skills of two people, a product against its
/// rival, this year against the last.
///
/// The chart is given its `series`, and each of them carries its own rows: the spoke a row stands on and its value
/// there. The chart sets out every spoke any of them names, in the order they are first named, clockwise from twelve
/// o'clock. All the spokes are read by one axis of values, which goes out from the middle: from nought, unless the axis
/// says otherwise, to a round number over the most of the values.
///
/// ```swift
/// PantrixRadarChart(
///     series: [
///         PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.skill }, y: { $0.ada }),
///         PantrixRadarSeries(key: "lin", name: "Lin", data: skills, x: { $0.skill }, y: { $0.lin })
///     ],
///     yAxis: PantrixChartAxis(max: 10),
///     accessibilityLabel: "Skills of Ada and Lin",
///     tagKey: "skills"
/// )
/// .frame(height: 260)
/// ```
///
/// Around the webs stand the parts a chart with places has, each given by what describes it and taken away by nil: the
/// two axes, the `legend`, which lists the series and takes one out of the chart when its entry is pressed, and the
/// `tooltip`, which shows the values at the spoke that is pointed at.
///
/// A pointer over the chart points at the spoke nearest it; a finger does by a tap, and a tap on the spoke it points at
/// lets go of it. With the keyboard the chart is one stop: the arrows go from spoke to spoke round the chart, and past
/// the last to the first again, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the
/// series apart, the arrows up and down go from one series' value to the next. A press, Return or the space bar on a
/// spoke calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each spoke with the values the series have there; the
/// legend's entries are switches.
///
/// The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says, a legend
/// above or under it adding its own. The web is the largest that has room in what the legend leaves, with the spokes'
/// names about it. It turns the same way in a language read from the right.
public struct PantrixRadarChart: View {
    private let series: [PantrixRadarSeries]
    private let xAxis: PantrixChartAxis?
    private let yAxis: PantrixChartAxis?
    private let grid: PantrixRadialGrid
    private let given: ChartGiven

    /// - Parameters:
    ///   - series: The series, in the order they are drawn and listed: a later one is drawn over an earlier. Their keys
    ///     tell them apart.
    ///   - xAxis: The spokes: whether their names are written about the chart (`labels`), how a name is written
    ///     (`label`), and whether the spokes are drawn (`line`). Nil draws nothing of them.
    ///   - yAxis: The axis of the values, out from the chart's middle: its ends, about how many values it marks, how a
    ///     value is written, whether the marked values are written (`labels`) and whether a ring is drawn at each
    ///     (`grid`). It starts at nought unless `startFromZero` or `min` says otherwise. Nil draws nothing of it.
    ///   - grid: Whether a ring goes straight from spoke to spoke, as a web, or round.
    ///   - legend: Where the names of the series stand. Nil shows none.
    ///   - tooltip: What is shown for the spoke that is pointed at. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader has hidden and what they point at: the chart's own where none is given.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its series.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `RadarChart_<tagKey>`, and inside it are its plot `Plot`, a
    ///     spoke of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and
    ///     the tooltip `Tooltip`.
    ///   - onSelect: Called with the value that is pressed: the one pointed at, or of the series nearest the press
    ///     where the spoke's values are pointed at together.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        series: [PantrixRadarSeries],
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        grid: PantrixRadialGrid = .polygon,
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
        self.series = series
        self.xAxis = xAxis
        self.yAxis = yAxis
        self.grid = grid
        given = ChartGiven(
            component: "RadarChart",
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
            grid: grid
        ) { $0.webs($1, opacities) }
    }
}
