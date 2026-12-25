import PantrixFoundation
import SwiftUI

/// A row of a `PantrixSidebar`: a destination, or a section that opens its own destinations.
public struct PantrixSidebarItem: Hashable, Sendable, Identifiable {
    /// What names the row, the same in every language and one to a sidebar.
    public let key: String
    /// The row's name.
    public let label: String
    /// Its icon, or nil for none. A rail stands the name's first letter in its place.
    public let icon: PantrixVector?
    /// The destinations a section opens. A row with none is a destination itself.
    public let children: [PantrixSidebarItem]
    /// A word at the row's end in a section's own card or column: how many there are.
    public let detail: String?
    /// Whether the row can be pressed.
    public let enabled: Bool
    /// A count or a dot at the row's end, or nil for none.
    public let badge: PantrixItemBadge?
    /// The row's automation key, where it is not `key`: a destination is `Item_<tagKey>` and a section
    /// `Section_<tagKey>`, inside the tag of a sidebar that has a key.
    public let tagKey: String?

    /// The row's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: What names the row.
    ///   - label: The row's name.
    ///   - icon: Its icon, or nil for none.
    ///   - children: The destinations a section opens.
    ///   - detail: A word at the row's end in a section's own card or column.
    ///   - enabled: Whether the row can be pressed.
    ///   - badge: A count or a dot at the row's end, or nil for none.
    ///   - tagKey: The row's automation key, where it is not `key`.
    public init(
        key: String,
        label: String,
        icon: PantrixVector? = nil,
        children: [PantrixSidebarItem] = [],
        detail: String? = nil,
        enabled: Bool = true,
        badge: PantrixItemBadge? = nil,
        tagKey: String? = nil
    ) {
        self.key = key
        self.label = label
        self.icon = icon
        self.children = children
        self.detail = detail
        self.enabled = enabled
        self.badge = badge
        self.tagKey = tagKey
    }
}

/// Rows of a `PantrixSidebar` that belong together, under a title or past a line.
public struct PantrixSidebarGroup: Hashable, Sendable {
    /// The rows, in order.
    public let items: [PantrixSidebarItem]
    /// What the group is called, or nil for a line in its place.
    public let title: String?

    /// - Parameters:
    ///   - items: The rows, in order.
    ///   - title: What the group is called, or nil for a line in its place.
    public init(items: [PantrixSidebarItem], title: String? = nil) {
        self.items = items
        self.title = title
    }

    /// Makes a group with no title.
    ///
    /// - Parameter items: The rows, in order.
    public init(_ items: PantrixSidebarItem...) { self.init(items: items) }
}

extension [PantrixSidebarGroup] {
    /// The section that holds a destination, or nil for one that is in none.
    func section(of key: String?) -> PantrixSidebarItem? {
        lazy.flatMap(\.items).first { section in section.children.contains { $0.key == key } }
    }

    /// The keys of the rows a keyboard walks in a sidebar, in the order they stand: a section's destinations after it
    /// while it is open in the column, and the rows that stay in view after the rest.
    ///
    /// - Parameters:
    ///   - expanded: The sections that are open.
    ///   - pinned: The rows that stay in view.
    ///   - isRail: Whether the sidebar is a rail, which has no destinations of a section's.
    func walked(expanded: Set<String>, pinned: [PantrixSidebarItem], isRail: Bool) -> [String] {
        let rows = flatMap(\.items).flatMap { item in
            isRail || !expanded.contains(item.key) ? [item] : [item] + item.children
        }
        return (rows + pinned).walked
    }
}

extension [PantrixSidebarItem] {
    /// The keys of those that can be pressed.
    var walked: [String] { filter(\.enabled).map(\.key) }
}
