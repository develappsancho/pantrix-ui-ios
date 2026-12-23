import SwiftUI

/// What a `PantrixListDetailScaffold` shows: which item of the list is open, whether its extra pane is shown, and how
/// wide the list was dragged.
@Observable
@MainActor
public final class PantrixListDetailState {
    /// The key of the item that is open in the detail pane, or nil while none is.
    public private(set) var selectedKey: String?
    /// Whether the extra pane is shown, the one beside the detail.
    public private(set) var isExtraVisible = false
    /// How wide the list was made by its handle, or nil while it is as wide as the scaffold's style says. An app that
    /// remembers a person's width sets it.
    public var listWidth: CGFloat?

    /// - Parameter initialSelectedKey: The item that is open at first, or nil for none.
    public init(initialSelectedKey: String? = nil) { selectedKey = initialSelectedKey }

    /// Opens an item in the detail pane: in one pane at a time the detail takes the list's place.
    ///
    /// - Parameter key: The item's key.
    public func select(_ key: String) { selectedKey = key }

    /// Goes back to the list: closes the detail and the extra pane, and no item is open.
    public func back() {
        isExtraVisible = false
        selectedKey = nil
    }

    /// Shows the extra pane: beside the detail where there is room for three panes, in a side sheet elsewhere.
    public func showExtra() { isExtraVisible = true }

    /// Hides the extra pane.
    public func hideExtra() { isExtraVisible = false }
}
