import PantrixComponents
import PantrixFoundation
import SwiftUI

@testable import PantrixCharts

extension Scene {
    nonisolated static var charts: [Scene] {
        [
            Scene("PantrixChart", hasFields: true) { ChartScene() },
            Scene("PantrixBarChart", hasFields: true) { BarChartScene() },
            Scene("PantrixBarChartHorizontal", hasFields: true) { HorizontalBarChartScene() },
            Scene("PantrixChartMarks", hasFields: true) { ChartMarksScene() },
            Scene("PantrixRangeChart", hasFields: true) { RangeChartScene() },
            Scene("PantrixWaterfallChart", hasFields: true) { WaterfallChartScene() },
            Scene("PantrixCandlestickChart", hasFields: true) { CandlestickChartScene() },
            Scene("PantrixChartZoom", hasFields: true) { ChartZoomScene() },
            Scene("PantrixPieChart", hasFields: true) { PieChartScene() },
            Scene("PantrixPieOptions", hasFields: true) { PieOptionsScene() },
            Scene("PantrixChartPatterns", hasFields: true) { ChartPatternsScene() },
            Scene("PantrixRadarChart", hasFields: true) { RadarChartScene() },
            Scene("PantrixPolarChart", hasFields: true) { PolarChartScene() },
            Scene("PantrixRadialOptions", hasFields: true) { RadialOptionsScene() },
            Scene("PantrixHeatmap", hasFields: true) { HeatmapScene() },
            Scene("PantrixTreemap", hasFields: true) { TreemapScene() },
            Scene("PantrixShadeScales", hasFields: true) { ShadeScalesScene() },
            Scene("PantrixFunnelChart", hasFields: true) { FunnelChartScene() },
            Scene("PantrixFunnelOptions", hasFields: true) { FunnelOptionsScene() },
            Scene("PantrixFunnelSteps", differs: "a look of its own", hasFields: true) { FunnelStepsScene() },
            Scene("PantrixSankeyChart", hasFields: true) { SankeyChartScene() },
            Scene("PantrixSankeyOptions", hasFields: true) { SankeyOptionsScene() },
            Scene("PantrixGanttChart", hasFields: true) { GanttChartScene() },
            Scene("PantrixGanttOptions", hasFields: true) { GanttOptionsScene() },
            Scene("PantrixScatterChart", hasFields: true) { ScatterChartScene() },
            Scene("PantrixGauge", hasFields: true) { GaugeScene() },
            Scene("PantrixSparkline") { SparklineScene() },
            Scene("PantrixSparklineOptions") { SparklineOptionsScene() },
            Scene("PantrixMeterGroup") { MeterGroupScene() },
            Scene("PantrixStatusTracker", hasFields: true) { StatusTrackerScene() },
            Scene("PantrixChartParts", differs: "there is no picture of it there", hasFields: true) {
                ChartPartsScene()
            },
            Scene("PantrixChartExportKinds", hasFields: true) { ChartExportKindsScene() },
            Scene("PantrixChartZoomKinds", hasFields: true) { ChartZoomKindsScene() }
        ]
    }
}

/// A state with a place pointed at, or a part of the places in view.
private func pointed(at x: AnyHashable? = nil, zoom: ClosedRange<Double>? = nil) -> PantrixChartState {
    let state = PantrixChartState()
    state.selection = x.map { PantrixChartSelection(x: $0) }
    if let zoom { state.zoom(to: zoom) }
    return state
}

struct Month {
    let name: String
    let desktop: Double
    let mobile: Double

    static let all = [
        Month(name: "Jan", desktop: 186, mobile: 80), Month(name: "Feb", desktop: 305, mobile: 200),
        Month(name: "Mar", desktop: 237, mobile: 120), Month(name: "Apr", desktop: 73, mobile: 190),
        Month(name: "May", desktop: 209, mobile: 130), Month(name: "Jun", desktop: 264, mobile: 140)
    ]

    static let both = [
        PantrixChartValue<Month>("desktop", "Desktop") { $0.desktop },
        PantrixChartValue("mobile", "Mobile") { $0.mobile }
    ]
}

private struct ChartScene: View {
    var body: some View {
        PageFrame { theme in
            PantrixChart(
                series: [
                    PantrixLineSeries(
                        key: "desktop",
                        name: "Desktop",
                        data: Month.all,
                        x: { $0.name },
                        y: { $0.desktop }
                    ),
                    PantrixLineSeries(
                        key: "mobile",
                        name: "Mobile",
                        data: Month.all,
                        x: { $0.name },
                        y: { $0.mobile },
                        marker: .circle,
                        dash: .dashed
                    )
                ],
                state: pointed(at: "Mar")
            )
            .frame(height: 210)
            PantrixChart(
                series: [
                    PantrixLineSeries(
                        key: "profit",
                        name: "Profit",
                        data: Month.all,
                        x: { $0.name },
                        y: { ($0.desktop - 150) * 1200 },
                        curve: .smooth,
                        fill: .gradient
                    )
                ],
                xAxis: PantrixChartAxis(title: "Month"),
                yAxis: PantrixChartAxis(title: "Profit"),
                legend: PantrixChartLegend(position: .end, always: true)
            )
            .frame(height: 170)
            PantrixSurface(color: theme.colors.primary.color) {
                PantrixChart(
                    series: [
                        PantrixLineSeries(
                            key: "visits",
                            name: "Visits",
                            data: Month.all,
                            x: { $0.name },
                            y: { $0.desktop },
                            color: theme.colors.primary.onColor,
                            marker: .diamond
                        )
                    ]
                )
                .frame(height: 120)
                .padding(theme.spacing.sm)
            }
        }
    }
}

private struct HorizontalBarChartScene: View {
    private let ranking = [
        "Wireless headphones", "Smart watch", "Portable charger", "Bluetooth speaker",
        "A high resolution webcam for meetings"
    ]

    var body: some View {
        PageFrame { _ in
            PantrixBarChart(
                data: Array(zip(ranking, Month.all.map { $0.desktop + $0.mobile })),
                x: { $0.0 },
                values: [PantrixChartValue("sold", "Sold") { $0.1 }],
                orientation: .horizontal,
                labels: PantrixChartDataLabels(),
                marks: [.line(y: 300, label: "Target")],
                state: pointed(at: "Portable charger")
            )
            .frame(height: 200)
            PantrixBarChart(
                data: Month.all,
                x: { $0.name },
                values: Month.both,
                stacking: .normal,
                orientation: .horizontal,
                labels: PantrixChartDataLabels(total: true)
            )
            .frame(height: 180)
            PantrixBarChart(
                data: Array(Month.all.prefix(3)),
                x: { $0.name },
                values: [PantrixChartValue("desktop", "Desktop") { $0.desktop }],
                orientation: .horizontal
            )
            .frame(height: 110)
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private struct BarChartScene: View {
    private func bars(_ key: String, _ name: String, _ y: @escaping (Month) -> Double) -> PantrixBarSeries<Month> {
        PantrixBarSeries(key: key, name: name, data: Month.all, x: { $0.name }, y: y, stack: "net")
    }

    var body: some View {
        PageFrame { _ in
            PantrixBarChart(data: Month.all, x: { $0.name }, values: Month.both, state: pointed(at: "Mar"))
                .frame(height: 200)
            PantrixChart(
                series: [
                    bars("sold", "Sold") { $0.desktop }, bars("added", "Added") { $0.mobile },
                    bars("returned", "Returned") { -$0.mobile / 2 }
                ],
                legend: PantrixChartLegend(position: .end)
            )
            .frame(height: 170)
            PantrixChart(
                series: [
                    PantrixBarSeries(key: "visits", name: "Visits", data: Month.all, x: { $0.name }, y: { $0.desktop }),
                    PantrixLineSeries(
                        key: "trend",
                        name: "Trend",
                        data: Month.all,
                        x: { $0.name },
                        y: { (($0.desktop + $0.mobile) / 2).rounded(.down) },
                        curve: .smooth,
                        marker: .circle
                    )
                ],
                legend: nil
            )
            .frame(height: 130)
        }
    }
}

private struct ChartMarksScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixChart(
                series: [
                    PantrixBarSeries(key: "visits", name: "Visits", data: Month.all, x: { $0.name }, y: { $0.desktop }),
                    PantrixLineSeries(
                        key: "share",
                        name: "Share",
                        data: Month.all,
                        x: { $0.name },
                        y: { $0.mobile / 400 },
                        marker: .circle,
                        axis: .second
                    )
                ],
                yAxis: PantrixChartAxis(title: "Visits"),
                secondYAxis: PantrixChartAxis(title: "Share", format: { "\(Int(($0 * 100).rounded()))%" }),
                marks: [.line(y: 250, label: "Target")]
            )
            .frame(height: 190)
            PantrixLineChart(
                data: Month.all,
                x: { $0.name },
                values: Month.both,
                marks: [
                    .band(y1: 100, y2: 200, label: "Usual"), .line(x: "Feb", label: "Launch", dash: .dotted),
                    .band(x1: "Apr", x2: "May", label: "Sale")
                ],
                legend: nil
            )
            .frame(height: 160)
            PantrixBarChart(
                data: Month.all,
                x: { $0.name },
                values: Month.both,
                stacking: .normal,
                labels: PantrixChartDataLabels(),
                legend: nil
            )
            .frame(height: 170)
            PantrixBarChart(
                data: Month.all,
                x: { $0.name },
                values: [PantrixChartValue("net", "Net") { $0.desktop - $0.mobile * 2 }],
                labels: PantrixChartDataLabels()
            )
            .frame(height: 150)
        }
    }
}

private struct RangeChartScene: View {
    private struct Day {
        let name: String
        let low: Double
        let high: Double
    }

    private let days = [
        Day(name: "Mon", low: 9, high: 17), Day(name: "Tue", low: 11, high: 19), Day(name: "Wed", low: 8, high: 15),
        Day(name: "Thu", low: 6, high: 14), Day(name: "Fri", low: 10, high: 21), Day(name: "Sat", low: 13, high: 24)
    ]

    var body: some View {
        PageFrame { _ in
            PantrixRangeChart(
                data: days,
                x: { $0.name },
                low: { $0.low },
                high: { $0.high },
                name: "Temperature",
                curve: .smooth,
                state: pointed(at: "Thu")
            )
            .frame(height: 170)
            PantrixRangeChart(
                data: days,
                x: { $0.name },
                low: { $0.low },
                high: { $0.high },
                name: "Temperature",
                kind: .bar,
                labels: PantrixChartDataLabels()
            )
            .frame(height: 170)
            PantrixChart(
                series: [
                    PantrixRangeSeries(
                        key: "bounds",
                        name: "Expected range",
                        data: days,
                        x: { $0.name },
                        low: { $0.low },
                        high: { $0.high }
                    ),
                    PantrixLineSeries(
                        key: "forecast",
                        name: "Forecast",
                        data: days,
                        x: { $0.name },
                        y: { (($0.low + $0.high) / 2).rounded(.down) },
                        dash: .dashed
                    )
                ],
                legend: PantrixChartLegend(position: .end)
            )
            .frame(height: 150)
        }
    }
}

private struct WaterfallChartScene: View {
    private struct Move {
        let name: String
        let amount: Double?
        var isTotal = false
    }

    private let cash = [
        Move(name: "Open", amount: 420, isTotal: true), Move(name: "Sales", amount: 310),
        Move(name: "Fees", amount: 120),
        Move(name: "Pay", amount: -260), Move(name: "Rent", amount: -90),
        Move(name: "Close", amount: nil, isTotal: true)
    ]
    private let underNought = [
        Move(name: "Jan", amount: 120), Move(name: "Feb", amount: -200), Move(name: "Mar", amount: -60),
        Move(name: "Q1", amount: nil, isTotal: true), Move(name: "Apr", amount: 190), Move(name: "May", amount: 80)
    ]

    var body: some View {
        PageFrame { theme in
            PantrixWaterfallChart(
                data: cash,
                x: { $0.name },
                y: { $0.amount },
                name: "Cash",
                total: { $0.isTotal },
                labels: PantrixChartDataLabels()
            )
            .frame(height: 200)
            PantrixWaterfallChart(
                data: underNought,
                x: { $0.name },
                y: { $0.amount },
                name: "Balance",
                total: { $0.isTotal },
                state: pointed(at: "Feb")
            )
            .frame(height: 160)
            PantrixWaterfallChart(
                data: cash,
                x: { $0.name },
                y: { $0.amount },
                name: "Cash",
                total: { $0.isTotal },
                connectors: false,
                color: theme.colors.neutral.color,
                colors: PantrixChartColors(rising: theme.colors.info.color, falling: theme.colors.warning.color)
            )
            .frame(height: 130)
        }
    }
}

private struct CandlestickChartScene: View {
    private struct Day {
        let day: Int
        let open: Double
        let high: Double
        let low: Double
        let close: Double

        init(_ day: Int, _ open: Double, _ high: Double, _ low: Double, _ close: Double) {
            (self.day, self.open, self.high, self.low, self.close) = (day, open, high, low, close)
        }

        var moment: Date {
            Date(timeIntervalSince1970: Double(PantrixDate(year: 2026, month: 6, day: day).epochDays) * 86_400)
        }
    }

    private let days = [
        Day(1, 118, 122, 116, 121), Day(2, 121, 124, 119, 123), Day(3, 123, 124, 117, 118), Day(4, 118, 120, 114, 115),
        Day(5, 115, 120, 115, 119), Day(8, 119, 126, 118, 125), Day(9, 125, 128, 122, 123), Day(10, 123, 126, 120, 123),
        Day(11, 123, 130, 122, 129), Day(12, 129, 131, 125, 126)
    ]

    var body: some View {
        PageFrame { theme in
            PantrixCandlestickChart(
                data: days,
                x: { $0.moment },
                open: { $0.open },
                high: { $0.high },
                low: { $0.low },
                close: { $0.close },
                name: "Price",
                xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 }))
            )
            .frame(height: 190)
            PantrixCandlestickChart(
                data: days,
                x: { "\($0.day)" },
                open: { $0.open },
                high: { $0.high },
                low: { $0.low },
                close: { $0.close },
                name: "Price",
                kind: .ohlc,
                state: pointed(at: "9")
            )
            .frame(height: 170)
            PantrixChart(
                series: [
                    PantrixCandlestickSeries(
                        key: "price",
                        name: "Price",
                        data: days,
                        x: { "\($0.day)" },
                        open: { $0.open },
                        high: { $0.high },
                        low: { $0.low },
                        close: { $0.close },
                        color: theme.colors.neutral.color
                    ),
                    PantrixLineSeries(
                        key: "middle",
                        name: "Middle",
                        data: days,
                        x: { "\($0.day)" },
                        y: { (($0.high + $0.low) / 2).rounded(.down) },
                        dash: .dashed
                    )
                ],
                colors: PantrixChartColors(rising: theme.colors.info.color, falling: theme.colors.warning.color)
            )
            .frame(height: 170)
        }
    }
}

private struct ChartZoomScene: View {
    /// Sixty days of visits: a slow rise, and a dip at each week's end.
    private let visits: [(day: Int, visits: Double)] = (0..<60).map { day in
        let dip = day % 7 >= 5 ? 110 : 0
        return (day: day + 1, visits: Double(300 + day * 4 - dip))
    }

    var body: some View {
        PageFrame { _ in
            PantrixChart(
                series: [
                    PantrixLineSeries(
                        key: "visits",
                        name: "Visits",
                        data: visits,
                        x: { $0.day },
                        y: { $0.visits },
                        fill: .gradient,
                        marker: .circle
                    )
                ],
                xAxis: PantrixChartAxis(label: { "Day \($0)" }),
                zoom: PantrixChartZoom(navigator: true),
                state: pointed(zoom: 0.4...0.7)
            )
            .frame(height: 290)
            PantrixChart(
                series: [
                    PantrixBarSeries(key: "visits", name: "Visits", data: visits, x: { $0.day }, y: { $0.visits })
                ],
                zoom: PantrixChartZoom(buttons: false, navigator: true),
                export: PantrixChartExport { _ in },
                state: pointed(zoom: 0...0.25)
            )
            .frame(height: 230)
        }
    }
}

private let sources = [
    PantrixPieSlice("direct", "Direct", 500), PantrixPieSlice("search", "Search", 300),
    PantrixPieSlice("social", "Social", 150), PantrixPieSlice("mail", "Mail", 50)
]

private func total(_ theme: PantrixThemeValues) -> () -> PantrixText {
    { PantrixText("1,000", style: theme.typography.title) }
}

private struct PieChartScene: View {
    var body: some View {
        PageFrame { theme in
            let own = [
                theme.colors.primary.color, theme.colors.success.color, theme.colors.warning.color,
                theme.colors.danger.color
            ]
            PantrixPieChart(slices: sources, labels: PantrixChartDataLabels(), state: pointed(at: "search"))
                .frame(height: 210)
            PantrixPieChart(
                slices: sources,
                hole: 0.6,
                legend: PantrixChartLegend(position: .end),
                center: total(theme)
            )
            .frame(height: 170)
            HStack(spacing: theme.spacing.md) {
                PantrixPieChart(
                    slices: zip(sources, own).map { PantrixPieSlice($0.key, $0.name, $0.value, color: $1) },
                    hole: 0.4,
                    labels: PantrixChartDataLabels(),
                    legend: nil,
                    style: PantrixChartStyle(sliceGap: 0)
                )
                PantrixPieChart(slices: [PantrixPieSlice("none", "None", nil)], hole: 0.6, legend: nil)
            }
            .frame(height: 130)
        }
    }
}

private struct PieOptionsScene: View {
    /// Eight browsers that come to a thousand, in no order of size: five of them less than five hundredths each.
    private let browsers = [
        PantrixPieSlice("safari", "Safari", 198), PantrixPieSlice("firefox", "Firefox", 42),
        PantrixPieSlice("chrome", "Chrome", 612), PantrixPieSlice("opera", "Opera", 24),
        PantrixPieSlice("edge", "Edge", 54), PantrixPieSlice("uc", "UC", 17),
        PantrixPieSlice("samsung", "Samsung", 31), PantrixPieSlice("yandex", "Yandex", 22)
    ]

    var body: some View {
        PageFrame { theme in
            PantrixPieChart(
                slices: sources,
                hole: 0.6,
                startAngle: 270,
                sweepAngle: 180,
                legend: nil,
                center: total(theme)
            )
            .frame(height: 150)
            PantrixPieChart(
                slices: browsers,
                sort: .descending,
                others: PantrixPieOthers(share: 0.05),
                labels: PantrixChartDataLabels(position: .outside),
                legend: nil
            )
            .frame(height: 200)
        }
    }
}

private struct ChartPatternsScene: View {
    private let values =
        Month.both + [PantrixChartValue("mean", "Mean") { (($0.desktop + $0.mobile) / 2).rounded(.down) }]
    private let patterns = PantrixChartStyle(patterns: true)

    var body: some View {
        PageFrame { _ in
            PantrixBarChart(data: Month.all, x: { $0.name }, values: values, style: patterns).frame(height: 160)
            PantrixLineChart(data: Month.all, x: { $0.name }, values: values, style: patterns).frame(height: 140)
            PantrixPieChart(
                slices: Month.all.map { PantrixPieSlice($0.name.lowercased(), $0.name, $0.desktop) },
                style: patterns
            )
            .frame(height: 160)
        }
    }
}

private struct Skill {
    let name: String
    let ada: Double
    let grace: Double
    let target: Double

    static let all = [
        Skill(name: "Design", ada: 80, grace: 45, target: 70), Skill(name: "Code", ada: 95, grace: 60, target: 80),
        Skill(name: "Testing", ada: 55, grace: 90, target: 70), Skill(name: "Writing", ada: 40, grace: 75, target: 60),
        Skill(name: "Support", ada: 65, grace: 85, target: 70), Skill(name: "Planning", ada: 70, grace: 50, target: 80)
    ]
}

private struct RadarChartScene: View {
    private let skills = Skill.all

    var body: some View {
        PageFrame { _ in
            PantrixRadarChart(
                series: [
                    PantrixRadarSeries(key: "ada", name: "Ada", data: skills, x: { $0.name }, y: { $0.ada }),
                    PantrixRadarSeries(key: "grace", name: "Grace", data: skills, x: { $0.name }, y: { $0.grace })
                ],
                state: pointed(at: "Testing")
            )
            .frame(height: 230)
            PantrixRadarChart(
                series: [
                    PantrixRadarSeries(
                        key: "team",
                        name: "Team",
                        data: skills,
                        x: { $0.name },
                        y: { $0.ada },
                        filled: false,
                        marker: .square
                    ),
                    PantrixRadarSeries(
                        key: "target",
                        name: "Target",
                        data: skills,
                        x: { $0.name },
                        y: { $0.target },
                        filled: false,
                        marker: .none,
                        dash: .dashed
                    )
                ],
                grid: .circle,
                legend: nil
            )
            .frame(height: 190)
        }
    }
}

private struct Hour {
    let name: String
    let visits: Double
    let orders: Double

    static let all: [Hour] = [
        ("00", 12, 4), ("03", 6, 2), ("06", 18, 7), ("09", 54, 26), ("12", 78, 41), ("15", 66, 30), ("18", 92, 58),
        ("21", 40, 17)
    ].map { Hour(name: $0, visits: $1, orders: $2) }

    static func series(stack: String? = nil, fillOpacity: Double = 1) -> [PantrixPolarSeries] {
        [
            PantrixPolarSeries(
                key: "visits",
                name: "Visits",
                data: all,
                x: { $0.name },
                y: { $0.visits },
                stack: stack,
                fillOpacity: fillOpacity
            ),
            PantrixPolarSeries(
                key: "orders",
                name: "Orders",
                data: all,
                x: { $0.name },
                y: { $0.orders },
                stack: stack,
                fillOpacity: fillOpacity
            )
        ]
    }
}

private struct PolarChartScene: View {

    var body: some View {
        PageFrame { _ in
            PantrixPolarChart(series: Hour.series(), hole: 0.3, state: pointed(at: "18")).frame(height: 230)
            PantrixPolarChart(series: Hour.series(stack: "all"), legend: nil).frame(height: 190)
        }
    }
}

private struct RadialOptionsScene: View {
    private func web(_ key: String, _ name: String, _ opacity: Double, _ y: @escaping (Skill) -> Double)
        -> PantrixRadarSeries
    {
        PantrixRadarSeries(key: key, name: name, data: Skill.all, x: { $0.name }, y: y, fillOpacity: opacity)
    }

    var body: some View {
        PageFrame { _ in
            PantrixPolarChart(series: Hour.series(fillOpacity: 0.6), hole: 0.3, grid: .polygon).frame(height: 230)
            PantrixRadarChart(
                series: [web("ada", "Ada", 0.5) { $0.ada }, web("grace", "Grace", 0.08) { $0.grace }],
                legend: nil
            )
            .frame(height: 190)
        }
    }
}

private struct Cell {
    let column: String
    let row: String
    let value: Double?

    /// A week by the hour: the more in the middle of a day, and the less at its end.
    static let week = ["Mon", "Tue", "Wed", "Thu", "Fri"].enumerated().flatMap { day, name in
        ["9", "11", "13", "15", "17", "19"].enumerated().map { slot, hour in
            Cell(column: hour, row: name, value: Double(8 + day * 7 + slot * 9 + (day * slot * 5) % 23))
        }
    }

    static let scores: [Cell] = [
        ("Maths", "Ada", 92), ("Physics", "Ada", 85), ("Art", "Ada", 78), ("History", "Ada", 64), ("Maths", "Lin", 71),
        ("Physics", "Lin", 58), ("Art", "Lin", nil), ("History", "Lin", 90), ("Maths", "Can", 45),
        ("Physics", "Can", 12), ("Art", "Can", 70), ("History", "Can", 81)
    ].map { Cell(column: $0, row: $1, value: $2) }
}

private struct HeatmapScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixHeatmap(
                data: Cell.week,
                x: { $0.column },
                y: { $0.row },
                value: { $0.value },
                state: pointed(at: 21)
            )
            .frame(height: 230)
            PantrixHeatmap(
                data: Cell.scores,
                x: { $0.column },
                y: { $0.row },
                value: { $0.value },
                scale: PantrixChartColorScale(min: 0, max: 100, steps: 5),
                labels: PantrixChartDataLabels(),
                legend: PantrixChartLegend(position: .end)
            )
            .frame(height: 170)
        }
    }
}

private let budget = [
    PantrixTreemapItem(
        "product",
        "Product",
        children: [
            PantrixTreemapItem("engineering", "Engineering", 420), PantrixTreemapItem("design", "Design", 160),
            PantrixTreemapItem("research", "Research", 90)
        ]
    ),
    PantrixTreemapItem(
        "growth",
        "Growth",
        children: [
            PantrixTreemapItem("ads", "Ads", 240), PantrixTreemapItem("events", "Events", 110),
            PantrixTreemapItem("content", "Content", 70)
        ]
    ),
    PantrixTreemapItem(
        "operations",
        "Operations",
        children: [
            PantrixTreemapItem("support", "Support", 130), PantrixTreemapItem("office", "Office", 80),
            PantrixTreemapItem("legal", "Legal", 45)
        ]
    )
]

private struct TreemapScene: View {
    private let folders = [
        PantrixTreemapItem("photos", "Photos", 148), PantrixTreemapItem("video", "Video", 96),
        PantrixTreemapItem("apps", "Apps", 64), PantrixTreemapItem("music", "Music", 41),
        PantrixTreemapItem("docs", "Documents", 27), PantrixTreemapItem("mail", "Mail", 14),
        PantrixTreemapItem("other", "Other", 9)
    ]

    var body: some View {
        PageFrame { _ in
            PantrixTreemap(items: folders, state: pointed(at: "music")).frame(height: 200)
            PantrixTreemap(items: budget).frame(height: 200)
        }
    }
}

private struct ShadeScalesScene: View {
    var body: some View {
        PageFrame { theme in
            let colors = theme.colors
            PantrixHeatmap(
                data: Cell.week,
                x: { $0.column },
                y: { $0.row },
                value: { $0.value },
                scale: PantrixChartColorScale(color: colors.danger.color, low: colors.warning.container),
                labels: PantrixChartDataLabels()
            )
            .frame(height: 230)
            PantrixTreemap(
                items: budget,
                scale: PantrixChartColorScale(color: colors.primary.color, low: colors.primary.container)
            )
            .frame(height: 200)
        }
    }
}

private let stages = [
    PantrixFunnelStage("visits", "Visits", 3000), PantrixFunnelStage("signups", "Sign-ups", 1240),
    PantrixFunnelStage("trials", "Trials", 520), PantrixFunnelStage("paid", "Paid", 310)
]

private struct FunnelChartScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFunnelChart(stages: stages).frame(height: 200)
            PantrixFunnelChart(
                stages: [
                    PantrixFunnelStage("leads", "Leads", 800), PantrixFunnelStage("calls", "Calls", 950),
                    PantrixFunnelStage("offers", "Offers", 300), PantrixFunnelStage("won", "Won", 40)
                ]
            )
            .frame(height: 160)
            PantrixFunnelChart(stages: stages, labels: nil, state: pointed(at: "paid")).frame(height: 130)
        }
    }
}

private struct FunnelOptionsScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFunnelChart(stages: stages, orientation: .horizontal, state: pointed(at: "paid")).frame(height: 170)
            // The tooltip is taller here by what its three lines are rounded up by, and has no room over the stage at
            // the theme's gap.
            PantrixFunnelChart(
                stages: stages,
                shape: .bars,
                rate: .both,
                state: pointed(at: "trials"),
                style: PantrixChartStyle(tooltipGap: 13)
            )
            .frame(height: 170)
        }
    }
}

/// Standing steps with what each lost over it, and what the caller has of them at their ends; and the same going down.
private struct FunnelStepsScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFunnelChart(
                stages: stages,
                shape: .steps,
                orientation: .horizontal,
                loss: PantrixFunnelLoss(dash: PantrixDividerDash(4, gap: 3)),
                labels: nil,
                stageHead: { PantrixText("\(Int($0.value / 30))%") },
                stageFoot: { PantrixText($0.name) }
            )
            .frame(height: 200)
            PantrixFunnelChart(stages: stages, shape: .steps, loss: PantrixFunnelLoss()).frame(height: 170)
        }
    }
}

private let nodes = [
    PantrixSankeyNode("search", "Search"), PantrixSankeyNode("social", "Social"),
    PantrixSankeyNode("direct", "Direct"), PantrixSankeyNode("signup", "Sign-up"),
    PantrixSankeyNode("browse", "Browse"), PantrixSankeyNode("paid", "Paid"), PantrixSankeyNode("free", "Free"),
    PantrixSankeyNode("left", "Left")
]

private func links(_ rows: [(String, String, Double)]) -> [PantrixSankeyLink] {
    rows.map { PantrixSankeyLink(from: $0, to: $1, value: $2) }
}

private let visitors = links([
    ("search", "signup", 300), ("search", "browse", 200), ("social", "signup", 100), ("social", "browse", 200),
    ("direct", "signup", 120), ("direct", "browse", 80), ("signup", "paid", 220), ("signup", "free", 300),
    ("browse", "free", 180), ("browse", "left", 300)
])

private struct SankeyChartScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixSankeyChart(nodes: nodes, links: visitors, state: pointed(at: "browse")).frame(height: 260)
            PantrixSankeyChart(
                nodes: [
                    PantrixSankeyNode("salary", "Salary"), PantrixSankeyNode("extra", "Extra"),
                    PantrixSankeyNode("rent", "Rent"), PantrixSankeyNode("food", "Food"),
                    PantrixSankeyNode("saved", "Saved")
                ],
                links: links([
                    ("salary", "rent", 1800), ("salary", "food", 1200), ("salary", "saved", 1000),
                    ("extra", "saved", 600), ("extra", "food", 200)
                ])
            )
            .frame(height: 180)
        }
    }
}

private struct SankeyOptionsScene: View {
    private var flow: PantrixChartState {
        let state = PantrixChartState()
        state.selection = PantrixChartSelection(x: "free", series: "signup")
        return state
    }

    var body: some View {
        PageFrame { _ in
            PantrixSankeyChart(nodes: nodes, links: visitors, align: .start, state: flow).frame(height: 220)
            PantrixSankeyChart(
                nodes: nodes,
                links: visitors,
                align: .end,
                order: .given,
                style: PantrixChartStyle(nodeWidth: 20, nodeGap: 16)
            )
            .frame(height: 200)
        }
    }
}

/// The midnight of UTC that starts a day of June 2026.
private func june(_ day: Int) -> Date {
    Date(timeIntervalSince1970: Double(PantrixDate(year: 2026, month: 6, day: day).epochDays) * 86_400)
}

private let byUTC = PantrixChartTime(offset: { _ in 0 })

private let plan = [
    PantrixGanttTask("research", "Research", start: june(1), end: june(6), progress: 1),
    PantrixGanttTask("design", "Design", start: june(4), end: june(13), progress: 1),
    PantrixGanttTask("build", "Build", start: june(10), end: june(24), progress: 0.4),
    PantrixGanttTask("test", "Test", start: june(20), end: june(27)),
    PantrixGanttTask("launch", "Launch", start: june(29), end: june(29))
]

private struct GanttChartScene: View {
    var body: some View {
        PageFrame { theme in
            let colors = [theme.colors.info.color, theme.colors.warning.color]
            PantrixGanttChart(tasks: plan, time: byUTC, today: june(12), state: pointed(at: "build"))
            PantrixGanttChart(
                tasks: plan.enumerated().map { place, task in
                    var own = task
                    own.color = colors[place % 2]
                    return own
                },
                time: byUTC,
                names: false
            )
            .frame(height: 130)
        }
    }
}

private struct GanttOptionsScene: View {
    private let grouped = [
        PantrixGanttTask("research", "Research", start: june(1), end: june(6), progress: 1, group: "Product"),
        PantrixGanttTask(
            "design",
            "Design",
            start: june(8),
            end: june(13),
            progress: 1,
            after: ["research"],
            group: "Product"
        ),
        PantrixGanttTask(
            "build",
            "Build",
            start: june(10),
            end: june(24),
            progress: 0.4,
            after: ["design"],
            group: "Software"
        ),
        PantrixGanttTask("test", "Test", start: june(25), end: june(27), after: ["build"], group: "Software"),
        PantrixGanttTask("launch", "Launch", start: june(29), end: june(29), after: ["test"])
    ]
    private let lanes = [
        PantrixGanttTask("login", "Sign-in", start: june(1), end: june(5), progress: 1, row: "Ada"),
        PantrixGanttTask("profile", "Profile", start: june(8), end: june(12), row: "Ada"),
        PantrixGanttTask("api", "API", start: june(1), end: june(10), progress: 0.7, row: "Lin"),
        PantrixGanttTask("sync", "Sync", start: june(10), end: june(15), after: ["api"], row: "Lin")
    ]

    var body: some View {
        PageFrame { _ in
            PantrixGanttChart(tasks: grouped, time: byUTC, today: june(12), weekends: true)
            PantrixGanttChart(tasks: lanes, time: byUTC, weekends: true)
        }
    }
}

private struct Spot {
    let x: Double
    let y: Double
    var size = 0.0
    var name = ""

    static let morning = [(12, 30), (16, 48), (19, 62), (23, 70), (27, 96), (31, 118)].map { Spot(x: $0, y: $1) }
    static let evening = [(13, 74), (18, 88), (22, 104), (26, 128), (30, 142)].map { Spot(x: $0, y: $1) }
    static let products = [
        Spot(x: 10, y: 36, size: 2100, name: "Cable"), Spot(x: 40, y: 44, size: 1260, name: "Mouse"),
        Spot(x: 95, y: 43, size: 540, name: "Keyboard"), Spot(x: 145, y: 46, size: 820, name: "Headset"),
        Spot(x: 235, y: 45, size: 150, name: "Microphone"), Spot(x: 280, y: 44, size: 360, name: "Disk")
    ]
}

private struct ScatterChartScene: View {
    private var state: PantrixChartState {
        let state = PantrixChartState()
        state.selection = PantrixChartSelection(x: 2, series: "morning")
        return state
    }

    var body: some View {
        PageFrame { _ in
            PantrixScatterChart(
                series: [
                    PantrixScatterSeries(key: "morning", name: "Morning", data: Spot.morning, x: { $0.x }, y: { $0.y }),
                    PantrixScatterSeries(
                        key: "evening",
                        name: "Evening",
                        data: Spot.evening,
                        x: { $0.x },
                        y: { $0.y },
                        marker: .square
                    )
                ],
                xAxis: PantrixChartAxis(title: "Heat"),
                yAxis: PantrixChartAxis(title: "Sold"),
                marks: [.band(x1: 28, label: "Hot"), .line(y: 100, label: "Target")],
                state: state
            )
            .frame(height: 230)
            PantrixScatterChart(
                series: [
                    PantrixScatterSeries(
                        key: "products",
                        name: "Products",
                        data: Spot.products,
                        x: { $0.x },
                        y: { $0.y },
                        size: { $0.size },
                        label: { $0.name }
                    )
                ],
                sizes: PantrixBubbleSizes(title: "Sales")
            )
            .frame(height: 170)
        }
    }
}

private struct GaugeScene: View {
    var body: some View {
        PageFrame { theme in
            let colors = theme.colors
            let ranges = [
                PantrixGaugeSegment(upTo: 60, color: colors.success.color, name: "Normal"),
                PantrixGaugeSegment(upTo: 85, color: colors.warning.color, name: "High"),
                PantrixGaugeSegment(upTo: 100, color: colors.danger.color, name: "Critical")
            ]
            PantrixGauge(value: 32, max: 50, format: { "\(Int($0)) GB" }).frame(height: 150)
            PantrixGauge(value: 72, segments: ranges, format: { "\(Int($0))%" }).frame(height: 150)
            PantrixGauge(value: 40, segments: ranges, needle: true, format: { "\(Int($0))%" }).frame(height: 150)
            HStack(spacing: theme.spacing.md) {
                PantrixGauge(value: 7.5, min: -20, max: 40, needle: true, style: PantrixChartStyle(gaugeWidth: 8))
                PantrixGauge(value: nil)
            }
            .frame(height: 120)
        }
    }
}

private func run(_ values: String) -> [Double?] { values.split(separator: " ").map { Double($0) } }
private let spark = run("3 5 4 7 6 9 8 12")

private struct SparklineScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.md) {
                ForEach(PantrixSparklineKind.allCases, id: \.self) { PantrixSparkline(values: spark, kind: $0) }
            }
            HStack(spacing: theme.spacing.md) {
                PantrixSparkline(values: run("4 6 5 - - 8 9 - 11"))
                PantrixSparkline(values: run("6 3 -2 -4 2 5 8"), kind: .bar)
            }
            PantrixSparkline(values: spark, kind: .area, color: theme.colors.success.color, size: nil)
                .frame(height: 48)
        }
    }
}

private struct SparklineOptionsScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(spacing: theme.spacing.md) {
                PantrixSparkline(values: spark, curve: .smooth, reference: 6, markLast: true)
                PantrixSparkline(values: spark, curve: .stepAfter, markLast: true)
                PantrixSparkline(values: spark, kind: .bar, reference: 6, markLast: true)
            }
            PantrixSparkline(
                values: run("2 4 3 7 9 14 11 10"),
                kind: .area,
                min: 0,
                max: 12,
                markLast: true,
                size: nil,
                style: PantrixChartStyle(lineWidth: 3, markerSize: 10)
            )
            .frame(height: 48)
        }
    }
}

private struct MeterGroupScene: View {
    private let parts = [
        PantrixMeterItem("apps", "Apps", 16), PantrixMeterItem("photos", "Photos", 24),
        PantrixMeterItem("system", "System", 10)
    ]

    var body: some View {
        SceneFrame { theme in
            let own = [theme.colors.primary.color, theme.colors.success.color, theme.colors.warning.color]
            PantrixMeterGroup(items: parts, max: 64, format: { "\(Int($0)) GB" })
            PantrixMeterGroup(
                items: parts,
                max: 64,
                legend: PantrixChartLegend(position: .top, alignment: .start)
            )
            PantrixMeterGroup(
                items: zip(parts, own).map { PantrixMeterItem($0.key, $0.name, $0.value, color: $1) },
                max: 64,
                legend: nil,
                style: PantrixChartStyle(barRadius: 0, sliceGap: 0, meterHeight: 16)
            )
        }
    }
}

private struct StatusTrackerScene: View {
    var body: some View {
        SceneFrame { theme in
            let colors = theme.colors
            let days = (0..<14).map { index in
                switch index {
                case 4: PantrixStatusBlock("Day \(index + 1): slow", color: colors.warning.color)
                case 9: PantrixStatusBlock("Day \(index + 1): down", color: colors.danger.color)
                case 12: PantrixStatusBlock("Day \(index + 1): no record")
                default: PantrixStatusBlock("Day \(index + 1): up", color: colors.success.color)
                }
            }
            PantrixStatusTracker(blocks: days, state: pointed(at: 9))
            PantrixStatusTracker(
                blocks: days,
                caption: false,
                style: PantrixChartStyle(barGap: 6, barRadius: 0, trackerHeight: 48)
            )
        }
    }
}

/// What parts of a chart may be told of by themselves: the ground between the parts of a stack, a node's share after
/// its name with a flow in a colour of its own, and blocks that are half full with a range of them marked.
private struct ChartPartsScene: View {
    private struct Quarter {
        let name: String
        let online: Double
        let stores: Double
        let partners: Double
    }

    private let quarters = [
        Quarter(name: "Q1", online: 20, stores: 12, partners: 1),
        Quarter(name: "Q2", online: 14, stores: 16, partners: 8),
        Quarter(name: "Q3", online: 24, stores: 9, partners: 12)
    ]

    var body: some View {
        PageFrame { theme in
            PantrixBarChart(
                data: quarters,
                x: { $0.name },
                values: [
                    PantrixChartValue("online", "Online") { $0.online },
                    PantrixChartValue("stores", "Stores") { $0.stores },
                    PantrixChartValue("partners", "Partners") { $0.partners }
                ],
                stacking: .normal,
                style: PantrixChartStyle(stackGap: 2)
            )
            .frame(height: 200)
            PantrixSankeyChart(
                nodes: nodes,
                links: visitors.map { link in
                    var link = link
                    if link.to == "left" { link.color = theme.colors.textDisabled }
                    return link
                },
                labels: PantrixChartDataLabels(format: { theme.strings.percent($0 / 1000) })
            )
            .frame(height: 260)
            PantrixStatusTracker(
                blocks: [24, 24, 18, 24, 12, 6, 0, 24, 12, 12, 4, 0, 0, 0].enumerated().map { day, taken in
                    PantrixStatusBlock(
                        "Day \(day + 1): \(taken) of 24",
                        color: theme.colors.success.color,
                        fraction: Double(taken) / 24
                    )
                },
                caption: false,
                highlighted: 7...13
            )
        }
    }
}

private struct ChartExportKindsScene: View {
    private let none = PantrixChartExport { _ in }
    private let cells = [
        Cell(column: "Mon", row: "Day", value: 1), Cell(column: "Tue", row: "Day", value: 3),
        Cell(column: "Mon", row: "Night", value: 2)
    ]

    var body: some View {
        PageFrame { _ in
            PantrixPieChart(
                slices: [PantrixPieSlice("direct", "Direct", 45), PantrixPieSlice("search", "Search", 30)],
                export: none
            )
            .frame(height: 150)
            HStack(alignment: .bottom, spacing: 16) {
                PantrixGauge(value: 62, export: none).frame(width: 120, height: 120)
                PantrixSparkline(values: run("3 5 4 7 6 9"), export: none)
                PantrixProgressCircle(value: 40).exporting(none)
            }
            PantrixHeatmap(data: cells, x: { $0.column }, y: { $0.row }, value: { $0.value }, export: none)
                .frame(height: 140)
        }
    }
}

private struct ChartZoomKindsScene: View {
    private var part: PantrixChartState {
        let state = pointed(zoom: 0...0.5)
        state.zoomValues(to: 0...0.5)
        return state
    }

    var body: some View {
        PageFrame { _ in
            PantrixGanttChart(tasks: plan, time: byUTC, zoom: PantrixChartZoom(), state: pointed(zoom: 0.25...0.75))
            PantrixScatterChart(
                series: [
                    PantrixScatterSeries(key: "morning", name: "Morning", data: Spot.morning, x: { $0.x }, y: { $0.y })
                ],
                zoom: PantrixChartZoom(),
                state: part
            )
            .frame(height: 170)
        }
    }
}
