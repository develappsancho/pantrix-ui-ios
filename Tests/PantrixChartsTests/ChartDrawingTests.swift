import SwiftUI
import Testing

@testable import PantrixCharts
@testable import PantrixComponents
@testable import PantrixFoundation

/// What a chart draws, read from the list of what it draws, and the files that are made of it.
@MainActor
struct ChartDrawingTests {
    struct Row {
        let name: String
        let one: Double?
        let other: Double?
    }

    private let rows = [
        Row(name: "Jan", one: 10, other: 4), Row(name: "Feb", one: nil, other: 6), Row(name: "Mar", one: -5, other: 8)
    ]

    private func look(_ style: PantrixChartStyle? = nil, hasPatterns: Bool = false) -> ChartLook {
        ChartLook(
            style: PantrixChartStyle.preset.merged(with: style),
            paint: ChartPaint(nil, Surroundings()),
            tag: nil,
            decimation: PantrixChartDecimation(),
            hasPatterns: hasPatterns,
            palette: Palette(EnvironmentValues())
        )
    }

    private let writing = Writing(PantrixTypography.standard.caption, .large)

    private func chart(
        _ series: [any PantrixChartSeries],
        xAxis: PantrixChartAxis? = PantrixChartAxis(),
        yAxis: PantrixChartAxis? = PantrixChartAxis(),
        orientation: PantrixChartOrientation = .vertical,
        marks: [any PantrixChartMark] = [],
        isPercent: Bool = false,
        hasPatterns: Bool = false,
        style: PantrixChartStyle? = nil
    ) -> ChartParts {
        let model = CartesianModel(series, isNumeric: xAxis?.numeric ?? false)
        let axes = ChartAxes(places: xAxis, values: yAxis, second: PantrixChartAxis(), orientation: orientation)
        let reading = ChartReading(model, axes, tooltip: nil, .english, isPercent: isPercent, clock: .system)
        return ChartParts(
            model,
            hidden: [],
            reading,
            axes,
            look(style, hasPatterns: hasPatterns),
            marks: marks,
            isPercent: isPercent
        )
    }

    private func drawn(
        _ chart: ChartParts,
        size: CGSize = CGSize(width: 360, height: 240),
        window: ClosedRange<Double> = .whole,
        isRightToLeft: Bool = false,
        pointed: Pointed? = nil
    ) -> Sheet {
        let sheet = Sheet(size: size)
        let geometry = chart.geometry(
            in: size,
            window: window,
            fitsValues: true,
            scale: 2,
            isRightToLeft: isRightToLeft,
            writing
        )
        sheet.draw(chart, geometry, writing, pointed: pointed)
        return sheet
    }

    /// The words on a sheet, in the order they are written.
    private func words(_ sheet: Sheet) -> [String] {
        func words(in steps: [Sheet.Step]) -> [String] {
            steps.flatMap { step -> [String] in
                switch step {
                case .words(let words, _, _): [words.text]
                case .clip(_, let inner), .frame(_, let inner): words(in: inner)
                case .fill, .stroke: []
                }
            }
        }
        return words(in: sheet.steps)
    }

    private func bars(_ key: String, _ y: @escaping (Row) -> Double?, axis: PantrixChartYAxis = .first)
        -> PantrixBarSeries<Row>
    {
        PantrixBarSeries(
            key: key,
            name: key,
            data: rows,
            x: { $0.name },
            y: y,
            stack: "all",
            axis: axis,
            labels: PantrixChartDataLabels(total: true)
        )
    }

    @Test func `a chart writes its places, its marked values and its labels`() {
        let said = words(drawn(chart([bars("one", \.one), bars("other", \.other)])))
        #expect(["Jan", "Feb", "Mar"].allSatisfy(said.contains))
        #expect(said.contains("0") && said.contains("14") && said.contains("6"))
    }

    @Test func `the parts of a stack leave the ground between them, and it ends where it would`() {
        /// The bar of a series at a place, in a chart with so much between the parts of its stack.
        func bar(_ series: Int, _ index: Int, gap: CGFloat) -> CGRect {
            let chart = chart(
                [bars("one", \.one), bars("other", \.other)],
                style: PantrixChartStyle(stackGap: gap)
            )
            let geometry = chart.geometry(
                in: CGSize(width: 360, height: 240),
                window: .whole,
                fitsValues: true,
                scale: 2,
                isRightToLeft: false,
                writing
            )
            let levels = chart.stand.levels[series]
            return geometry.bar(levels, index, .one(0), of: 1, to: levels.to[index] ?? 0)
        }
        let (whole, parted) = (bar(1, 0, gap: 0), bar(1, 0, gap: 4))
        #expect(parted.minY == whole.minY && parted.maxY == whole.maxY - 4, "\(whole) \(parted)")
        #expect(bar(0, 0, gap: 4) == bar(0, 0, gap: 0), "what stands on nought keeps all of itself")
        #expect(bar(1, 1, gap: 4) == bar(1, 1, gap: 0), "and so does one that has nothing under it")
        #expect(bar(1, 0, gap: 900).height >= whole.height * 0.75, "a thin one gives less of itself")
        #expect(PantrixChartStyle.preset.stackGap == 0)
    }

    // MARK: Status trackers

    private func tracker(
        _ blocks: [PantrixStatusBlock],
        highlighted: ClosedRange<Int>? = nil,
        isRightToLeft: Bool = false
    ) -> TrackerMarks {
        TrackerMarks(
            blocks: blocks,
            highlighted: highlighted,
            patterns: blocks.patterns(isOn: false),
            look: look(),
            size: CGSize(width: 100, height: highlighted == nil ? 32 : 32 + TrackerMarks.markRoom),
            scale: 2,
            isRightToLeft: isRightToLeft
        )
    }

    private func steps(_ marks: TrackerMarks) -> [Sheet.Step] {
        let sheet = Sheet(size: marks.size)
        marks.draw(on: sheet, MarksMoment(), pointed: nil)
        return sheet.steps
    }

    @Test func `a block that is not full is filled from its foot, and empty over that`() throws {
        let blocks = [1, 0.25, 0].map { PantrixStatusBlock("Day", color: .green, fraction: $0) }
        let steps = steps(tracker(blocks))
        #expect(steps.count == 1 + 2 + 2)
        guard case .clip(let above, _) = steps[1], case .clip(let below, _) = steps[2] else {
            Issue.record("the two parts of the second block are each drawn in a box of its own")
            return
        }
        #expect(above.boundingBox.maxY == 24 && below.boundingBox.minY == 24 && below.boundingBox.maxY == 32)
        guard case .clip(let whole, _) = steps[3] else { return }
        #expect(whole.boundingBox.height == 32)
    }

    @Test func `a line runs under the blocks that are highlighted, of those there are`() throws {
        let blocks = (0..<4).map { PantrixStatusBlock("Day \($0)", color: .green) }
        func line(_ range: ClosedRange<Int>, isRightToLeft: Bool = false) -> CGRect? {
            let steps = steps(tracker(blocks, highlighted: range, isRightToLeft: isRightToLeft))
            guard steps.count == 5, case .fill(let path, _) = steps[4] else { return nil }
            return path.boundingBox
        }
        let marked = try #require(line(2...9))
        #expect(marked.minY == 35 && marked.height == 2 && marked.minX >= 50 && marked.maxX > 95)
        #expect(try #require(line(2...9, isRightToLeft: true)).maxX <= 50)
        #expect(line(7...9) == nil, "none of them is in the row")
        let stops = tracker(blocks, highlighted: 1...2).stops
        #expect(stops.map(\.isSelected) == [false, true, true, false])
        #expect(stops.allSatisfy { $0.box.height == 32 })
    }

    // MARK: Sankeys

    private func sankey(
        _ links: [PantrixSankeyLink],
        labels: PantrixChartDataLabels? = nil,
        writesNames: Bool = true
    ) -> SankeyParts {
        SankeyParts(
            model: SankeyModel(
                [PantrixSankeyNode("in", "Search engines"), PantrixSankeyNode("out", "Left")],
                links,
                .justify,
                .untangled
            ),
            look: look(),
            strings: .english,
            format: nil,
            writesNames: writesNames,
            labels: labels,
            isRightToLeft: false
        )
    }

    private func written(_ parts: SankeyParts, width: CGFloat = 400) -> [String] {
        let size = CGSize(width: width, height: 200)
        let room = TileRoom(size: size, writing: writing, gap: 2, labelGap: 8, isRightToLeft: false, scale: 2)
        return parts.lay(in: room).words.map(\.name.text)
    }

    @Test func `a node has what it counts for after its name, which gives way to it`() throws {
        let links = [PantrixSankeyLink(from: "in", to: "out", value: 12_500)]
        #expect(written(sankey(links)) == ["Search engines", "Left"])
        #expect(written(sankey(links, labels: .init())) == ["Search engines 12.5K", "Left 12.5K"])
        let shares = PantrixChartDataLabels(format: { _ in "100%" })
        #expect(written(sankey(links, labels: shares, writesNames: false)) == ["100%", "100%"])
        #expect(written(sankey(links, labels: .init(format: { _ in "" }))) == ["Search engines", "Left"])
        let narrow = written(sankey(links, labels: shares), width: 160)
        let first = try #require(narrow.first)
        #expect(first.hasSuffix("… 100%") && first.hasPrefix("S"), "\(narrow)")
    }

    @Test func `a flow is in its own colour, and one of several links in the first that has one`() {
        let parts = sankey([
            PantrixSankeyLink(from: "in", to: "out", value: 1),
            PantrixSankeyLink(from: "in", to: "out", value: 2, color: .red),
            PantrixSankeyLink(from: "in", to: "out", value: 3, color: .blue)
        ])
        #expect(parts.model.flows.count == 1 && parts.model.flows[0].amount == 6)
        #expect(parts.point(2)?.color == .red, "the flow is counted after the two nodes")
        #expect(parts.rows(of: 0).last?.color == .red && parts.point(0)?.color != .red)
        let plain = sankey([PantrixSankeyLink(from: "in", to: "out", value: 1)])
        #expect(plain.point(2)?.color == plain.point(0)?.color)
        #expect(plain.rows(of: 0).last?.color == plain.point(1)?.color, "by the node at its other end")
    }

    @Test func `a stack of shares is read as shares`() {
        let shares = chart([bars("one", \.one), bars("other", \.other)], isPercent: true)
        #expect(words(drawn(shares)).contains("100%"))
        #expect(shares.share(of: "other", at: 0).map { abs($0 - 4.0 / 14) < 1e-9 } == true)
    }

    @Test func `a turned chart and one from the right write the same`() {
        let series = [bars("one", \.one), bars("other", \.other)]
        let upright = Set(words(drawn(chart(series))))
        #expect(["Jan", "Feb", "Mar"].allSatisfy(Set(words(drawn(chart(series, orientation: .horizontal)))).contains))
        #expect(Set(words(drawn(chart(series), isRightToLeft: true))) == upright)
    }

    @Test func `marks are written where they stand, and none past the axis`() {
        let marked = chart(
            [bars("one", \.one)],
            marks: [
                .line(y: 8, label: "Target"), .line(x: "Feb", label: "Launch"), .band(y1: 2, y2: 4, label: "Usual"),
                .band(x1: "Jan", x2: "Feb", label: "Sale"), .line(y: 900, label: "Beyond"),
                .line(x: "Dec", label: "None")
            ]
        )
        let said = words(drawn(marked))
        #expect(["Target", "Launch", "Usual", "Sale"].allSatisfy(said.contains))
        #expect(!said.contains("None"))
        #expect(marked.told("Visits", saysNoData: true).contains("Target"))
    }

    @Test func `each kind of series is said by what it is`() {
        let range = PantrixRangeSeries(key: "r", name: "Range", data: rows, x: { $0.name }, low: \.one, high: \.other)
        #expect(chart([range]).said(at: 0).contains("10") && chart([range]).said(at: 0).contains("4"))
        let steps = PantrixWaterfallSeries(key: "w", name: "Cash", data: rows, x: { $0.name }, y: \.other)
        #expect(chart([steps]).said(at: 1).contains("+6"))
        let candles = PantrixCandlestickSeries(
            key: "c",
            name: "Price",
            data: rows,
            x: { $0.name },
            open: { _ in 3 },
            high: { _ in 9 },
            low: { _ in 1 },
            close: \.other
        )
        #expect(chart([candles]).rows(at: 0).count == 4)
        for one in [
            chart([range], hasPatterns: true), chart([steps], hasPatterns: true), chart([candles], hasPatterns: true)
        ] {
            #expect(!drawn(one, pointed: Pointed(index: 1, series: nil, hasCrosshair: true)).steps.isEmpty)
        }
    }

    @Test func `numbers and moments stand by their values`() {
        let points = [1.0, 2, 10]
        let numbers = PantrixLineSeries(key: "n", name: "N", data: points, x: { $0 }, y: { $0 })
        let along = chart([numbers], xAxis: PantrixChartAxis(numeric: true))
        let geometry = along.geometry(
            in: CGSize(width: 360, height: 200),
            window: .whole,
            fitsValues: false,
            scale: 1,
            isRightToLeft: false,
            writing
        )
        #expect(geometry.xs[2] - geometry.xs[1] > 5 * (geometry.xs[1] - geometry.xs[0]))
        #expect(geometry.nearest(to: geometry.xs[1] + 5) == 1)
        let days = PantrixLineSeries(
            key: "d",
            name: "D",
            data: points,
            x: { Date(timeIntervalSince1970: $0 * 86_400) },
            y: { $0 }
        )
        let time = chart([days], xAxis: PantrixChartAxis(time: PantrixChartTime(offset: { _ in 0 })))
        #expect(words(drawn(time)).contains { $0.hasPrefix("Jan") })
        #expect(time.reading.places[0].contains("1970"))
        #expect(words(drawn(time, window: 0.2...0.5)).count > 3)
    }

    @Test func `every curve, mark and texture is drawn`() {
        for curve in PantrixChartCurve.allCases {
            let line = PantrixLineSeries(
                key: "l",
                name: "L",
                data: rows,
                x: { $0.name },
                y: \.other,
                curve: curve,
                fill: .gradient,
                marker: .diamond
            )
            #expect(drawn(chart([line])).steps.count > 3)
        }
        let sheet = Sheet(size: CGSize(width: 40, height: 40))
        for pattern in PantrixChartPattern.allCases {
            let before = sheet.steps.count
            sheet.pattern(pattern, over: sheet.bounds, in: Tint(red: 0, green: 0, blue: 0))
            #expect(sheet.steps.count == before + (pattern == .none ? 0 : 1))
        }
        for marker in PantrixChartMarker.allCases where marker != .none {
            #expect(marker.path(about: .zero, size: 10).contains(.zero))
        }
    }

    @Test func `a chart's files are one picture`() throws {
        let entries = [
            LegendEntry(key: "a", name: "Desktop & more", color: .blue, swatch: .patch(.dots), isShown: true),
            LegendEntry(
                key: "b",
                name: "Mobile",
                color: .red,
                swatch: Swatch(dash: .dashed, marker: .circle),
                isShown: false
            )
        ]
        let look = look()
        let picture = ChartPicture(
            plot: drawn(chart([bars("one", \.one)], hasPatterns: true)),
            under: .legend(entries, width: 360, look, writing, isRightToLeft: false)
        )
        let export = PantrixChartExport(fileName: "visits", padding: 10) { _ in }
        let ground = Tint(red: 1, green: 1, blue: 1)
        let png = picture.file(.png, export, ground: ground)
        let image = try #require(UIImage(data: png.data))
        #expect(png.name == "visits.png" && image.size.width == 760)
        let pdf = picture.file(.pdf, export, ground: ground)
        #expect(pdf.data.starts(with: Array("%PDF".utf8)))
        let svg = String(decoding: picture.file(.svg, export, ground: ground).data, as: UTF8.self)
        #expect(svg.contains("Desktop &amp; more") && svg.contains("width=\"380\"") && svg.contains("<clipPath"))
        #expect(throws: Never.self) { try XMLDocumentCheck.parse(svg) }
    }

    @Test func `a scale is drawn as a run, as steps and as bands`() {
        let look = look()
        let values = Extent([0, 10])
        let bands = [
            PantrixChartColorBand(from: 0, color: .green, name: "Good"),
            PantrixChartColorBand(from: 5, color: .red, name: "Bad")
        ]
        for scale in [
            PantrixChartColorScale(), PantrixChartColorScale(low: .yellow), PantrixChartColorScale(steps: 5),
            PantrixChartColorScale(bands: bands)
        ] {
            let shades = Shades(scale, values, look)
            for isRightToLeft in [false, true] {
                let sheet = Sheet.scale(
                    shades,
                    written: { "\(Int($0))" },
                    width: 300,
                    writing,
                    isRightToLeft: isRightToLeft
                )
                #expect(words(sheet).count == 2 && sheet.size.width == 300)
            }
        }
        let shades = Shades(PantrixChartColorScale(bands: bands), values, look)
        #expect(shades.shade(of: 4) != shades.shade(of: 5) && shades.shade(of: -1) == shades.shade(of: 0))
    }

    @Test func `the style keeps what it is not given`() {
        #expect(!PantrixChartStyle.name.isEmpty)
        #expect(PantrixChartStyle.preset.merged(with: nil) == .preset)
        #expect(PantrixChartStyle.preset.merged(with: .preset) == .preset)
        #expect(PantrixChartStyle.preset.scaled(by: 1) == .preset)
        #expect(PantrixChartStyle.preset.merged(with: PantrixChartStyle(lineWidth: 9)).lineWidth == 9)
    }
}

/// Whether a text is well-formed XML.
private enum XMLDocumentCheck {
    static func parse(_ text: String) throws {
        let parser = XMLParser(data: Data(text.utf8))
        guard parser.parse() else { throw parser.parserError ?? CocoaError(.formatting) }
    }
}
