import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart of values along a run of places: lines and filled areas through the values each series has at each place,
/// and bars up to them, with an axis of the places under them and an axis of the values beside them.
///
/// The chart is given its `series`, and each of them carries its own rows: what the series is drawn from, where a row
/// stands and what its value is. The chart sets out every place any of them names, in the order they are first named.
/// Series of different kinds are drawn in one chart, a line over bars, and need not be read from the same rows. The
/// series that name the same `stack` stand on one another.
///
/// Around the series stand the chart's parts, each given by what describes it and taken away by nil: the axes, the
/// `legend` and the `tooltip`. Left as they are, the axes write the places and round values with lines across the chart
/// at them, the legend lists the series from the second on, and the tooltip shows the values at the place that is
/// pointed at.
///
/// ```swift
/// PantrixChart(
///     series: [
///         PantrixLineSeries(key: "visits", name: "Visits", data: days, x: { $0.day }, y: { $0.visits }),
///         PantrixLineSeries(key: "orders", name: "Orders", data: days, x: { $0.day }, y: { $0.orders }, dash: .dashed)
///     ],
///     accessibilityLabel: "Visits and orders of the last thirty days",
///     tagKey: "traffic"
/// )
/// .frame(height: 240)
/// ```
///
/// Where every place of the chart is a `Date`, the places are set out by time: in the order of time, as far from each
/// other as their moments are, and the axis is marked at round moments; see `PantrixChartTime`. Numbers are names like
/// any other unless the axis of places is `numeric`.
///
/// A pointer over the chart points at the place nearest it; a finger does by a tap, or drawn along the chart, and a tap
/// on the place it points at lets go of it. With the keyboard the chart is one stop: the arrows along the chart go from
/// place to place, Home and End to the first and the last, and Escape lets go. Where the tooltip tells the series
/// apart, the arrows up and down go from one series' value to the next. A press, Return or the space bar on a place
/// calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each place with the values the series have there; the
/// legend's entries are switches. A chart of more than two hundred places is told by its label alone.
///
/// The chart fills the room it is given. In a page that scrolls, which gives it no height, its plot is as tall as the
/// chart's style says and a legend above or under it adds its own. In a language read from the right the places run
/// from the right and the values are written at the right.
public struct PantrixChart: View {
    private let series: [any PantrixChartSeries]
    private let xAxis: PantrixChartAxis?
    private let yAxis: PantrixChartAxis?
    private let secondYAxis: PantrixChartAxis?
    private let marks: [any PantrixChartMark]
    private let stacking: PantrixChartStacking
    private let orientation: PantrixChartOrientation
    private let legend: PantrixChartLegend?
    private let tooltip: PantrixChartTooltip?
    private let zoom: PantrixChartZoom?
    private let decimation: PantrixChartDecimation?
    private let export: PantrixChartExport?
    private let given: PantrixChartState?
    private let label: String?
    private let style: PantrixChartStyle?
    private let colors: PantrixChartColors?
    private let tagKey: String?
    private let onSelect: ((PantrixChartPoint) -> Void)?
    private let empty: (() -> AnyView)?
    private var around = Surroundings()
    @State private var own = PantrixChartState()
    @State private var holder = PlotHolder()
    @Environment(\.self) private var environment

    /// - Parameters:
    ///   - series: The series, in the order they are drawn and listed: a later one is drawn over an earlier. Their keys
    ///     tell them apart.
    ///   - xAxis: The axis of the places, under the chart, or beside it in a horizontal chart. Nil draws nothing of it.
    ///   - yAxis: The axis of the values, beside the chart, or under it in a horizontal chart. Nil draws nothing of it.
    ///   - secondYAxis: The second axis of the values, at the chart's other side: drawn where a series, or a mark at a
    ///     value, is read by it, and not otherwise.
    ///   - marks: The lines and the bands drawn in the plot besides the series.
    ///   - stacking: How the series of a stack stand on one another: as their values, or as their shares of the stack.
    ///   - orientation: Which way the places go: along the chart's foot, as columns, or down its side, as horizontal
    ///     bars, each name written across in the room of a line.
    ///   - legend: Where the names of the series stand. Nil shows none.
    ///   - tooltip: What is shown for the place that is pointed at. Nil shows none.
    ///   - zoom: What lets the reader look closer at a part of the places and move along the rest. Nil shows all the
    ///     places and no more.
    ///   - decimation: How a line with more points in view than the plot has room for is drawn through fewer of them.
    ///     Nil draws every point.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader has hidden and what they point at: the chart's own where none is given.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its series.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `Chart_<tagKey>`, and inside it are its plot `Plot`, a
    ///     place of it `Point_<number>` counted from one, the legend's entry of a series `Legend_<series' key>` and the
    ///     tooltip `Tooltip`.
    ///   - onSelect: Called with the value that is pressed: the one pointed at, or of the series nearest the press
    ///     where the place's values are pointed at together.
    ///   - empty: What the chart shows in its plot while it has no value to draw, in the place of the theme's words for
    ///     it.
    public init<Empty: View>(
        series: [any PantrixChartSeries],
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        secondYAxis: PantrixChartAxis? = PantrixChartAxis(),
        marks: [any PantrixChartMark] = [],
        stacking: PantrixChartStacking = .normal,
        orientation: PantrixChartOrientation = .vertical,
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        zoom: PantrixChartZoom? = nil,
        decimation: PantrixChartDecimation? = PantrixChartDecimation(),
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
        self.secondYAxis = secondYAxis
        self.marks = marks
        self.stacking = stacking
        self.orientation = orientation
        self.legend = legend
        self.tooltip = tooltip
        self.zoom = zoom
        self.decimation = decimation
        self.export = export
        given = state
        label = accessibilityLabel
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.onSelect = onSelect
        self.empty = slot(empty)
    }

    public var body: some View {
        let theme = around.theme
        let state = given ?? own
        let tag = around.tag("Chart", tagKey)
        let look = ChartLook(style, colors, tag: tag, decimation: decimation, around, environment)
        let model = CartesianModel(series, isNumeric: xAxis?.numeric ?? false)
        let axes = ChartAxes(places: xAxis, values: yAxis, second: secondYAxis, orientation: orientation)
        let reading = ChartReading(
            model,
            axes,
            tooltip: tooltip?.format,
            theme.strings,
            isPercent: stacking == .percent,
            clock: environment.pantrixClock
        )
        let chart = ChartParts(
            model,
            hidden: state.hidden,
            reading,
            axes,
            look,
            marks: marks,
            isPercent: stacking == .percent
        )
        let report = ChartReport(around: around, tag: tag)
        let pointing = Pointing(state: state, tooltip: tooltip, zoom: zoom, report: report, onSelect: onSelect)
        let writing = Writing(
            theme.typography.caption,
            environment.dynamicTypeSize,
            isRightToLeft: environment.layoutDirection == .rightToLeft
        )
        let entries = model.entries(without: state.hidden, look)
        let legend = legend.flatMap { $0.always || model.runs.count > 1 ? $0 : nil }
        ChartFrame(style: look.style, legend: legend, hasNavigator: zoom?.navigator == true && !axes.isTurned) {
            if let legend, legend.leads { self.legend(legend, entries, look, state, report) }
            if zoom?.buttons == true || export != nil {
                HStack(spacing: ToolButton.gap) {
                    if let zoom, zoom.buttons {
                        ZoomButtons(zoom: zoom, state: state, report: report, look: look, isTurned: axes.isTurned)
                    }
                    if let export {
                        ExportButton(export: export, look: look, report: report, isInARow: zoom?.buttons == true) {
                            picture(chart, writing, legend == nil ? [] : entries)
                        }
                    }
                }
                .chartSlot(.tools)
            }
            PlotView(
                chart: chart,
                writing: writing,
                pointing: pointing,
                holder: holder,
                label: chart.told(label, saysNoData: empty == nil),
                empty: empty
            )
            .chartSlot(.plot)
            if let legend, !legend.leads { self.legend(legend, entries, look, state, report) }
        }
        .accessibilityElement(children: .contain)
        .checkContrast("Chart") { look.pairs }
        .pantrixTestTag(tag)
    }

    private func legend(
        _ legend: PantrixChartLegend,
        _ entries: [LegendEntry],
        _ look: ChartLook,
        _ state: PantrixChartState,
        _ report: ChartReport
    ) -> some View {
        LegendView(entries: entries, legend: legend, look: look) { key in
            state.toggle(key)
            report.toggled(key, isShown: !state.hidden.contains(key))
        }
        .chartSlot(.legend)
    }

    /// The chart as it is on the screen: a picture is of the chart, and not of a moment of its coming in.
    private func picture(_ chart: ChartParts, _ writing: Writing, _ entries: [LegendEntry]) -> ChartPicture? {
        guard let geometry = holder.geometry else { return nil }
        let plot = Sheet(size: holder.size)
        plot.draw(chart, geometry, writing)
        let isRightToLeft = environment.layoutDirection == .rightToLeft
        let under = Sheet.legend(entries, width: plot.size.width, chart.look, writing, isRightToLeft: isRightToLeft)
        return ChartPicture(plot: plot, under: under)
    }
}

extension CartesianModel {
    /// The legend's entries for the series of this chart: each in its colour, and faint where it is taken out. A series
    /// of candles is in the two colours of the ways a candle goes.
    func entries(without hidden: Set<String>, _ look: ChartLook) -> [LegendEntry] {
        runs.map { run in
            var swatch = Swatch(run, look)
            if run.isCandles { (swatch.split, swatch.pattern) = (look.paint.falling, look.fallingPattern) }
            return LegendEntry(
                key: run.series.key,
                name: run.series.name,
                color: run.isCandles ? look.paint.rising : look.paint.color(run.place, own: run.series.color),
                swatch: swatch,
                isShown: !hidden.contains(run.series.key)
            )
        }
    }
}

extension ChartLook {
    /// What a chart is drawn with where it stands.
    @MainActor
    convenience init(
        _ style: PantrixChartStyle?,
        _ colors: PantrixChartColors?,
        tag: String?,
        decimation: PantrixChartDecimation? = PantrixChartDecimation(),
        _ around: Surroundings,
        _ environment: EnvironmentValues
    ) {
        let resolved = around.theme.style(PantrixChartStyle.self, override: style)
        self.init(
            style: resolved,
            paint: ChartPaint(colors, around),
            tag: tag,
            decimation: decimation,
            hasPatterns: resolved.patterns ?? environment.accessibilityDifferentiateWithoutColor,
            palette: Palette(environment)
        )
    }

    /// What a chart is read by, for the theme's diagnostics: the colours of its series and its words on what it stands
    /// on, and its tooltip's words on the tooltip. A series given a colour of its own is drawn in that colour, which is
    /// not measured here.
    var pairs: [PantrixContrastPair] {
        paint.series.enumerated().map { .init("series \($0 + 1) on its ground", $1, on: .clear, need: .mark) }
            + [
                .init("rising on its ground", paint.rising, on: .clear, need: .mark),
                .init("falling on its ground", paint.falling, on: .clear, need: .mark),
                .init("label on its ground", paint.label, on: .clear, need: .text),
                .init("tooltipText on tooltipContainer", paint.tooltipText, on: paint.tooltipContainer, need: .text),
                .init("tooltipLabel on tooltipContainer", paint.tooltipLabel, on: paint.tooltipContainer, need: .text)
            ]
    }
}
