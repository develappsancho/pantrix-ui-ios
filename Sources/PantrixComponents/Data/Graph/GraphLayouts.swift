import CoreGraphics

/// What a layout takes from the nodes' sizes, along the way the graph goes and across it, and the gaps.
struct GraphSides: Sendable {
    /// Each node's size along the way the graph goes, and across it, by which a layer's cards stand side by side.
    var along: [CGFloat]
    var breadth: [CGFloat]
    let siblingGap: CGFloat
}

/// A layout before it is turned the graph's way.
struct GraphLaid: Sendable {
    /// Where each shown node starts across its layer.
    var start: [CGFloat]
    /// For each shown link that passes layers between its ends, the points across them, one for each.
    var passes: [Int: [CGFloat]] = [:]
    /// The shown nodes of each layer, in the order they stand across it.
    var layers: [[Int]]
}

// MARK: - A tree

extension GraphLaid {
    /// Lays a graph out as a tree: each parent across from the middle of its children, and each subtree as close to the
    /// one before it as their outlines allow, a layer at a time, as Reingold and Tilford drew theirs.
    ///
    /// It goes from the deepest nodes up, without calls that call themselves: how deep a tree goes is the caller's to
    /// say.
    init(treeOf shape: GraphShape, _ sides: GraphSides) {
        let count = shape.nodes.count
        var children = [[Int]](repeating: [], count: count)
        for node in shape.reading { if let parent = shape.parent[node] { children[parent].append(node) } }
        // Where each node starts in its subtree's own frame, and where that starts in its parent's.
        var own = [CGFloat](repeating: 0, count: count)
        var shift = own
        var outlines = [Outline?](repeating: nil, count: count)
        /// Sets subtrees side by side, each as close to those before it as their outlines allow.
        func beside(_ nodes: [Int]) -> Outline {
            var joined = Outline()
            for (place, node) in nodes.enumerated() {
                guard var next = outlines[node] else { continue }
                outlines[node] = nil
                guard place > 0 else {
                    joined = next
                    continue
                }
                let apart = joined.apart(from: next, gap: sides.siblingGap)
                shift[node] = apart
                next.offset += apart
                joined = joined.joined(with: next)
            }
            return joined
        }
        // The reading order turned round has every node after all its children.
        for node in shape.reading.reversed() {
            let size = sides.breadth[node]
            var outline = beside(children[node])
            if let first = children[node].first, let last = children[node].last {
                let span = (shift[first] + own[first], shift[last] + own[last] + sides.breadth[last])
                own[node] = (span.0 + span.1) / 2 - size / 2
            }
            outline.addTop(own[node], own[node] + size)
            outlines[node] = outline
        }
        _ = beside(shape.reading.filter { shape.parent[$0] == nil })
        var frame = [CGFloat](repeating: 0, count: count)
        var start = frame
        for node in shape.reading {
            frame[node] = shift[node] + (shape.parent[node].map { frame[$0] } ?? 0)
            start[node] = frame[node] + own[node]
        }
        let least = shape.reading.map { start[$0] }.min() ?? 0
        for node in shape.reading { start[node] -= least }
        self.start = start
        layers = Self.layers(of: shape).map { layer in layer.sorted { start[$0] < start[$1] } }
    }

    private static func layers(of shape: GraphShape) -> [[Int]] {
        var layers = [[Int]](repeating: [], count: shape.layerCount)
        for node in shape.reading { layers[shape.layer[node]].append(node) }
        return layers
    }
}

/// The outline of a subtree across its layers: how far across each it reaches at its least and at its most.
///
/// The layers are kept from the deepest up, so that a parent's goes on at the end, and every value less `offset`, so
/// that the whole moves across by a sum. Joining two goes into the deeper one and costs the shallower one's depth.
private struct Outline {
    private var least: [CGFloat] = []
    private var most: [CGFloat] = []
    var offset: CGFloat = 0

    mutating func addTop(_ from: CGFloat, _ to: CGFloat) {
        least.append(from - offset)
        most.append(to - offset)
    }

    /// How far another outline is to move to stand a gap after this one in every layer the two share.
    func apart(from other: Outline, gap: CGFloat) -> CGFloat {
        let depths = zip(most.reversed(), other.least.reversed())
        return depths.map { $0 + offset + gap - $1 - other.offset }.max() ?? 0
    }

    consuming func joined(with other: consuming Outline) -> Outline {
        var (deep, shallow) = least.count >= other.least.count ? (self, other) : (other, self)
        for layer in 1...max(1, shallow.least.count) where layer <= shallow.least.count {
            let (at, from) = (deep.least.count - layer, shallow.least.count - layer)
            deep.least[at] = min(deep.least[at] + deep.offset, shallow.least[from] + shallow.offset) - deep.offset
            deep.most[at] = max(deep.most[at] + deep.offset, shallow.most[from] + shallow.offset) - deep.offset
        }
        shallow.least = []
        return deep
    }
}

// MARK: - Layers

extension GraphLaid {
    /// Lays a graph out in layers, where a node has two links coming to it, as Sugiyama, Tagawa and Toda set out: a
    /// link that passes layers goes through each at a point of its own; the order across each layer swept down and up,
    /// keeping the one that crosses the fewest links; and each layer then set where its nodes come nearest to the
    /// middles of the nodes they link with.
    init(layersOf shape: GraphShape, _ sides: GraphSides) {
        let slots = Slots(shape, sides)
        let order = slots.ordered()
        let placed = slots.placed(order, gap: sides.siblingGap)
        let least = order.joined().map { placed[$0] }.min() ?? 0
        start = shape.nodes.indices.map { shape.isShown($0) ? placed[$0] - least : 0 }
        passes = slots.points.mapValues { points in points.map { placed[$0] - least } }
        layers = order.map { layer in layer.filter { $0 < shape.nodes.count } }
    }
}

/// What a layered layout places: the nodes, each at its own place, and after them the points the links that pass layers
/// go through.
private struct Slots {
    private let nodeCount: Int
    private var layer: [Int]
    private var breadth: [CGFloat]
    /// The slots each links with in the layer before it, and in the one after.
    private var ups: [[Int]]
    private var downs: [[Int]]
    private var key: [CGFloat]
    /// The points each link that passes layers goes through, from its start down.
    private(set) var points: [Int: [Int]] = [:]

    init(_ shape: GraphShape, _ sides: GraphSides) {
        nodeCount = shape.nodes.count
        layer = shape.layer
        breadth = sides.breadth
        ups = Array(repeating: [], count: nodeCount)
        downs = ups
        key = shape.readingIndex.map { CGFloat($0 ?? -1) }
        for link in shape.shownLinks where !shape.isBack[link] {
            let (from, to) = (shape.from[link], shape.to[link])
            var before = from
            for step in (shape.layer[from] + 1)..<max(shape.layer[from] + 1, shape.layer[to]) {
                let point = layer.count
                layer.append(step)
                breadth.append(0)
                ups.append([before])
                downs.append([])
                // A link's points start just before the node it goes to, until the sweeps find them their places.
                key.append(key[to] - 0.5)
                downs[before].append(point)
                points[link, default: []].append(point)
                before = point
            }
            downs[before].append(to)
            ups[to].append(before)
        }
    }

    /// The slots of each layer in the order that crosses the fewest links of the sweeps tried: first by the reader's
    /// order, then each slot to the middle of the places of those it links with.
    func ordered() -> [[Int]] {
        var order = [[Int]](repeating: [], count: (layer.max() ?? -1) + 1)
        for slot in layer.indices where layer[slot] >= 0 { order[layer[slot]].append(slot) }
        order = order.map { layer in stable(layer) { key[$0] } }
        var place = [Int](repeating: 0, count: layer.count)
        for layer in order { for (at, slot) in layer.enumerated() { place[slot] = at } }
        func sort(_ layer: Int, _ neighbours: [[Int]]) {
            order[layer] = stable(order[layer]) { slot in
                let near = neighbours[slot]
                return near.isEmpty
                    ? CGFloat(place[slot]) : CGFloat(near.reduce(0) { $0 + place[$1] }) / CGFloat(near.count)
            }
            for (at, slot) in order[layer].enumerated() { place[slot] = at }
        }
        var (best, fewest) = (order, crossings(order, place))
        for _ in 0..<6 {
            for layer in order.indices.dropFirst() { sort(layer, ups) }
            for layer in order.indices.dropLast().reversed() { sort(layer, downs) }
            let crossed = crossings(order, place)
            if crossed < fewest { (best, fewest) = (order, crossed) }
        }
        return best
    }

    /// Slots by a number, those that share one in the order they were.
    private func stable(_ slots: [Int], _ key: (Int) -> CGFloat) -> [Int] {
        slots.enumerated().map { (at: $0, slot: $1, key: key($1)) }
            .sorted { ($0.key, $0.at) < ($1.key, $1.at) }
            .map(\.slot)
    }

    /// How many links cross between each layer and the next.
    private func crossings(_ order: [[Int]], _ place: [Int]) -> Int {
        var total = 0
        for (layer, next) in zip(order, order.dropFirst()) {
            // Links in the order of their upper end: one crosses each before it whose lower end lies after its own.
            let lowers = layer.flatMap { slot in downs[slot].map { place[$0] }.sorted() }
            var tree = [Int](repeating: 0, count: next.count + 1)
            for (seen, lower) in lowers.enumerated() {
                var (at, before) = (lower + 1, 0)
                while at > 0 {
                    before += tree[at]
                    at -= at & -at
                }
                total += seen - before
                at = lower + 1
                while at < tree.count {
                    tree[at] += 1
                    at += at & -at
                }
            }
        }
        return total
    }

    /// Where each slot starts across its layer: first one after another, then, layer by layer down and up a few times,
    /// each layer as near as its order and its gaps allow to where the slots it links with want it.
    func placed(_ order: [[Int]], gap: CGFloat) -> [CGFloat] {
        var start = [CGFloat](repeating: 0, count: layer.count)
        for layer in order {
            var at: CGFloat = 0
            for slot in layer {
                start[slot] = at
                at += breadth[slot] + gap
            }
        }
        for _ in 0..<8 {
            for layer in order { settle(layer, &start, gap) }
            for layer in order.reversed() { settle(layer, &start, gap) }
        }
        return start
    }

    /// Sets a layer where its slots' wishes cost the least by their squares: each slot's middle as near the weighed
    /// middle of the slots it links with as the order and the gaps allow. A link through a point weighs twice, so that
    /// a long one runs straight.
    private func settle(_ layer: [Int], _ start: inout [CGFloat], _ gap: CGFloat) {
        var (wishes, weights) = ([CGFloat](), [CGFloat]())
        var before: CGFloat = 0
        for slot in layer {
            var (sum, weight): (CGFloat, CGFloat) = (0, 0)
            for other in ups[slot] + downs[slot] {
                let heavy: CGFloat = slot >= nodeCount || other >= nodeCount ? 2 : 1
                sum += (start[other] + breadth[other] / 2) * heavy
                weight += heavy
            }
            let want = weight == 0 ? start[slot] : sum / weight - breadth[slot] / 2
            // Less what the slots before it need, the wishes only have to keep their order.
            wishes.append(want - before)
            weights.append(weight == 0 ? 1 : weight)
            before += breadth[slot] + gap
        }
        before = 0
        for (slot, kept) in zip(layer, Self.inOrder(wishes, weights)) {
            start[slot] = kept + before
            before += breadth[slot] + gap
        }
    }

    /// The values nearest some wishes that never go down, by the sum of their squared distances: pools of neighbours
    /// that are out of order are set at their weighed mean, as Ayer and his fellows did it.
    static func inOrder(_ wishes: [CGFloat], _ weights: [CGFloat]) -> [CGFloat] {
        var pools: [(sum: CGFloat, weight: CGFloat, count: Int)] = []
        for (wish, weight) in zip(wishes, weights) {
            pools.append((wish * weight, weight, 1))
            while pools.count > 1 {
                let (before, last) = (pools[pools.count - 2], pools[pools.count - 1])
                guard before.sum / before.weight > last.sum / last.weight else { break }
                pools.removeLast()
                pools[pools.count - 1] = (before.sum + last.sum, before.weight + last.weight, before.count + last.count)
            }
        }
        return pools.flatMap { Array(repeating: $0.sum / $0.weight, count: $0.count) }
    }
}
