import CoreGraphics
import Foundation
import SwiftUI
import Testing

@testable import PantrixCharts
@testable import PantrixComponents
@testable import PantrixFoundation

/// Where the parts of the round charts, of the charts of rectangles and of the small ones are.
struct ChartGeometryTests {
    // MARK: Pie

    private let slices = [
        PantrixPieSlice("a", "A", 50), PantrixPieSlice("b", "B", 30), PantrixPieSlice("c", "C", 2),
        PantrixPieSlice("d", "D", 1), PantrixPieSlice("e", "E", nil), PantrixPieSlice("f", "F", -4)
    ]

    @Test func `slices are as much of the turn as their values are of the whole`() {
        let arcs = PieArc.all([50, 0, 30, 20], in: PieTurn())
        #expect(arcs.map(\.index) == [0, 2, 3])
        #expect(arcs.map(\.start) == [0, 180, 288] && arcs.map(\.sweep) == [180, 108, 72])
        #expect(PieArc.all([0, 0], in: PieTurn()).isEmpty)
        #expect(PieArc.all([1, 1], in: PieTurn(start: 270, sweep: 180)).map(\.start) == [270, 360])
    }

    @Test func `a pie gathers its smallest slices last, and sorts the others`() {
        let model = PieModel(slices, .ascending, PantrixPieOthers(share: 0.05), othersName: "Other")
        #expect(model.slices.map(\.key) == ["e", "f", "b", "a", "others"])
        #expect(model.members.map(\.key) == ["c", "d"] && model.gathers(4))
        #expect(model.slices[4].value == 3 && model.index(of: "others") == 4)
        // A lone small slice is no crowd.
        let alone = PieModel(slices, .descending, PantrixPieOthers(share: 0.02), othersName: "Other")
        #expect(alone.members.isEmpty && alone.slices[0].key == "a")
    }

    @Test func `a point is on the slice it is on, and on none in the hole`() {
        let geometry = PieGeometry(
            size: CGSize(width: 200, height: 200),
            hole: 0.5,
            gap: 2,
            reach: 4,
            turn: PieTurn()
        )
        let arcs = PieArc.all([1, 1], in: PieTurn())
        #expect(geometry.arc(at: CGPoint(x: 170, y: 100), arcs)?.index == 0)
        #expect(geometry.arc(at: CGPoint(x: 30, y: 100), arcs)?.index == 1)
        #expect(geometry.arc(at: CGPoint(x: 100, y: 100), arcs) == nil)
        #expect(geometry.arc(at: CGPoint(x: 199, y: 199), arcs) == nil)
        #expect(geometry.hole.map { $0.width > 60 && $0.width < 70 } == true)
        // A half pie is as wide as its box.
        let half = PieGeometry(
            size: CGSize(width: 200, height: 100),
            hole: 0,
            gap: 0,
            reach: 0,
            turn: PieTurn(start: 270, sweep: 180)
        )
        #expect(abs(half.outer - 100) < 0.001 && abs(half.center.y - 100) < 0.001)
    }

    @Test func `a ring's outline has its hole in it`() {
        let ring = CGPath.ring(.zero, inner: 5, outer: 10, from: 0, sweep: 360, gap: 0)
        #expect(ring.contains(CGPoint(x: 7, y: 0)) && !ring.contains(.zero))
        let slice = CGPath.ring(.zero, inner: 5, outer: 10, from: 0, sweep: 90, gap: 1)
        #expect(slice.contains(CGPoint(x: 5, y: -5)) && !slice.contains(CGPoint(x: -5, y: -5)))
        let flat = CGPath.flatRing(.zero, inner: 0, outer: 10, from: 0, sweep: 60, gap: 0, in: 0...60)
        #expect(flat.contains(CGPoint(x: 3, y: -5)) && !flat.contains(CGPoint(x: 5, y: -8.6)))
    }

    @Test func `the arrows go round a round chart`() {
        #expect(placeRound(nil, by: 1, of: 3) == 0 && placeRound(nil, by: -1, of: 3) == 2)
        #expect(placeRound(2, by: 1, of: 3) == 0 && placeRound(0, by: -1, of: 3) == 2)
        #expect(placeRound(nil, by: 1, of: 0) == nil)
    }

    // MARK: Tiles

    @Test func `tiles fill their box by their values and lie in it`() {
        let box = CGRect(x: 0, y: 0, width: 300, height: 200)
        let cut = box.squarified([6, 6, 4, 3, 2, 2, 1])
        #expect(cut.count == 7)
        for (tile, value) in zip(cut, [6.0, 6, 4, 3, 2, 2, 1]) {
            #expect(abs(tile.width * tile.height - value / 24 * 60_000) < 1)
            #expect(box.insetBy(dx: -0.01, dy: -0.01).contains(tile))
            #expect(max(tile.width / tile.height, tile.height / tile.width) < 4)
        }
        #expect(box.squarified([0, 0]).allSatisfy { $0.size == .zero })
    }

    @Test func `a treemap counts its groups by what lies in them`() {
        let model = TreemapModel([
            PantrixTreemapItem("one", "One", 5), PantrixTreemapItem("none", "None", 0),
            PantrixTreemapItem(
                "group",
                "Group",
                children: [PantrixTreemapItem("x", "X", 3), PantrixTreemapItem("y", "Y", 9)]
            )
        ])
        #expect(model.groups.map(\.item.key) == ["group", "one"] && model.total == 17)
        #expect(model.leaves.map(\.item.key) == ["y", "x", "one"])
        #expect(model.index(of: "one") == 2 && model.groups[0].isHeaded)
    }

    @Test func `an arrow goes to the nearest tile the way it points`() {
        let tint = Tint(red: 0, green: 0, blue: 0)
        let tiles = [(0, 0), (10, 0), (0, 10), (10, 10)].enumerated().map { index, corner in
            Tile(index: index, rect: CGRect(x: corner.0, y: corner.1, width: 10, height: 10), tint: tint)
        }
        let geometry = TileGeometry(tiles: tiles)
        #expect(geometry.next(from: 0, across: 1, down: 0) == 1)
        #expect(geometry.next(from: 0, across: 0, down: 1) == 2)
        #expect(geometry.next(from: 0, across: -1, down: 0) == 0)
        #expect(geometry.next(from: nil, across: 0, down: -1) == 3)
        #expect(geometry.value(at: CGPoint(x: 15, y: 5)) == 1)
    }

    @Test func `the card of a tile stands over it, and under it where it has no room`() {
        let tint = Tint(red: 0, green: 0, blue: 0)
        let size = CGSize(width: 200, height: 100)
        let card = CGSize(width: 60, height: 30)
        func corner(_ rect: CGRect) -> CGPoint {
            Tile(index: 0, rect: rect, tint: tint).corner(of: card, gap: 5, in: size, isRightToLeft: false)
        }
        #expect(corner(CGRect(x: 80, y: 60, width: 100, height: 20)) == CGPoint(x: 100, y: 25))
        #expect(corner(CGRect(x: 80, y: 10, width: 100, height: 20)) == CGPoint(x: 100, y: 35))
        // As tall as its box, and narrower than the card: beside it.
        #expect(corner(CGRect(x: 80, y: 0, width: 10, height: 100)) == CGPoint(x: 95, y: 35))
    }

    @Test func `a heatmap has the cells its data name`() {
        let data = [("a", "x", 1.0), ("b", "x", 2.0), ("a", "y", .nan), ("a", "x", 5.0)]
        let model = HeatmapModel(data, { $0.0 }, { $0.1 }, { $0.2 })
        #expect(model.columns == ["a", "b"] && model.rows == ["x", "y"])
        #expect(model.filled == [3, 1] && model.owner(column: 0, row: 1) == nil)
        #expect(model.cell(of: 0) == nil && model.cell(of: 3)?.column == 0)
    }

    // MARK: Sankey

    private func sankey(_ links: [(String, String, Double)], _ align: PantrixSankeyAlign = .justify) -> SankeyModel {
        let nodes = ["a", "b", "c", "d"].map { PantrixSankeyNode($0, $0) }
        return SankeyModel(nodes, links.map { PantrixSankeyLink(from: $0, to: $1, value: $2) }, align, .untangled)
    }

    @Test func `a sankey's columns come from its links`() {
        let model = sankey([("a", "b", 3), ("b", "c", 2), ("a", "c", 1), ("a", "b", 1)])
        #expect(model.columns == [[0], [1], [2]] && model.totals == [5, 4, 3, 0])
        #expect(model.flows.count == 3 && model.lanes.stops.count == 1)
        #expect(model.index(of: "d") == nil && model.index(of: "b") == 1)
        #expect(sankey([("a", "b", 1), ("b", "c", 1), ("a", "d", 1)], .start).columns == [[0], [1, 3], [2]])
        #expect(sankey([("a", "b", 1), ("b", "c", 1), ("a", "d", 1)]).columns[2].sorted() == [2, 3])
    }

    @Test func `the bands of a sankey hold the points they cross`() {
        let ribbon = Ribbon(
            from: 0,
            to: 1,
            start: CGPoint(x: 0, y: 0),
            end: CGPoint(x: 100, y: 50),
            width: 10,
            tint: Tint(red: 0, green: 0, blue: 0)
        )
        #expect(ribbon.holds(CGPoint(x: 0.5, y: 5)) && ribbon.holds(CGPoint(x: 50, y: 30)))
        #expect(!ribbon.holds(CGPoint(x: 50, y: 5)) && !ribbon.holds(CGPoint(x: 120, y: 55)))
        #expect(ribbon.path.contains(CGPoint(x: 50, y: 30)))
        #expect(ribbon.middle == CGPoint(x: 50, y: 25))
    }

    // MARK: Gantt

    private func task(_ key: String, _ from: Double, _ to: Double, group: String? = nil, row: String? = nil)
        -> PantrixGanttTask
    {
        PantrixGanttTask(
            key,
            key,
            start: Date(timeIntervalSince1970: from),
            end: Date(timeIntervalSince1970: to),
            group: group,
            row: row
        )
    }

    @Test func `tasks that share a row and overlap stand in lanes`() {
        let model = GanttModel([
            task("a", 0, 10, row: "Ada"), task("b", 5, 15, row: "Ada"), task("c", 15, 20, row: "Ada"),
            task("d", 0, 1, group: "G"), task("e", 30, 25)
        ])
        #expect(model.rows.map(\.name) == ["Ada", "G", "d", "e"])
        #expect(model.laneOf == [0, 1, 0, 0, 0] && model.laneStarts == [0, 2, 3, 4, 5])
        #expect(model.time == 0...30 && model.starts[4] == 25)
        #expect(GanttModel([]).time == nil)
    }

    // MARK: The small ones

    @Test func `a gauge's reading is in the first segment that reaches it`() {
        let segments = [PantrixGaugeSegment(upTo: 60, name: "Normal"), PantrixGaugeSegment(upTo: 100, name: "High")]
        func reading(_ value: Double?) -> GaugeReading {
            GaugeReading(value, from: 0, to: 100, segments) { "\(Int($0))" }
        }
        #expect(reading(60).band(at: 0.6)?.index == 0 && reading(61).band(at: 0.61)?.index == 1)
        #expect(reading(72).said("Load", .english) == "Load: 72, High")
        #expect(reading(nil).text == nil && reading(.nan).value == nil)
        #expect(reading(400).share == 1 && reading(400).text == "400")
    }

    @Test func `a sparkline goes from the least of its values to the most`() {
        #expect(Spark.ends([3, nil, 9], nil, nil, nil, fromNought: false) == 3...9)
        #expect(Spark.ends([3, 9], nil, nil, 12, fromNought: true) == 0...12)
        #expect(Spark.ends([3, 9], 10, nil, nil, fromNought: false) == 10...11)
        #expect(Spark.ends([nil], nil, nil, nil, fromNought: false) == nil)
        #expect(Spark.ends([4, 4], nil, nil, nil, fromNought: false) == 4...4)
    }

    @Test func `bands share a row, the first where lines start`() {
        let size = CGSize(width: 100, height: 10)
        #expect(CGRect.band(0, of: 4, in: size, gap: 5, false) == CGRect(x: 2.5, y: 0, width: 20, height: 10))
        #expect(CGRect.band(0, of: 4, in: size, gap: 5, true) == CGRect(x: 77.5, y: 0, width: 20, height: 10))
        #expect(CGRect.band(0, of: 100, in: size, gap: 5, false).width == 0.75)
    }
}
