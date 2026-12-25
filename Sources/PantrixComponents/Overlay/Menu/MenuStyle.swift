import PantrixFoundation
import SwiftUI

/// `PantrixMenu`'s geometry: the panel it draws, how far that stands from its anchor and from the edges of the window,
/// and the rows in it.
public struct PantrixMenuStyle: PantrixStyleKey {
    /// The panel's corners.
    public var shape: PantrixShapeSpec?
    /// The narrowest the panel gets, however short its labels.
    public var minWidth: CGFloat?
    /// The widest the panel gets: a longer label is cut short.
    public var maxWidth: CGFloat?
    /// The tallest the panel gets: more rows than fit scroll.
    public var maxHeight: CGFloat?
    /// How high the panel floats over the app, which is how large its shadow is.
    public var elevation: CGFloat?
    /// The room between the anchor and the panel.
    public var gap: CGFloat?
    /// What is kept clear between the panel and the edges of the window, its bars and the keyboard.
    public var margin: CGFloat?
    /// The room above the first row and below the last.
    public var verticalPadding: CGFloat?
    /// The least a row is tall, where a finger does not need more.
    public var itemHeight: CGFloat?
    /// The room inside a row, before its icon and after its shortcut.
    public var itemHorizontalPadding: CGFloat?
    /// The size of a row's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between a row's icon and its label, and between its label and its shortcut.
    public var iconGap: CGFloat?
    /// The panel's shadow, drawn as a web page draws one, in place of `elevation`.
    public var shadow: PantrixShadowSpec?
    /// The room at the panel's sides, between its edge and its rows: none unless given. A design whose rows are rounded
    /// sets it with `itemShape`.
    public var horizontalPadding: CGFloat?
    /// A row's corners, which its fill and its focus ring take: square unless given.
    public var itemShape: PantrixShapeSpec?
    /// The role of the type scale a row's label is set in: `label` unless given.
    public var labelRole: PantrixTypeRole?
    /// A row's label's weight: its role's own unless given.
    public var labelWeight: Font.Weight?
    /// Whether a chosen row has a check at its end: it has unless told not to. A screen reader is told that it is
    /// chosen either way.
    public var checksSelected: Bool?

    /// A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`,
    /// `margin`, `verticalPadding`, `itemHeight`, `itemHorizontalPadding`, `iconSize`, `iconGap`, `shadow`,
    /// `horizontalPadding`, `itemShape`, `labelRole`, `labelWeight` and `checksSelected`.
    public init(
        shape: PantrixShapeSpec? = nil,
        minWidth: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        elevation: CGFloat? = nil,
        gap: CGFloat? = nil,
        margin: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        itemHeight: CGFloat? = nil,
        itemHorizontalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        iconGap: CGFloat? = nil,
        shadow: PantrixShadowSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        itemShape: PantrixShapeSpec? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil,
        checksSelected: Bool? = nil
    ) {
        self.shape = shape
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.elevation = elevation
        self.gap = gap
        self.margin = margin
        self.verticalPadding = verticalPadding
        self.itemHeight = itemHeight
        self.itemHorizontalPadding = itemHorizontalPadding
        self.iconSize = iconSize
        self.iconGap = iconGap
        self.shadow = shadow
        self.horizontalPadding = horizontalPadding
        self.itemShape = itemShape
        self.labelRole = labelRole
        self.labelWeight = labelWeight
        self.checksSelected = checksSelected
    }

    public static let name = "menu"

    public static let preset = PantrixMenuStyle(
        shape: .medium,
        minWidth: 180,
        maxWidth: 320,
        maxHeight: 320,
        elevation: 8,
        gap: 8,
        margin: 8,
        verticalPadding: 6,
        itemHeight: 44,
        itemHorizontalPadding: 16,
        iconSize: .extraLarge,
        iconGap: 12
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixMenuStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixMenuStyle(
            shape: overrides.shape("menu.shape"),
            minWidth: overrides.dimension("menu.minWidth"),
            maxWidth: overrides.dimension("menu.maxWidth"),
            maxHeight: overrides.dimension("menu.maxHeight"),
            elevation: overrides.dimension("menu.elevation"),
            gap: overrides.dimension("menu.gap"),
            margin: overrides.dimension("menu.margin"),
            verticalPadding: overrides.dimension("menu.verticalPadding"),
            itemHeight: overrides.dimension("menu.itemHeight"),
            itemHorizontalPadding: overrides.dimension("menu.itemHorizontalPadding"),
            iconSize: overrides.iconSize("menu.iconSize"),
            iconGap: overrides.dimension("menu.iconGap"),
            horizontalPadding: overrides.dimension("menu.horizontalPadding"),
            itemShape: overrides.shape("menu.itemShape"),
            checksSelected: overrides.flag("menu.checksSelected")
        )
    }

    public func merged(with other: PantrixMenuStyle?) -> PantrixMenuStyle {
        PantrixMenuStyle(
            shape: other?.shape ?? shape,
            minWidth: other?.minWidth ?? minWidth,
            maxWidth: other?.maxWidth ?? maxWidth,
            maxHeight: other?.maxHeight ?? maxHeight,
            elevation: other?.elevation ?? elevation,
            gap: other?.gap ?? gap,
            margin: other?.margin ?? margin,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            itemHeight: other?.itemHeight ?? itemHeight,
            itemHorizontalPadding: other?.itemHorizontalPadding ?? itemHorizontalPadding,
            iconSize: other?.iconSize ?? iconSize,
            iconGap: other?.iconGap ?? iconGap,
            shadow: other?.shadow ?? shadow,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            itemShape: other?.itemShape ?? itemShape,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight,
            checksSelected: other?.checksSelected ?? checksSelected
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixMenuStyle {
        var style = self
        style.minWidth = minWidth.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.itemHeight = itemHeight.scaled(by: scale)
        style.itemHorizontalPadding = itemHorizontalPadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        return style
    }

    /// What a row's label is set in.
    func label(in typography: PantrixTypography) -> PantrixTextStyle {
        typography[labelRole ?? .label].merged(with: PantrixTextStyle(weight: labelWeight))
    }
}

/// What a `PantrixMenu` is painted with, for one that does not take the theme's colours: a colour that is set is used,
/// and one that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the rows, unless
/// `content` is given too. A fill no role has does not: what reads on it is the caller's to give, and so is a
/// `destructive` colour that reads on it.
public struct PantrixMenuColors: Hashable, Sendable {
    /// The panel's fill: the theme's `surface`.
    public var container: Color?
    /// A row's label and icon: the theme's `textPrimary`. A row's shortcut is the theme's `textSecondary` on the
    /// theme's own grounds, and this colour on a fill of the caller's.
    public var content: Color?
    /// The label and the icon of a row that deletes or cannot be undone: the theme's `danger` colour.
    public var destructive: Color?
    /// The hairline round the panel: the theme's `divider` on the theme's own grounds, and a share of `content` on a
    /// fill. A clear colour draws none.
    public var border: Color?
    /// The fill of the chosen row: none unless given, the check at its end telling it.
    public var selectedContainer: Color?
    /// The chosen row's label, icon and check: what the theme pairs with `selectedContainer` where that is a role's
    /// colour, and `content` otherwise.
    public var selectedContent: Color?

    /// Colours that set what they are given of `container`, `content`, `destructive`, `border`, `selectedContainer` and
    /// `selectedContent`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        destructive: Color? = nil,
        border: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.destructive = destructive
        self.border = border
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
    }
}

/// What a menu and its rows are painted with, every colour of them.
struct MenuPaint: Hashable {
    let container: Color
    let content: Color
    let shortcut: Color
    let destructive: Color
    let disabled: Color
    let border: Color
    /// What stands among the rows on a fill of the caller's, a line between two groups of them, or nil on a ground.
    let amongTheRows: Color?
    let selectedContainer: Color?
    let selectedContent: Color

    init(_ own: PantrixMenuColors?, in theme: PantrixColors) {
        let fill = own?.container ?? theme.surface
        let isOnAGround = theme.isGround(fill)
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        container = fill
        self.content = content
        // The theme writes a second and a disabled text for its own grounds alone.
        shortcut = isOnAGround ? theme.textSecondary : content
        destructive = own?.destructive ?? theme.danger.color
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        border = own?.border ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        amongTheRows = isOnAGround ? nil : content
        selectedContainer = own?.selectedContainer
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: fill, otherwise: content)
    }
}
