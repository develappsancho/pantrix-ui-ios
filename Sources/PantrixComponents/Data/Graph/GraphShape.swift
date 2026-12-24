import Foundation

/// What of a graph is shown and in what order, before any of it is laid out: which links close a circle, which nodes
/// the open ones show, in what order a reader goes through them, and in which layer each stands.
///
/// The nodes are told by their place among the graph's, and the links by theirs.
struct GraphShape: Sendable {
    let nodes: [PantrixGraphNode]
    let links: [PantrixGraphLink]
    /// Each node's place, by its key.
    let places: [String: Int]
    /// The node each link comes from, and the one it goes to.
    let from: [Int]
    let to: [Int]
    /// Whether each link closes a circle: it is drawn backwards and lays nothing out.
    let isBack: [Bool]
    /// Whether each node has a link of its own that lays a node out after it, and so can be closed.
    let hasChildren: [Bool]
    let isOpen: [Bool]
    /// The shown nodes in the order a reader goes through them: depth first, each the first time it is reached.
    private(set) var reading: [Int] = []
    /// Each node's place in `reading`, or nil where it is not shown.
    private(set) var readingIndex: [Int?]
    /// Each shown node's parent on the way `reading` first reached it, or nil for a root.
    private(set) var parent: [Int?]
    /// Each shown node's place among the nodes its parent reached first, and how many they are.
    private(set) var position: [Int]
    private(set) var siblings: [Int]
    /// How many links lie on the longest way down to each shown node from a root, or -1 where it is not shown.
    private(set) var layer: [Int]
    /// The links drawn: from a shown node that is open to a shown node.
    private(set) var shownLinks: [Int] = []
    /// Whether no shown node has two links coming to it that lay it out.
    private(set) var isTree = true

    /// How many layers the shown nodes stand in.
    var layerCount: Int { (layer.max() ?? -1) + 1 }
    func isShown(_ node: Int) -> Bool { readingIndex[node] != nil }

    /// The links that close a circle, by the nodes' keys: what the diagnostics are told.
    var cycles: [String] { links.indices.filter { isBack[$0] }.map { "\(links[$0].from) → \(links[$0].to)" } }

    /// The first child a shown node's links lead to.
    func firstChild(of node: Int) -> Int? { shownLinks.first { !isBack[$0] && from[$0] == node }.map { to[$0] } }

    /// - Parameter expanded: The keys of the open nodes, or nil where all of them are.
    init(_ nodes: [PantrixGraphNode], _ links: [PantrixGraphLink], expanded: Set<String>?) {
        self.nodes = nodes
        self.links = links
        var places: [String: Int] = [:]
        for (place, node) in nodes.enumerated() {
            precondition(places.updateValue(place, forKey: node.key) == nil, "No two nodes have one key: \(node.key)")
        }
        func place(_ key: String) -> Int {
            guard let place = places[key] else { preconditionFailure("No node of the graph has the key \(key).") }
            return place
        }
        self.places = places
        from = links.map { place($0.from) }
        to = links.map { place($0.to) }
        var outs = [[Int]](repeating: [], count: nodes.count)
        for link in links.indices { outs[from[link]].append(link) }
        let isBack = Self.backLinks(nodes.count, from, to, outs)
        self.isBack = isBack
        hasChildren = outs.map { $0.contains { !isBack[$0] } }
        isOpen = nodes.map { expanded?.contains($0.key) ?? true }
        readingIndex = Array(repeating: nil, count: nodes.count)
        parent = Array(repeating: nil, count: nodes.count)
        position = Array(repeating: 0, count: nodes.count)
        siblings = position
        layer = Array(repeating: -1, count: nodes.count)
        read(outs)
        shownLinks = links.indices.filter { link in
            isShown(from[link]) && isShown(to[link]) && isOpen[from[link]] && from[link] != to[link]
        }
        setLayers()
    }

    /// The links that close a circle: going depth first from the nodes no link comes to and then from each not yet
    /// reached, a link to a node still on the way down is one.
    private static func backLinks(_ count: Int, _ from: [Int], _ to: [Int], _ outs: [[Int]]) -> [Bool] {
        enum State { case new, onTheWay, done }
        var isBack = zip(from, to).map { $0 == $1 }
        var comingTo = [Int](repeating: 0, count: count)
        for link in from.indices where !isBack[link] { comingTo[to[link]] += 1 }
        var state = [State](repeating: .new, count: count)
        var next = [Int](repeating: 0, count: count)
        var stack: [Int] = []
        for start in (0..<count).filter({ comingTo[$0] == 0 }) + Array(0..<count) where state[start] == .new {
            state[start] = .onTheWay
            stack.append(start)
            while let node = stack.last {
                guard next[node] < outs[node].count else {
                    state[node] = .done
                    stack.removeLast()
                    continue
                }
                let link = outs[node][next[node]]
                next[node] += 1
                if isBack[link] { continue }
                if state[to[link]] == .onTheWay { isBack[link] = true }
                if state[to[link]] == .new {
                    state[to[link]] = .onTheWay
                    stack.append(to[link])
                }
            }
        }
        return isBack
    }

    /// The reader's way through the shown nodes: a node's links in the order they are given, each node the first time
    /// it is reached, and through a node's links only while it is open.
    private mutating func read(_ outs: [[Int]]) {
        var isReached = [Bool](repeating: false, count: nodes.count)
        for link in links.indices where !isBack[link] { isReached[to[link]] = true }
        let roots = nodes.indices.filter { !isReached[$0] }
        var stack = roots.enumerated().reversed().map {
            (node: $1, parent: Int?.none, position: $0, siblings: roots.count)
        }
        while let visit = stack.popLast() {
            guard readingIndex[visit.node] == nil else { continue }
            readingIndex[visit.node] = reading.count
            reading.append(visit.node)
            parent[visit.node] = visit.parent
            position[visit.node] = visit.position
            siblings[visit.node] = visit.siblings
            guard isOpen[visit.node] else { continue }
            var children: [Int] = []
            for link in outs[visit.node] where !isBack[link] {
                if readingIndex[to[link]] == nil, !children.contains(to[link]) { children.append(to[link]) }
            }
            // Depth first: the first child is read next, before its siblings, which wait under it.
            for (place, child) in children.enumerated().reversed() {
                stack.append((child, visit.node, place, children.count))
            }
        }
    }

    /// Each shown node's layer: one more than the deepest node a shown link comes to it from.
    private mutating func setLayers() {
        var waiting = [Int](repeating: 0, count: nodes.count)
        var outs = [[Int]](repeating: [], count: nodes.count)
        for link in shownLinks where !isBack[link] {
            waiting[to[link]] += 1
            outs[from[link]].append(to[link])
        }
        isTree = waiting.allSatisfy { $0 <= 1 }
        var ready = reading.filter { waiting[$0] == 0 }
        for node in ready { layer[node] = 0 }
        var at = 0
        while at < ready.count {
            let node = ready[at]
            at += 1
            for child in outs[node] {
                layer[child] = max(layer[child], layer[node] + 1)
                waiting[child] -= 1
                if waiting[child] == 0 { ready.append(child) }
            }
        }
    }
}
