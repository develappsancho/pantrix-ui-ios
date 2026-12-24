/// The tree of a source as it is shown: only the counts of the open branches are asked for as it is laid out, and a
/// node only as its row is asked for, so that the rows of a branch of a hundred thousand children cost what the rows on
/// the screen do.
final class SourcedTreeShape: TreeShape {
    /// What a tree has learnt of its source: where the nodes it met stand. It is kept while the source is the same.
    final class Knowledge {
        struct Place {
            let parent: String?
            let index: Int
        }

        private var places: [String: Place] = [:]
        /// The branches that were looked through for a key that is not under them.
        private var misses: [String: Set<String?>] = [:]

        func place(of key: String) -> Place? { places[key] }

        func met(_ key: String, under parent: String?, at index: Int) {
            places[key] = Place(parent: parent, index: index)
        }

        /// Where a node stands under a branch, from where it was met or else by asking the source, once for each
        /// branch.
        func find(_ key: String, under parent: PantrixTreeNode?, in source: any PantrixTreeSource) -> Int? {
            if let known = places[key] { return known.parent == parent?.key ? known.index : nil }
            guard misses[key]?.contains(parent?.key) != true else { return nil }
            guard let index = source.index(of: key, under: parent) else {
                misses[key, default: []].insert(parent?.key)
                return nil
            }
            met(key, under: parent?.key, at: index)
            return index
        }
    }

    /// An open branch laid out: how many children it has, which of them are open, and how many rows it holds.
    private final class Branch {
        let node: PantrixTreeNode?
        /// How deep its children stand.
        let depth: Int
        let count: Int
        /// The place among all the rows of the row of its first child.
        let firstRow: Int
        let parentKey: String?
        /// The open children: the index of each, its row counted from `firstRow`, and its own branch.
        var open: [(index: Int, row: Int, branch: Branch)] = []
        /// How many rows stand under the branch's own.
        var size: Int

        init(node: PantrixTreeNode?, depth: Int, count: Int, firstRow: Int, parentKey: String?) {
            self.node = node
            self.depth = depth
            self.count = count
            self.firstRow = firstRow
            self.parentKey = parentKey
            size = count
        }

        /// The place among all the rows of the row of a child.
        func row(of index: Int) -> Int {
            guard let before = open.last(where: { $0.index < index }) else { return firstRow + index }
            return firstRow + before.row + before.branch.size + index - before.index
        }
    }

    let open: Set<String>
    let forced: Set<String> = []
    let found: [String: [Range<Int>]] = [:]
    let count: Int
    private let source: any PantrixTreeSource
    private let knowledge: Knowledge
    private let top: Branch
    private var branches: [String: Branch] = [:]
    private var rows: [Int: TreeRowAt] = [:]

    init(_ source: any PantrixTreeSource, expanded: Set<String>, knowledge: Knowledge) {
        open = expanded
        self.source = source
        self.knowledge = knowledge
        var waiting = expanded
        var branches: [String: Branch] = [:]
        func lay(_ node: PantrixTreeNode?, depth: Int, firstRow: Int, parentKey: String?) -> Branch {
            let branch = Branch(
                node: node,
                depth: depth,
                count: max(0, source.childCount(of: node)),
                firstRow: firstRow,
                parentKey: parentKey
            )
            if let node { branches[node.key] = branch }
            guard branch.count > 0, !waiting.isEmpty else { return branch }
            let here = waiting.compactMap { key in knowledge.find(key, under: node, in: source).map { (key, $0) } }
                .filter { $0.1 < branch.count }.sorted { $0.1 < $1.1 }
            here.forEach { waiting.remove($0.0) }
            var under = 0
            for (_, index) in here {
                let child = source.child(of: node, at: index)
                let opened = lay(child, depth: depth + 1, firstRow: firstRow + index + under + 1, parentKey: node?.key)
                branch.open.append((index, index + under, opened))
                under += opened.size
            }
            branch.size = branch.count + under
            return branch
        }
        top = lay(nil, depth: 0, firstRow: 0, parentKey: nil)
        count = top.size
        self.branches = branches
    }

    var typedReach: Int { min(count, 2000) }

    func row(at index: Int) -> TreeRowAt {
        if let row = rows[index] { return row }
        if rows.count > 512 { rows.removeAll(keepingCapacity: true) }
        let row = find(index, in: top)
        rows[index] = row
        return row
    }

    /// The row at an index, found by going down the open branches it stands in.
    private func find(_ index: Int, in branch: Branch) -> TreeRowAt {
        let at = index - branch.firstRow
        // The last open child at the row or over it, found by halves: a branch may have thousands of them open.
        var (low, high) = (0, branch.open.count)
        while low < high {
            let middle = (low + high) / 2
            if branch.open[middle].row <= at { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return child(at, of: branch) }
        let last = branch.open[low - 1]
        if at == last.row, let node = last.branch.node {
            return TreeRowAt(node, depth: branch.depth, parent: branch.node)
        }
        if at <= last.row + last.branch.size { return find(index, in: last.branch) }
        return child(last.index + at - last.row - last.branch.size, of: branch)
    }

    private func child(_ index: Int, of branch: Branch) -> TreeRowAt {
        let node = source.child(of: branch.node, at: index)
        knowledge.met(node.key, under: branch.node?.key, at: index)
        return TreeRowAt(node, depth: branch.depth, parent: branch.node)
    }

    func index(of key: String) -> Int? {
        if let branch = branches[key] { return branch.firstRow - 1 }
        if knowledge.place(of: key) == nil {
            for branch in [top] + branches.values where knowledge.find(key, under: branch.node, in: source) != nil {
                break
            }
        }
        guard let place = knowledge.place(of: key),
            let branch = place.parent.map({ branches[$0] }) ?? top, place.index < branch.count
        else { return nil }
        return branch.row(of: place.index)
    }

    func parentKey(of key: String) -> String? { branches[key]?.parentKey ?? knowledge.place(of: key)?.parent }
    func childCount(of node: PantrixTreeNode) -> Int { max(0, source.childCount(of: node)) }

    func firstChild(of node: PantrixTreeNode) -> PantrixTreeNode? {
        childCount(of: node) > 0 ? source.child(of: node, at: 0) : nil
    }

    func beside(_ row: TreeRowAt) -> [PantrixTreeNode] {
        (0..<max(0, source.childCount(of: row.parent))).map { source.child(of: row.parent, at: $0) }
    }

    func firstShown(of keys: Set<String>) -> String? {
        keys.compactMap(index(of:)).min().map { row(at: $0).node.key }
    }
}

/// The shape of a source's tree, laid out again only where the source or the open branches have changed.
final class SourcedShapeKept {
    private var source: (any PantrixTreeSource)?
    private var expanded: Set<String> = []
    private var knowledge = SourcedTreeShape.Knowledge()
    private var shape: SourcedTreeShape?

    func shape(_ next: some PantrixTreeSource, expanded: Set<String>) -> SourcedTreeShape {
        func isSame(_ kept: (any PantrixTreeSource)?) -> Bool { type(of: next).isSame(kept, next) }
        let isKept = isSame(source)
        if let shape, isKept, expanded == self.expanded { return shape }
        if !isKept { knowledge = SourcedTreeShape.Knowledge() }
        let made = SourcedTreeShape(next, expanded: expanded, knowledge: knowledge)
        (source, self.expanded, shape) = (next, expanded, made)
        return made
    }
}

extension PantrixTreeSource {
    fileprivate static func isSame(_ kept: (any PantrixTreeSource)?, _ next: Self) -> Bool { (kept as? Self) == next }
}
