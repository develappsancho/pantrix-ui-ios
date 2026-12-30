import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One node of a sankey: something that what the chart follows flows out of, into, or through.
///
/// ```swift
/// PantrixSankeyNode("search", "Search")
/// ```
public struct PantrixSankeyNode: Hashable, Sendable {
    /// What tells the node from the others of its chart: what a link names it by, what a selection names, and what an
    /// event reports. Written as a test tag's key is, in small letters and digits.
    public var key: String
    /// What the node is called: beside it, in the tooltip and to a screen reader.
    public var name: String
    /// The colour the node is drawn in, and the flows that leave it. Left out, it is the theme's chart colour for its
    /// place among the nodes.
    public var color: Color?
    /// The texture the node is drawn with besides its colour. Left out, none, and where the chart's patterns are on
    /// (`PantrixChartStyle.patterns`), its turn by its place among the nodes: none for the first.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the node from the others of its chart.
    ///   - name: What the node is called.
    ///   - color: The colour the node is drawn in, or nil for the theme's chart colour of its place.
    ///   - pattern: The texture the node is drawn with besides its colour, or nil for the chart's way.
    public init(_ key: String, _ name: String, color: Color? = nil, pattern: PantrixChartPattern? = nil) {
        self.key = key
        self.name = name
        self.color = color
        self.pattern = pattern
    }
}

/// One link of a sankey: how much flows from one node to another.
///
/// ```swift
/// PantrixSankeyLink(from: "search", to: "signup", value: 420)
/// ```
public struct PantrixSankeyLink: Hashable, Sendable {
    /// The key of the node it leaves.
    public var from: String
    /// The key of the node it reaches: another node than the one it leaves.
    public var to: String
    /// How much flows. One that is no number, has no end or is not over nought is no flow.
    public var value: Double
    /// The colour the flow is drawn in, fainter than a node is, and its row in a tooltip has: what sets a flow apart
    /// from the others of its node, as those who left from those who went on. Left out, it is the colour of the node
    /// the flow leaves. Of several links between the same two nodes, which are one flow, the first that has a colour
    /// gives it.
    public var color: Color?

    /// - Parameters:
    ///   - from: The key of the node it leaves.
    ///   - to: The key of the node it reaches.
    ///   - value: How much flows.
    ///   - color: The colour the flow is drawn in, or nil for that of the node it leaves.
    public init(from: String, to: String, value: Double, color: Color? = nil) {
        self.from = from
        self.to = to
        self.value = value
        self.color = color
    }
}

/// Which column each node of a sankey stands in. Every node stands a column past the nodes that flow into it; the four
/// differ in where a node stands that could stand in more than one.
public enum PantrixSankeyAlign: Hashable, Sendable, CaseIterable {
    /// A column past the last of the nodes that flow into it, and a node nothing flows out of in the last column.
    case justify
    /// A column past the last of the nodes that flow into it: a node nothing flows out of too.
    case start
    /// A column before the first of the nodes it flows into, and a node nothing flows into as late as it can be.
    case end
    /// A column past the last of the nodes that flow into it, and a node nothing flows into a column before the first
    /// of those it flows into.
    case center
}

/// The order the nodes of a column of a sankey stand in, from the top down.
public enum PantrixSankeyOrder: Hashable, Sendable, CaseIterable {
    /// The order that keeps their flows from crossing where that can be helped.
    case untangled
    /// The order the nodes are given in.
    case given
}

/// A flow of a sankey as it is counted: from one node to another, by their places among the chart's nodes.
struct Flow {
    let from: Int
    let to: Int
    var amount: Double
    /// The colour it was given, or nil where it is in that of the node it leaves.
    var color: Color?
}

/// A sankey's nodes and links as they are counted and set out, before anything is measured: what flows between which
/// nodes, what each node counts for, and which column each stands in.
struct SankeyModel {
    let nodes: [PantrixSankeyNode]
    /// What flows, each pair of nodes once, in the order the links first name them: two links that name the same two
    /// nodes are one flow, of what they come to together and in the colour of the first of them that has one.
    let flows: [Flow]
    /// What each node counts for: the greater of what flows into it and what flows out of it. Nought for a node that no
    /// flow names: it has no place in the chart.
    let totals: [Double]
    /// The columns with the way each flow takes through them.
    let lanes: SankeyLanes
    private let places: [String: Int]

    init(
        _ nodes: [PantrixSankeyNode],
        _ links: [PantrixSankeyLink],
        _ align: PantrixSankeyAlign,
        _ order: PantrixSankeyOrder
    ) {
        let places = Dictionary(nodes.enumerated().map { ($1.key, $0) }) { first, _ in
            preconditionFailure("Each node of a sankey has a key of its own, and two have \(nodes[first].key)")
        }
        var flows: [Flow] = []
        var known: [[Int]: Int] = [:]
        for link in links {
            guard let from = places[link.from], let to = places[link.to] else {
                preconditionFailure("A link of a sankey leads between two nodes of it: \(link.from) to \(link.to)")
            }
            precondition(from != to, "A link of a sankey leads from one node to another: \(link.from)")
            guard link.value.isFinite, link.value > 0 else { continue }
            if let place = known[[from, to]] {
                flows[place].amount += link.value
                flows[place].color = flows[place].color ?? link.color
            } else {
                known[[from, to]] = flows.count
                flows.append(Flow(from: from, to: to, amount: link.value, color: link.color))
            }
        }
        var (into, out) = ([Double](repeating: 0, count: nodes.count), [Double](repeating: 0, count: nodes.count))
        for flow in flows {
            into[flow.to] += flow.amount
            out[flow.from] += flow.amount
        }
        self.nodes = nodes
        self.places = places
        self.flows = flows
        totals = zip(into, out).map(max)
        lanes = SankeyLanes(
            count: nodes.count,
            columns: Self.columns(nodes, flows, align),
            flows,
            isUntangled: order == .untangled
        )
    }

    /// The nodes of each column, from the first to the last and in each from the top down.
    var columns: [[Int]] { lanes.lanes.map { lane in lane.filter { $0 < nodes.count } } }

    /// The node with a key that has a place in the chart.
    func index(of key: AnyHashable) -> Int? {
        (key.base as? String).flatMap { places[$0] }.flatMap { totals[$0] > 0 ? $0 : nil }
    }

    /// The columns the nodes stand in, in each the nodes in the order they were given. A node no flow names stands in
    /// none.
    private static func columns(
        _ nodes: [PantrixSankeyNode],
        _ flows: [Flow],
        _ align: PantrixSankeyAlign
    ) -> [[Int]] {
        let into = Dictionary(grouping: flows, by: \.to)
        let out = Dictionary(grouping: flows, by: \.from)
        let (depth, height) = reach(nodes, into, out)
        let linked = nodes.indices.filter { into[$0] != nil || out[$0] != nil }
        guard let last = linked.map({ depth[$0] }).max() else { return [] }
        var columns = [[Int]](repeating: [], count: last + 1)
        for node in linked {
            let onwards = out[node]?.map { depth[$0.to] }.min()
            let column =
                switch align {
                case .justify: onwards == nil ? last : depth[node]
                case .start: depth[node]
                case .end: last - height[node]
                case .center: into[node] == nil ? onwards.map { $0 - 1 } ?? depth[node] : depth[node]
                }
            columns[column].append(node)
        }
        return columns
    }

    /// How far each node is from the ends of what flows between them: how many columns past the first it can stand, the
    /// longest way to it from a node nothing flows into, and how many it has after it.
    private static func reach(
        _ nodes: [PantrixSankeyNode],
        _ into: [Int: [Flow]],
        _ out: [Int: [Flow]]
    ) -> (depth: [Int], height: [Int]) {
        var waiting = nodes.indices.map { into[$0]?.count ?? 0 }
        var (depth, height) = ([Int](repeating: 0, count: nodes.count), [Int](repeating: 0, count: nodes.count))
        var sorted = nodes.indices.filter { waiting[$0] == 0 }
        var next = 0
        while next < sorted.count {
            for flow in out[sorted[next]] ?? [] {
                depth[flow.to] = max(depth[flow.to], depth[flow.from] + 1)
                waiting[flow.to] -= 1
                if waiting[flow.to] == 0 { sorted.append(flow.to) }
            }
            next += 1
        }
        precondition(
            sorted.count == nodes.count,
            "The links of a sankey lead one way, and these lead back to where they came from: "
                + "\(nodes.indices.filter { waiting[$0] > 0 }.map { nodes[$0].key })"
        )
        for node in sorted.reversed() { height[node] = out[node]?.map { height[$0.to] + 1 }.max() ?? 0 }
        return (depth, height)
    }
}

/// A sankey's columns with the way each of its flows takes through them. A flow between two columns that stand side by
/// side goes straight across. One that goes past a column has a stop in it: room of its own among the column's nodes,
/// as tall as what flows, that it goes through, so that it passes beside the nodes and not behind one of them, where it
/// would look as if it came to it.
///
/// What stands in a column is known by a number: a node by its place among the chart's nodes, and a stop by its place
/// among the stops, counted after the nodes.
struct SankeyLanes {
    /// A part of a flow, from what stands in one column to what stands in the next.
    struct Leg {
        let flow: Int
        let from: Int
        let to: Int
        let amount: Double
    }

    /// What stands in each column, from the top down.
    private(set) var lanes: [[Int]]
    /// The flow each stop is of.
    let stops: [Int]
    /// The parts the flows are in, flow by flow and in each from where it leaves on.
    let legs: [Leg]

    init(count: Int, columns: [[Int]], _ flows: [Flow], isUntangled: Bool) {
        var columnOf: [Int: Int] = [:]
        for (place, column) in columns.enumerated() { for node in column { columnOf[node] = place } }
        var (stops, legs): ([Int], [Leg]) = ([], [])
        var passed = [[Int]](repeating: [], count: columns.count)
        for (place, flow) in flows.enumerated() {
            var from = flow.from
            for column in ((columnOf[flow.from] ?? 0) + 1)..<max(columnOf[flow.to] ?? 0, (columnOf[flow.from] ?? 0) + 1)
            {
                let stop = count + stops.count
                stops.append(place)
                passed[column].append(stop)
                legs.append(Leg(flow: place, from: from, to: stop, amount: flow.amount))
                from = stop
            }
            legs.append(Leg(flow: place, from: from, to: flow.to, amount: flow.amount))
        }
        self.stops = stops
        self.legs = legs
        if isUntangled {
            lanes = zip(columns, passed).map(+)
            untangle()
        } else {
            // The nodes stay as they are, and each stop stands where its flow is levelest.
            let heights = Self.heights(columns)
            lanes = zip(columns, passed).map { column, passing in
                let levels = passing.map { stop -> (stop: Int, level: Double) in
                    let flow = flows[stops[stop - count]]
                    return (stop, ((heights[flow.from] ?? 0) + (heights[flow.to] ?? 0)) / 2)
                }
                var waiting = levels.sorted { $0.level < $1.level }[...]
                var stood: [Int] = []
                for node in column {
                    while let first = waiting.first, first.level < heights[node] ?? 0 {
                        stood.append(first.stop)
                        waiting = waiting.dropFirst()
                    }
                    stood.append(node)
                }
                return stood + waiting.map(\.stop)
            }
        }
    }

    /// How far down its column each thing stands, nought at the top and one at the foot.
    private static func heights(_ lanes: [[Int]]) -> [Int: Double] {
        var heights: [Int: Double] = [:]
        for lane in lanes {
            for (place, thing) in lane.enumerated() { heights[thing] = (Double(place) + 0.5) / Double(lane.count) }
        }
        return heights
    }

    /// Puts what stands in each column in the order that keeps the flows level: a thing goes where what it flows from,
    /// or flows to, stands on average, weighed by how much flows. The columns are gone through four times, from the
    /// first to the last by what flows in and back by what flows out, each time from the order before. Things that
    /// would stand at the same height keep the order they had.
    private mutating func untangle() {
        let into = Dictionary(grouping: legs, by: \.to)
        let out = Dictionary(grouping: legs, by: \.from)
        for sweep in 0..<4 {
            let isForwards = sweep.isMultiple(of: 2)
            for column in isForwards ? Array(lanes.indices) : lanes.indices.reversed() {
                let at = Self.heights(lanes)
                let levels = lanes[column].map { thing -> Double in
                    let joined = (isForwards ? into : out)[thing] ?? []
                    let weight = joined.map(\.amount).reduce(0, +)
                    let pull = joined.map { $0.amount * (at[isForwards ? $0.from : $0.to] ?? 0) }.reduce(0, +)
                    return weight > 0 ? pull / weight : at[thing] ?? 0
                }
                lanes[column] = lanes[column].indices.sorted { one, other in
                    levels[one] == levels[other] ? one < other : levels[one] < levels[other]
                }.map { lanes[column][$0] }
            }
        }
    }
}

/// How tall everything in a sankey's columns is, how far apart two things of a column stand, and the box they stand in.
struct LaneRoom {
    /// How tall each thing is, by its number, and how wide the band of each leg is.
    let talls: [CGFloat]
    let widths: [CGFloat]
    let gap: CGFloat
    let height: CGFloat
}

extension SankeyLanes {
    /// How far down the box everything in a sankey's columns starts, by its number: as level with what it is tied to as
    /// the columns let it be. A column keeps its order and the gaps between its things, and nothing leaves the box.
    ///
    /// Every column starts in the middle of the box, its things under one another. Then they are drawn level: a thing
    /// goes where the bands that come to it and leave it would be level, weighed by how wide they are, and those of a
    /// column that would then stand in one another share the way between them. The columns are gone through to and fro,
    /// each by where the others stand by then, until that is no matter of a pixel.
    func levels(_ room: LaneRoom) -> [CGFloat] {
        var tops = [CGFloat](repeating: 0, count: room.talls.count)
        for lane in lanes {
            let tall = lane.map { room.talls[$0] }.reduce(room.gap * CGFloat(lane.count - 1), +)
            var top = (room.height - tall) / 2
            for thing in lane {
                tops[thing] = top
                top += room.talls[thing] + room.gap
            }
        }
        let leaves = offsets(room.widths, at: \.from, other: \.to)
        let comes = offsets(room.widths, at: \.to, other: \.from)
        let into = Dictionary(grouping: legs.indices, by: { legs[$0].to })
        let out = Dictionary(grouping: legs.indices, by: { legs[$0].from })
        for round in 0..<64 {
            var moved: CGFloat = 0
            for lane in round.isMultiple(of: 2) ? lanes : lanes.reversed() {
                var (wanted, weights): ([CGFloat], [CGFloat]) = ([], [])
                for thing in lane {
                    var (pull, weight): (CGFloat, CGFloat) = (0, 0)
                    for leg in into[thing] ?? [] {
                        pull += room.widths[leg] * (tops[legs[leg].from] + leaves[leg] - comes[leg])
                        weight += room.widths[leg]
                    }
                    for leg in out[thing] ?? [] {
                        pull += room.widths[leg] * (tops[legs[leg].to] + comes[leg] - leaves[leg])
                        weight += room.widths[leg]
                    }
                    wanted.append(weight > 0 ? pull / weight : tops[thing])
                    weights.append(weight)
                }
                for (thing, top) in zip(lane, Self.fitted(lane, wanted, weights, room)) {
                    moved = max(moved, abs(tops[thing] - top))
                    tops[thing] = top
                }
            }
            if moved < 0.05 { break }
        }
        return tops
    }

    /// How far down the side of the thing at its end each leg starts: under the bands there that lead to things higher
    /// in the next column, or come from things higher in the column before.
    func offsets(_ widths: [CGFloat], at end: KeyPath<Leg, Int>, other: KeyPath<Leg, Int>) -> [CGFloat] {
        var place: [Int: Int] = [:]
        for lane in lanes { for (at, thing) in lane.enumerated() { place[thing] = at } }
        var taken: [Int: CGFloat] = [:]
        var offsets = [CGFloat](repeating: 0, count: legs.count)
        let sorted = legs.indices.sorted { one, two in
            let (first, second) = (place[legs[one][keyPath: other]] ?? 0, place[legs[two][keyPath: other]] ?? 0)
            return first == second ? one < two : first < second
        }
        for leg in sorted {
            let thing = legs[leg][keyPath: end]
            offsets[leg] = taken[thing] ?? 0
            taken[thing] = offsets[leg] + widths[leg]
        }
        return offsets
    }

    /// Where the things of a column start that would start elsewhere: as near it as they can be, all together, with
    /// none in another, a gap between two of them and all in the box. Those that would stand in one another go
    /// together, to the middle of what they want.
    private static func fitted(
        _ lane: [Int],
        _ wanted: [CGFloat],
        _ weights: [CGFloat],
        _ room: LaneRoom
    ) -> [CGFloat] {
        /// Things that stand a gap apart from a place on, at one level once what is over them is taken off.
        struct Block {
            let from: Int
            var level: CGFloat
            var weight: CGFloat
        }
        guard let last = lane.last else { return [] }
        // What stands over each: with it taken off, the things only have to stand in order.
        var over: [CGFloat] = [0]
        for thing in lane.dropLast() { over.append(over[over.count - 1] + room.talls[thing] + room.gap) }
        let slack = max(room.height - over[over.count - 1] - room.talls[last], 0)
        var blocks: [Block] = []
        for at in lane.indices {
            // What has no flow weighs next to nothing, and not nothing.
            var block = Block(from: at, level: wanted[at] - over[at], weight: max(weights[at], 1e-3))
            while let above = blocks.last, above.level > block.level {
                let both = above.weight + block.weight
                let level = (above.level * above.weight + block.level * block.weight) / both
                block = Block(from: above.from, level: level, weight: both)
                blocks.removeLast()
            }
            blocks.append(block)
        }
        var place = 0
        return lane.indices.map { at in
            while place + 1 < blocks.count, blocks[place + 1].from <= at { place += 1 }
            return min(max(blocks[place].level, 0), slack) + over[at]
        }
    }
}
