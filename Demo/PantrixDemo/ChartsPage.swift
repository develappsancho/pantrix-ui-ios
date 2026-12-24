import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What draws numbers: charts with axes, round ones, those of rectangles, and the small ones that stand beside a
/// number.
struct ChartsPage: View {
    var body: some View {
        Page("Charts") {
            Part("Lines and bars") { LinesAndBars() }
            Part("Looked at closer") { Closer() }
            Part("Prices, ranges and steps") { Prices() }
            Part("Points") { Points() }
            Part("Round charts") { Round() }
            Part("Shades and tiles") { Tiles() }
            Part("Flows") { Flows() }
            Part("A plan") { Plan() }
            Part("Small charts") { Small() }
        }
    }
}

private struct Month {
    let name: String
    let desktop: Double
    let mobile: Double

    static func all(_ strings: PantrixStrings) -> [Month] {
        [(186, 80), (305, 200), (237, 120), (73, 190), (209, 130), (264, 140)].enumerated().map { index, visits in
            Month(name: strings.month(index + 1), desktop: visits.0, mobile: visits.1)
        }
    }

    static var values: [PantrixChartValue<Month>] {
        [
            PantrixChartValue("desktop", String(localized: "Desktop")) { $0.desktop },
            PantrixChartValue("mobile", String(localized: "Mobile")) { $0.mobile }
        ]
    }
}

private struct LinesAndBars: View {
    @State private var pressed = ""
    @State private var hasPatterns = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let months = Month.all(theme.strings)
        let style = PantrixChartStyle(patterns: hasPatterns)
        PantrixSwitchButton(checked: $hasPatterns, label: String(localized: "Patterns"), tagKey: "patterns")
        PantrixLineChart(
            data: months,
            x: { $0.name },
            values: Month.values,
            marks: [.line(y: 250, label: String(localized: "Target"))],
            accessibilityLabel: String(localized: "Visits by month"),
            style: style,
            tagKey: "line",
            onSelect: { pressed = "\($0.label): \($0.text)" }
        )
        .frame(height: 240)
        PantrixText(pressed.isEmpty ? String(localized: "Press a month") : pressed)
        PantrixBarChart(
            data: months,
            x: { $0.name },
            values: Month.values,
            stacking: .normal,
            labels: PantrixChartDataLabels(),
            style: style,
            tagKey: "bars"
        )
        .frame(height: 240)
        PantrixBarChart(
            data: months,
            x: { $0.name },
            values: Month.values,
            orientation: .horizontal,
            tooltip: PantrixChartTooltip(shared: false, pin: true),
            style: style,
            tagKey: "sideways"
        )
        .frame(height: 280)
        PantrixAreaChart(data: months, x: { $0.name }, values: Month.values, style: style, tagKey: "area")
            .frame(height: 200)
    }
}

/// Forty thousand moments of a reading, a second apart: drawn through as many points as the plot has room for.
private struct Closer: View {
    private static let start = Date(timeIntervalSince1970: 1_780_272_000)
    private static let readings: [(at: Date, value: Double)] = (0..<40_000).map { second in
        let turn = Double(second) / 1500
        return (start + Double(second), 60 + 25 * sin(turn) + 9 * sin(turn * 7.3) + Double((second * 7919) % 13))
    }
    @State private var file: String?

    var body: some View {
        PantrixChart(
            series: [
                PantrixLineSeries(
                    key: "load",
                    name: String(localized: "Load"),
                    data: Self.readings,
                    x: { $0.at },
                    y: { $0.value },
                    fill: .gradient
                )
            ],
            zoom: PantrixChartZoom(navigator: true),
            export: PantrixChartExport(fileName: "load") { file = "\($0.name), \($0.data.count)" },
            accessibilityLabel: String(localized: "Load of the last eleven hours"),
            tagKey: "load"
        )
        .frame(height: 320)
        if let file { PantrixText(String(localized: "Made \(file) bytes")) }
    }
}

private struct Prices: View {
    private let days: [(day: Int, open: Double, high: Double, low: Double, close: Double)] = [
        (1, 118, 122, 116, 121), (2, 121, 124, 119, 123), (3, 123, 124, 117, 118), (4, 118, 120, 114, 115),
        (5, 115, 120, 115, 119), (8, 119, 126, 118, 125), (9, 125, 128, 122, 123), (10, 123, 126, 120, 123),
        (11, 123, 130, 122, 129), (12, 129, 131, 125, 126)
    ]
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCandlestickChart(
            data: days,
            x: { Date(timeIntervalSince1970: 1_780_272_000 + Double($0.day - 1) * 86_400) },
            open: { $0.open },
            high: { $0.high },
            low: { $0.low },
            close: { $0.close },
            name: String(localized: "Price"),
            tagKey: "price"
        )
        .frame(height: 220)
        PantrixRangeChart(
            data: days,
            x: { $0.day },
            low: { $0.low },
            high: { $0.high },
            name: String(localized: "Range of the day"),
            curve: .smooth,
            tagKey: "range"
        )
        .frame(height: 200)
        PantrixWaterfallChart(
            data: Month.all(theme.strings),
            x: { $0.name },
            y: { $0.desktop - $0.mobile },
            name: String(localized: "Balance"),
            labels: PantrixChartDataLabels(),
            tagKey: "balance"
        )
        .frame(height: 220)
    }
}

private struct Points: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixScatterChart(
            series: [
                PantrixScatterSeries(
                    key: "months",
                    name: String(localized: "Months"),
                    data: Month.all(theme.strings),
                    x: { $0.desktop },
                    y: { $0.mobile },
                    size: { $0.desktop + $0.mobile },
                    label: { $0.name }
                )
            ],
            xAxis: PantrixChartAxis(title: String(localized: "Desktop")),
            yAxis: PantrixChartAxis(title: String(localized: "Mobile")),
            zoom: PantrixChartZoom(),
            tagKey: "months"
        )
        .frame(height: 300)
    }
}

private struct Round: View {
    @State private var isWhole = true
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let months = Month.all(theme.strings)
        PantrixSwitchButton(checked: $isWhole, label: String(localized: "The whole year"), tagKey: "year")
        PantrixPieChart(
            slices: months.enumerated().map { index, month in
                PantrixPieSlice("m\(index)", month.name, isWhole || index < 3 ? month.desktop : month.desktop / 6)
            },
            hole: 0.55,
            others: PantrixPieOthers(share: 0.05),
            labels: PantrixChartDataLabels(position: .outside),
            tagKey: "share",
            center: { PantrixText(theme.strings.number(1274), style: theme.typography.title) }
        )
        .frame(height: 280)
        PantrixRadarChart(
            series: [
                PantrixRadarSeries(
                    key: "desktop",
                    name: String(localized: "Desktop"),
                    data: months,
                    x: { $0.name },
                    y: { $0.desktop }
                ),
                PantrixRadarSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: months,
                    x: { $0.name },
                    y: { $0.mobile }
                )
            ],
            tagKey: "radar"
        )
        .frame(height: 300)
        PantrixPolarChart(
            series: [
                PantrixPolarSeries(
                    key: "mobile",
                    name: String(localized: "Mobile"),
                    data: months,
                    x: { $0.name },
                    y: { $0.mobile }
                )
            ],
            hole: 0.25,
            tagKey: "polar"
        )
        .frame(height: 280)
    }
}

private struct Tiles: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixHeatmap(
            data: Array(0..<42),
            x: { theme.strings.number(8 + $0 % 7 * 2) },
            y: { theme.strings.month($0 / 7 + 1) },
            value: { Double(($0 * 29) % 61) },
            labels: PantrixChartDataLabels(),
            tagKey: "hours"
        )
        .frame(height: 280)
        PantrixTreemap(
            items: Month.all(theme.strings).map { month in
                PantrixTreemapItem(
                    month.name,
                    month.name,
                    children: [
                        PantrixTreemapItem("\(month.name)-d", String(localized: "Desktop"), month.desktop),
                        PantrixTreemapItem("\(month.name)-m", String(localized: "Mobile"), month.mobile)
                    ]
                )
            },
            tagKey: "tiles"
        )
        .frame(height: 280)
    }
}

private struct Flows: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let stages = [
            PantrixFunnelStage("visits", String(localized: "Visits"), 3000),
            PantrixFunnelStage("signups", String(localized: "Sign-ups"), 1240),
            PantrixFunnelStage("trials", String(localized: "Trials"), 520),
            PantrixFunnelStage("paid", String(localized: "Paid"), 310)
        ]
        PantrixFunnelChart(stages: stages, tagKey: "funnel").frame(height: 220)
        PantrixFunnelChart(
            stages: stages,
            shape: .steps,
            orientation: .horizontal,
            loss: PantrixFunnelLoss(dash: PantrixDividerDash(4, gap: 3)),
            labels: nil,
            tagKey: "steps",
            stageHead: { PantrixText(theme.strings.percent($0.value / 3000)) },
            stageFoot: { PantrixText($0.name) }
        )
        .frame(height: 220)
        PantrixSankeyChart(
            nodes: [
                PantrixSankeyNode("search", String(localized: "Search")),
                PantrixSankeyNode("social", String(localized: "Social")),
                PantrixSankeyNode("signup", String(localized: "Sign-ups")),
                PantrixSankeyNode("paid", String(localized: "Paid")),
                PantrixSankeyNode("left", String(localized: "Left"))
            ],
            links: [
                PantrixSankeyLink(from: "search", to: "signup", value: 420),
                PantrixSankeyLink(from: "search", to: "left", value: 380),
                PantrixSankeyLink(from: "social", to: "signup", value: 180),
                PantrixSankeyLink(from: "signup", to: "paid", value: 260),
                PantrixSankeyLink(from: "signup", to: "left", value: 340)
            ],
            tagKey: "sankey"
        )
        .frame(height: 260)
    }
}

private struct Plan: View {
    private func day(_ days: Double) -> Date { Date(timeIntervalSince1970: 1_780_272_000 + days * 86_400) }

    var body: some View {
        let product = String(localized: "Product")
        PantrixGanttChart(
            tasks: [
                PantrixGanttTask(
                    "research",
                    String(localized: "Research"),
                    start: day(0),
                    end: day(5),
                    progress: 1,
                    group: product
                ),
                PantrixGanttTask(
                    "design",
                    String(localized: "Design"),
                    start: day(7),
                    end: day(12),
                    progress: 0.8,
                    after: ["research"],
                    group: product
                ),
                PantrixGanttTask(
                    "build",
                    String(localized: "Build"),
                    start: day(9),
                    end: day(23),
                    progress: 0.4,
                    after: ["design"]
                ),
                PantrixGanttTask("launch", String(localized: "Launch"), start: day(28), end: day(28), after: ["build"])
            ],
            today: day(11),
            weekends: true,
            zoom: PantrixChartZoom(),
            tagKey: "plan"
        )
    }
}

private struct Small: View {
    @State private var load = 72.0
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixGauge(
            value: load,
            segments: [
                PantrixGaugeSegment(upTo: 60, color: colors.success.color, name: String(localized: "Normal")),
                PantrixGaugeSegment(upTo: 85, color: colors.warning.color, name: String(localized: "High")),
                PantrixGaugeSegment(upTo: 100, color: colors.danger.color, name: String(localized: "Critical"))
            ],
            needle: true,
            accessibilityLabel: String(localized: "Load"),
            tagKey: "load"
        )
        .frame(height: 180)
        PantrixButton(String(localized: "Read again"), tagKey: "read") { load = load > 50 ? 34 : 91 }
        PantrixMeterGroup(
            items: [
                PantrixMeterItem("apps", String(localized: "Apps"), 16),
                PantrixMeterItem("photos", String(localized: "Photos"), 24),
                PantrixMeterItem("system", String(localized: "System"), 10)
            ],
            max: 64,
            accessibilityLabel: String(localized: "Storage"),
            tagKey: "storage"
        )
        HStack {
            PantrixText(theme.strings.number(1274), style: theme.typography.title)
            PantrixSparkline(values: [3, 5, 4, 7, 6, 9, 8, 12], curve: .smooth, reference: 6, markLast: true)
            PantrixSparkline(values: [6, 3, -2, -4, 2, 5, 8], kind: .bar)
        }
        PantrixStatusTracker(
            blocks: (1...30).map { day in
                let isDown = day == 11 || day == 12
                return PantrixStatusBlock(
                    isDown ? String(localized: "Day \(day): down") : String(localized: "Day \(day): up"),
                    color: isDown ? colors.danger.color : colors.success.color
                )
            },
            accessibilityLabel: String(localized: "The last thirty days"),
            tagKey: "uptime"
        )
    }
}
