import PantrixFoundation
import SwiftUI

/// A hierarchy whose branches open and close: folders and files, categories, a document's headings.
///
/// Which branches are open and which rows are chosen are the caller's state, by the nodes' keys. With `.none` a press
/// on a row opens its branch or closes it. With `.single` a press chooses the row, and with `.checkbox` it checks the
/// row's checkbox, and a branch's checks everything under it; the twisty at the row's start is then a press of its own.
///
/// A node whose `hasChildren` is true and whose `children` are still empty is loaded once it is opened: while its key
/// is in `loading`, a spinner stands in its twisty's place. While `filter` holds more than spaces the tree shows the
/// nodes whose labels hold it, with the letters marked, and the branches they stand in.
///
/// An attached keyboard walks the tree as one stop: the arrows go from row to row and open and close branches, a letter
/// goes to the next row that starts with it, `*` opens every branch beside the row, Home and End go to the first row
/// and the last, Return or the space bar presses the row and `⇧↩` runs its action.
///
/// The tree is as tall as its open rows and stands in a page that scrolls. One of many thousands of open rows is a
/// `PantrixLazyTreeView`.
///
/// ```swift
/// PantrixTreeView(nodes: files, expanded: $open, selection: .single, selected: $chosen, tagKey: "files")
/// ```
public struct PantrixTreeView<Trailing: View>: View {
    private let nodes: [PantrixTreeNode]
    private let filter: String
    @Kept private var options: TreeOptions

    /// - Parameters:
    ///   - nodes: The nodes at the top of the tree. No two nodes of the tree have one key.
    ///   - expanded: The keys of the branches that are open.
    ///   - selection: How rows are chosen: not at all, one at a time, or by checkboxes.
    ///   - selected: The keys of the chosen rows, or of every node that is checked. With nil no row is chosen, and a
    ///     press on a row opens its branch or closes it.
    ///   - loading: The keys of the branches whose children are being loaded.
    ///   - filter: What the rows' labels are to hold for the rows to be shown, or nothing for all of them.
    ///   - guides: Whether a faint line runs down from each open branch's twisty along what it holds.
    ///   - style: This tree's own changes to the theme's `PantrixTreeViewStyle`.
    ///   - colors: The tree's own colours, in place of the theme's.
    ///   - tagKey: The tree's automation key: it is `TreeView_<tagKey>`, and a row in it `Node_<key>`, with its action
    ///     `Action_<key>`.
    ///   - rowAction: What the row of a node does besides being chosen, or nil for a row that does nothing more.
    ///   - trailing: What stands at a row's end for its node, after the node's own trailing text: a badge, a mark of a
    ///     value's kind. It is read with the row, and takes no press of its own.
    public init(
        nodes: [PantrixTreeNode],
        expanded: Binding<Set<String>>,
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
        self.nodes = nodes
        self.filter = filter
        options = TreeOptions(
            component: "TreeView",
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

    public var body: some View { NodeTree(nodes: nodes, filter: filter, options: options, state: nil) }
}
