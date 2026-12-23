import PantrixFoundation
import SwiftUI

/// What stands between two pages of a `PantrixBreadcrumb`.
public enum PantrixBreadcrumbSeparator: CaseIterable, Hashable, Sendable {
    /// A chevron that points on.
    case chevron
    /// A slash.
    case slash
}

/// `PantrixBreadcrumb`'s geometry.
public struct PantrixBreadcrumbStyle: PantrixStyleKey {
    /// The room between a page and the mark beside it, and between a page's icon and its name.
    public var itemGap: CGFloat?
    /// How large the mark between two pages is.
    public var separatorSize: CGFloat?
    /// The size of a page's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The least the trail is tall: what a finger needs unless given.
    public var minHeight: CGFloat?
    /// What stands between two pages.
    public var separator: PantrixBreadcrumbSeparator?

    /// A style that sets what it is given of `itemGap`, `separatorSize`, `iconSize`, `minHeight` and `separator`.
    public init(
        itemGap: CGFloat? = nil,
        separatorSize: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        minHeight: CGFloat? = nil,
        separator: PantrixBreadcrumbSeparator? = nil
    ) {
        self.itemGap = itemGap
        self.separatorSize = separatorSize
        self.iconSize = iconSize
        self.minHeight = minHeight
        self.separator = separator
    }

    public static let name = "breadcrumb"

    public static let preset = PantrixBreadcrumbStyle(
        itemGap: 4,
        separatorSize: 16,
        iconSize: .medium,
        separator: .chevron
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixBreadcrumbStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixBreadcrumbStyle(
            itemGap: overrides.dimension("breadcrumb.itemGap"),
            separatorSize: overrides.dimension("breadcrumb.separatorSize"),
            iconSize: overrides.iconSize("breadcrumb.iconSize"),
            minHeight: overrides.dimension("breadcrumb.minHeight")
        )
    }

    public func merged(with other: PantrixBreadcrumbStyle?) -> PantrixBreadcrumbStyle {
        PantrixBreadcrumbStyle(
            itemGap: other?.itemGap ?? itemGap,
            separatorSize: other?.separatorSize ?? separatorSize,
            iconSize: other?.iconSize ?? iconSize,
            minHeight: other?.minHeight ?? minHeight,
            separator: other?.separator ?? separator
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixBreadcrumbStyle {
        var style = self
        style.itemGap = itemGap.scaled(by: scale)
        style.minHeight = minHeight.scaled(by: scale)
        return style
    }
}

/// What a `PantrixBreadcrumb` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
public struct PantrixBreadcrumbColors: Hashable, Sendable {
    /// The pages that lead here: the theme's `primary`, or on a fill what is written there.
    public var link: Color?
    /// The page that is shown: the theme's `textPrimary`, or on a fill what is written there.
    public var current: Color?
    /// The marks between the pages: the theme's `textSecondary`, or on a fill what is written there.
    public var separator: Color?

    /// Colours that set what they are given of `link`, `current` and `separator`.
    public init(link: Color? = nil, current: Color? = nil, separator: Color? = nil) {
        self.link = link
        self.current = current
        self.separator = separator
    }
}
