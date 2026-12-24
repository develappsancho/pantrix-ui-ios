/// Which nodes of a tree of checkboxes are checked, given the keys the caller holds: each node among them, everything
/// under a node among them, and each branch all of whose children are checked.
struct TreeChecks {
    /// The keys of every node that is checked, branches and all.
    private(set) var checked: Set<String> = []
    /// The keys of the branches something under which is checked while they are not.
    private(set) var dashed: Set<String> = []
    private let nodes: [PantrixTreeNode]

    init(_ nodes: [PantrixTreeNode], given: Set<String>) {
        self.nodes = nodes
        nodes.forEach { visit($0, given, isUnderOne: false) }
    }

    /// Whether a node is checked, and whether something under it is.
    @discardableResult
    private mutating func visit(
        _ node: PantrixTreeNode,
        _ given: Set<String>,
        isUnderOne: Bool
    ) -> (all: Bool, some: Bool) {
        let isGiven = isUnderOne || given.contains(node.key)
        // Every child is visited, so that each one under a checked node is counted as checked too.
        let below = node.children.map { visit($0, given, isUnderOne: isGiven) }
        let isChecked = isGiven || (!below.isEmpty && below.allSatisfy(\.all))
        let hasSome = below.contains(where: \.some)
        if isChecked { checked.insert(node.key) } else if hasSome { dashed.insert(node.key) }
        return (isChecked, isChecked || hasSome)
    }

    func state(of key: String) -> PantrixCheckboxState {
        checked.contains(key) ? .on : dashed.contains(key) ? .indeterminate : .off
    }

    /// The keys checked after a node's checkbox was pressed.
    ///
    /// Everything under it that can be checked is checked, or where all of that already is, nothing under it is. A node
    /// that cannot be checked, and what stands under it, keep as they are, and what stands over it follows.
    func toggled(_ node: PantrixTreeNode) -> Set<String> {
        var mine: [PantrixTreeNode] = []
        var todo = [node]
        while let next = todo.popLast() {
            guard next.enabled else { continue }
            mine.append(next)
            todo += next.children
        }
        // The ends of what is under it decide: a branch may wait on a child that cannot be checked.
        let ends = mine.filter(\.children.isEmpty).map(\.key)
        if ends.contains(where: { !checked.contains($0) }) {
            return TreeChecks(nodes, given: checked.union(ends)).checked
        }
        var parents: [String: String] = [:]
        NodeTreeShape.visit(nodes) { child, parent in if let parent { parents[child.key] = parent.key } }
        var over: Set<String> = []
        var at = parents[node.key]
        while let key = at {
            over.insert(key)
            at = parents[key]
        }
        return TreeChecks(nodes, given: checked.subtracting(mine.map(\.key)).subtracting(over)).checked
    }
}
