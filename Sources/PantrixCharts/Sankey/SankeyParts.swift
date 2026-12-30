import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a sankey is drawn from, once its flows are counted and its words are known.
///
/// A value of it is a node, by its place among the chart's nodes, or a flow, counted after them.
struct SankeyParts: TileParts {
    let model: SankeyModel
    let look: ChartLook
    let strings: PantrixStrings
    /// How a value is written in the tooltip and to a screen reader, where the tooltip says.
    let format: ((Double) -> String)?
    let writesNames: Bool
    /// How what a node counts for is written beside it, or nil where it is not.
    let labels: PantrixChartDataLabels?
    let isRightToLeft: Bool

    var part: String { "Node" }
    /// The nodes that have a place in the chart: column by column, and in each from the top down.
    var indexes: [Int] { model.columns.flatMap(\.self) }

    private func written(_ amount: Double) -> String { format?(amount) ?? strings.decimal(amount) }
    private func color(_ node: Int) -> Color { look.paint.color(node, own: model.nodes[node].color) }
    /// The colour of a flow: its own, or that of the node it leaves.
    private func color(_ flow: Flow) -> Color { flow.color ?? color(flow.from) }

    private func flow(_ index: Int) -> Flow? {
        let place = index - model.nodes.count
        return model.flows.indices.contains(place) ? model.flows[place] : nil
    }

    /// The texture of a value's fill: of a flow, the node it leaves.
    func pattern(of index: Int) -> PantrixChartPattern {
        let node = flow(index)?.from ?? index
        return .at(node, own: model.nodes[node].pattern, isOn: look.hasPatterns)
    }

    /// A node: what it counts for. A flow: the node it leaves is its `series`, the node it reaches its `x`, and it is
    /// called by the two, the way it flows.
    func point(_ index: Int) -> PantrixChartPoint? {
        if let flow = flow(index) {
            let (from, to) = (model.nodes[flow.from], model.nodes[flow.to])
            let name = "\(from.name) \(isRightToLeft ? "\u{2190}" : "\u{2192}") \(to.name)"
            return PantrixChartPoint(
                series: from.key,
                name: name,
                x: to.key,
                label: name,
                value: flow.amount,
                text: written(flow.amount),
                color: color(flow)
            )
        }
        guard model.nodes.indices.contains(index), model.totals[index] > 0 else { return nil }
        let node = model.nodes[index]
        return PantrixChartPoint(
            series: node.key,
            name: node.name,
            x: node.key,
            label: node.name,
            value: model.totals[index],
            text: written(model.totals[index]),
            color: color(index)
        )
    }

    /// The node with what it counts for, then each flow into it, named by the node it comes from, and each flow out of
    /// it, named by the node it goes to, in its own colour or that of the node at its other end. A flow's tooltip has
    /// its own row alone.
    func rows(of index: Int) -> [PantrixChartPoint] {
        guard let own = point(index) else { return [] }
        guard flow(index) == nil else { return [own] }
        func row(_ flow: Flow, _ other: Int, _ name: (String) -> String) -> PantrixChartPoint {
            let end = model.nodes[other]
            return PantrixChartPoint(
                series: end.key,
                name: name(end.name),
                x: end.key,
                label: end.name,
                value: flow.amount,
                text: written(flow.amount),
                color: flow.color ?? color(other)
            )
        }
        return [own] + model.flows.filter { $0.to == index }.map { row($0, $0.from, strings.flowFrom) }
            + model.flows.filter { $0.from == index }.map { row($0, $0.to, strings.flowTo) }
    }

    func said(_ index: Int) -> String? {
        let rows = rows(of: index)
        return rows.isEmpty
            ? nil : rows.map { strings.named($0.name, $0.text) }.joined(separator: strings.sentenceSeparator)
    }

    /// A node by its key, and a flow by the keys of the node it leaves and the node it reaches.
    func reported(_ index: Int) -> String {
        flow(index).map { "\(model.nodes[$0.from].key)>\(model.nodes[$0.to].key)" } ?? model.nodes[index].key
    }

    func selection(_ index: Int) -> PantrixChartSelection {
        flow(index).map { PantrixChartSelection(x: model.nodes[$0.to].key, series: model.nodes[$0.from].key) }
            ?? PantrixChartSelection(x: model.nodes[index].key)
    }

    func index(of selection: PantrixChartSelection) -> Int? {
        guard let from = selection.series else { return model.index(of: selection.x) }
        let to = selection.x.base as? String
        return model.flows.firstIndex { model.nodes[$0.from].key == from && model.nodes[$0.to].key == to }
            .map { model.nodes.count + $0 }
    }

    /// The columns from where lines start to where they end, the first at the box's one side and the last at its other;
    /// in each column its nodes one under another, a gap apart at the least, each as level with what it flows from and
    /// flows to as its column lets it be. A node is as tall as it counts for, on the scale of the column that has least
    /// room to spare.
    ///
    /// Between the nodes lie the flows, each a band as wide as what flows: out of the side of its node that faces the
    /// next columns, into the side of the other that faces the columns before.
    func lay(in room: TileRoom) -> TileGeometry {
        let (size, lanes) = (room.size, model.lanes)
        guard !lanes.lanes.isEmpty, size.width > 0, size.height > 0 else { return TileGeometry() }
        let wide = look.style.nodeWidth ?? 0
        var gap = look.style.nodeGap ?? 0
        if !lanes.stops.isEmpty {
            // Where flows go past columns, the gaps beside them take no more than a share of the box between them, so
            // that many of them leave the nodes their height.
            let gaps = (lanes.lanes.map(\.count).max() ?? 1) - 1
            gap = min(gap, size.height * 0.4 / CGFloat(max(gaps, 1)))
        }
        let counts = model.totals + lanes.stops.map { model.flows[$0].amount }
        let scale =
            lanes.lanes.map { lane -> CGFloat in
                max(size.height - gap * CGFloat(lane.count - 1), 0) / lane.map { counts[$0] }.reduce(0, +)
            }.min() ?? 0
        // A point at the least: a node that counts for next to nothing is still seen, and pointed at.
        let talls = counts.map { max(CGFloat($0) * scale, 1) }
        let widths = lanes.legs.map { CGFloat($0.amount) * scale }
        let tops = lanes.levels(LaneRoom(talls: talls, widths: widths, gap: gap, height: size.height))
        let stride = (size.width - wide) / CGFloat(max(lanes.lanes.count - 1, 1))
        var boxes: [Int: CGRect] = [:]
        for (place, lane) in lanes.lanes.enumerated() {
            let along = CGFloat(place) * stride
            let left = room.whole(room.isRightToLeft ? size.width - wide - along : along)
            for thing in lane {
                let (top, foot) = (room.whole(tops[thing]), room.whole(tops[thing] + talls[thing]))
                boxes[thing] = CGRect(left: left, top: top, right: left + wide, bottom: foot)
            }
        }
        var geometry = TileGeometry(isPlated: true)
        geometry.tiles = indexes.compactMap { node in
            boxes[node].map { Tile(index: node, rect: $0, tint: look.tint(color(node))) }
        }
        geometry.ribbons = ribbons(boxes, widths, room.isRightToLeft)
        if writesNames || labels != nil { geometry.words = words(boxes, between: stride - wide, room) }
        return geometry
    }

    /// The bands of the flows, each from the side of its node that faces onwards to the side of the other that faces
    /// back, through its stops on the way, under the bands that leave or reach the same node higher up.
    private func ribbons(_ boxes: [Int: CGRect], _ widths: [CGFloat], _ isRightToLeft: Bool) -> [Ribbon] {
        let lanes = model.lanes
        let leaves = lanes.offsets(widths, at: \.from, other: \.to)
        let comes = lanes.offsets(widths, at: \.to, other: \.from)
        var legs = [[Int]](repeating: [], count: model.flows.count)
        for (place, leg) in lanes.legs.enumerated() { legs[leg.flow].append(place) }
        return zip(model.flows.indices, legs).compactMap { place, legs in
            let flow = model.flows[place]
            guard let from = boxes[flow.from], let to = boxes[flow.to], let first = legs.first, let last = legs.last
            else { return nil }
            var ribbon = Ribbon(
                from: flow.from,
                to: flow.to,
                start: CGPoint(x: isRightToLeft ? from.minX : from.maxX, y: from.minY + leaves[first]),
                end: CGPoint(x: isRightToLeft ? to.maxX : to.minX, y: to.minY + comes[last]),
                width: widths[first],
                tint: look.tint(color(flow))
            )
            ribbon.index = model.nodes.count + place
            ribbon.by = legs.dropFirst().compactMap { boxes[lanes.legs[$0].from] }.map { stop in
                let sides = (CGPoint(x: stop.minX, y: stop.minY), CGPoint(x: stop.maxX, y: stop.minY))
                return isRightToLeft ? (sides.1, sides.0) : sides
            }
            return ribbon
        }
    }

    /// What is written beside a node in a room: its name, and after it what it counts for where the labels say so.
    ///
    /// A name that has no room is cut short, and what the node counts for is kept, since a part of a number says
    /// another; where not one letter of the name has room beside it, the name stands alone. Without the names what it
    /// counts for is written by itself, whole. Nil where nothing has room, or nothing is written.
    private func words(of node: Int, in across: CGFloat, _ room: TileRoom) -> String? {
        let total = model.totals[node]
        let label = labels.map { $0.format?(total) ?? strings.compact(total) }.flatMap { $0.isEmpty ? nil : $0 }
        guard writesNames else { return label.flatMap { room.wide($0) <= across ? $0 : nil } }
        let name = model.nodes[node].name
        guard let label else { return room.shortened(name, to: across) }
        return shortened(name, to: across) { room.wide("\($0) \(label)") }.map { "\($0) \(label)" }
            ?? room.shortened(name, to: across)
    }

    /// The words of the nodes, each node's beside it, halfway up it, towards the middle of the chart: after the nodes
    /// of every column but the last, and before those of the last. Words wider than the room two columns leave are cut
    /// short to it, and those that would stand on the words over them are left out. The last two columns write into the
    /// same room, from its two sides: two nodes of theirs whose words stand beside each other share it.
    private func words(_ boxes: [Int: CGRect], between: CGFloat, _ room: TileRoom) -> [PlacedWords] {
        let across = between - room.labelGap * 2
        /// How wide the words of a node are where they have all the room they need.
        func wide(_ node: Int) -> CGFloat { words(of: node, in: .infinity, room).map(room.wide) ?? 0 }
        func top(_ node: Int) -> CGFloat { (boxes[node]?.midY ?? 0) - room.line / 2 }
        // In each column those that stand clear of the one over them.
        let written = model.columns.map { column -> [Int] in
            var free = -CGFloat.infinity
            return column.filter { node in
                guard top(node) >= free, words(of: node, in: across, room) != nil else { return false }
                free = top(node) + room.line
                return true
            }
        }
        let last = written.count - 1
        /// The room the words of a node have beside those that stand at their height, across from them.
        func share(_ node: Int, beside others: [Int]) -> CGFloat {
            let shared = across - room.labelGap
            return others.filter { abs(top($0) - top(node)) < room.line }.map { other in
                let left = shared - wide(other)
                return wide(node) <= left ? across : max(left, shared / 2)
            }.min() ?? across
        }
        return written.enumerated().flatMap { place, column in
            let isBefore = place == last
            let others = isBefore ? (last > 0 ? written[last - 1] : []) : place == last - 1 ? written[last] : []
            return column.compactMap { node -> PlacedWords? in
                guard let box = boxes[node], let text = words(of: node, in: share(node, beside: others), room)
                else { return nil }
                let x =
                    isBefore != room.isRightToLeft
                    ? box.minX - room.labelGap - room.wide(text) : box.maxX + room.labelGap
                return PlacedWords(PlaceName(text), x: x, y: top(node))
            }
        }
    }
}
