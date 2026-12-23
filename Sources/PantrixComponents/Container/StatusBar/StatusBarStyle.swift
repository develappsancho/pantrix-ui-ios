import PantrixFoundation
import SwiftUI

/// `PantrixStatusBar`'s geometry: how tall the bar is, the room at its two ends and the room between two items.
public struct PantrixStatusBarStyle: PantrixStyleKey {
    /// How tall the bar is, under its line.
    public var height: CGFloat?
    /// The room at the bar's leading and trailing edges.
    public var horizontalPadding: CGFloat?
    /// The room between two items. A button that is narrower than a finger needs is pressed in half of it on either
    /// side.
    public var gap: CGFloat?

    /// A style that sets what it is given of `height`, `horizontalPadding` and `gap`.
    public init(height: CGFloat? = nil, horizontalPadding: CGFloat? = nil, gap: CGFloat? = nil) {
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.gap = gap
    }

    public static let name = "statusBar"

    public static let preset = PantrixStatusBarStyle(height: 32, horizontalPadding: 12, gap: 16)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixStatusBarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixStatusBarStyle(
            height: overrides.dimension("statusBar.height"),
            horizontalPadding: overrides.dimension("statusBar.horizontalPadding"),
            gap: overrides.dimension("statusBar.gap")
        )
    }

    public func merged(with other: PantrixStatusBarStyle?) -> PantrixStatusBarStyle {
        PantrixStatusBarStyle(
            height: other?.height ?? height,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            gap: other?.gap ?? gap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixStatusBarStyle {
        PantrixStatusBarStyle(
            height: height.scaled(by: scale),
            horizontalPadding: horizontalPadding.scaled(by: scale),
            gap: gap.scaled(by: scale)
        )
    }
}

/// A `PantrixStatusBar`'s own colours, where they are not the theme's.
public struct PantrixStatusBarColors: Hashable, Sendable {
    /// The bar's fill: the theme's `background`, a step from the `surface` of the panes over it.
    public var container: Color?
    /// The line over the bar: the theme's `divider`.
    public var line: Color?
    /// Its words, a button's among them: the theme's `textSecondary`.
    public var content: Color?
    /// The words of a button that is selected: the theme's `primary` colour.
    public var selected: Color?

    /// Colours that set what they are given of `container`, `line`, `content` and `selected`.
    public init(container: Color? = nil, line: Color? = nil, content: Color? = nil, selected: Color? = nil) {
        self.container = container
        self.line = line
        self.content = content
        self.selected = selected
    }
}
