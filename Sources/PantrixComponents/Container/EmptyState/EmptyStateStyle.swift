import PantrixFoundation
import SwiftUI

/// `PantrixEmptyState`'s geometry: what its icon stands on, the room round what it holds and between its parts, the
/// type of its words and how wide they run.
public struct PantrixEmptyStateStyle: PantrixStyleKey {
    /// The icon's own size.
    public var iconSize: PantrixIconSizeSpec?
    /// The width and height of what the icon stands in the middle of.
    public var iconContainerSize: CGFloat?
    /// The room between the edge of what the empty state stands in and what it holds.
    public var padding: CGFloat?
    /// The room between the circle and the title.
    public var iconGap: CGFloat?
    /// The room between the title and the description.
    public var textGap: CGFloat?
    /// The room between the words and the action under them.
    public var actionGap: CGFloat?
    /// How wide the title and the description run at the most: a line that runs across a whole window is not read.
    public var maxTextWidth: CGFloat?
    /// The corners of what the icon stands in: a circle unless given.
    public var iconShape: PantrixShapeSpec?
    /// The role of the type scale the title is set in: `title`.
    public var titleRole: PantrixTypeRole?
    /// The title's weight: its role's own unless given.
    public var titleWeight: Font.Weight?
    /// The role of the type scale the description is set in: `callout`.
    public var descriptionRole: PantrixTypeRole?
    /// The description's weight: its role's own unless given.
    public var descriptionWeight: Font.Weight?

    /// A style that sets what it is given of `iconSize`, `iconContainerSize`, `padding`, `iconGap`, `textGap`,
    /// `actionGap`, `maxTextWidth`, `iconShape`, `titleRole`, `titleWeight`, `descriptionRole` and `descriptionWeight`.
    public init(
        iconSize: PantrixIconSizeSpec? = nil,
        iconContainerSize: CGFloat? = nil,
        padding: CGFloat? = nil,
        iconGap: CGFloat? = nil,
        textGap: CGFloat? = nil,
        actionGap: CGFloat? = nil,
        maxTextWidth: CGFloat? = nil,
        iconShape: PantrixShapeSpec? = nil,
        titleRole: PantrixTypeRole? = nil,
        titleWeight: Font.Weight? = nil,
        descriptionRole: PantrixTypeRole? = nil,
        descriptionWeight: Font.Weight? = nil
    ) {
        self.iconSize = iconSize
        self.iconContainerSize = iconContainerSize
        self.padding = padding
        self.iconGap = iconGap
        self.textGap = textGap
        self.actionGap = actionGap
        self.maxTextWidth = maxTextWidth
        self.iconShape = iconShape
        self.titleRole = titleRole
        self.titleWeight = titleWeight
        self.descriptionRole = descriptionRole
        self.descriptionWeight = descriptionWeight
    }

    public static let name = "emptyState"

    public static let preset = PantrixEmptyStateStyle(
        iconSize: .fixed(32),
        iconContainerSize: 64,
        padding: 24,
        iconGap: 16,
        textGap: 4,
        actionGap: 16,
        maxTextWidth: 360,
        iconShape: .full,
        titleRole: .title,
        descriptionRole: .callout
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixEmptyStateStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixEmptyStateStyle(
            iconSize: overrides.iconSize("emptyState.iconSize"),
            iconContainerSize: overrides.dimension("emptyState.iconContainerSize"),
            padding: overrides.dimension("emptyState.padding"),
            iconGap: overrides.dimension("emptyState.iconGap"),
            textGap: overrides.dimension("emptyState.textGap"),
            actionGap: overrides.dimension("emptyState.actionGap"),
            maxTextWidth: overrides.dimension("emptyState.maxTextWidth"),
            iconShape: overrides.shape("emptyState.iconShape")
        )
    }

    public func merged(with other: PantrixEmptyStateStyle?) -> PantrixEmptyStateStyle {
        PantrixEmptyStateStyle(
            iconSize: other?.iconSize ?? iconSize,
            iconContainerSize: other?.iconContainerSize ?? iconContainerSize,
            padding: other?.padding ?? padding,
            iconGap: other?.iconGap ?? iconGap,
            textGap: other?.textGap ?? textGap,
            actionGap: other?.actionGap ?? actionGap,
            maxTextWidth: other?.maxTextWidth ?? maxTextWidth,
            iconShape: other?.iconShape ?? iconShape,
            titleRole: other?.titleRole ?? titleRole,
            titleWeight: other?.titleWeight ?? titleWeight,
            descriptionRole: other?.descriptionRole ?? descriptionRole,
            descriptionWeight: other?.descriptionWeight ?? descriptionWeight
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixEmptyStateStyle {
        var style = self
        style.padding = padding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        style.textGap = textGap.scaled(by: scale)
        style.actionGap = actionGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixEmptyState` is painted with, where it is not the theme's: a colour that is set is used, and one that
/// is left out stays the theme's.
public struct PantrixEmptyStateColors: Hashable, Sendable {
    /// The icon: the `onContainer` of the theme's neutral role.
    public var icon: Color?
    /// The circle behind the icon: the `container` of the theme's neutral role.
    public var iconContainer: Color?
    /// The title: the theme's `textPrimary`.
    public var title: Color?
    /// The description: the theme's `textSecondary`.
    public var description: Color?

    /// Colours that set what they are given of `icon`, `iconContainer`, `title` and `description`.
    public init(icon: Color? = nil, iconContainer: Color? = nil, title: Color? = nil, description: Color? = nil) {
        self.icon = icon
        self.iconContainer = iconContainer
        self.title = title
        self.description = description
    }
}
