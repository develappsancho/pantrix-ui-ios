import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// Values along a run of places: lines and filled areas through the value each series has at each place, with the axis
/// of the places under them and the axis of the values beside them. This is how the course of a measurement over the
/// months, or two things going side by side, is shown.
///
/// The chart takes its series, and each series carries its own rows: what it is drawn from, where a row stands and what
/// its value is. The axes, the legend and the tooltip are parts of the chart: each is given by the value that describes
/// it and taken away by nil. The charts are a product of their own, `PantrixCharts`.
///
/// - **Series.** A `PantrixLineSeries` is a line; with `fill` the room under the line is filled and it becomes an area.
///   A `PantrixBarSeries` is a bar at each place. Each series takes a key (`key`), a name, its rows and two closures
///   that read two things from those rows: `x` the row's place, `y` its value. A row with no value gives nil. Series of
///   different kinds are drawn in one chart: a line over bars.
/// - **Stacking.** Series that name the same `stack` stand on one another at each place: bars in a single bar, areas on
///   top of each other. A series that names none stands on zero by itself.
/// - **Places.** A place is what a row's `x` gives: a name, a day, anything that equals itself. The chart sets out
///   every place any of its series names, in the order they are first named. Series need not be read from one list, and
///   need not stand at the same places either.
/// - **Time axis.** A chart whose every place is a moment (a `Date`) sets its places out by time: in the order of time
///   whatever the order of the rows, and as far apart as their moments are. The axis is marked at round moments (hour,
///   day, month) and a place is written as a date: by the device's clock and in the theme's language, unless the `time`
///   of `xAxis` (`PantrixChartTime`) says otherwise.
/// - **Axes.** `xAxis` is the axis of the places, `yAxis` of the values. A `PantrixChartAxis` says its title, whether
///   it is written, its line and its grid lines; the axis of values also its least, its most, whether it starts at zero
///   and how many values are marked. Values are marked at round numbers.
/// - **A place's own writing.** `xAxis`' `placeLabel` gives a `PantrixChartPlaceLabel` for each place: its name, a
///   smaller second line under it, its own colour and its weight. A name of two lines is one place; turned, or beside a
///   horizontal chart, its two lines go onto one. The tooltip and VoiceOver say both lines together.
/// - **A second axis.** In a chart with two kinds of value (a count and a rate), a series that says `axis: .second` is
///   drawn by a scale of its own; that scale's axis (`secondYAxis`) is written at the chart's other side, and its marks
///   stand on the first axis' grid lines. Each value is written the way its own axis writes. A stack is made of the
///   series of one axis.
/// - **Writing.** Values are written in the theme's language: short beside the axis from ten thousand on (`12K`), in
///   full in the tooltip. `format` says how an axis' values are written, `label` how its places are.
/// - **Marks.** `marks` draws what the series are read against: a line at a value or at a place
///   (`PantrixChartReferenceLine`), a shaded band between two values or two places (`PantrixChartReferenceBand`). A
///   mark at a value makes its axis go far enough to show it. A mark that has a label is said to VoiceOver too.
/// - **Value labels.** A series' `labels` writes its values at their marks: over a line's point, at the end of a bar,
///   inside a bar of a stack. A label that has no room is left out.
/// - **Legend.** The names of the series, each beside a sample that shows how the series is drawn. A chart of one
///   series has no legend. Pressing an entry takes the series out of the chart, pressing it again brings it back; the
///   axis is set again for the series that stay. The legend stands on one of the chart's four sides.
/// - **Tooltip.** The values at the place shown, on a small card beside it. With `shared` the values of every series
///   there come together; off, only the value of the series nearest the finger or the pointer. `format` says how the
///   card writes its values; left out, the axis' `format` writes them. `content` leaves what is in the card to the
///   screen. In a narrow chart with no room beside the place, the card stands over it, at the end with no values. With
///   `pin` the card of a place pressed stays open: it does not go with the pointer, has a close at its head, and moves
///   to another place that is pressed; a place the screen sets with `PantrixChartState.selection` stays open so too.
/// - **Pointing at a place.** A finger points by touching, or drawn along the chart; a second touch on the place it
///   points at lets go of it. A pointer over the chart points at the nearest place. The place is marked by a line; in a
///   chart that has bars its band is shaded.
/// - **Keyboard.** To an attached keyboard the chart is one stop. The arrow keys go from place to place, Home and End
///   to the first and the last place, and Escape lets go; Return and Space press the value pointed at. Where the
///   tooltip tells the series apart, the arrows up and down go from one series' value to the next.
/// - **State.** `PantrixChartState` holds the series the reader has hidden and the place they point at. A screen that
///   keeps one in its `@State` and gives it to the chart reads both, and says both; two charts given the same state
///   behave as one.
/// - **Zoom.** A chart that is given a `zoom` (`PantrixChartZoom`) shows a part of its places as wide as the plot, and
///   is moved along the rest. Two fingers spread apart zoom in, and moved together they take the places along; one
///   finger points at a place, as in any chart. With a pointer: a pinch on the trackpad, or the wheel while Command or
///   Control is held, zooms about the place under the pointer, and a wheel turned sideways and a drag move along the
///   places; any other turn of the wheel is the page's. On the keyboard plus and minus zoom in and out, zero brings all
///   the places back, and the arrows bring the place they go to into view. For whoever uses none of those there are the
///   buttons (`buttons`) and, under the plot, the navigator that all the places lie on (`navigator`). The part in view
///   is in the `PantrixChartState` (`window`, `zoom(to:)`, `resetZoom()`): two charts given the same state zoom
///   together. The axes of values stay as all the values have them and hold still as you move along;
///   `fitValues: true` makes them again for the values of the places in view, and the navigator stays on the axes of
///   all the values. A chart that is given no `zoom` does none of this.
/// - **Export.** A chart that is given an `export` (`PantrixChartExport`) has an export button among its own: the
///   reader chooses the kind (PNG, SVG, PDF), the chart makes the file and hands it to `onExport`. Where the file goes
///   is the app's to say. The file shows the chart as it is on the screen: a series that was taken out is out, and of a
///   chart that is zoomed it has the part in view; the place that is pointed at, the tooltip and the buttons are not in
///   it, and the legend stands under the plot. An SVG and a PDF are lines and shapes, sharp at any size; an SVG's words
///   are written in a typeface of whatever opens the file. A chart that is given no `export` has no such button.
/// - **Many points.** A line with more points in view than twice the plot's width is thinned (`decimation`,
///   `PantrixChartDecimation`): the default `.minMax` goes through the first, the highest, the lowest and the last
///   point of each narrow column of the plot, so no peak and no dip is lost, and does far less work; `.lttb` keeps as
///   many points as the plot is wide and keeps the line's shape. `threshold` says after how many points it is thinned;
///   `decimation: nil` draws every point. A thinned line is drawn straight, and its points have no marks. A chart that
///   is looked at closer draws only the places in view.
/// - **Size.** The chart fills the width it is given. The height of a `.frame(height:)` is the whole chart's; in a page
///   that scrolls, which gives it none, the plot is as tall as the style says and a legend above or under it adds to
///   that. Place names that have no room left to be written are left out by a rule: every second, every third is
///   written.
/// - **Motion.** The chart comes in drawn from the side where the places start; when the values change, each goes from
///   where it was to where it is. Where the system asks for reduced motion none of it moves.
/// - **Colour.** A series that does not say its colour takes the one at its place among the theme's chart colours; a
///   hidden series keeps its place and its colour. The grid lines and the words are the theme's; where the chart stands
///   on a fill they come from the colour that is read there.
/// - **Patterns.** `PantrixChartStyle(patterns: true)` tells series apart by more than their colours: the first series
///   stays plain, the others have a texture cut into their fills in turn (`PantrixChartPattern`), lines are drawn
///   dashed and dotted in turn, and from the fourth line on their points are marked. A step of a waterfall that takes
///   away and a candle that falls take a texture too. The legend, the tooltip and an exported file show the same
///   texture. Left out, the system's setting is followed: the patterns are on where Differentiate Without Color is. A
///   series says its own texture with `pattern` and its own dashes with `dash`; what it says always holds.
/// - **Reading direction.** In a language written from right to left the places start at the right and the values are
///   written at the right.
/// - **VoiceOver.** The chart first says its description, given with `accessibilityLabel`, then each place with the
///   values the series have there. The legend's entries are switches. A chart of more than two hundred places is read
///   by its description alone.
/// - **Automation.** With `tagKey` the chart is `Chart_<tagKey>`, the plot `Chart_<tagKey>.Plot`, a place
///   `Chart_<tagKey>.Point_<number>`, a series' legend entry `Chart_<tagKey>.Legend_<the series' key>`, and the tooltip
///   `Chart_<tagKey>.Tooltip`. The zoom buttons are `Chart_<tagKey>.Zoom_in`, `.Zoom_out`, `.Zoom_all`, `.Zoom_back`
///   and `.Zoom_on`, the navigator is `Chart_<tagKey>.Navigator`, and the export button `Chart_<tagKey>.Export`. A
///   press on a value is reported as `select`, a press on a legend entry as `toggle`, a press of a zoom button or key
///   as `zoom`, and a file that is made as `export` with its kind; nothing of the values is reported.
enum ChartSamples: DemoSamples {
    static let api = [
        "PantrixChart", "PantrixChartSeries", "PantrixLineSeries", "PantrixBarSeries", "PantrixChartAxis",
        "PantrixChartPlaceLabel", "PantrixChartYAxis", "PantrixChartTime", "PantrixChartTimeUnit", "PantrixChartMark",
        "PantrixChartReferenceLine", "PantrixChartMarkLabelPosition", "PantrixChartStacking",
        "PantrixChartReferenceBand", "PantrixChartDataLabels", "PantrixChartDataLabelPosition", "PantrixChartLegend",
        "PantrixChartLegendPosition", "PantrixChartLegendAlignment", "PantrixChartTooltip", "PantrixChartZoom",
        "PantrixChartDecimation", "PantrixChartDecimationAlgorithm", "PantrixChartPattern", "PantrixChartExport",
        "PantrixChartExportFormat", "PantrixChartExportFile", "PantrixChartState", "PantrixChartSelection",
        "PantrixChartPoint", "PantrixChartCurve", "PantrixChartFill", "PantrixChartDash", "PantrixChartMarker",
        "PantrixChartMissing", "PantrixChartStyle", "PantrixChartColors"
    ]

    static let examples = [
        DemoExample("Two series") { ChartTwoSeriesSample() },
        DemoExample("Series from their own rows") { ChartOwnRowsSample() },
        DemoExample("A line over bars") { ChartBarsAndLineSample() },
        DemoExample("Two axes") { ChartTwoAxesSample() },
        DemoExample("A target line and bands") { ChartMarksSample() },
        DemoExample("Axes") { ChartAxesSample() },
        DemoExample("Where the legend stands") { ChartLegendPlaceSample() },
        DemoExample("Tooltip: together or one at a time") { ChartTooltipKindsSample() },
        DemoExample("Your own tooltip") { ChartOwnTooltipSample() },
        DemoExample("Two charts that share a state") { ChartSharedStateSample() },
        DemoExample("Pressing a value") { ChartPressedSample() },
        DemoExample("Missing values") { ChartMissingValuesSample() },
        DemoExample("A chart with no data") { ChartWithNoDataSample() },
        DemoExample("Many places") { ChartManyPlacesSample() },
        DemoExample("Time axis") { ChartTimeAxisSample() },
        DemoExample("Zoom") { ChartZoomedSample() },
        DemoExample("Navigator") { ChartNavigatedSample() },
        DemoExample("Two charts zoomed together") { ChartZoomedTogetherSample() },
        DemoExample("The screen's own buttons") { ChartZoomFromScreenSample() },
        DemoExample("Tens of thousands of points") { ChartManyPointsSample() },
        DemoExample("Export") { ChartExportedSample() },
        DemoExample("The part in view, one kind") { ChartExportedPartSample() },
        DemoExample("Patterns for colour blindness") { ChartPatternsSample() },
        DemoExample("Your own colours and sizes") { ChartOwnLookSample() },
        DemoExample("Days and their weekdays") { ChartPlaceLabelsSample() },
        DemoExample("A tooltip a press keeps open") { ChartPinnedTooltipSample() }
    ]
}

/// The visits of a month, by device.
private struct MonthOfVisits {
    let month: String
    let desktop: Double
    let mobile: Double
    let tablet: Double

    /// The twelve months of a year, by their short names in the theme's language.
    static func year(_ strings: PantrixStrings) -> [MonthOfVisits] {
        [
            (186, 80, 40), (305, 200, 62), (237, 120, 58), (173, 190, 51), (209, 130, 66), (214, 140, 70),
            (280, 170, 76), (310, 210, 83), (268, 232, 90), (342, 250, 96), (390, 286, 91), (420, 301, 120)
        ]
        .enumerated().map { index, visits in
            MonthOfVisits(
                month: strings.month(index + 1),
                desktop: visits.0,
                mobile: visits.1,
                tablet: visits.2
            )
        }
    }
}

/// The sessions of a day, and how many of a hundred of them ended in an order.
private struct DayOfSessions {
    let day: Int
    let sessions: Double
    let conversion: Double

    /// Ninety days: a weekly wave over a slow rise. At a weekend there are fewer sessions, and more of them end in an
    /// order.
    static let ninety = (0..<90).map { day in
        let wave = [40, 62, 55, 70, 48, -90, -120][day % 7]
        return DayOfSessions(
            day: day + 1,
            sessions: Double(320 + day * 3 + wave),
            conversion: 3.2 - Double(wave) / 100 + Double(day) / 120
        )
    }

    /// How a chart writes one of its places: a day, by its number.
    static func name(_ place: AnyHashable) -> String { String(localized: "Day \(place as? Int ?? 0)") }
}

extension PantrixDate {
    /// The moment the day begins at by the clock of UTC.
    fileprivate var startInUTC: Date { Date(timeIntervalSince1970: Double(epochDays) * 86_400) }
}

/// At its plainest: two series read from the same rows. Each `PantrixLineSeries` takes its key, its name, the rows, and
/// the two closures that read the place (`x`) and the value (`y`) from those rows.
///
/// The rest comes by itself: the axis of the months under the chart and of round values beside it, grid lines at the
/// values, a legend since there are two series, and the tooltip of the place pointed at. Touch the chart, or draw a
/// finger along it; press a name in the legend to take its series out.
private struct ChartTwoSeriesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                )
            ],
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            tagKey: "two_series"
        )
    }
}

/// Series need not be read from one list. Here the measured values come from one list and the forecast from another,
/// and the two meet only in September. The chart sets out every place any of its series names, in the order they are
/// first named; where a series gives no value it has no line.
///
/// The forecast is drawn in dashes (`dash`) and its points are marked (`marker`): it is told from the measured by more
/// than its colour.
private struct ChartOwnRowsSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// What was measured, up to September.
    private let measured: [Double] = [42, 48, 45, 57, 61, 58, 66, 71, 69]
    /// The forecast: each month by its number, from the last one that was measured to the year's end.
    private let forecast: [(month: Int, sales: Double)] = [(9, 69), (10, 74), (11, 80), (12, 88)]

    var body: some View {
        let strings = theme.strings
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "measured",
                    name: String(localized: "Measured"),
                    data: Array(measured.enumerated()),
                    x: { strings.month($0.offset + 1) },
                    y: { $0.element }
                ),
                PantrixLineSeries(
                    key: "forecast",
                    name: String(localized: "Forecast"),
                    data: forecast,
                    x: { strings.month($0.month) },
                    y: { $0.sales },
                    marker: .circle,
                    dash: .dashed
                )
            ],
            accessibilityLabel: String(localized: "The year's measured and forecast sales"),
            tagKey: "own_rows"
        )
    }
}

/// Kinds mix in one chart: each month's orders are a bar (`PantrixBarSeries`), and their three-month average is a line
/// (`PantrixLineSeries`). In a chart that has bars each place has a band, and the line goes through the middles of the
/// bands. A series given later is drawn over an earlier one: give the line after the bars.
///
/// The tooltip writes the two values of the place together; in the legend a bar is a patch, and the line a short line
/// with its mark.
private struct ChartBarsAndLineSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// Half a year: a month's orders, and their average with those of the two months before it.
    private let months: [(month: Int, orders: Double, average: Double)] = [
        (1, 310, 298), (2, 285, 302), (3, 342, 312), (4, 398, 342), (5, 371, 370), (6, 426, 398)
    ]

    var body: some View {
        let strings = theme.strings
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "orders",
                    name: String(localized: "Orders"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { $0.orders }
                ),
                PantrixLineSeries(
                    key: "average",
                    name: String(localized: "Three-month average"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { $0.average },
                    marker: .circle
                )
            ],
            accessibilityLabel: String(localized: "Orders by month and their three-month average"),
            tagKey: "bars_and_line"
        )
    }
}

/// Two kinds of value in one chart: each month's orders are a count, and the return rate is a share. Drawn against one
/// axis, the rate would lie flat on zero. A series that says `axis: .second` is read by the second axis; that axis is
/// written at the chart's other side (`secondYAxis`), and its marks stand on the first axis' grid lines.
///
/// Each value is written the way its own axis writes: in the tooltip the orders are a number and the rate a percentage,
/// and VoiceOver says them so. `secondYAxis: nil` does not draw the axis; the series still stands by its own scale.
private struct ChartTwoAxesSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// Half a year: a month's orders, and the share of them that came back.
    private let months: [(month: Int, orders: Double, returned: Double)] = [
        (1, 310, 0.042), (2, 285, 0.051), (3, 342, 0.038), (4, 398, 0.036), (5, 371, 0.047), (6, 426, 0.031)
    ]

    var body: some View {
        let strings = theme.strings
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "orders",
                    name: String(localized: "Orders"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { $0.orders }
                ),
                PantrixLineSeries(
                    key: "returned",
                    name: String(localized: "Return rate"),
                    data: months,
                    x: { strings.month($0.month) },
                    y: { $0.returned },
                    marker: .circle,
                    axis: .second
                )
            ],
            yAxis: PantrixChartAxis(title: String(localized: "Orders")),
            secondYAxis: PantrixChartAxis(
                title: String(localized: "Return rate"),
                format: { strings.percent($0, fractionDigits: 1) }
            ),
            accessibilityLabel: String(localized: "Orders and return rate by month"),
            tagKey: "two_axes"
        )
    }
}

/// Series are read against something: a target, a usual range, the months of a campaign. `marks` takes the marks the
/// chart draws besides its series.
///
/// - `PantrixChartReferenceLine(y:)` is a line across the plot at a value, and `PantrixChartReferenceLine(x:)` a line
///   up it at a place.
/// - `PantrixChartReferenceBand(y1:y2:)` is a shaded band between two values, and `PantrixChartReferenceBand(x1:x2:)`
///   one between two places. A band given one end goes on to the end of the axis.
///
/// Lines are drawn over the series and bands behind them; `inFront` changes that. A mark at a value stretches its axis
/// far enough to show it: the target here is at 450, which none of the visits reach. A mark with a label is read by
/// VoiceOver after the chart's description.
///
/// A mark's words are written over the series, on a plate in the tooltip's colour: they read over a line or a bar as
/// well. `labelPosition` says where along the mark they stand: a line's words are at its end by default, a band's at
/// its start. Here "Usual" is at the end of its band and "New site" at the foot of its line.
///
/// How thick the lines are and how deep the bands' tint is belongs to the style: two points and a fifth of the colour
/// here (`markLineWidth`, `markBandOpacity`).
private struct ChartMarksSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: MonthOfVisits.year(strings),
                    x: { $0.month },
                    y: { $0.desktop }
                )
            ],
            marks: [
                PantrixChartReferenceBand(y1: 200, y2: 300, label: String(localized: "Usual"), labelPosition: .end),
                PantrixChartReferenceBand(
                    x1: strings.month(6),
                    x2: strings.month(8),
                    label: String(localized: "Summer campaign")
                ),
                PantrixChartReferenceLine(
                    x: strings.month(10),
                    label: String(localized: "New site"),
                    dash: .dotted,
                    labelPosition: .start
                ),
                PantrixChartReferenceLine(
                    y: 450,
                    label: String(localized: "Target"),
                    color: theme.colors.success.color
                )
            ],
            accessibilityLabel: String(localized: "Desktop visits by month"),
            style: PantrixChartStyle(markLineWidth: 2, markBandOpacity: 0.2),
            tagKey: "marks"
        )
    }
}

/// An axis is described by a `PantrixChartAxis`. Here the axis of values has a title and writes its values short, in
/// the theme's language (`format`); the axis of places has a title too.
///
/// The axis of a chart of lines does not start at zero: what is read is the line's rise and fall. `startFromZero` takes
/// the axis down to zero; turn the switch and see how the same values look on the two axes. A chart with a filled
/// series starts at zero by itself: an area's height is read as an amount.
private struct ChartAxesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var startsAtZero = false

    /// The revenue of a year's months, January first.
    private let revenue: [Double] = [
        1_240_000, 1_310_000, 1_285_000, 1_420_000, 1_390_000, 1_510_000, 1_640_000, 1_585_000, 1_720_000, 1_790_000,
        1_865_000, 1_950_000
    ]

    var body: some View {
        let strings = theme.strings
        PantrixSwitchButton(
            checked: $startsAtZero,
            label: String(localized: "Start the value axis at zero"),
            tagKey: "chart_from_zero"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "revenue",
                    name: String(localized: "Revenue"),
                    data: Array(revenue.enumerated()),
                    x: { strings.month($0.offset + 1) },
                    y: { $0.element }
                )
            ],
            xAxis: PantrixChartAxis(title: "2026"),
            yAxis: PantrixChartAxis(
                title: String(localized: "Revenue (TL)"),
                startFromZero: startsAtZero,
                format: { strings.compact($0) }
            ),
            accessibilityLabel: String(localized: "Monthly revenue of 2026"),
            tagKey: "axes"
        )
    }
}

/// The legend stands on one of the chart's four sides, under it unless told. Above and under it the entries are set in
/// a row and go on to the next row where they do not fit; at the sides they stand under one another. `alignment` says
/// where the legend stands along its own side.
///
/// Each entry is a switch for its series: pressed, the series leaves the chart and the axis is set again for the ones
/// that stay, while the entry stays in place, drawn faint. A series that is out keeps its colour; the others' colours
/// do not change either.
private struct ChartLegendPlaceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var place = PantrixChartLegendPosition.top

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
                PantrixSegmentOption(value: .bottom, label: String(localized: "Bottom"), tagKey: "bottom"),
                PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
                PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
            ],
            selected: $place,
            fullWidth: false,
            tagKey: "legend_place"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                ),
                PantrixLineSeries(
                    key: "tablet",
                    name: String(localized: "Tablet"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.tablet }
                )
            ],
            legend: PantrixChartLegend(position: place),
            accessibilityLabel: String(localized: "Visits from three devices by month"),
            tagKey: "legend"
        )
    }
}

/// The tooltip reads in two ways. With `shared` on, the values of all the series at the place pointed at come together:
/// that is how a chart is read at a place, and a finger need not aim. With it off the tooltip is the value of the
/// series nearest the finger or the pointer alone; on an attached keyboard the arrows up and down go from one series'
/// value to the next.
///
/// `crosshair` is the line through the place pointed at. With nil in the tooltip's place no card is shown at all; the
/// place is still marked and still written to the chart's state.
private struct ChartTooltipKindsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isShared = true
    @State private var hasCrosshair = true

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixSwitchButton(checked: $isShared, label: String(localized: "Series together"), tagKey: "tooltip_shared")
        PantrixSwitchButton(
            checked: $hasCrosshair,
            label: String(localized: "A line through the place"),
            tagKey: "tooltip_crosshair"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop },
                    marker: .circle
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile },
                    marker: .square
                )
            ],
            tooltip: PantrixChartTooltip(shared: isShared, crosshair: hasCrosshair),
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            tagKey: "tooltip"
        )
    }
}

/// The inside of the card can be the screen's: `content` takes the values at the place pointed at and draws what it
/// wants from them. Here the two series' values are added up and mobile's share is written as a percentage, both in the
/// theme's number format.
///
/// The card itself, its fill, its edge and where it stands remain the chart's.
private struct ChartOwnTooltipSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        let visits = MonthOfVisits.year(strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                )
            ],
            tooltip: PantrixChartTooltip(content: { points in
                let total = points.reduce(0) { $0 + $1.value }
                let mobile = points.first { $0.series == "mobile" }?.value ?? 0
                PantrixText(points.first?.label ?? "", style: theme.typography.footnote)
                PantrixText(String(localized: "\(strings.decimal(total)) visits"), style: theme.typography.label)
                PantrixText(
                    String(localized: "Mobile's share \(strings.percent(mobile / total))"),
                    style: theme.typography.caption,
                    color: theme.colors.textSecondary
                )
            }),
            accessibilityLabel: String(localized: "Total visits and mobile's share by month"),
            tagKey: "own_tooltip"
        )
    }
}

/// `PantrixChartState` holds the series the reader has hidden and the place they point at. A screen that keeps one in
/// its `@State` and gives it to the chart reads both: the row underneath writes the month pointed at from the state.
///
/// Two charts given the same state behave as one. Point at a month in the upper one: the lower one marks the same
/// month. A series hidden in the legend of one is hidden in the other too, since the two charts' series carry the same
/// keys.
///
/// The state is written from the screen too: the button gives `state.selection` a `PantrixChartSelection(x:)` with the
/// name of March, and both charts show it.
private struct ChartSharedStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var state = PantrixChartState()

    var body: some View {
        let strings = theme.strings
        let visits = MonthOfVisits.year(strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                )
            ],
            state: state,
            accessibilityLabel: String(localized: "Visits by month"),
            tagKey: "shared_visits"
        )
        .frame(height: 200)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { ($0.desktop * 0.03).rounded(.down) },
                    fill: .solid
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { ($0.mobile * 0.02).rounded(.down) },
                    fill: .solid
                )
            ],
            legend: nil,
            state: state,
            accessibilityLabel: String(localized: "Orders by month"),
            tagKey: "shared_orders"
        )
        .frame(height: 160)
        PantrixText(
            (state.selection?.x as? String).map { String(localized: "Month pointed at: \($0)") }
                ?? String(localized: "No month is pointed at"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
        PantrixButton(String(localized: "Show March"), variant: .outline, size: .small, tagKey: "show_march") {
            state.selection = PantrixChartSelection(x: strings.month(3))
        }
    }
}

/// `onSelect` gives the value that is pressed: its series, its place, its value and how the chart writes it. Press a
/// value, or go to a place with an attached keyboard and press Return: the row under the card writes what was pressed.
///
/// Here the tooltip tells the series apart (`shared: false`), so what is pressed is the value of the series pointed at.
/// Where the series are shown together, what is pressed is the value of the series nearest the press.
private struct ChartPressedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop },
                    marker: .circle
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile },
                    marker: .circle
                )
            ],
            tooltip: PantrixChartTooltip(shared: false),
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            tagKey: "pressed"
        ) { point in
            log("\(point.label), \(point.name): \(point.text)")
        }
    }
}

/// `missing` says what the line does at a row that has no value. This sensor gave no reading in April and in August.
/// `.gap` breaks the line there: what is missing is seen to be missing. `.connect` goes on from the point before to the
/// point after. `.zero` counts the row as zero.
///
/// A value with no point before it and none after it is drawn as a dot though no mark was asked for: a line through a
/// single point has nothing to show.
private struct ChartMissingValuesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var missing = PantrixChartMissing.gap

    /// A sensor's mean temperature by month: two months have no reading.
    private let readings: [Double?] = [4.5, 6.1, 9.8, nil, 18.2, 23.4, 26.9, nil, 21.3, 15.6, 10.2, 5.9]

    var body: some View {
        let strings = theme.strings
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .gap, label: String(localized: "Gap"), tagKey: "gap"),
                PantrixSegmentOption(value: .connect, label: String(localized: "Connect"), tagKey: "connect"),
                PantrixSegmentOption(value: .zero, label: String(localized: "Count as zero"), tagKey: "zero")
            ],
            selected: $missing,
            fullWidth: false,
            tagKey: "missing"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "sensor",
                    name: String(localized: "Temperature"),
                    data: Array(readings.enumerated()),
                    x: { strings.month($0.offset + 1) },
                    y: { $0.element },
                    marker: .circle,
                    missing: missing
                )
            ],
            accessibilityLabel: String(localized: "The sensor's mean temperature by month"),
            tagKey: "missing"
        )
    }
}

/// A chart with no value writes the theme's words ("No data") in the middle of its plot. `empty` puts content of its
/// own in their place: here a line that says what is going on and a button that brings the data. VoiceOver is not told
/// "No data" either; the content speaks for itself. Once there are values, the content goes.
private struct ChartWithNoDataSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoaded = false

    var body: some View {
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: isLoaded ? Array(MonthOfVisits.year(theme.strings).prefix(6)) : [],
                    x: { $0.month },
                    y: { $0.desktop }
                )
            ],
            accessibilityLabel: String(localized: "Desktop visits"),
            tagKey: "no_data",
            empty: {
                VStack(spacing: theme.spacing.sm) {
                    PantrixText(
                        String(localized: "No visits in this period"),
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                    PantrixButton(
                        String(localized: "Load sample data"),
                        variant: .outline,
                        size: .small,
                        tagKey: "no_data_load"
                    ) {
                        isLoaded = true
                    }
                }
            }
        )
        if isLoaded {
            PantrixButton(String(localized: "Remove the data"), variant: .soft, size: .small, tagKey: "no_data_clear") {
                isLoaded = false
            }
        }
    }
}

/// Ninety days. The days' names do not fit side by side; the chart writes every so many of them, slanted where more fit
/// that way, and sets the same rule again when its width changes. All the values stay where they are: the value of
/// every day is shown with a finger or a pointer.
///
/// The line goes through smoothly (`curve: .smooth`): it stays between its points, and shows no peak or dip that the
/// values do not have.
private struct ChartManyPlacesSample: View {
    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "sessions",
                    name: String(localized: "Sessions"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.sessions },
                    curve: .smooth,
                    fill: .gradient
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            accessibilityLabel: String(localized: "Daily sessions of the last ninety days"),
            tagKey: "many"
        )
    }
}

/// A chart whose places are moments: a server's response time, measured at uneven intervals over a day. Since the rows'
/// `x` gives a `Date`, the chart sets them out by time: the hours measured often stand close together and those
/// measured seldom far apart, and the axis is marked at round hours, not at the measurements.
///
/// The line and the band stand at moments too, whether a row has that moment or not: when the deployment went out and
/// the maintenance window. A mark after the measurements, the next morning's maintenance, stretches the axis as far as
/// itself, as a target line stretches an axis of values. The hours are read by UTC (`PantrixChartTime`'s `offset`);
/// left out, they are read by the device's clock.
///
/// Moments are written as the app writes them too (`PantrixChartTime`'s `format`): the axis' marks on the hour as
/// "14h", a measurement's moment in the tooltip to its minute. The `PantrixChartTimeUnit` given to `format` says what
/// is written: the axis' marks are asked for by the unit between them, a place by the finest unit the places are told
/// apart by.
private struct ChartTimeAxisSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// The response time of a server on 13 October 2026: when it was measured, and how many milliseconds it was.
    private static let measured: [(at: Date, took: Double)] = [
        (0, 10, 182), (1, 40, 176), (2, 30, 240), (3, 30, 262), (5, 0, 190), (8, 0, 205), (9, 0, 231), (9, 30, 248),
        (10, 0, 236), (10, 30, 259), (11, 0, 244), (12, 0, 228), (13, 0, 252), (13, 30, 171), (14, 0, 158),
        (15, 0, 149), (17, 30, 144), (21, 0, 139), (23, 30, 133)
    ]
    .map { hour, minute, took in (moment(13, hour, minute), took) }

    private static func moment(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        PantrixDate(year: 2026, month: 10, day: day).startInUTC + Double(hour * 3600 + minute * 60)
    }

    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "response",
                    name: String(localized: "Response time (ms)"),
                    data: Self.measured,
                    x: { $0.at },
                    y: { $0.took },
                    marker: .circle
                )
            ],
            xAxis: PantrixChartAxis(time: PantrixChartTime(format: { written($0, to: $1) }, offset: { _ in 0 })),
            marks: [
                PantrixChartReferenceBand(
                    x1: Self.moment(13, 2),
                    x2: Self.moment(13, 4),
                    label: String(localized: "Maintenance")
                ),
                PantrixChartReferenceLine(x: Self.moment(13, 13, 20), label: String(localized: "Release")),
                PantrixChartReferenceLine(x: Self.moment(14, 3), label: String(localized: "Next maintenance"))
            ],
            accessibilityLabel: String(
                localized: "A server's response time over a day, at the moments it was measured"
            ),
            tagKey: "time"
        )
    }

    /// A moment by the clock of UTC: a mark of an hour or more by its hour, a place to its minute.
    private func written(_ moment: Date, to unit: PantrixChartTimeUnit) -> String {
        let time = PantrixTime(moment, offset: 0)
        return unit >= .hour
            ? String(localized: "\(time.hour)h") : theme.strings.clock(hour: time.hour, minute: time.minute)
    }
}

/// `zoom: PantrixChartZoom()` lets the chart be looked at closer: a part of the ninety days fills the whole plot, and
/// the rest is moved along. The buttons over the plot scroll back and forward, zoom out, zoom in and bring all the days
/// back, in that order; a button with nothing to do is drawn faint.
///
/// Spread two fingers, then move them together; one finger still points at a day. With a pointer, pinch on the trackpad
/// or turn the wheel while Command or Control is held: the day under the pointer stays where it is. Once it is zoomed,
/// drag the chart. With an attached keyboard, go to the chart and press plus, minus and zero. Zoomed in, more of the
/// days' names find room to be written.
private struct ChartZoomedSample: View {
    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "sessions",
                    name: String(localized: "Sessions"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.sessions },
                    marker: .circle
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            zoom: PantrixChartZoom(),
            accessibilityLabel: String(
                localized: "The daily sessions of the last ninety days, which can be looked at closer"
            ),
            tagKey: "zoomed"
        )
    }
}

/// The navigator (`navigator: true`) lies under the plot and holds all the places: the series are drawn small on it,
/// and the part in view is marked. Take the marked part by its middle and drag it; widen or narrow it by the grips at
/// its two ends; press somewhere else on the strip, and the part comes there. On an attached keyboard, on the strip the
/// arrows move the part, and Home and End take it to the start and the end.
///
/// The places here are moments: the hourly measurements of sixty days. As you zoom in the axis' marks go from weeks to
/// days and from days to hours. VoiceOver says the strip as the "range in view", with the first and the last moment in
/// view, and a swipe up or down moves it.
private struct ChartNavigatedSample: View {
    /// The hourly load of a server over sixty days from 15 August 2026 on, in percent: a wave through each day, and
    /// less at weekends.
    private static let hours: [(at: Date, load: Double)] = (0..<60 * 24).map { hour in
        let isWeekend = hour / 24 % 7 >= 5
        let wave = Int(sin(Double(hour) / 24 * 2 * .pi) * 26)
        let start = PantrixDate(year: 2026, month: 8, day: 15).startInUTC
        return (start + Double(hour) * 3600, Double((isWeekend ? 36 : 52) + wave + hour * 7 % 9))
    }

    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "load",
                    name: String(localized: "Load (%)"),
                    data: Self.hours,
                    x: { $0.at },
                    y: { $0.load },
                    fill: .gradient
                )
            ],
            xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 })),
            yAxis: PantrixChartAxis(min: 0, max: 100),
            zoom: PantrixChartZoom(navigator: true),
            accessibilityLabel: String(localized: "A server's hourly load over sixty days"),
            tagKey: "navigated"
        )
    }
}

/// Two charts that are given the same `PantrixChartState` zoom together: the part in view is kept in the state, and
/// both show it. Zoom the upper chart, or drag the lower one's navigator: the other shows the same days. Pointing at a
/// day is shared too.
///
/// The buttons are on the upper chart and the strip on the lower: `PantrixChartZoom(buttons: false, navigator: true)`.
/// The two charts have the same places, so the same part is the same days.
private struct ChartZoomedTogetherSample: View {
    @State private var state = PantrixChartState()

    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "sessions",
                    name: String(localized: "Sessions"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.sessions }
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            zoom: PantrixChartZoom(),
            state: state,
            accessibilityLabel: String(localized: "Daily sessions of the last ninety days"),
            tagKey: "together_sessions"
        )
        .frame(height: 220)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "conversion",
                    name: String(localized: "Conversion (%)"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.conversion },
                    fill: .solid
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            zoom: PantrixChartZoom(buttons: false, navigator: true),
            state: state,
            accessibilityLabel: String(localized: "The daily conversion rate of the last ninety days"),
            tagKey: "together_conversion"
        )
        .frame(height: 220)
    }
}

/// The screen can say the part in view too: `zoom(to:)` of `PantrixChartState` takes two shares of the way along the
/// places, from zero to one, and `resetZoom()` brings them all back. The three options here stand in for the chart's
/// own buttons (`PantrixChartZoom(buttons: false)`); the fingers, the pointer and the keyboard still work.
///
/// The state is read as well: the line underneath writes `state.window`. The part in view and the hidden series are
/// kept for as long as the screen keeps the state: turning the device changes neither.
private struct ChartZoomFromScreenSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var state = PantrixChartState()
    @State private var span = 90

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 90, label: String(localized: "All"), tagKey: "all"),
                PantrixSegmentOption(value: 30, label: String(localized: "Last 30 days"), tagKey: "month"),
                PantrixSegmentOption(value: 7, label: String(localized: "Last 7 days"), tagKey: "week")
            ],
            selected: $span,
            fullWidth: false,
            tagKey: "zoom_span"
        )
        .onChange(of: span) {
            // The days stand at even steps from the chart's start to its end: the last `span` days start that far
            // from the end.
            if span == 90 { state.resetZoom() } else { state.zoom(to: 1 - Double(span - 1) / 89...1) }
        }
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "sessions",
                    name: String(localized: "Sessions"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.sessions },
                    marker: .circle
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            zoom: PantrixChartZoom(buttons: false),
            state: state,
            accessibilityLabel: String(localized: "Daily sessions of the last ninety days"),
            tagKey: "zoom_from_screen"
        )
        PantrixText(inView, style: theme.typography.footnote, color: theme.colors.textSecondary)
    }

    private var inView: String {
        guard state.isZoomed else { return String(localized: "All the days are in view") }
        let from = theme.strings.percent(state.window.lowerBound)
        let to = theme.strings.percent(state.window.upperBound)
        return String(localized: "In view: \(from) – \(to)")
    }
}

/// Fifty thousand points: what a sensor measured once a minute for thirty-five days. They are far more than the plot is
/// wide, so the line goes through the first, the highest, the lowest and the last point of each narrow column of the
/// plot: the line on the screen covers what one through every point would, and no peak or dip is lost.
///
/// Zoom in: only the minutes in view are drawn, and once few enough of them are left each point is drawn itself.
/// `closest` says how close the chart may be looked at, at the most: here a thousand times, which is fifty minutes.
///
/// "Thin with LTTB" (`PantrixChartDecimation(algorithm: .lttb)`) draws the line through as many points as the plot is
/// wide and keeps its shape; a minute's flicker between two kept points is not drawn, and the line looks smoother. "Fit
/// the axis to the part in view" (`PantrixChartZoom(fitValues: true)`) makes the axis of values for the minutes in view
/// alone as you zoom in: a degree or two over a few hours fills the plot. Turned off, the axis stays as all the days
/// have it and holds still as you move along.
private struct ChartManyPointsSample: View {
    @State private var usesLTTB = false
    @State private var fitsValues = false

    /// A sensor's temperature, a reading a minute from 8 September 2026 on: a wave through each day, a slow drift, and
    /// the flicker of the measurement.
    private static let minutes: [(at: Date, degrees: Double)] = {
        let start = PantrixDate(year: 2026, month: 9, day: 8).startInUTC
        return (0..<50_000).map { minute in
            let wave = sin(Double(minute) / 1440 * 2 * .pi) * 6
            let flicker = Double(minute * 7919 % 41 - 20) / 25
            return (start + Double(minute) * 60, 18 + wave + Double(minute) / 20_000 + flicker)
        }
    }()

    var body: some View {
        PantrixSwitchButton(checked: $usesLTTB, label: String(localized: "Thin with LTTB"), tagKey: "many_points_lttb")
        PantrixSwitchButton(
            checked: $fitsValues,
            label: String(localized: "Fit the axis to the part in view"),
            tagKey: "many_points_fit"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "temperature",
                    name: String(localized: "Temperature (°C)"),
                    data: Self.minutes,
                    x: { $0.at },
                    y: { $0.degrees }
                )
            ],
            xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 })),
            zoom: PantrixChartZoom(closest: 1000, navigator: true, fitValues: fitsValues),
            decimation: PantrixChartDecimation(algorithm: usesLTTB ? .lttb : .minMax),
            accessibilityLabel: String(
                localized: "The temperature a sensor measured once a minute for thirty-five days"
            ),
            tagKey: "many_points"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button among the chart's own. Press it and choose the kind: the chart
/// makes the file and hands it to `onExport`. Where the file goes is the app's to say: this example says its name, its
/// type and its size, shows the picture again underneath when it is a PNG, and "Save the file" hands it over in the
/// system's own window, which keeps it in Files (`pantrixFileSaver`).
///
/// The file shows the chart as it is on the screen: take a series out from the legend and export again. The place that
/// is pointed at and its tooltip are not in the file; the legend stands under the plot. An SVG and a PDF are sharp at
/// any size, and small.
private struct ChartExportedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var file: PantrixChartExportFile?

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop },
                    fill: .gradient
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile },
                    dash: .dashed
                )
            ],
            export: PantrixChartExport(fileName: String(localized: "visits")) { file = $0 },
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}

/// Given one kind alone the button opens no choice: a press makes that file. Here only a PNG, at three pixels to a
/// point (`scale: 3`) and on a white ground (`background`); with no ground given it is the theme's, dark in the dark
/// theme.
///
/// The chart can be zoomed: zoom in and export. The file has the part in view, and neither the navigator nor the
/// buttons. The picture that was made is shown underneath; the room around the chart is the file's own (`padding`).
private struct ChartExportedPartSample: View {
    @State private var state = PantrixChartState()
    @State private var picture: UIImage?

    var body: some View {
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "sessions",
                    name: String(localized: "Sessions"),
                    data: DayOfSessions.ninety,
                    x: { $0.day },
                    y: { $0.sessions }
                )
            ],
            xAxis: PantrixChartAxis(label: { DayOfSessions.name($0) }),
            zoom: PantrixChartZoom(navigator: true),
            export: PantrixChartExport(
                formats: [.png],
                fileName: String(localized: "sessions"),
                scale: 3,
                background: .white
            ) { file in
                picture = UIImage(data: file.data, scale: 3)
            },
            state: state,
            accessibilityLabel: String(
                localized: "The daily sessions of the last ninety days, which can be exported"
            ),
            tagKey: "exported_part"
        )
        // The chart opens on the last thirty-six days.
        .onAppear { state.zoom(to: 0.6...1) }
        if let picture {
            PantrixImage(Image(uiImage: picture), accessibilityLabel: String(localized: "The picture made"))
                .frame(maxWidth: picture.size.width)
        }
    }
}

/// Patterns for colour blindness (`PantrixChartStyle(patterns: true)`): the first series stays plain, the others have a
/// texture cut into their bars in turn, and lines are drawn dashed and dotted in turn; the legend and the tooltip show
/// the same texture. Turn the switch off: the patterns go, and the series are told apart by their colours alone.
///
/// A series can say its own texture with `pattern` (`PantrixChartPattern`); a texture it says is drawn with the switch
/// off too: here the dots in the tablet's bars.
private struct ChartPatternsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasPatterns = true

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        let half = Array(visits.prefix(6))
        PantrixSwitchButton(checked: $hasPatterns, label: String(localized: "Patterns"), tagKey: "chart_patterns")
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: half,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixBarSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: half,
                    x: { $0.month },
                    y: { $0.mobile }
                ),
                PantrixBarSeries(
                    key: "tablet",
                    name: String(localized: "Tablet"),
                    data: half,
                    x: { $0.month },
                    y: { $0.tablet },
                    pattern: .dots
                )
            ],
            accessibilityLabel: String(localized: "Visits of the first six months by device, in textured bars"),
            style: PantrixChartStyle(patterns: hasPatterns),
            tagKey: "patterns"
        )
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                ),
                PantrixLineSeries(
                    key: "tablet",
                    name: String(localized: "Tablet"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.tablet }
                )
            ],
            accessibilityLabel: String(localized: "Visits by device and month, in lines dashed in turn"),
            style: PantrixChartStyle(patterns: hasPatterns),
            tagKey: "patterns_lines"
        )
    }
}

/// A chart's own colours and sizes. `PantrixChartColors(series:)` has the colours handed out to the series in order;
/// here a violet and a pink from the palette in the place of the theme's chart colours. The grid lines are fainter in
/// this chart too.
///
/// `PantrixChartStyle` gives the sizes: the line is thicker, the marks larger. A field that is not given stays the
/// theme's. The same for all charts is given to the theme: the colours with `PantrixColors`' `chart`, the sizes with
/// the theme's `styles`.
private struct ChartOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        let (violet, pink) = (PantrixPalette.violet, PantrixPalette.pink)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop },
                    marker: .diamond
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile },
                    marker: .triangle
                )
            ],
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            style: PantrixChartStyle(lineWidth: 3, markerSize: 10),
            colors: PantrixChartColors(
                series: theme.isDark ? [violet.shade400, pink.shade300] : [violet.shade600, pink.shade500],
                grid: theme.colors.divider.opacity(0.5)
            ),
            tagKey: "own_look"
        )
    }
}

/// Two weeks of daily orders: on weekdays and at weekends, one on the other. Under each day's number its weekday is
/// written smaller, and the weekend's days in the colour of their bars (`placeLabel`, `PantrixChartPlaceLabel`). A name
/// of two lines is one place: in a narrow chart every second or third day is written, or the days are turned and
/// written on one line. Touch a day: the tooltip writes the day with its weekday.
private struct ChartPlaceLabelsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let days = DayOfOrders.twoWeeks
        let weekend = theme.colors.chartColor(2)
        PantrixChart(
            series: [
                PantrixBarSeries(
                    key: "weekdays",
                    name: String(localized: "Weekdays"),
                    data: days,
                    x: { $0.day },
                    y: { $0.isWeekend ? nil : $0.orders },
                    stack: "days"
                ),
                PantrixBarSeries(
                    key: "weekends",
                    name: String(localized: "Weekends"),
                    data: days,
                    x: { $0.day },
                    y: { $0.isWeekend ? $0.orders : nil },
                    color: weekend,
                    stack: "days"
                )
            ],
            xAxis: PantrixChartAxis(placeLabel: { place in
                let day = days.first { $0.day == place as? Int }
                return PantrixChartPlaceLabel(
                    theme.strings.number(day?.day ?? 0),
                    secondLine: day?.name,
                    color: day?.isWeekend == true ? weekend : nil
                )
            }),
            accessibilityLabel: String(localized: "Two weeks of daily orders, on weekdays and at weekends"),
            tagKey: "place_labels"
        )
    }
}

/// A day of the month with its weekday, and its orders.
private struct DayOfOrders {
    let day: Int
    let name: String
    let isWeekend: Bool
    let orders: Double

    /// Two weeks from a Tuesday, the twelfth, on.
    static var twoWeeks: [DayOfOrders] {
        let names = [
            String(localized: "TUE"), String(localized: "WED"), String(localized: "THU"), String(localized: "FRI"),
            String(localized: "SAT"), String(localized: "SUN"), String(localized: "MON")
        ]
        return (0..<14).map { index in
            DayOfOrders(
                day: 12 + index,
                name: names[index % 7],
                isWeekend: [4, 5].contains(index % 7),
                orders: Double(80 + index * 37 % 41)
            )
        }
    }
}

/// The card of the place pressed stays open (`PantrixChartTooltip(pin: true)`): it does not go when a pointer leaves
/// the month or the chart. A press on another month moves it there; the close at its head, a second touch on the month,
/// or Escape closes it. The chart opens with March open: the screen set `PantrixChartState.selection` itself.
private struct ChartPinnedTooltipSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var state = PantrixChartState()

    var body: some View {
        let visits = MonthOfVisits.year(theme.strings)
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.desktop }
                ),
                PantrixLineSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: visits,
                    x: { $0.month },
                    y: { $0.mobile }
                )
            ],
            tooltip: PantrixChartTooltip(pin: true),
            state: state,
            accessibilityLabel: String(localized: "Desktop and mobile visits by month"),
            tagKey: "pinned"
        )
        .onAppear { state.selection = PantrixChartSelection(x: theme.strings.month(3)) }
    }
}
