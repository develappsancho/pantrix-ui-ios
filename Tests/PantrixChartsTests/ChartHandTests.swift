import SwiftUI
import Testing
import UIKit

@testable import PantrixCharts
@testable import PantrixComponents
@testable import PantrixFoundation

/// What a finger, a pointer and the keys do to the charts.
@MainActor
struct ChartHandTests {
    /// What a press handed over.
    final class Pressed {
        var points: [PantrixChartPoint] = []
        var values: [Double] { points.map(\.value) }
    }

    private let names = ["Jan", "Feb", "Mar", "Apr"]
    private let size = CGSize(width: 400, height: 240)
    private let writing = Writing(PantrixTypography.standard.caption, .large)
    private let look = ChartLook(
        style: .preset,
        paint: ChartPaint(nil, Surroundings()),
        tag: nil,
        decimation: nil,
        hasPatterns: false,
        palette: Palette(EnvironmentValues())
    )

    private func pointing(
        _ state: PantrixChartState,
        _ pressed: Pressed,
        shared: Bool = true,
        zoom: PantrixChartZoom? = nil
    ) -> Pointing {
        Pointing(
            state: state,
            tooltip: PantrixChartTooltip(shared: shared),
            zoom: zoom,
            report: ChartReport(around: Surroundings(), tag: nil),
            onSelect: { pressed.points.append($0) }
        )
    }

    /// Two series over four months, laid out with a hand on them.
    private func plot(
        _ state: PantrixChartState,
        _ pressed: Pressed,
        shared: Bool = true,
        zoom: PantrixChartZoom? = nil,
        orientation: PantrixChartOrientation = .vertical,
        isRightToLeft: Bool = false
    ) -> PlotHand {
        let low = PantrixLineSeries(key: "low", name: "Low", data: Array(0..<4), x: { names[$0] }, y: { Double($0) })
        let high = PantrixBarSeries(
            key: "high",
            name: "High",
            data: Array(0..<4),
            x: { names[$0] },
            y: { Double(9 - $0) }
        )
        let model = CartesianModel([low, high])
        let axes = ChartAxes(places: PantrixChartAxis(), values: PantrixChartAxis(), orientation: orientation)
        let chart = ChartParts(
            model,
            hidden: [],
            ChartReading(model, axes, tooltip: nil, .english, isPercent: false, clock: .system),
            axes,
            look,
            marks: [],
            isPercent: false
        )
        let holder = PlotHolder()
        holder.size = size
        holder.geometry = chart.geometry(
            in: size,
            window: state.window,
            fitsValues: false,
            scale: 1,
            isRightToLeft: isRightToLeft,
            writing
        )
        return PlotHand(chart, pointing(state, pressed, shared: shared, zoom: zoom), holder)
    }

    private func place(_ index: Int, _ hand: PlotHand) -> CGPoint {
        guard let geometry = hand.holder.geometry else { return .zero }
        return geometry.toScreen(CGPoint(x: geometry.xs[index], y: geometry.plot.midY))
    }

    @Test func `a press on a chart points at the place under it and hands its value over`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let hand = plot(state, pressed)
        hand.press(place(2, hand), isPointer: false)
        #expect(state.selection == PantrixChartSelection(x: "Mar") && pressed.points.count == 1)
        hand.press(place(2, hand), isPointer: false)
        #expect(state.selection == nil && pressed.points.count == 1)
        hand.point(at: place(1, hand))
        #expect(state.selection == PantrixChartSelection(x: "Feb"))
        hand.leave()
        #expect(state.selection == nil)
        hand.hover(at: place(3, hand))
        #expect(state.selection == PantrixChartSelection(x: "Apr"))
    }

    @Test func `the keys go along a chart, up its values and press`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let hand = plot(state, pressed, shared: false)
        func take(_ key: KeyEquivalent) -> Bool { hand.take(ChartKey(key), isRightToLeft: false) }
        #expect(!take(.return) && !take(.escape))
        #expect(take(.rightArrow) && state.selection == PantrixChartSelection(x: "Jan", series: "low"))
        #expect(take(.upArrow) && state.selection?.series == "high")
        #expect(take(.upArrow) && state.selection?.series == "high")
        #expect(take(.end) && state.selection == PantrixChartSelection(x: "Apr", series: "high"))
        #expect(take(.rightArrow) && state.selection?.x == AnyHashable("Apr"))
        #expect(take(.leftArrow) && take(.return))
        #expect(pressed.values == [7])
        #expect(take(.home) && take(.escape) && state.selection == nil)
        #expect(!take(.tab))
        #expect(take(.leftArrow) && state.selection?.x == AnyHashable("Apr"))
        hand.leaveKeys()
        #expect(state.selection == nil)
    }

    @Test func `the arrows go the way the eye sees the places`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let mirrored = plot(state, pressed, isRightToLeft: true)
        #expect(mirrored.take(ChartKey(.leftArrow), isRightToLeft: true))
        #expect(mirrored.take(ChartKey(.leftArrow), isRightToLeft: true))
        #expect(state.selection?.x == AnyHashable("Feb"))
        state.selection = nil
        let turned = plot(state, pressed, shared: false, orientation: .horizontal)
        #expect(turned.take(ChartKey(.downArrow), isRightToLeft: false))
        #expect(turned.take(ChartKey(.downArrow), isRightToLeft: false))
        #expect(turned.take(ChartKey(.rightArrow), isRightToLeft: false))
        #expect(state.selection == PantrixChartSelection(x: "Feb", series: "high"))
        turned.press(place(3, turned), isPointer: true)
        #expect(state.selection?.x == AnyHashable("Apr") && !turned.pointsAlong)
    }

    @Test func `a chart is looked at closer about what is pointed at, and moves along`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let hand = plot(state, pressed, zoom: PantrixChartZoom())
        #expect(hand.canZoom && !hand.isZoomed && !hand.carries(CGSize(width: -20, height: 0)))
        #expect(!hand.take(ChartKey("0"), isRightToLeft: false))
        #expect(hand.take(ChartKey(.end), isRightToLeft: false) && hand.take(ChartKey("+"), isRightToLeft: false))
        #expect(hand.isZoomed && state.window.upperBound > 0.85)
        #expect(hand.carries(CGSize(width: 20, height: 3)) && !hand.carries(CGSize(width: 3, height: 20)))
        let start = state.window.lowerBound
        hand.carry(by: CGSize(width: 40, height: 0))
        #expect(state.window.lowerBound < start)
        #expect(hand.take(ChartKey("-"), isRightToLeft: false) && !state.isZoomed)
        #expect(hand.take(ChartKey("+"), isRightToLeft: false) && hand.take(ChartKey("0"), isRightToLeft: false))
        #expect(!state.isZoomed)
        hand.pinch(by: 2, about: place(0, hand))
        #expect(abs(state.window.share - 0.5) < 0.001 && state.window.lowerBound < 0.1)
        #expect(!plot(state, pressed).take(ChartKey("+"), isRightToLeft: false))
    }

    // MARK: Part by part

    private func room(isRightToLeft: Bool = false) -> TileRoom {
        TileRoom(size: size, writing: writing, gap: 2, labelGap: 8, isRightToLeft: isRightToLeft, scale: 1)
    }

    private func hand(_ marks: any Marks, _ state: PantrixChartState, _ pressed: Pressed, zoom: PantrixChartZoom? = nil)
        -> MarksHand
    {
        let hand = MarksHand(pointing(state, pressed, zoom: zoom))
        hand.marks = marks
        return hand
    }

    private func go(_ marks: any Marks, _ from: PantrixChartSelection?, _ key: KeyEquivalent) -> String? {
        marks.next(from: from, key)?.x.base as? String
    }

    @Test func `the arrows go round a pie, and its tooltip stands clear of its slice`() throws {
        let slices = [PantrixPieSlice("a", "A", 3), PantrixPieSlice("none", "None", 0), PantrixPieSlice("b", "B", 1)]
        let parts = PieParts(
            PieModel(slices, .given, nil, othersName: "Other"),
            hidden: [],
            look,
            .english,
            format: nil,
            labels: PantrixChartDataLabels(position: .outside),
            turn: PieTurn()
        )
        let pie = PieMarks(parts, hole: 0.5, writing, in: size)
        #expect(go(pie, nil, .rightArrow) == "a" && go(pie, .init(x: "a"), .rightArrow) == "b")
        #expect(go(pie, .init(x: "b"), .downArrow) == "a" && go(pie, .init(x: "a"), .leftArrow) == "b")
        #expect(go(pie, nil, .end) == "b" && go(pie, nil, .home) == "a" && go(pie, nil, .tab) == nil)
        let card = try #require(pie.card(of: .init(x: "a")))
        #expect(card.points[0].text == "3 (75%)" && pie.card(of: .init(x: "none")) == nil)
        let corner = pie.corner(of: CGSize(width: 40, height: 30), by: .init(x: "a"))
        #expect(corner.x > pie.center.x + pie.geometry.outer)
        #expect(pie.said(.init(x: "b")) == "B: 1 (25%)" && pie.stops.map(\.id) == ["Slice_1", "Slice_3"])
    }

    @Test func `the keys go round a radar, and from one series to the next`() {
        let series = ["one", "two"].enumerated().map { index, key in
            PantrixRadarSeries(key: key, name: key, data: Array(0..<4), x: { names[$0] }, y: { Double($0 + index) })
                .drawn
        }
        let model = CartesianModel(series)
        let axes = ChartAxes(places: PantrixChartAxis(), values: PantrixChartAxis())
        let chart = ChartParts(
            model,
            hidden: [],
            ChartReading(model, axes, tooltip: nil, .english, isPercent: false, clock: .system),
            axes,
            look,
            marks: [],
            isPercent: false
        )
        func marks(isShared: Bool, grid isRound: Bool) -> RadialMarks {
            var words = RadialWords(places: chart.reading.placeNames.all)
            words.isRound = isRound
            return RadialMarks(
                chart: chart,
                geometry: RadialGeometry(
                    size: size,
                    words,
                    PlotMetrics(look.style, scale: 1),
                    hole: 0,
                    scale: { .fitted(to: Extent(chart.shown), nil, steps: $0, fromNought: true) },
                    write: { chart.reading.mark($0, $1) },
                    measure: writing.size
                ),
                size: size,
                writing: writing,
                isShared: isShared,
                hasCrosshair: true,
                series: { $0.webs($1, [0.2, 0.2]) }
            )
        }
        let apart = marks(isShared: false, grid: false)
        #expect(go(apart, nil, .leftArrow) == "Apr" && go(apart, .init(x: "Apr"), .rightArrow) == "Jan")
        let down = apart.next(from: .init(x: "Feb", series: "one"), .downArrow)
        #expect(down == PantrixChartSelection(x: "Feb", series: "two"))
        #expect(apart.next(from: down, .downArrow) == down && apart.next(from: nil, .downArrow) == nil)
        #expect(go(marks(isShared: true, grid: true), .init(x: "Jan"), .downArrow) == "Feb")
        #expect(go(apart, nil, .home) == "Jan" && go(apart, nil, .end) == "Apr")
        // The spoke of April goes straight to the left.
        let left = CGPoint(x: apart.center.x - apart.geometry.outer * 0.8, y: apart.center.y)
        #expect(apart.mark(at: left, isPointer: true)?.x == AnyHashable("Apr"))
        #expect(apart.mark(at: .zero, isPointer: true) == nil)
        #expect(apart.corner(of: CGSize(width: 60, height: 40), by: .init(x: "Apr")).x < apart.center.x)
    }

    @Test func `tiles are pointed at, pressed and gone through by the keys`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let model = TreemapModel([PantrixTreemapItem("a", "A", 6), PantrixTreemapItem("b", "B", 3)])
        let parts = TreemapParts(model, look, .english, format: nil, labels: PantrixChartDataLabels(), scale: nil)
        let hand = hand(TileMarks(parts, room()), state, pressed)
        hand.press(CGPoint(x: 20, y: 20), isPointer: false)
        #expect(state.selection?.x == AnyHashable("a") && pressed.values == [6])
        #expect(hand.take(ChartKey(.rightArrow), isRightToLeft: false) && state.selection?.x == AnyHashable("b"))
        #expect(hand.take(ChartKey(.space), isRightToLeft: false) && pressed.values == [6, 3])
        #expect(hand.take(ChartKey(.home), isRightToLeft: false) && state.selection?.x == AnyHashable("a"))
        #expect(!hand.take(ChartKey("+"), isRightToLeft: false) && !hand.canZoom)
        #expect(hand.take(ChartKey(.escape), isRightToLeft: false) && state.selection == nil)
        // Laid out from the right, the largest lies at the right.
        #expect(TileMarks(parts, room(isRightToLeft: true)).geometry.tiles[0].rect.maxX > 390)
    }

    @Test func `a point of a scatter chart is found near it, and the keys go to the nearest of the next series`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let series = [("a", [1.0, 5, 9]), ("b", [2.0, 6])].map { key, xs in
            PantrixScatterSeries(key: key, name: key, data: xs, x: { $0 }, y: { $0 }, size: key == "b" ? { $0 } : nil)
        }
        let given = ChartGiven(component: "ScatterChart", part: "series", zoom: PantrixChartZoom())
        func marks() -> ScatterMarks {
            ScatterMarks(
                ScatterParts(
                    series,
                    hidden: [],
                    look,
                    .english,
                    xAxis: PantrixChartAxis(title: "Heat"),
                    yAxis: PantrixChartAxis(),
                    sizes: nil,
                    format: nil,
                    marks: [.line(x: 3, label: "Here"), .band(y1: 2, y2: 4, label: "Usual")]
                ),
                in: size,
                ChartSite(
                    given: given,
                    state: state,
                    look: look,
                    writing: writing,
                    strings: .english,
                    theme: .standard,
                    environment: EnvironmentValues(),
                    report: ChartReport(around: Surroundings(), tag: nil)
                )
            )
        }
        let chart = marks()
        let first = chart.geometry.place(1, 1)
        #expect(chart.mark(at: first, isPointer: true) == PantrixChartSelection(x: 0, series: "a"))
        #expect(chart.mark(at: CGPoint(x: first.x + 15, y: first.y), isPointer: true) == nil)
        #expect(chart.mark(at: CGPoint(x: first.x - 15, y: first.y), isPointer: false) != nil)
        #expect(chart.next(from: .init(x: 2, series: "a"), .downArrow) == PantrixChartSelection(x: 1, series: "b"))
        #expect(chart.next(from: .init(x: 1, series: "b"), .downArrow) == PantrixChartSelection(x: 1, series: "b"))
        #expect(chart.next(from: nil, .rightArrow) == PantrixChartSelection(x: 0, series: "a"))
        #expect(chart.next(from: .init(x: 1, series: "a"), .end) == PantrixChartSelection(x: 2, series: "a"))
        #expect(chart.parts.told("Points").contains("Here"))
        #expect(chart.corner(of: CGSize(width: 80, height: 40), by: .init(x: 0, series: "a")).x > first.x)

        let hand = hand(chart, state, pressed, zoom: PantrixChartZoom())
        hand.pinch(by: 2, about: chart.geometry.place(9, 9))
        #expect(state.window.upperBound > 0.9 && state.valueWindow.upperBound > 0.9 && state.isZoomed)
        hand.marks = marks()
        #expect(marks().viewport?.said?.contains("Heat") == true && marks().stops.count < 5)
        #expect(hand.carries(CGSize(width: 0, height: -20)) && hand.carries(CGSize(width: 20, height: 0)))
        hand.carry(by: CGSize(width: 0, height: -30))
        #expect(state.valueWindow.upperBound < 1)
        // The keys bring what they go to into view.
        #expect(hand.take(ChartKey(.home), isRightToLeft: false) && state.window.lowerBound < 0.2)
        #expect(hand.take(ChartKey("0"), isRightToLeft: false) && !state.isZoomed)
    }

    @Test func `a task that is out of view has no tooltip and no stop`() {
        let day = { (days: Double) in Date(timeIntervalSince1970: days * 86_400) }
        let model = GanttModel([
            PantrixGanttTask("first", "First", start: day(0), end: day(2)),
            PantrixGanttTask("last", "Last", start: day(8), end: day(10))
        ])
        func chart(_ window: ClosedRange<Double>) -> TileMarks {
            TileMarks(
                GanttParts(
                    model: model,
                    look: look,
                    strings: .english,
                    words: TimeWords(clock: ChartClock(offset: { _ in 0 }), strings: .english, format: nil),
                    unit: .day,
                    writesNames: true,
                    today: nil,
                    shadesWeekends: false,
                    window: window
                ),
                room()
            )
        }
        let (whole, part) = (chart(.whole), chart(0...0.4))
        #expect(whole.card(of: .init(x: "last")) != nil && whole.stops.count == 2)
        #expect(part.card(of: .init(x: "last")) == nil && part.card(of: .init(x: "first")) != nil)
        #expect(part.stops.map(\.id) == ["Task_1"] && part.viewport?.said?.contains("1970") == true)
    }

    // MARK: Gestures

    /// A pan as UIKit has it, of so many fingers at a speed.
    private final class Pan: UIPanGestureRecognizer {
        var fingers = 1
        var speed = CGPoint.zero

        override var numberOfTouches: Int { fingers }
        override func velocity(in view: UIView?) -> CGPoint { speed }
    }

    @Test func `a drag across the strip of all the places is the page's`() {
        let judge = StripPan.Judge(isTurned: false)
        let pan = Pan()
        pan.speed = CGPoint(x: 10, y: 100)
        #expect(!judge.gestureRecognizerShouldBegin(pan))
        pan.speed = CGPoint(x: -100, y: 10)
        #expect(judge.gestureRecognizerShouldBegin(pan))
        judge.isTurned = true
        #expect(!judge.gestureRecognizerShouldBegin(pan))
        pan.speed = CGPoint(x: 10, y: 100)
        #expect(judge.gestureRecognizerShouldBegin(pan))
    }

    @Test func `a drag the chart has no use for is the page's`() {
        let (state, pressed) = (PantrixChartState(), Pressed())
        let judge = ChartPan.Judge(plot(state, pressed, zoom: PantrixChartZoom()))
        let pan = Pan()
        pan.speed = CGPoint(x: 100, y: 10)
        #expect(judge.gestureRecognizerShouldBegin(pan))
        pan.speed = CGPoint(x: 10, y: 100)
        #expect(!judge.gestureRecognizerShouldBegin(pan))
        pan.fingers = 2
        #expect(judge.gestureRecognizerShouldBegin(pan))
        // A wheel turned across a chart that shows all its places.
        pan.fingers = 0
        #expect(!judge.gestureRecognizerShouldBegin(pan))
        judge.isPointer = true
        pan.fingers = 1
        pan.speed = CGPoint(x: 100, y: 0)
        #expect(judge.gestureRecognizerShouldBegin(pan))
        state.zoom(to: 0...0.5)
        #expect(!judge.gestureRecognizerShouldBegin(pan))
        pan.speed = CGPoint(x: -100, y: 0)
        #expect(judge.gestureRecognizerShouldBegin(pan))
        #expect(!judge.gestureRecognizer(pan, shouldRecognizeSimultaneouslyWith: UITapGestureRecognizer()))
        #expect(ChartPan.Judge(plot(state, pressed)).gestureRecognizerShouldBegin(UIPinchGestureRecognizer()) == false)
    }
}
