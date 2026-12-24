import CoreGraphics

/// How a graph is laid out: the way it goes, the room between its layers and between two cards of one layer.
struct GraphRoom: Equatable, Sendable {
    let direction: PantrixGraphDirection
    let layerGap: CGFloat
    let siblingGap: CGFloat
    let isFromTheRight: Bool
    /// The room the labels of the links that come to each layer need before it, by the layer's place.
    var labelGaps: [CGFloat] = []

    /// The room before a layer, after the one before it.
    func gap(before layer: Int) -> CGFloat { max(layerGap, labelGaps.indices.contains(layer) ? labelGaps[layer] : 0) }
}

/// Where a graph's shown cards stand and which way its shown links go, on the graph's own ground: its top-left corner
/// is nought, and the zoom and the pan of the view are laid over it.
struct GraphPlan: Sendable {
    let shape: GraphShape
    let size: CGSize
    /// The box of each shown node, by its place.
    let boxes: [Int: CGRect]
    /// The points each shown link goes through, from where it leaves the card it comes from to where it comes to the
    /// other.
    let ways: [Int: [CGPoint]]
    /// The shown nodes of each layer, in the order they stand across it.
    let layers: [[Int]]

    /// Lays a graph out: as a tree where no shown node has two links coming to it, and else in layers.
    init(_ shape: GraphShape, _ room: GraphRoom, sizes: [Int: CGSize]) {
        let isAcross = room.direction == .startToEnd
        var sides = GraphSides(
            along: Array(repeating: 0, count: shape.nodes.count),
            breadth: Array(repeating: 0, count: shape.nodes.count),
            siblingGap: room.siblingGap
        )
        for node in shape.reading {
            let size = sizes[node] ?? .zero
            sides.along[node] = isAcross ? size.width : size.height
            sides.breadth[node] = isAcross ? size.height : size.width
        }
        let laid = shape.isTree ? GraphLaid(treeOf: shape, sides) : GraphLaid(layersOf: shape, sides)
        let turn = Turn(shape, laid, sides, room)
        self.shape = shape
        size = turn.size
        layers = laid.layers
        boxes = Dictionary(uniqueKeysWithValues: shape.reading.map { ($0, turn.box(of: $0)) })
        ways = Dictionary(uniqueKeysWithValues: shape.shownLinks.map { ($0, turn.way(of: $0, laid.passes[$0] ?? [])) })
    }

    /// The box of the card of a key, or nil where it is not shown.
    func box(of key: String) -> CGRect? { shape.places[key].flatMap { boxes[$0] } }

    /// The shown nodes whose boxes meet a part of the ground.
    func nodes(in area: CGRect) -> [Int] { shape.reading.filter { boxes[$0]?.intersects(area) == true } }

    /// The shown links whose ways cross a part of the ground, by the box their points span.
    func links(in area: CGRect) -> [Int] {
        shape.shownLinks.filter { link in
            guard let way = ways[link], let first = way.first else { return false }
            let span = way.reduce(CGRect(origin: first, size: .zero)) { $0.union(CGRect(origin: $1, size: .zero)) }
            return span.insetBy(dx: -1, dy: -1).intersects(area)
        }
    }

    /// Where an arrow takes the keys from a card.
    enum Step { case onward, back, before, after }

    /// The shown card a step goes to: the first child, the parent, or the one beside it across its layer.
    func step(_ step: Step, from node: Int) -> Int? {
        switch step {
        case .onward: return shape.firstChild(of: node)
        case .back: return shape.parent[node]
        case .before, .after:
            let layer = layers[shape.layer[node]]
            guard let at = layer.firstIndex(of: node) else { return nil }
            let to = step == .after ? at + 1 : at - 1
            return layer.indices.contains(to) ? layer[to] : nil
        }
    }
}

/// Where the layers of a layout stand along the way the graph goes, and how a point given along that way and across it
/// stands on the ground: turned for a graph from the top down, and mirrored where lines start at the right.
private struct Turn {
    private let shape: GraphShape
    private let laid: GraphLaid
    private let sides: GraphSides
    private let room: GraphRoom
    private var layerSize: [CGFloat]
    private var layerStart: [CGFloat]
    let size: CGSize

    private var isAcross: Bool { room.direction == .startToEnd }

    init(_ shape: GraphShape, _ laid: GraphLaid, _ sides: GraphSides, _ room: GraphRoom) {
        self.shape = shape
        self.laid = laid
        self.sides = sides
        self.room = room
        var layerSize = [CGFloat](repeating: 0, count: shape.layerCount)
        for node in shape.reading {
            layerSize[shape.layer[node]] = max(layerSize[shape.layer[node]], sides.along[node])
        }
        var layerStart = [CGFloat](repeating: 0, count: shape.layerCount)
        for layer in layerStart.indices.dropFirst() {
            layerStart[layer] = layerStart[layer - 1] + layerSize[layer - 1] + room.gap(before: layer)
        }
        let across = shape.reading.map { laid.start[$0] + sides.breadth[$0] }.max() ?? 0
        let along = (layerStart.last ?? 0) + (layerSize.last ?? 0)
        size =
            room.direction == .startToEnd ? CGSize(width: along, height: across) : CGSize(width: across, height: along)
        self.layerSize = layerSize
        self.layerStart = layerStart
    }

    /// A point along the way and across it, on the ground.
    private func point(_ along: CGFloat, _ across: CGFloat) -> CGPoint {
        let (x, y) = isAcross ? (along, across) : (across, along)
        return CGPoint(x: room.isFromTheRight ? size.width - x : x, y: y)
    }

    func box(of node: Int) -> CGRect {
        let corner = point(layerStart[shape.layer[node]], laid.start[node])
        let (along, breadth) = (sides.along[node], sides.breadth[node])
        let size = isAcross ? CGSize(width: along, height: breadth) : CGSize(width: breadth, height: along)
        return CGRect(
            origin: CGPoint(x: room.isFromTheRight ? corner.x - size.width : corner.x, y: corner.y),
            size: size
        )
    }

    /// The way of a link through the points across the layers it passes: from the middle of the end of the card it
    /// comes from to the middle of the start of the one it goes to, or backwards for one that closes a circle.
    func way(of link: Int, _ passes: [CGFloat]) -> [CGPoint] {
        let (from, to) = (shape.from[link], shape.to[link])
        func middle(_ node: Int) -> CGFloat { laid.start[node] + sides.breadth[node] / 2 }
        let (first, last) = (shape.layer[from], shape.layer[to])
        if shape.isBack[link] {
            return [point(layerStart[first], middle(from)), point(layerStart[last] + sides.along[to], middle(to))]
        }
        var points = [point(layerStart[first] + sides.along[from], middle(from))]
        for (at, across) in passes.enumerated() {
            let layer = first + 1 + at
            points.append(point(layerStart[layer], across))
            points.append(point(layerStart[layer] + layerSize[layer], across))
        }
        return points + [point(layerStart[last], middle(to))]
    }
}
