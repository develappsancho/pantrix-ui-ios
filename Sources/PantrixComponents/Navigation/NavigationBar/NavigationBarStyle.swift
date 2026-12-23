import PantrixFoundation
import SwiftUI

/// `PantrixNavigationBar`'s geometry, and how it marks the destination that is shown.
public struct PantrixNavigationBarStyle: PantrixStyleKey {
    /// How tall the bar is, over the home indicator.
    public var height: CGFloat?
    /// How wide the pill behind an icon is.
    public var indicatorWidth: CGFloat?
    /// How tall the pill is.
    public var indicatorHeight: CGFloat?
    /// The size of a destination's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between the pill and the label.
    public var labelGap: CGFloat?
    /// What marks the destination that is shown.
    public var indicator: PantrixNavigationIndicator?
    /// Whether a hairline parts the bar from what is over it.
    public var divider: Bool?
    /// How wide the pill is in a bar that stands upright.
    public var uprightIndicatorWidth: CGFloat?
    /// How long the line under a label is, where that is the mark: 24 points unless given.
    public var underlineWidth: CGFloat?
    /// How thick that line is: 3 points unless given.
    public var underlineThickness: CGFloat?

    /// A style that sets what it is given of `height`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`,
    /// `indicator`, `divider`, `uprightIndicatorWidth`, `underlineWidth` and `underlineThickness`.
    public init(
        height: CGFloat? = nil,
        indicatorWidth: CGFloat? = nil,
        indicatorHeight: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        labelGap: CGFloat? = nil,
        indicator: PantrixNavigationIndicator? = nil,
        divider: Bool? = nil,
        uprightIndicatorWidth: CGFloat? = nil,
        underlineWidth: CGFloat? = nil,
        underlineThickness: CGFloat? = nil
    ) {
        self.height = height
        self.indicatorWidth = indicatorWidth
        self.indicatorHeight = indicatorHeight
        self.iconSize = iconSize
        self.labelGap = labelGap
        self.indicator = indicator
        self.divider = divider
        self.uprightIndicatorWidth = uprightIndicatorWidth
        self.underlineWidth = underlineWidth
        self.underlineThickness = underlineThickness
    }

    public static let name = "navigationBar"

    public static let preset = PantrixNavigationBarStyle(
        height: 64,
        indicatorWidth: 56,
        indicatorHeight: 28,
        iconSize: .large,
        labelGap: 4,
        indicator: .pill,
        divider: true,
        uprightIndicatorWidth: 40
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixNavigationBarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixNavigationBarStyle(
            height: overrides.dimension("navigationBar.height"),
            indicatorWidth: overrides.dimension("navigationBar.indicatorWidth"),
            indicatorHeight: overrides.dimension("navigationBar.indicatorHeight"),
            iconSize: overrides.iconSize("navigationBar.iconSize"),
            labelGap: overrides.dimension("navigationBar.labelGap"),
            divider: overrides.flag("navigationBar.divider"),
            uprightIndicatorWidth: overrides.dimension("navigationBar.uprightIndicatorWidth")
        )
    }

    public func merged(with other: PantrixNavigationBarStyle?) -> PantrixNavigationBarStyle {
        PantrixNavigationBarStyle(
            height: other?.height ?? height,
            indicatorWidth: other?.indicatorWidth ?? indicatorWidth,
            indicatorHeight: other?.indicatorHeight ?? indicatorHeight,
            iconSize: other?.iconSize ?? iconSize,
            labelGap: other?.labelGap ?? labelGap,
            indicator: other?.indicator ?? indicator,
            divider: other?.divider ?? divider,
            uprightIndicatorWidth: other?.uprightIndicatorWidth ?? uprightIndicatorWidth,
            underlineWidth: other?.underlineWidth ?? underlineWidth,
            underlineThickness: other?.underlineThickness ?? underlineThickness
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixNavigationBarStyle {
        var style = self
        style.height = height.scaled(by: scale)
        style.labelGap = labelGap.scaled(by: scale)
        return style
    }
}
