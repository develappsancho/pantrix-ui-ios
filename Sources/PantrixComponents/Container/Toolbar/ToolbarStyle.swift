import PantrixFoundation
import SwiftUI

/// `PantrixToolbar`'s geometry: the room between two of its items, and how tall a line between two groups is.
public struct PantrixToolbarStyle: PantrixStyleKey {
    /// The room between two items, and between the last item and the "…".
    public var gap: CGFloat?
    /// How tall a line between two groups is.
    public var dividerHeight: CGFloat?

    /// A style that sets what it is given of `gap` and `dividerHeight`.
    public init(gap: CGFloat? = nil, dividerHeight: CGFloat? = nil) {
        self.gap = gap
        self.dividerHeight = dividerHeight
    }

    public static let name = "toolbar"

    public static let preset = PantrixToolbarStyle(gap: 4, dividerHeight: 28)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixToolbarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixToolbarStyle(
            gap: overrides.dimension("toolbar.gap"),
            dividerHeight: overrides.dimension("toolbar.dividerHeight")
        )
    }

    public func merged(with other: PantrixToolbarStyle?) -> PantrixToolbarStyle {
        PantrixToolbarStyle(gap: other?.gap ?? gap, dividerHeight: other?.dividerHeight ?? dividerHeight)
    }

    public func scaled(by scale: CGFloat) -> PantrixToolbarStyle {
        PantrixToolbarStyle(gap: gap.scaled(by: scale), dividerHeight: dividerHeight.scaled(by: scale))
    }
}

/// A `PantrixToolbar`'s own colours, where they are not the theme's. The bar has no fill of its own, and its buttons
/// are drawn in their variants' colours.
public struct PantrixToolbarColors: Hashable, Sendable {
    /// The line between two groups: the theme's `divider`.
    public var divider: Color?

    /// Colours that set `divider`.
    public init(divider: Color? = nil) { self.divider = divider }
}
