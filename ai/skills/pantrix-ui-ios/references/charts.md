# Charts

Which chart a set of data takes, and what every chart shares: its series read from the app's own rows, its parts, its
state, its file, what VoiceOver says and its tags. They are the product `PantrixCharts`: `import PantrixCharts`. Each
has a page with every example: `chart`, `line-chart`, `bar-chart`, `pie-chart`, `gantt-chart` and the rest.

Contents: Which chart · Series from the app's rows · Kinds mixed in one chart · Parts · State, zoom and pointing · A file · VoiceOver and tags · Mistakes

## Which chart

| Data | Chart |
| :--- | :--- |
| Values along a run of places or moments: sales by month | `PantrixLineChart`; `PantrixAreaChart` for amounts read by their height; `PantrixBarChart` to compare place by place |
| Lines over bars, a second axis, series from lists of their own | `PantrixChart` |
| Long names, a ranking | `PantrixBarChart(orientation: .horizontal)` |
| What lies between two values at each place: a day's least and most | `PantrixRangeChart` |
| How an amount comes about, step by step | `PantrixWaterfallChart` |
| Open, high, low and close at each place | `PantrixCandlestickChart` |
| The parts of a whole, a few | `PantrixPieChart`; with `hole: 0.6` a ring, with room in its `center` |
| The parts of a whole on one line | `PantrixMeterGroup` |
| The parts of a whole, many or in groups | `PantrixTreemap` |
| One reading on a scale | `PantrixGauge` |
| How much of a known amount is done | `PantrixProgressCircle`, in `PantrixComponents` |
| A run of steps, each in a state: days up and down | `PantrixStatusTracker` |
| The run of a number beside the number itself | `PantrixSparkline` |
| Points by two values, bubbles by a third | `PantrixScatterChart`; `sizes: PantrixBubbleSizes(title: …)` names the third |
| Several measures of one thing, two things compared | `PantrixRadarChart` |
| What comes round again: the hours of a day, the points of a compass | `PantrixPolarChart` |
| Two names and a number: hours by weekdays, a retention grid | `PantrixHeatmap` |
| Stages fewer and fewer get through | `PantrixFunnelChart`; as steps with what is lost `shape: .steps, orientation: .horizontal, loss: PantrixFunnelLoss()` |
| What flows from where to where | `PantrixSankeyChart` |
| The tasks of a plan along time | `PantrixGanttChart` |

## Series from the app's rows

`data` is the app's own array: no row is copied into a type of the library. `x` gives a row's place, and each
`PantrixChartValue` is a series: its key, its name, and a closure that reads its value, or nil where there is none.

```swift
import PantrixCharts
import PantrixFoundation
import SwiftUI

struct DayOfSales {
    let day: PantrixDate
    let online: Double
    let stores: Double?
}

struct SalesChart: View {
    let sales: [DayOfSales]

    var body: some View {
        PantrixLineChart(
            data: sales,
            x: { $0.day.at(PantrixTime(hour: 0, minute: 0)) },
            values: [
                PantrixChartValue("online", String(localized: "Online")) { $0.online },
                PantrixChartValue("stores", String(localized: "Stores"), dash: .dashed) { $0.stores }
            ],
            accessibilityLabel: String(localized: "Sales of the last thirty days, online and in the stores"),
            tagKey: "sales"
        )
    }
}
```

- **A place** is anything that equals itself: a name, a number, a `Date`. Places are set out in the order the rows
  name them, at even steps.
- **Moments.** Where every place is a `Date`, they are set out by time, in its order, and the axis is marked at round
  moments. A `PantrixDate` is a name and not a moment: `day.at(_:)` makes one.
  `xAxis: PantrixChartAxis(time: PantrixChartTime(gapless: true))` leaves no gap for the days with no row.
- **Numbers.** `PantrixChartAxis(numeric: true)` sets places that are numbers out as far apart as they are.
- **A `key`** is the same in every language: the legend's tag and the events carry it. The `name` is what is read.
- **No value** is nil, not nought. `missing` says what a line does there: `.gap`, `.connect`, `.zero`.
- **Stacked.** `stacking: .normal` stands the values of a bar or an area chart on one another, `.percent` as shares.
- **A share beside a node.** `PantrixSankeyChart(labels: PantrixChartDataLabels(format:))` writes what each node counts
  for after its name, and the `color` of a `PantrixSankeyLink` sets one flow apart from the others of its node.
- **Charts with no axes** take values of their own: `PantrixPieSlice("search", name, 420)`, `PantrixMeterItem`,
  `PantrixTreemapItem` with `children`, `PantrixFunnelStage`, `PantrixGanttTask`, `PantrixSankeyNode` and
  `PantrixSankeyLink`. Map the rows to them in the `body`.

## Kinds mixed in one chart

`PantrixChart` takes series, each with its own `data`, `x` and `y`. One given later is drawn over an earlier one.

```swift
struct OrdersChart: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixFileSaver) private var saver
    @State private var state = PantrixChartState()
    let months: [MonthOfOrders]

    var body: some View {
        let strings = theme.strings
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "orders",
                    name: String(localized: "Orders"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { Double($0.orders) }
                ),
                PantrixLineSeries(
                    key: "returns",
                    name: String(localized: "Returned"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { $0.returnedShare },
                    marker: .circle,
                    axis: .second
                )
            ],
            secondYAxis: PantrixChartAxis(max: 0.2, format: { strings.percent($0) }),
            marks: [.line(y: 500, label: String(localized: "Target"))],
            tooltip: PantrixChartTooltip(pin: true),
            zoom: PantrixChartZoom(navigator: true),
            export: PantrixChartExport(fileName: "orders") { file in
                Task { await saver?.save(PantrixFile(name: file.name, data: file.data, mimeType: file.mimeType)) }
            },
            state: state,
            accessibilityLabel: String(localized: "Orders by month, and the share that came back"),
            tagKey: "orders"
        )
        .frame(height: 320)
    }
}
```

Series that name one `stack` stand on one another; a stack is of series of one axis.

## Parts

| Part | Its value | Left out, and nil |
| :--- | :--- | :--- |
| The places' axis, the values' axes | `xAxis`, `yAxis`, `secondYAxis`: `PantrixChartAxis(title:labels:min:max:startFromZero:format:label:)` | Drawn; nil draws nothing of it |
| The legend | `legend: PantrixChartLegend(position:alignment:toggles:always:)` | Under the chart, and none for one series alone; nil has none |
| The tooltip | `tooltip: PantrixChartTooltip(shared:crosshair:format:pin:content:)` | A card with every series' value; nil shows none |
| Lines and bands to read against | `marks: [.line(y:label:), .band(y1:y2:label:)]` | None |
| Values written at their marks | `labels: PantrixChartDataLabels(format:position:total:priority:)` | None; a funnel's and a treemap's are on |
| What stands in for no data | The closure `empty` | The theme's words |

- **Nought.** An axis starts at nought where a series has bars or is filled, and not for lines alone: `startFromZero`.
- **Numbers** are written in the theme's language, short beside the axis from ten thousand on (`12K`), in full in the
  tooltip. `format` on the axis changes both.
- **A tooltip that stays.** `pin: true` holds a pressed place's card until the reader closes it: for figures read at
  leisure, never a dialog of the screen's own over the chart.
- **Heatmap thresholds.** `scale: PantrixChartColorScale(bands: [PantrixChartColorBand(from:color:name:)])` colours by
  named bands, from the lowest up; `plainColumns: ["size"]` leaves a column unshaded, a cohort's size.
- **Size.** A chart fills its width. Its height is the one number a screen gives it: `.frame(height:)` is the whole chart's, legend and buttons in it; without one its
  plot is as tall as the style says, `PantrixChartStyle(height:)`.
- **Colours.** A series with none of its own takes the theme's `chart` colours in turn, and keeps its place among them
  while another is hidden. Give a colour from the theme, or `colors: PantrixChartColors(series:)`, never a literal.
- **Many places.** A line with more places in view than twice its plot's width in points is thinned, and no peak is
  lost. `decimation: nil` draws every one.

## State, zoom and pointing

- **`PantrixChartState`**, kept in `@State`, holds what the reader did: `hidden` (keys of series), `selection` (the
  place pointed at) and `window` (the part in view, from 0 to 1). Two charts given one state act as one.
- **From code.** `state.zoom(to: 0.75...1)`, `state.resetZoom()`, `state.toggle("stores")`,
  `state.selection = PantrixChartSelection(x: "Mar")`.
- **Zoom** is of the charts with axes, the scatter chart and the Gantt chart: `zoom: PantrixChartZoom()`. Two fingers,
  a trackpad's pinch, `⌘` or Control with the wheel, plus and minus, or the chart's buttons. `navigator: true` adds
  the strip under a chart with axes, and `fitValues: true` fits the values' axis to the part in view.
- **Pointing.** One finger points, a second touch on the place lets go; a pointer points as it moves. To a keyboard
  the chart is one stop: arrows, Home and End, Escape. A drag the chart has no use for is the page's.
- **`onSelect`** gives the `PantrixChartPoint` that was pressed: its `series`, `x`, `label`, `value` and `text`.

## A file

`export: PantrixChartExport(formats:fileName:scale:background:onExport:)` puts a button over the chart; the reader
chooses PNG, SVG or PDF, and the app gets the file and says where it goes: the environment's `pantrixFileSaver`
([platform.md](platform.md)). The file is the chart as it stands, hidden series out and the part in view, without the
tooltip and the buttons. A `PantrixProgressCircle` gets the button by `.exporting(_:)`.

## VoiceOver and tags

- **`accessibilityLabel` on every chart:** what it shows, in a few words. It is said first, then each place with its
  values. Over 200 places the label is all that is said. Without one the chart is called by its series' names, and a
  sparkline is not read at all.
- **More than colour.** `PantrixChartStyle(patterns: true)` tells series apart by textures and dashes as well, and is
  on by itself where the system's Differentiate Without Color is.

| Chart | Its tag | What is in it, counted from 1 |
| :--- | :--- | :--- |
| `PantrixChart`, line, area, range, bar, waterfall, candlestick | `Chart_<tagKey>` | `.Plot`, `.Point_<n>`, `.Legend_<key>`, `.Tooltip`, `.Zoom_in`, `.Navigator`, `.Export` |
| Pie | `PieChart_<tagKey>` | `.Slice_<n>`, `.Legend_<key>` |
| Scatter, radar, polar | `ScatterChart_`, `RadarChart_`, `PolarChart_<tagKey>` | `.Point_<series>_<n>` in a scatter chart, `.Point_<n>` in the others |
| Heatmap, treemap | `Heatmap_`, `Treemap_<tagKey>` | `.Cell_<n>`, `.Tile_<n>` |
| Funnel, Sankey, Gantt | `Funnel_`, `Sankey_`, `Gantt_<tagKey>` | `.Stage_<n>`, `.Node_<n>`, `.Task_<n>` |
| Meter group, status tracker | `MeterGroup_`, `StatusTracker_<tagKey>` | `.Legend_<key>`, `.Block_<n>` |
| Gauge, sparkline, progress circle | `Gauge_`, `Sparkline_`, `ProgressCircle_<tagKey>` | |

## Mistakes

- **Two rows at one place.** Of two rows with the same `x` in a series the later one stays: "Jan" of two years is one
  place. Name the year too, or give the `Date`.
- **Two series with one key** stop the app, as do bands that do not go up.
- **An `Int` in a value's closure.** Values are `Double?`: `{ Double($0.count) }`.
- **A closure alone after `PantrixChartTooltip`** is its `format`. The card's own content is written with its name:
  `PantrixChartTooltip(content: { points in … })`.
- **`PantrixTime` and `PantrixDate` as places** where the gaps between them matter: they are names, at even steps.
- **A chart in a `PantrixCard` with a height that is too small** for its axis, legend and buttons: the plot gets what
  is left. For a small chart use `PantrixSparkline`, or `xAxis: nil, yAxis: nil`.
- **SwiftUI's `Chart`** beside these: it has neither the theme's colours nor the tags.
