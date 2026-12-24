import PantrixFoundation
import SwiftUI

/// One `PantrixListItemSize`'s heights: how tall a row of one, two and three lines is at the least. A row is taller
/// where what it holds needs more, and one that is pressed is never lower than the platform's touch target.
public struct PantrixListItemSizeStyle: PantrixStyle {
    /// The least height of a row of its title alone.
    public var oneLineHeight: CGFloat?
    /// The least height of a row of a title and one other line: an overline or a supporting text.
    public var twoLineHeight: CGFloat?
    /// The least height of a row of a title, an overline and a supporting text.
    public var threeLineHeight: CGFloat?

    /// A style that sets what it is given of `oneLineHeight`, `twoLineHeight` and `threeLineHeight`.
    public init(oneLineHeight: CGFloat? = nil, twoLineHeight: CGFloat? = nil, threeLineHeight: CGFloat? = nil) {
        self.oneLineHeight = oneLineHeight
        self.twoLineHeight = twoLineHeight
        self.threeLineHeight = threeLineHeight
    }

    /// What a brand sets of one size, by its path.
    static func brand(_ overrides: PantrixComponentTokenOverrides, _ path: String) -> PantrixListItemSizeStyle {
        PantrixListItemSizeStyle(
            oneLineHeight: overrides.dimension("\(path).oneLineHeight"),
            twoLineHeight: overrides.dimension("\(path).twoLineHeight"),
            threeLineHeight: overrides.dimension("\(path).threeLineHeight")
        )
    }

    public func merged(with other: PantrixListItemSizeStyle?) -> PantrixListItemSizeStyle {
        PantrixListItemSizeStyle(
            oneLineHeight: other?.oneLineHeight ?? oneLineHeight,
            twoLineHeight: other?.twoLineHeight ?? twoLineHeight,
            threeLineHeight: other?.threeLineHeight ?? threeLineHeight
        )
    }

    /// The heights are air, and follow the density.
    public func scaled(by scale: CGFloat) -> PantrixListItemSizeStyle {
        var style = self
        style.oneLineHeight = oneLineHeight.scaled(by: scale)
        style.twoLineHeight = twoLineHeight.scaled(by: scale)
        style.threeLineHeight = threeLineHeight.scaled(by: scale)
        return style
    }
}

extension PantrixListItemSizeStyle {
    /// A step's rows: one line as tall as told, two lines 16 taller and three 32.
    fileprivate static func rows(_ oneLine: CGFloat) -> PantrixListItemSizeStyle {
        PantrixListItemSizeStyle(
            oneLineHeight: oneLine,
            twoLineHeight: oneLine + 16,
            threeLineHeight: oneLine + 32
        )
    }
}

/// `PantrixListItem`'s geometry and type: how tall a row of one, two and three lines is at the least at each
/// `PantrixListItemSize`, the room round and between what it holds, the corners of its fill and the types it writes in.
///
/// The rows are iOS's own: 44, 60 and 76 at the medium size, the title in the body type, and a fill that runs to the
/// row's edges.
public struct PantrixListItemStyle: PantrixStyleKey {
    /// The room between the row's sides and what it holds.
    public var horizontalPadding: CGFloat?
    /// The room over and under what the row holds, where it is taller than the least height.
    public var verticalPadding: CGFloat?
    /// The room between what leads the row, its text and what ends it.
    public var gap: CGFloat?
    /// The corners of the row's fill.
    public var shape: PantrixShapeSpec?
    /// How large the chevron at the end of a row that leads on is.
    public var chevronSize: PantrixIconSizeSpec?
    /// The type the title is set in.
    public var headlineRole: PantrixTypeRole?
    /// The type the supporting text and the trailing text are set in.
    public var supportingRole: PantrixTypeRole?
    /// The densest row's heights.
    public var extraSmall: PantrixListItemSizeStyle
    /// A dense row's heights.
    public var small: PantrixListItemSizeStyle
    /// The usual row's heights.
    public var medium: PantrixListItemSizeStyle
    /// A tall row's heights.
    public var large: PantrixListItemSizeStyle

    /// A style that sets what it is given of `horizontalPadding`, `verticalPadding`, `gap`, `shape`, `chevronSize`,
    /// `headlineRole`, `supportingRole`, `extraSmall`, `small`, `medium` and `large`.
    public init(
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        gap: CGFloat? = nil,
        shape: PantrixShapeSpec? = nil,
        chevronSize: PantrixIconSizeSpec? = nil,
        headlineRole: PantrixTypeRole? = nil,
        supportingRole: PantrixTypeRole? = nil,
        extraSmall: PantrixListItemSizeStyle = PantrixListItemSizeStyle(),
        small: PantrixListItemSizeStyle = PantrixListItemSizeStyle(),
        medium: PantrixListItemSizeStyle = PantrixListItemSizeStyle(),
        large: PantrixListItemSizeStyle = PantrixListItemSizeStyle()
    ) {
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.gap = gap
        self.shape = shape
        self.chevronSize = chevronSize
        self.headlineRole = headlineRole
        self.supportingRole = supportingRole
        self.extraSmall = extraSmall
        self.small = small
        self.medium = medium
        self.large = large
    }

    public static let name = "listItem"

    public static let preset = PantrixListItemStyle(
        horizontalPadding: 16,
        verticalPadding: 8,
        gap: 12,
        shape: .fixed(.rectangle),
        chevronSize: .large,
        headlineRole: .body,
        supportingRole: .label,
        extraSmall: .rows(36),
        small: .rows(40),
        medium: .rows(44),
        large: .rows(52)
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixListItemStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixListItemStyle(
            horizontalPadding: overrides.dimension("listItem.horizontalPadding"),
            verticalPadding: overrides.dimension("listItem.verticalPadding"),
            gap: overrides.dimension("listItem.gap"),
            shape: overrides.shape("listItem.shape"),
            chevronSize: overrides.iconSize("listItem.chevronSize"),
            extraSmall: .brand(overrides, "listItem.size.extraSmall"),
            small: .brand(overrides, "listItem.size.small"),
            medium: .brand(overrides, "listItem.size.medium"),
            large: .brand(overrides, "listItem.size.large")
        )
    }

    public func merged(with other: PantrixListItemStyle?) -> PantrixListItemStyle {
        PantrixListItemStyle(
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            gap: other?.gap ?? gap,
            shape: other?.shape ?? shape,
            chevronSize: other?.chevronSize ?? chevronSize,
            headlineRole: other?.headlineRole ?? headlineRole,
            supportingRole: other?.supportingRole ?? supportingRole,
            extraSmall: extraSmall.merged(with: other?.extraSmall),
            small: small.merged(with: other?.small),
            medium: medium.merged(with: other?.medium),
            large: large.merged(with: other?.large)
        )
    }

    /// The heights and the room are air, and follow the density. The corners, the chevron and the types do not.
    public func scaled(by scale: CGFloat) -> PantrixListItemStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        style.extraSmall = extraSmall.scaled(by: scale)
        style.small = small.scaled(by: scale)
        style.medium = medium.scaled(by: scale)
        style.large = large.scaled(by: scale)
        return style
    }

    subscript(size: PantrixListItemSize) -> PantrixListItemSizeStyle {
        switch size {
        case .extraSmall: extraSmall
        case .small: small
        case .medium: medium
        case .large: large
        }
    }
}

/// What a `PantrixListItem` is painted with, where it is not the theme's: a colour that is set is used, and one that is
/// left out stays the theme's.
///
/// A row has no fill of its own unless `container` is given: it stands on what holds it, and is written in what is
/// written there.
public struct PantrixListItemColors: Hashable, Sendable {
    /// The row's own fill: none, unless given.
    public var container: Color?
    /// The title and the trailing text: the theme's primary text on its grounds, and what reads on a fill.
    public var content: Color?
    /// The overline, the supporting text and the chevron: the theme's secondary text on its grounds, and `content` on a
    /// fill.
    public var supportingContent: Color?
    /// The fill of a selected row: the primary role's `container`.
    public var selectedContainer: Color?
    /// What a selected row is written in: what the theme pairs with `selectedContainer`.
    public var selectedContent: Color?
    /// The line under a row that draws one: the theme's divider on its grounds, and a share of `content` on a fill.
    public var divider: Color?

    /// Colours that set what they are given of `container`, `content`, `supportingContent`, `selectedContainer`,
    /// `selectedContent` and `divider`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        supportingContent: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        divider: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.supportingContent = supportingContent
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.divider = divider
    }
}

/// What a row is drawn in: the caller's colours, and the theme's where one is not set.
struct ListItemPaint: Hashable {
    /// The fill, or nil where the row has none.
    let fill: Color?
    let ink: Color
    /// What the rest of the row is written and drawn in.
    let quiet: Color
    let ring: Color
    let divider: Color

    /// - Parameter around: What is written on the fill the row stands on, or nil on the theme's own grounds.
    init(
        _ own: PantrixListItemColors?,
        isSelected: Bool,
        isEnabled: Bool,
        around: Color?,
        in theme: PantrixColors
    ) {
        let content =
            own?.content ?? own?.container.map {
                theme.contentColor(on: $0, usual: theme.surface, otherwise: theme.textPrimary)
            }
            ?? around ?? theme.textPrimary
        let isOnAGround = own?.container.map(theme.isGround) ?? (around == nil)
        let primary = theme.primary
        let selectedFill = own?.selectedContainer ?? primary.container
        let selected =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: primary.container, otherwise: primary.onContainer)
        let disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        fill = isSelected ? selectedFill : own?.container
        ink = !isEnabled ? disabled : isSelected ? selected : content
        quiet =
            !isEnabled
            ? disabled
            : isSelected ? selected : own?.supportingContent ?? (isOnAGround ? theme.textSecondary : content)
        // The theme's ring is a colour for its own grounds and its own fill of a selected row. On a fill of the
        // caller's a row's ring is its ink.
        ring = (isSelected ? selectedFill == primary.container : isOnAGround) ? theme.focusRing : ink
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
    }
}
