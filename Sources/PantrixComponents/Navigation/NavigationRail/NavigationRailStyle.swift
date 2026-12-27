import PantrixFoundation
import SwiftUI

/// `PantrixNavigationRail`'s geometry, and how it marks the destination that is shown.
public struct PantrixNavigationRailStyle: PantrixStyleKey {
    /// How wide the rail is.
    public var width: CGFloat?
    /// How wide the pill behind an icon is, and the least it is wide where it goes round the label too.
    public var indicatorWidth: CGFloat?
    /// How tall the pill is, and the least it is tall where it goes round the label too.
    public var indicatorHeight: CGFloat?
    /// The size of a destination's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between the pill and the label.
    public var labelGap: CGFloat?
    /// The least a destination is tall.
    public var itemMinHeight: CGFloat?
    /// The room between two destinations.
    public var itemSpacing: CGFloat?
    /// The room between the header and the first destination.
    public var headerGap: CGFloat?
    /// The room above what the rail holds and below it.
    public var verticalPadding: CGFloat?
    /// What marks the destination that is shown.
    public var indicator: PantrixNavigationIndicator?
    /// Whether a hairline parts the rail from what is beside it.
    public var divider: Bool?
    /// The pill's shape: fully round unless given.
    public var indicatorShape: PantrixShapeSpec?
    /// Whether the pill goes round the icon and the label, and not behind the icon alone. The label is then drawn in
    /// the colour of the icon on the pill.
    public var indicatorHoldsLabel: Bool?

    /// A style that sets what it is given of `width`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`,
    /// `itemMinHeight`, `itemSpacing`, `headerGap`, `verticalPadding`, `indicator`, `divider`, `indicatorShape` and
    /// `indicatorHoldsLabel`.
    public init(
        width: CGFloat? = nil,
        indicatorWidth: CGFloat? = nil,
        indicatorHeight: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        labelGap: CGFloat? = nil,
        itemMinHeight: CGFloat? = nil,
        itemSpacing: CGFloat? = nil,
        headerGap: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        indicator: PantrixNavigationIndicator? = nil,
        divider: Bool? = nil,
        indicatorShape: PantrixShapeSpec? = nil,
        indicatorHoldsLabel: Bool? = nil
    ) {
        self.width = width
        self.indicatorWidth = indicatorWidth
        self.indicatorHeight = indicatorHeight
        self.iconSize = iconSize
        self.labelGap = labelGap
        self.itemMinHeight = itemMinHeight
        self.itemSpacing = itemSpacing
        self.headerGap = headerGap
        self.verticalPadding = verticalPadding
        self.indicator = indicator
        self.divider = divider
        self.indicatorShape = indicatorShape
        self.indicatorHoldsLabel = indicatorHoldsLabel
    }

    public static let name = "navigationRail"

    public static let preset = PantrixNavigationRailStyle(
        width: 80,
        indicatorWidth: 56,
        indicatorHeight: 28,
        iconSize: .large,
        labelGap: 4,
        itemMinHeight: 56,
        itemSpacing: 4,
        headerGap: 8,
        verticalPadding: 8,
        indicator: .pill,
        divider: true,
        indicatorShape: .full,
        indicatorHoldsLabel: false
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixNavigationRailStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixNavigationRailStyle(
            width: overrides.dimension("navigationRail.width"),
            indicatorWidth: overrides.dimension("navigationRail.indicatorWidth"),
            indicatorHeight: overrides.dimension("navigationRail.indicatorHeight"),
            iconSize: overrides.iconSize("navigationRail.iconSize"),
            labelGap: overrides.dimension("navigationRail.labelGap"),
            itemMinHeight: overrides.dimension("navigationRail.itemMinHeight"),
            itemSpacing: overrides.dimension("navigationRail.itemSpacing"),
            headerGap: overrides.dimension("navigationRail.headerGap"),
            verticalPadding: overrides.dimension("navigationRail.verticalPadding"),
            divider: overrides.flag("navigationRail.divider")
        )
    }

    public func merged(with other: PantrixNavigationRailStyle?) -> PantrixNavigationRailStyle {
        PantrixNavigationRailStyle(
            width: other?.width ?? width,
            indicatorWidth: other?.indicatorWidth ?? indicatorWidth,
            indicatorHeight: other?.indicatorHeight ?? indicatorHeight,
            iconSize: other?.iconSize ?? iconSize,
            labelGap: other?.labelGap ?? labelGap,
            itemMinHeight: other?.itemMinHeight ?? itemMinHeight,
            itemSpacing: other?.itemSpacing ?? itemSpacing,
            headerGap: other?.headerGap ?? headerGap,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            indicator: other?.indicator ?? indicator,
            divider: other?.divider ?? divider,
            indicatorShape: other?.indicatorShape ?? indicatorShape,
            indicatorHoldsLabel: other?.indicatorHoldsLabel ?? indicatorHoldsLabel
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixNavigationRailStyle {
        var style = self
        style.width = width.scaled(by: scale)
        style.labelGap = labelGap.scaled(by: scale)
        style.itemMinHeight = itemMinHeight.scaled(by: scale)
        style.itemSpacing = itemSpacing.scaled(by: scale)
        style.headerGap = headerGap.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        return style
    }
}
