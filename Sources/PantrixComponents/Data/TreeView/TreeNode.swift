import PantrixFoundation
import SwiftUI

/// How the rows of a `PantrixTreeView` and a `PantrixLazyTreeView` are chosen.
public enum PantrixTreeSelection: CaseIterable, Hashable, Sendable {
    /// None is chosen: a press on a row opens its branch or closes it.
    case none
    /// One row at a time: a press chooses it and lets go of the one chosen before.
    case single
    /// Any number of rows, each by a checkbox: a branch checks everything under it, and shows a dash where only some of
    /// what is under it is checked.
    case checkbox
}

/// One node of a `PantrixTreeView` or a `PantrixLazyTreeView`, and the nodes under it.
///
/// ```swift
/// PantrixTreeNode(
///     key: "src",
///     label: "src",
///     children: [PantrixTreeNode(key: "src/main.swift", label: "main.swift", trailing: "4 KB")],
///     icon: .folder
/// )
/// ```
public struct PantrixTreeNode: Hashable, Sendable {
    /// What tells this node from every other one in the tree: what the tree's `expanded` and `selected` hold for it. It
    /// is the same in every language, and no two nodes of a tree have one key.
    public let key: String
    /// What the row says, and the node's name for a screen reader.
    public let label: String
    /// The nodes under this one, in the order they are shown.
    public let children: [PantrixTreeNode]
    /// What stands before the label, or nil for nothing: a folder, a file's kind.
    public let icon: PantrixVector?
    /// A short text at the row's end, or nil for none: how many things the node holds, how large a file is.
    public let trailing: String?
    /// Whether the node can be chosen or checked. The branch of one that cannot still opens and closes.
    public let enabled: Bool
    /// Whether the node is a branch, even while `children` is still empty, for a tree that loads a level when it is
    /// opened.
    public let hasChildren: Bool
    /// `label` in styles of its own, or nil to draw it as it is: the colours of a document's syntax, a part in bold.
    public let styledLabel: AttributedString?
    /// How many children a branch whose children are still to come will have, where the node knows it.
    public let childCount: Int?
    /// The row's automation key, where it is to be another than `key`.
    public let tagKey: String?

    /// - Parameters:
    ///   - key: What tells this node from every other one in the tree. No two nodes of a tree have one key.
    ///   - label: What the row says, and the node's name for a screen reader.
    ///   - children: The nodes under this one, in the order they are shown.
    ///   - icon: What stands before the label: a folder, a file's kind. A screen reader passes over it.
    ///   - trailing: A short text at the row's end. It is read with the label.
    ///   - enabled: Whether the node can be chosen or checked.
    ///   - hasChildren: Whether the node is a branch: it is one that has children unless told. One that is told so
    ///     while `children` is empty is loaded once it is opened.
    ///   - styledLabel: `label` in styles of its own: its text and nothing else, so that what a filter finds is marked
    ///     over them. The chosen row and one that cannot be chosen keep its styles but its colours.
    ///   - childCount: How many children a branch whose children are still to come will have: what a screen reader is
    ///     told of the closed row.
    ///   - tagKey: The row's automation key, where it is to be another than `key`: the row is `Node_<tagKey>`, inside
    ///     the tag of a tree that has a key.
    public init(
        key: String,
        label: String,
        children: [PantrixTreeNode] = [],
        icon: PantrixVector? = nil,
        trailing: String? = nil,
        enabled: Bool = true,
        hasChildren: Bool? = nil,
        styledLabel: AttributedString? = nil,
        childCount: Int? = nil,
        tagKey: String? = nil
    ) {
        precondition(
            styledLabel.map { String($0.characters) == label } ?? true,
            "A node's styled label is its label in styles, and '\(label)' has another text"
        )
        precondition(childCount ?? 0 >= 0, "A node has no fewer children than none: \(childCount ?? 0)")
        self.key = key
        self.label = label
        self.children = children
        self.icon = icon
        self.trailing = trailing
        self.enabled = enabled
        self.hasChildren = hasChildren ?? !children.isEmpty
        self.styledLabel = styledLabel
        self.childCount = childCount
        self.tagKey = tagKey
    }

    /// The end of the tags of what belongs to the node's row.
    var tagPart: String { tagKey ?? key }
}

/// What a row of a tree does besides being chosen, for the node it is given: open the link a value holds, show a file
/// in its folder.
///
/// The tree draws it as an icon button at the row's end. A press on it does not choose the row, `⇧↩` on the row runs it
/// from a keyboard, and a screen reader is offered it among the row's actions.
public struct PantrixTreeRowAction {
    /// What the button shows.
    public let icon: PantrixVector
    /// What the action is called: what a screen reader offers on the row.
    public let label: String
    /// What the action does.
    public let action: @MainActor () -> Void

    /// - Parameters:
    ///   - icon: What the button shows.
    ///   - label: What the action is called: what a screen reader offers on the row.
    ///   - action: What the action does.
    public init(_ icon: PantrixVector, label: String, action: @escaping @MainActor () -> Void) {
        self.icon = icon
        self.label = label
        self.action = action
    }
}
