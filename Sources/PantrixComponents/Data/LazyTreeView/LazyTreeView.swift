import PantrixFoundation
import SwiftUI

/// A hierarchy of many rows that scrolls in a room of its own: a document's values, a project's files, an outline of
/// thousands of headings. Only the rows in view are made.
///
/// It is the `PantrixTreeView`'s sibling, of the same rows: what is open and what is chosen are the caller's, a press
/// chooses, checks, or opens and closes as the `selection` has it, a `filter` shows what holds it, and the keys walk
/// it. A tree of a few dozen rows that stands in a page that scrolls is a `PantrixTreeView`.
///
/// The tree is as tall as its open rows, up to the room it is given: it is given a height of its own in a column that
/// scrolls. Its `state` brings a row into view.
///
/// ```swift
/// PantrixLazyTreeView(
///     nodes: document,
///     expanded: $open,
///     state: tree,
///     selection: .single,
///     selected: $chosen,
///     tagKey: "document"
/// )
/// ```
public struct PantrixLazyTreeView<Trailing: View>: View {
    private let tree: Tree
    @Kept private var options: TreeOptions
    private let given: PantrixTreeViewState?
    @State private var own = PantrixTreeViewState()

    private enum Tree {
        case nodes([PantrixTreeNode], filter: String)
        case source(any PantrixTreeSource)
    }

    /// - Parameters:
    ///   - nodes: The nodes at the top of the tree. No two nodes of the tree have one key.
    ///   - expanded: The keys of the branches that are open.
    ///   - state: Brings a row into view, for a screen that does.
    ///   - selection: How rows are chosen: not at all, one at a time, or by checkboxes.
    ///   - selected: The keys of the chosen rows, or of every node that is checked. With nil no row is chosen, and a
    ///     press on a row opens its branch or closes it.
    ///   - loading: The keys of the branches whose children are being loaded.
    ///   - filter: What the rows' labels are to hold for the rows to be shown, or nothing for all of them.
    ///   - guides: Whether a faint line runs down from each open branch's twisty along what it holds.
    ///   - style: This tree's own changes to the theme's `PantrixTreeViewStyle`.
    ///   - colors: The tree's own colours, in place of the theme's.
    ///   - tagKey: The tree's automation key: it is `LazyTreeView_<tagKey>`, and a row in it `Node_<key>`, with its
    ///     action `Action_<key>`.
    ///   - rowAction: What the row of a node does besides being chosen, or nil for a row that does nothing more.
    ///   - trailing: What stands at a row's end for its node, after the node's own trailing text. It is read with the
    ///     row, and takes no press of its own.
    public init(
        nodes: [PantrixTreeNode],
        expanded: Binding<Set<String>>,
        state: PantrixTreeViewState? = nil,
        selection: PantrixTreeSelection = .none,
        selected: Binding<Set<String>>? = nil,
        loading: Set<String> = [],
        filter: String = "",
        guides: Bool = false,
        style: PantrixTreeViewStyle? = nil,
        colors: PantrixTreeViewColors? = nil,
        tagKey: String? = nil,
        rowAction: ((_ node: PantrixTreeNode) -> PantrixTreeRowAction?)? = nil,
        @ViewBuilder trailing: @escaping (_ node: PantrixTreeNode) -> Trailing = emptySlot
    ) {
        tree = .nodes(nodes, filter: filter)
        given = state
        options = TreeOptions(
            component: "LazyTreeView",
            expanded: expanded,
            selection: selection,
            selected: selected,
            loading: loading,
            guides: guides,
            style: style,
            colors: colors,
            tagKey: tagKey,
            rowAction: rowAction,
            trailing: Trailing.self == EmptyView.self ? nil : { AnyView(trailing($0)) }
        )
    }

    /// Makes a tree that takes its nodes from a source as it shows them, for one too large to be given as a list.
    ///
    /// It has no filter, and it chooses its rows one at a time or not at all: both would read every node.
    ///
    /// - Parameters:
    ///   - source: What the tree takes its nodes from. One that is not equal to the last is a tree laid out afresh.
    ///   - expanded: The keys of the branches that are open.
    ///   - state: Brings a row into view, for a screen that does.
    ///   - selection: How rows are chosen: not at all, or one at a time. Checkboxes would read every node, and are
    ///     refused.
    ///   - selected: The keys of the chosen rows.
    ///   - loading: The keys of the branches whose children are being loaded.
    ///   - guides: Whether a faint line runs down from each open branch's twisty along what it holds.
    ///   - style: This tree's own changes to the theme's `PantrixTreeViewStyle`.
    ///   - colors: The tree's own colours, in place of the theme's.
    ///   - tagKey: The tree's automation key, as in a tree of nodes.
    ///   - rowAction: What the row of a node does besides being chosen.
    ///   - trailing: What stands at a row's end for its node.
    public init(
        source: some PantrixTreeSource,
        expanded: Binding<Set<String>>,
        state: PantrixTreeViewState? = nil,
        selection: PantrixTreeSelection = .none,
        selected: Binding<Set<String>>? = nil,
        loading: Set<String> = [],
        guides: Bool = false,
        style: PantrixTreeViewStyle? = nil,
        colors: PantrixTreeViewColors? = nil,
        tagKey: String? = nil,
        rowAction: ((_ node: PantrixTreeNode) -> PantrixTreeRowAction?)? = nil,
        @ViewBuilder trailing: @escaping (_ node: PantrixTreeNode) -> Trailing = emptySlot
    ) {
        precondition(
            selection != .checkbox,
            "A tree of a source has no checkboxes: one says what stands under a branch"
        )
        tree = .source(source)
        given = state
        options = TreeOptions(
            component: "LazyTreeView",
            expanded: expanded,
            selection: selection,
            selected: selected,
            loading: loading,
            guides: guides,
            style: style,
            colors: colors,
            tagKey: tagKey,
            rowAction: rowAction,
            trailing: Trailing.self == EmptyView.self ? nil : { AnyView(trailing($0)) }
        )
    }

    public var body: some View {
        switch tree {
        case .nodes(let nodes, let filter):
            NodeTree(nodes: nodes, filter: filter, options: options, state: given ?? own)
        case .source(let source): SourcedTree(source: source, options: options, state: given ?? own)
        }
    }
}

private struct SourcedTree: View {
    let source: any PantrixTreeSource
    @Kept var options: TreeOptions
    let state: PantrixTreeViewState
    @State private var kept = SourcedShapeKept()

    var body: some View {
        TreeCore(
            shape: kept.shape(source, expanded: options.expanded.wrappedValue),
            options: options,
            nodes: [],
            state: state,
            // A source opens nothing by a filter, so the reader closes nothing of what one opened.
            closed: .constant([])
        )
    }
}
