import PantrixFoundation
import SwiftUI

/// The list a `PantrixSelect` opens: the panel it is drawn in, how far that stands from its box and from the edges of
/// the window, and its rows.
///
/// The box is no part of it: a select's box is a text field's, which `PantrixTextFieldStyle` draws.
public struct PantrixSelectStyle: PantrixStyleKey {
    /// The panel's corners.
    public var shape: PantrixShapeSpec?
    /// The tallest the panel gets: more options than fit scroll.
    public var maxHeight: CGFloat?
    /// How high the panel floats over the app, which is how large its shadow is.
    public var elevation: CGFloat?
    /// The room between the box and its list.
    public var gap: CGFloat?
    /// What is kept clear between the panel and the edges of the window, its bars and the keyboard.
    public var margin: CGFloat?
    /// The room above the first row and below the last.
    public var verticalPadding: CGFloat?
    /// The least a row is tall, where a finger does not need more.
    public var itemHeight: CGFloat?
    /// The room from the panel's edge to what a row starts with: a text field's own, so that an option's label starts
    /// where the box's text does.
    public var horizontalPadding: CGFloat?
    /// The size of an option's icon, and of the check beside the chosen one.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between a row's parts: its check box, its icon, its label and its check.
    public var iconGap: CGFloat?
    /// The least the list is wide, where its box is narrower: as wide as the box unless given.
    public var minListWidth: CGFloat?
    /// The role of the type scale a group's head is set in: `footnote` unless given.
    public var groupRole: PantrixTypeRole?
    /// The weight of a group's head: its role's own unless given.
    public var groupWeight: Font.Weight?

    /// A style that sets what it is given of `shape`, `maxHeight`, `elevation`, `gap`, `margin`, `verticalPadding`,
    /// `itemHeight`, `horizontalPadding`, `iconSize`, `iconGap`, `minListWidth`, `groupRole` and `groupWeight`.
    public init(
        shape: PantrixShapeSpec? = nil,
        maxHeight: CGFloat? = nil,
        elevation: CGFloat? = nil,
        gap: CGFloat? = nil,
        margin: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        itemHeight: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        iconGap: CGFloat? = nil,
        minListWidth: CGFloat? = nil,
        groupRole: PantrixTypeRole? = nil,
        groupWeight: Font.Weight? = nil
    ) {
        self.shape = shape
        self.maxHeight = maxHeight
        self.elevation = elevation
        self.gap = gap
        self.margin = margin
        self.verticalPadding = verticalPadding
        self.itemHeight = itemHeight
        self.horizontalPadding = horizontalPadding
        self.iconSize = iconSize
        self.iconGap = iconGap
        self.minListWidth = minListWidth
        self.groupRole = groupRole
        self.groupWeight = groupWeight
    }

    public static let name = "select"

    public static let preset = PantrixSelectStyle(
        shape: .medium,
        maxHeight: 320,
        elevation: 3,
        gap: 6,
        margin: 8,
        verticalPadding: 6,
        itemHeight: 44,
        horizontalPadding: 12,
        iconSize: .large,
        iconGap: 12
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSelectStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSelectStyle(
            shape: overrides.shape("select.shape"),
            maxHeight: overrides.dimension("select.maxHeight"),
            elevation: overrides.dimension("select.elevation"),
            gap: overrides.dimension("select.gap"),
            margin: overrides.dimension("select.margin"),
            verticalPadding: overrides.dimension("select.verticalPadding"),
            itemHeight: overrides.dimension("select.itemHeight"),
            horizontalPadding: overrides.dimension("select.horizontalPadding"),
            iconSize: overrides.iconSize("select.iconSize"),
            iconGap: overrides.dimension("select.iconGap"),
            minListWidth: overrides.dimension("select.minListWidth")
        )
    }

    public func merged(with other: PantrixSelectStyle?) -> PantrixSelectStyle {
        PantrixSelectStyle(
            shape: other?.shape ?? shape,
            maxHeight: other?.maxHeight ?? maxHeight,
            elevation: other?.elevation ?? elevation,
            gap: other?.gap ?? gap,
            margin: other?.margin ?? margin,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            itemHeight: other?.itemHeight ?? itemHeight,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            iconSize: other?.iconSize ?? iconSize,
            iconGap: other?.iconGap ?? iconGap,
            minListWidth: other?.minListWidth ?? minListWidth,
            groupRole: other?.groupRole ?? groupRole,
            groupWeight: other?.groupWeight ?? groupWeight
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSelectStyle {
        var style = self
        style.gap = gap.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.itemHeight = itemHeight.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        style.minListWidth = minListWidth.scaled(by: scale)
        return style
    }
}

/// What the list of a `PantrixSelect` is painted with, for one that does not take the theme's colours: a colour that is
/// set is used, and one that is left out stays the theme's. The box's colours are `PantrixTextFieldColors`.
///
/// A `container` or a `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs
/// with it for what is written on it, unless that is given too.
public struct PantrixSelectColors: Hashable, Sendable {
    /// The panel's fill: the theme's `surface`.
    public var container: Color?
    /// An option's label and icon: the theme's `textPrimary`.
    public var content: Color?
    /// The fill of the chosen option's row, in a select of one choice: the primary role's `container`. A select of
    /// several marks its choices with check boxes, and fills no row.
    public var selectedContainer: Color?
    /// The chosen option's label, its icon and the check beside it: the primary role's `onContainer`.
    public var selectedContent: Color?
    /// The hairline round the panel, and the line between the rows and the field they are searched by: the theme's
    /// `divider` on the theme's own grounds, and a share of `content` on a fill. A clear colour draws none.
    public var border: Color?

    /// Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent` and
    /// `border`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        border: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.border = border
    }
}

/// What a select's list is painted with, every colour of it.
struct SelectPaint: Hashable {
    let container: Color
    let content: Color
    let selectedContainer: Color
    let selectedContent: Color
    let disabled: Color
    let quiet: Color
    /// What the search field shows while it is empty.
    let hint: Color
    let border: Color
    /// The ring of a row, and of the filled one.
    let ring: Color
    let selectedRing: Color

    init(_ own: PantrixSelectColors?, in theme: PantrixColors) {
        let fill = own?.container ?? theme.surface
        let isOnAGround = theme.isGround(fill)
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        let usual = theme.primary.container
        container = fill
        self.content = content
        selectedContainer = own?.selectedContainer ?? usual
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: usual, otherwise: theme.primary.onContainer)
        // The theme writes a second and a disabled text for its own grounds alone.
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        quiet = isOnAGround ? theme.textSecondary : content
        hint = isOnAGround ? theme.textSecondary : content.opacity(0.7)
        border = own?.border ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        ring = isOnAGround ? theme.focusRing : content
        selectedRing = isOnAGround && selectedContainer == usual ? theme.focusRing : selectedContent
    }
}
