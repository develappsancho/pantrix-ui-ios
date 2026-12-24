import PantrixTesting
import SwiftUI
import Testing
import UIKit

@testable import PantrixCharts
@testable import PantrixComponents
@testable import PantrixFoundation

extension PantrixChartSelection {
    fileprivate var name: String? { x.base as? String }
    fileprivate var number: Int? { x.base as? Int }
}

/// Charts on a screen: what a screen reader finds in them, and what a press does.
@MainActor
struct ChartViewTests {
    struct Month {
        let name: String
        let desktop: Double
        let mobile: Double

        static let all = [("Jan", 186, 80), ("Feb", 305, 200), ("Mar", 237, 120)].map {
            Month(name: $0, desktop: $1, mobile: $2)
        }
        static var values: [PantrixChartValue<Month>] {
            [
                PantrixChartValue("desktop", "Desktop") { $0.desktop },
                PantrixChartValue("mobile", "Mobile") { $0.mobile }
            ]
        }
    }

    /// What a press handed over.
    final class Pressed {
        var points: [PantrixChartPoint] = []
        var places: [Int] = []
        var files: [PantrixChartExportFile] = []
    }

    private func host(@ViewBuilder _ content: @escaping () -> some View) async throws -> HostedView {
        try await HostedView { PantrixTestTheme { content() } }
    }

    @Test func `a chart is told by its label, its places and its legend`() async throws {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let view = try await host {
            PantrixLineChart(
                data: Month.all,
                x: { $0.name },
                values: Month.values,
                state: state,
                accessibilityLabel: "Visits",
                tagKey: "visits",
                onSelect: { pressed.points.append($0) }
            )
            .frame(height: 300)
        }
        #expect(try view.element(tagged: "Chart_visits.Plot").label == "Visits")
        let place = try view.element(tagged: "Chart_visits.Point_2")
        #expect(place.label.contains("Feb") && place.label.contains("305") && place.label.contains("Mobile"))
        try await view.activate("Chart_visits.Point_2")
        #expect(state.selection?.name == "Feb" && pressed.points.first?.value == 305)
        #expect(try view.element(tagged: "Chart_visits.Tooltip").label.contains("200"))

        try await view.activate("Chart_visits.Legend_mobile")
        #expect(state.hidden == ["mobile"])
        #expect(try !view.element(tagged: "Chart_visits.Point_2").label.contains("Mobile"))
        try await view.activate("Chart_visits.Legend_mobile")
        #expect(state.hidden.isEmpty)
    }

    @Test func `every series of a place is pressed by a screen reader`() async throws {
        let state = PantrixChartState()
        let pressed = Pressed()
        let view = try await host {
            PantrixBarChart(
                data: Month.all,
                x: { $0.name },
                values: Month.values,
                tooltip: PantrixChartTooltip(shared: false),
                state: state,
                accessibilityLabel: "Visits",
                tagKey: "apart",
                onSelect: { pressed.points.append($0) }
            )
            .frame(height: 300)
        }
        try await view.activate("Chart_apart.Point_2")
        #expect(state.selection?.series == "desktop")
        try await view.act("Mobile", on: "Chart_apart.Point_2")
        #expect(state.selection?.series == "mobile")
        #expect(pressed.points.map(\.series) == ["desktop", "mobile"])
    }

    @Test func `the buttons of a chart look closer, move along and show all again`() async throws {
        let state = PantrixChartState()
        let view = try await host {
            PantrixBarChart(
                data: Array(0..<60),
                x: { $0 },
                values: [PantrixChartValue("visits", "Visits") { Double($0) }],
                zoom: PantrixChartZoom(navigator: true),
                state: state,
                tagKey: "days"
            )
            .frame(height: 300)
        }
        #expect(try !view.element(tagged: "Chart_days.Zoom_out").isEnabled)
        try await view.activate("Chart_days.Zoom_in")
        #expect(state.isZoomed && abs(state.window.share - 1 / 1.5) < 0.001)
        let start = state.window.lowerBound
        try await view.activate("Chart_days.Zoom_on")
        #expect(state.window.lowerBound > start)
        try await view.activate("Chart_days.Zoom_back")
        #expect(abs(state.window.lowerBound - start) < 0.001)
        // A place that is out of view has no stop.
        #expect(throws: HostedView.Missing.self) { try view.element(tagged: "Chart_days.Point_60") }
        try await view.activate("Chart_days.Zoom_all")
        #expect(!state.isZoomed)
        #expect(throws: Never.self) { try view.element(tagged: "Chart_days.Point_60") }
    }

    @Test func `a chart is taken out as the file it is asked for`() async throws {
        let pressed = Pressed()
        let view = try await host {
            PantrixPieChart(
                slices: [PantrixPieSlice("a", "Direct", 3), PantrixPieSlice("b", "Search", 1)],
                export: PantrixChartExport(formats: [.svg], fileName: "sources") { pressed.files.append($0) },
                tagKey: "sources"
            )
            .frame(height: 260)
        }
        try await view.activate("PieChart_sources.Export")
        let file = try #require(pressed.files.first)
        let text = String(decoding: file.data, as: UTF8.self)
        #expect(file.name == "sources.svg" && file.mimeType == "image/svg+xml")
        #expect(text.hasPrefix("<svg") && text.contains("Direct") && text.contains("Search"))
    }

    @Test func `a chart with nothing to show says so, or shows what it is given for it`() async throws {
        let view = try await host {
            VStack {
                PantrixPieChart(slices: [], accessibilityLabel: "Sources", tagKey: "none").frame(height: 200)
                PantrixTreemap(items: [], tagKey: "own", empty: { PantrixText("Nothing yet") }).frame(height: 200)
            }
        }
        #expect(try view.element(tagged: "PieChart_none.Plot").label.contains("No data"))
        #expect(try !view.element(tagged: "Treemap_own.Plot").label.contains("No data"))
        #expect(view.elements.contains { $0.label == "Nothing yet" })
    }

    @Test func `every part of a chart that is pointed at part by part is found and pressed`() async throws {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let day = { (days: Double) in Date(timeIntervalSince1970: days * 86_400) }
        let view = try await HostedView(size: CGSize(width: 402, height: 1800)) {
            PantrixTestTheme {
                VStack {
                    PantrixRadarChart(
                        series: [
                            PantrixRadarSeries(
                                key: "d",
                                name: "Desktop",
                                data: Month.all,
                                x: { $0.name },
                                y: { $0.desktop }
                            )
                        ],
                        state: state,
                        tagKey: "radar",
                        onSelect: { pressed.points.append($0) }
                    )
                    PantrixPolarChart(
                        series: [
                            PantrixPolarSeries(
                                key: "d",
                                name: "Desktop",
                                data: Month.all,
                                x: { $0.name },
                                y: { $0.desktop }
                            )
                        ],
                        tagKey: "polar",
                        onSelect: { pressed.points.append($0) }
                    )
                    PantrixHeatmap(
                        data: Month.all,
                        x: { $0.name },
                        y: { _ in "Visits" },
                        value: { $0.desktop },
                        tagKey: "heat",
                        onSelect: { pressed.points.append($0) }
                    )
                    PantrixFunnelChart(
                        stages: Month.all.map { PantrixFunnelStage($0.name, $0.name, $0.desktop) },
                        rate: .both,
                        tagKey: "funnel",
                        onSelect: { pressed.points.append($0) },
                        stageHead: { PantrixText("Head \($0.name)") }
                    )
                    PantrixSankeyChart(
                        nodes: [PantrixSankeyNode("a", "Search"), PantrixSankeyNode("b", "Sign-up")],
                        links: [PantrixSankeyLink(from: "a", to: "b", value: 7)],
                        tagKey: "sankey",
                        onSelect: { pressed.points.append($0) }
                    )
                    PantrixGanttChart(
                        tasks: [
                            PantrixGanttTask("a", "Design", start: day(0), end: day(4), progress: 0.5, group: "Plan"),
                            PantrixGanttTask("b", "Launch", start: day(9), end: day(9), after: ["a"])
                        ],
                        time: PantrixChartTime(offset: { _ in 0 }),
                        today: day(5),
                        tagKey: "gantt",
                        onSelect: { pressed.points.append($0) }
                    )
                    PantrixScatterChart(
                        series: [
                            PantrixScatterSeries(
                                key: "m",
                                name: "Months",
                                data: Month.all,
                                x: { $0.desktop },
                                y: { $0.mobile },
                                label: { $0.name }
                            )
                        ],
                        tagKey: "scatter",
                        onSelect: { pressed.points.append($0) }
                    )
                }
            }
        }
        for tag in [
            "RadarChart_radar.Point_2", "PolarChart_polar.Point_1", "Heatmap_heat.Cell_3", "Funnel_funnel.Stage_2",
            "Sankey_sankey.Node_1", "Gantt_gantt.Task_2", "ScatterChart_scatter.Point_m_3"
        ] {
            #expect(try !view.element(tagged: tag).label.isEmpty)
            try await view.activate(tag)
        }
        #expect(pressed.points.map(\.value) == [305, 186, 237, 305, 7, 0, 120])
        #expect(state.selection?.name == "Feb")
        #expect(try view.element(tagged: "Funnel_funnel.Stage_2").label.contains("164"))
        #expect(try view.element(tagged: "Gantt_gantt.Task_1").label.contains("Plan"))
        #expect(try view.element(tagged: "Gantt_gantt.Plot").label.contains("Today"))
        #expect(view.elements.contains { $0.label == "Head Mar" })
    }

    @Test func `the small charts say what they show`() async throws {
        let pressed = Pressed()
        let view = try await host {
            VStack {
                PantrixGauge(
                    value: 72,
                    segments: [PantrixGaugeSegment(upTo: 100, name: "High")],
                    accessibilityLabel: "Load",
                    tagKey: "load"
                )
                PantrixMeterGroup(
                    items: [PantrixMeterItem("apps", "Apps", 16)],
                    legend: nil,
                    accessibilityLabel: "Storage",
                    tagKey: "storage"
                )
                PantrixSparkline(values: [1, 2], accessibilityLabel: "Orders", tagKey: "orders")
                PantrixStatusTracker(
                    blocks: [PantrixStatusBlock("Day 1: up"), PantrixStatusBlock("Day 2: down")],
                    accessibilityLabel: "Uptime",
                    tagKey: "uptime",
                    onSelect: { pressed.places.append($0) }
                )
                PantrixProgressCircle(value: 40, accessibilityLabel: "Done", tagKey: "done")
                    .exporting(PantrixChartExport { pressed.files.append($0) })
            }
        }
        #expect(try view.element(tagged: "Gauge_load").label == "Load: 72, High")
        #expect(try view.element(tagged: "MeterGroup_storage.Bar").label == "Storage: Apps: 16")
        #expect(view.elements.contains { $0.label == "Orders" })
        try await view.activate("StatusTracker_uptime.Block_2")
        #expect(pressed.places == [1])
        #expect(throws: Never.self) { try view.element(tagged: "ProgressCircle_done.Export") }
    }

    @Test func `a chart's own buttons are not reported to the app`() async throws {
        let findings = PantrixFindings()
        let view = try await HostedView {
            PantrixTestTheme(findings: findings) {
                VStack {
                    PantrixProgressCircle(value: 40, accessibilityLabel: "Done", tagKey: "done")
                        .exporting(PantrixChartExport { _ in })
                    PantrixLineChart(
                        data: Month.all,
                        x: { $0.name },
                        values: Month.values,
                        zoom: PantrixChartZoom(),
                        export: PantrixChartExport { _ in },
                        accessibilityLabel: "Visits",
                        tagKey: "visits"
                    )
                    .frame(height: 300)
                }
            }
        }
        #expect(throws: Never.self) { try view.element(tagged: "Chart_visits.Export") }
        let found = await findings.settled()
        #expect(found.isEmpty, "\(found.map(\.message))")
    }

    // MARK: What a finger, a pointer and the keys do

    /// The parts of a chart as they lie in a box, with a hand on them.
    private func hand(_ state: PantrixChartState, pin: Bool = false, _ pressed: Pressed) -> MarksHand {
        let blocks = (1...4).map { PantrixStatusBlock("Block \($0)") }
        let around = Surroundings()
        let look = ChartLook(
            style: .preset,
            paint: ChartPaint(nil, around),
            tag: nil,
            decimation: nil,
            hasPatterns: false,
            palette: Palette(EnvironmentValues())
        )
        let hand = MarksHand(
            Pointing(
                state: state,
                tooltip: PantrixChartTooltip(pin: pin),
                zoom: nil,
                report: ChartReport(around: around, tag: nil),
                onSelect: { pressed.points.append($0) }
            )
        )
        hand.marks = TrackerMarks(
            blocks: blocks,
            patterns: blocks.patterns(isOn: false),
            look: look,
            size: CGSize(width: 400, height: 20),
            isRightToLeft: false
        )
        return hand
    }

    @Test func `a finger points and lets go, and a pointer points by being there`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let hand = hand(state, pressed)
        hand.press(CGPoint(x: 150, y: 5), isPointer: false)
        #expect(state.selection?.number == 1 && pressed.points.count == 1)
        hand.press(CGPoint(x: 150, y: 5), isPointer: false)
        #expect(state.selection == nil && pressed.points.count == 1)
        hand.hover(at: CGPoint(x: 350, y: 5))
        #expect(state.selection?.number == 3)
        hand.leave()
        #expect(state.selection == nil)
        // What another points at is not this hand's to let go of.
        state.selection = PantrixChartSelection(x: 0)
        hand.leave()
        #expect(state.selection?.number == 0)
    }

    @Test func `a place held by a press stays under a pointer that moves on`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let hand = hand(state, pin: true, pressed)
        hand.hover(at: CGPoint(x: 50, y: 5))
        hand.press(CGPoint(x: 50, y: 5), isPointer: true)
        hand.hover(at: CGPoint(x: 350, y: 5))
        hand.leave()
        #expect(state.selection?.number == 0)
    }

    @Test func `the arrows of a row of blocks stop at its ends`() throws {
        let hand = hand(PantrixChartState(), Pressed())
        let marks = try #require(hand.marks)
        #expect(marks.next(from: nil, .rightArrow)?.number == 0 && marks.next(from: nil, .leftArrow)?.number == 3)
        #expect(marks.next(from: PantrixChartSelection(x: 3), .rightArrow)?.number == 3)
        #expect(marks.next(from: PantrixChartSelection(x: 2), .home)?.number == 0)
        #expect(marks.next(from: nil, .upArrow) == nil)
    }

    // MARK: Speed

    @Test func `a line of a hundred thousand points is laid out and drawn in no time`() throws {
        let around = Surroundings()
        let look = ChartLook(
            style: .preset,
            paint: ChartPaint(nil, around),
            tag: nil,
            decimation: PantrixChartDecimation(),
            hasPatterns: false,
            palette: Palette(EnvironmentValues())
        )
        let series = PantrixLineSeries(
            key: "long",
            name: "Long",
            data: Array(0..<100_000),
            x: { $0 },
            y: { Double(($0 * 7919) % 1000) }
        )
        let axes = ChartAxes(places: PantrixChartAxis(numeric: true), values: PantrixChartAxis())
        let writing = Writing(PantrixTypography.standard.caption, .large)
        let clock = ContinuousClock()
        var chart: ChartParts?
        let read = clock.measure {
            let model = CartesianModel([series], isNumeric: true)
            let reading = ChartReading(model, axes, tooltip: nil, .english, isPercent: false, clock: .system)
            chart = ChartParts(model, hidden: [], reading, axes, look, marks: [], isPercent: false)
        }
        let parts = try #require(chart)
        let sheet = Sheet(size: CGSize(width: 360, height: 240))
        let drawn = clock.measure {
            let geometry = parts.geometry(
                in: sheet.size,
                window: 0.2...0.6,
                fitsValues: false,
                scale: 3,
                isRightToLeft: false,
                writing
            )
            sheet.draw(parts, geometry, writing)
        }
        #expect(!sheet.steps.isEmpty)
        // Far over what it takes on a phone, for a test host without optimization on a busy computer.
        #expect(read < .seconds(4) && drawn < .seconds(2), "read in \(read), drawn in \(drawn)")
    }
}
