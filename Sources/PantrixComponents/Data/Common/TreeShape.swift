import Foundation
import PantrixFoundation

/// A row of a tree as it is shown: its node, how deep it stands, and the node it stands under, nil for one at the top.
struct TreeRowAt {
    let node: PantrixTreeNode
    let depth: Int
    var parent: PantrixTreeNode? { above.first }
    /// The parent, in an array: a value cannot hold another of its own kind.
    private let above: [PantrixTreeNode]

    init(_ node: PantrixTreeNode, depth: Int, parent: PantrixTreeNode?) {
        self.node = node
        self.depth = depth
        above = parent.map { [$0] } ?? []
    }
}

/// The tree as it is shown: which branches stand open, the rows one under another, and where a filter is found in the
/// labels. What a row and the keys ask of it, whether the tree was given its nodes or a source of them.
protocol TreeShape: AnyObject {
    /// The keys of the branches shown open.
    var open: Set<String> { get }
    /// The keys of the branches a filter opens because something under them holds what it looks for.
    var forced: Set<String> { get }
    /// Where the filter is found in each label it is found in, by the node's key.
    var found: [String: [Range<Int>]] { get }
    /// How many rows are shown.
    var count: Int { get }
    /// How many rows after the one a letter is typed on are looked through for a label that starts with it.
    var typedReach: Int { get }

    func row(at index: Int) -> TreeRowAt
    /// The place of a node's row among the shown rows, or nil where it is not shown.
    func index(of key: String) -> Int?
    /// The key of the node another stands under: nil for one at the top, and for one the tree does not know.
    func parentKey(of key: String) -> String?
    /// How many nodes are shown under a node when it is open.
    func childCount(of node: PantrixTreeNode) -> Int
    func firstChild(of node: PantrixTreeNode) -> PantrixTreeNode?
    /// The nodes in the branch a row stands in, its own among them.
    func beside(_ row: TreeRowAt) -> [PantrixTreeNode]
    /// The key of the first shown row whose key is one of some.
    func firstShown(of keys: Set<String>) -> String?
}

extension TreeShape {
    /// The row the keys start on: the one they were on last while it is shown, the nearest branch over it that is where
    /// it was closed away, and else the first chosen row that is shown, or the first row.
    func stop(after last: String?, chosen: Set<String>) -> String? {
        var at = last
        while let key = at, index(of: key) == nil { at = parentKey(of: key) }
        return at ?? firstShown(of: chosen) ?? (count > 0 ? row(at: 0).node.key : nil)
    }
}

/// The tree of its nodes as it is shown, all of them known at once.
final class NodeTreeShape: TreeShape {
    let open: Set<String>
    let forced: Set<String>
    let found: [String: [Range<Int>]]
    private(set) var rows: [TreeRowAt] = []
    private let roots: [PantrixTreeNode]
    /// The nodes a filter lets through under each node it lets through itself.
    private let shown: [String: [PantrixTreeNode]]
    private var parents: [String: String] = [:]
    private var places: [String: Int] = [:]

    /// The tree with some branches open.
    ///
    /// While the filter holds more than spaces, the tree shows the nodes whose labels hold it, what stands over them,
    /// which is open unless the reader closed it since, and all that stands under a node that holds it.
    ///
    /// - Parameters:
    ///   - nodes: The nodes at the top.
    ///   - expanded: The keys of the branches the caller has open.
    ///   - filter: What the labels are to hold.
    ///   - closed: What the reader closed of what the filter opened.
    ///   - locale: The language the filter is folded in.
    init(
        _ nodes: [PantrixTreeNode],
        expanded: Set<String>,
        filter: String = "",
        closed: Set<String> = [],
        locale: PantrixLocale = .english
    ) {
        let query = Array(locale.fold(filter.trimmingCharacters(in: .whitespacesAndNewlines)))
        if query.isEmpty {
            (roots, shown, found, forced) = (nodes, [:], [:], [])
        } else {
            var filtered = Filtered(query: query, locale: locale)
            roots = filtered.letThrough(nodes)
            (shown, found, forced) = (filtered.shown, filtered.found, filtered.forced)
        }
        open = expanded.union(forced).subtracting(closed)
        Self.visit(nodes) { [self] node, parent in if let parent { parents[node.key] = parent.key } }
        roots.forEach { lay($0, depth: 0, parent: nil) }
        places = Dictionary(uniqueKeysWithValues: rows.enumerated().map { ($1.node.key, $0) })
    }

    private func lay(_ node: PantrixTreeNode, depth: Int, parent: PantrixTreeNode?) {
        rows.append(TreeRowAt(node, depth: depth, parent: parent))
        guard open.contains(node.key) else { return }
        children(of: node).forEach { lay($0, depth: depth + 1, parent: node) }
    }

    private func children(of node: PantrixTreeNode) -> [PantrixTreeNode] { shown[node.key] ?? node.children }

    var count: Int { rows.count }
    var typedReach: Int { count }
    func row(at index: Int) -> TreeRowAt { rows[index] }
    func index(of key: String) -> Int? { places[key] }
    func parentKey(of key: String) -> String? { parents[key] }
    func childCount(of node: PantrixTreeNode) -> Int { children(of: node).count }
    func firstChild(of node: PantrixTreeNode) -> PantrixTreeNode? { children(of: node).first }
    func beside(_ row: TreeRowAt) -> [PantrixTreeNode] { row.parent.map(children(of:)) ?? roots }

    func firstShown(of keys: Set<String>) -> String? {
        keys.isEmpty ? nil : rows.first { keys.contains($0.node.key) }?.node.key
    }

    /// Goes through every node, whatever is under it, with the node it stands under.
    static func visit(_ nodes: [PantrixTreeNode], _ look: (PantrixTreeNode, PantrixTreeNode?) -> Void) {
        func go(_ node: PantrixTreeNode, _ parent: PantrixTreeNode?) {
            look(node, parent)
            node.children.forEach { go($0, node) }
        }
        nodes.forEach { go($0, nil) }
    }
}

/// The nodes a filter lets through: the ones that hold it, the ones over them, and all that is under the first.
private struct Filtered {
    let query: [Character]
    let locale: PantrixLocale
    var shown: [String: [PantrixTreeNode]] = [:]
    var found: [String: [Range<Int>]] = [:]
    var forced: Set<String> = []
    private var holds: Set<String> = []

    init(query: [Character], locale: PantrixLocale) {
        self.query = query
        self.locale = locale
    }

    mutating func letThrough(_ nodes: [PantrixTreeNode]) -> [PantrixTreeNode] {
        nodes.forEach { look(in: $0) }
        let roots = nodes.filter { holds.contains($0.key) }
        roots.forEach { keep($0, isUnderOneFound: false) }
        return roots
    }

    /// Whether a node or something under it holds the filter. Every child is asked, so that each one's answer is kept.
    @discardableResult
    private mutating func look(in node: PantrixTreeNode) -> Bool {
        let places = places(in: node.label)
        if !places.isEmpty { found[node.key] = places }
        var below = false
        for child in node.children where look(in: child) { below = true }
        if below { forced.insert(node.key) }
        let isHeld = below || !places.isEmpty
        if isHeld { holds.insert(node.key) }
        return isHeld
    }

    private mutating func keep(_ node: PantrixTreeNode, isUnderOneFound: Bool) {
        let all = isUnderOneFound || found[node.key] != nil
        let kept = all ? node.children : node.children.filter { holds.contains($0.key) }
        shown[node.key] = kept
        kept.forEach { keep($0, isUnderOneFound: all) }
    }

    private func places(in label: String) -> [Range<Int>] {
        let letters = Array(locale.fold(label))
        var places: [Range<Int>] = []
        var at = 0
        while at + query.count <= letters.count {
            if letters[at..<(at + query.count)].elementsEqual(query) {
                places.append(at..<(at + query.count))
                at += query.count
            } else {
                at += 1
            }
        }
        return places
    }
}

/// The shape of a tree's nodes, worked out again only where what it is made of has changed: a tree of many nodes is
/// drawn for each key and each press.
final class TreeShapeKept {
    private struct Asked: Equatable {
        let nodes: [PantrixTreeNode]
        let expanded: Set<String>
        let filter: String
        let closed: Set<String>
        let locale: PantrixLocale
    }

    private var asked: Asked?
    private var shape: NodeTreeShape?

    func shape(
        _ nodes: [PantrixTreeNode],
        expanded: Set<String>,
        filter: String,
        closed: Set<String>,
        locale: PantrixLocale
    ) -> NodeTreeShape {
        let now = Asked(nodes: nodes, expanded: expanded, filter: filter, closed: closed, locale: locale)
        if let shape, now == asked { return shape }
        if asked?.nodes != nodes {
            var seen = Set<String>()
            NodeTreeShape.visit(nodes) { node, _ in
                precondition(seen.insert(node.key).inserted, "No two nodes of a tree have one key: \(node.key)")
            }
        }
        let made = NodeTreeShape(nodes, expanded: expanded, filter: filter, closed: closed, locale: locale)
        (asked, shape) = (now, made)
        return made
    }
}
