import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A heatmap: a grid of cells, each in a shade that says how much its value is. It suits what has two names and a
/// number: the hours of the days of a week, the months of several years, one list set against another. What is much and
/// what is little is seen at a glance, where a table of the same numbers would have to be read.
///
/// The chart is given its `data` and three ways to read a datum: the column it stands in, `x`, its row, `y`, and its
/// `value`. The columns and the rows are those the data name, each once, in the order it is first named. A datum whose
/// value is no number fills no cell, and a cell that no datum fills is drawn faint; of two that name the same cell, the
/// later is the cell's.
///
/// ```swift
/// PantrixHeatmap(
///     data: visits,
///     x: { $0.hour },
///     y: { $0.day },
///     value: { $0.count },
///     accessibilityLabel: "Visits by day and hour",
///     tagKey: "visits"
/// )
/// .frame(height: 240)
/// ```
///
/// Around the cells stand the parts a chart has, each given by what describes it and taken away by nil: the names of
/// the columns and of the rows, the `legend`, which here is the scale of shades with its least and its most, and the
/// `tooltip`, which shows the value of the cell that is pointed at.
///
/// A pointer over a cell points at it; a finger does by a tap, and a tap on the cell it points at lets go of it. With
/// the keyboard the chart is one stop: the arrows go from cell to cell, past the cells that nothing fills, Home and End
/// to the first cell and the last, and Escape lets go. The cell is ringed. A press, Return or the space bar on it calls
/// `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each cell with its column, its row and its value, row
/// after row. A chart of more than two hundred cells is told by its label alone.
///
/// The chart fills the room it is given, and in a page that scrolls its cells are as tall as the chart's style says, a
/// scale above or under them adding its own. Every column is as wide as the next and every row as tall. In a language
/// read from the right the columns run from the right, and the rows' names are written at the right.
public struct PantrixHeatmap: View {
    private let model: HeatmapModel
    private let xAxis: PantrixChartAxis?
    private let yAxis: PantrixChartAxis?
    private let scale: PantrixChartColorScale
    private let plainColumns: Set<AnyHashable>
    private let labels: PantrixChartDataLabels?
    private let given: ChartGiven

    /// - Parameters:
    ///   - data: The data, a datum for each cell that has a value.
    ///   - x: The column a datum stands in: a name, an hour, anything that is equal to itself.
    ///   - y: Its row, in the same way.
    ///   - value: Its value, or nil where it has none.
    ///   - xAxis: The columns: whether their names are written under the cells (`labels`) and how a name is written
    ///     (`label`). Nothing else of it is read. Nil writes none.
    ///   - yAxis: The rows: whether their names are written beside the cells, and how. Nil writes none.
    ///   - scale: How a value becomes a shade.
    ///   - plainColumns: The columns whose cells are not shaded, as `x` names them: a figure that is no part of the
    ///     scale, as how large each cohort of a retention grid was. Their values are written whether the chart writes
    ///     its values or not, and are left out of the scale's least and most.
    ///   - labels: The values written in the cells, each in the one of black and white that reads better on its shade,
    ///     where the cell has room for it. Nil writes none.
    ///   - legend: Where the scale of shades stands. Nil shows none. A scale has nothing to take out of the chart: only
    ///     where it stands is read.
    ///   - tooltip: What is shown for the cell that is pointed at: its column as the heading, and under it its row and
    ///     its value, written as `format` says. `shared` and `crosshair` are not read. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. The scale
    ///     of shades stands under the cells in the file.
    ///   - state: What the reader points at: the chart's own where none is given. A cell is pointed at by a selection
    ///     whose `x` is its datum's place among `data`, counted from nought.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its rows.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`. Two cells are a `sliceGap` apart, and
    ///     their corners as round as `barRadius` says.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `Heatmap_<tagKey>`, and inside it are its cells together
    ///     `Plot`, a cell `Cell_<number>`, counted from one row after row among the cells that are filled, the scale
    ///     `Legend` and the tooltip `Tooltip`.
    ///   - onSelect: Called with the cell that is pressed: its `x` is the datum's place among `data`, counted from
    ///     nought, its `label` its column, its `name` its row, and its `value` its value.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Datum, Empty: View>(
        data: [Datum],
        x: (Datum) -> AnyHashable,
        y: (Datum) -> AnyHashable,
        value: (Datum) -> Double?,
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        scale: PantrixChartColorScale = PantrixChartColorScale(),
        plainColumns: Set<AnyHashable> = [],
        labels: PantrixChartDataLabels? = nil,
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
        model = HeatmapModel(data, x, y, value)
        self.xAxis = xAxis
        self.yAxis = yAxis
        self.scale = scale
        self.plainColumns = plainColumns
        self.labels = labels
        given = ChartGiven(
            component: "Heatmap",
            part: "cell",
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
        ChartHost(given) { site in
            let parts = HeatmapParts(
                model,
                site.look,
                site.strings,
                xAxis: xAxis,
                yAxis: yAxis,
                scale: scale,
                plain: plainColumns,
                format: given.tooltip?.format,
                labels: labels
            )
            site.tiles(
                parts,
                label: site.strings.saidOfChart(parts.rows),
                frame: site.frame(parts.indexes.isEmpty ? nil : parts.shades, written: parts.written)
            )
        }
    }
}
