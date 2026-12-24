/// Where a `PantrixLazyTreeView` takes its nodes from as it shows them, for a tree too large to be given as a list: a
/// document of a hundred thousand values, a disk's folders.
///
/// The tree asks how many nodes stand under each open branch, and for a node only as its row is about to be shown.
///
/// ```swift
/// struct ValuesSource: PantrixTreeSource {
///     let document: Value
///
///     func childCount(of parent: PantrixTreeNode?) -> Int { value(of: parent).children.count }
///     func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode { node(value(of: parent), index) }
/// }
/// ```
///
/// A source says the same of a node every time it is asked. What changes is given to the tree as another source, one
/// that is not equal to this one. A node's own `children` are not read: its `hasChildren` says that it is a branch.
public protocol PantrixTreeSource: Equatable {
    /// How many nodes stand under a node, or at the top.
    ///
    /// - Parameter parent: The node, or nil for the top.
    func childCount(of parent: PantrixTreeNode?) -> Int

    /// One of the nodes under a node, or at the top.
    ///
    /// - Parameters:
    ///   - parent: The node, or nil for the top.
    ///   - index: Its place among them, from nought and under `childCount(of:)`.
    func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode

    /// Where a node stands among those under another, or at the top, or nil where it is none of them.
    ///
    /// The tree asks it of a key it has not shown yet: a branch opened in `expanded`, or a row that is to be brought
    /// into view. Unless a source answers it from the key, as `$[2048]` says its index, the nodes are walked one by
    /// one.
    ///
    /// - Parameters:
    ///   - key: The node's key.
    ///   - parent: The node it is looked for under, or nil for the top.
    func index(of key: String, under parent: PantrixTreeNode?) -> Int?
}

extension PantrixTreeSource {
    /// Where a node stands among those under another: found by walking them one by one.
    ///
    /// - Parameters:
    ///   - key: The node's key.
    ///   - parent: The node it is looked for under, or nil for the top.
    public func index(of key: String, under parent: PantrixTreeNode?) -> Int? {
        (0..<childCount(of: parent)).first { child(of: parent, at: $0).key == key }
    }
}
