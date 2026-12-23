import PantrixFoundation
import SwiftUI

/// `PantrixChip`'s geometry, and the type of what it says.
public struct PantrixChipStyle: PantrixStyleKey {
    /// The chip's shape: fully round unless a brand or a theme sets another.
    public var shape: PantrixShapeSpec?
    /// The least the chip is tall. A label set larger makes it taller.
    public var height: CGFloat?
    /// The room between the label and an end of the chip that has nothing beside the label.
    public var horizontalPadding: CGFloat?
    /// The room on each side of an icon and of the cross.
    public var iconPadding: CGFloat?
    /// The width and height of the icon and of the cross.
    public var iconSize: PantrixIconSizeSpec?
    /// How thick the chip's edge is.
    public var borderWidth: CGFloat?
    /// The role of the type scale the label is set in: `label` unless given.
    public var labelRole: PantrixTypeRole?
    /// The label's weight: its role's own unless given.
    public var labelWeight: Font.Weight?
    /// The role what stands beside the label is set in, such as a count: the label's unless given.
    public var countRole: PantrixTypeRole?
    /// Whether the chip keeps the room a finger needs round itself. Without it the chips of a dense row stand closer,
    /// and a press just past one still reaches it.
    public var reservesTouchTarget: Bool?
    /// How the edge is broken into dashes, or nil for a solid one: a chip that offers to add something.
    public var borderDash: PantrixDividerDash?

    /// A style that sets what it is given of `shape`, `height`, `horizontalPadding`, `iconPadding`, `iconSize`,
    /// `borderWidth`, `labelRole`, `labelWeight`, `countRole`, `reservesTouchTarget` and `borderDash`.
    public init(
        shape: PantrixShapeSpec? = nil,
        height: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        iconPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil,
        countRole: PantrixTypeRole? = nil,
        reservesTouchTarget: Bool? = nil,
        borderDash: PantrixDividerDash? = nil
    ) {
        self.shape = shape
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.iconPadding = iconPadding
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.labelRole = labelRole
        self.labelWeight = labelWeight
        self.countRole = countRole
        self.reservesTouchTarget = reservesTouchTarget
        self.borderDash = borderDash
    }

    public static let name = "chip"

    public static let preset = PantrixChipStyle(
        shape: .full,
        height: 32,
        horizontalPadding: 12,
        iconPadding: 8,
        iconSize: .large,
        borderWidth: 1
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixChipStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixChipStyle(
            shape: overrides.shape("chip.shape"),
            height: overrides.dimension("chip.height"),
            horizontalPadding: overrides.dimension("chip.horizontalPadding"),
            iconPadding: overrides.dimension("chip.iconPadding"),
            iconSize: overrides.iconSize("chip.iconSize"),
            borderWidth: overrides.dimension("chip.borderWidth"),
            reservesTouchTarget: overrides.flag("chip.reservesTouchTarget")
        )
    }

    public func merged(with other: PantrixChipStyle?) -> PantrixChipStyle {
        PantrixChipStyle(
            shape: other?.shape ?? shape,
            height: other?.height ?? height,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            iconPadding: other?.iconPadding ?? iconPadding,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight,
            countRole: other?.countRole ?? countRole,
            reservesTouchTarget: other?.reservesTouchTarget ?? reservesTouchTarget,
            borderDash: other?.borderDash ?? borderDash
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixChipStyle {
        var style = self
        style.height = height.map { $0 * scale }
        style.horizontalPadding = horizontalPadding.map { $0 * scale }
        style.iconPadding = iconPadding.map { $0 * scale }
        return style
    }

    func label(in typography: PantrixTypography) -> PantrixTextStyle {
        typography[labelRole ?? .label].merged(with: PantrixTextStyle(weight: labelWeight))
    }

    func count(in typography: PantrixTypography) -> PantrixTextStyle {
        typography[countRole ?? labelRole ?? .label].merged(with: PantrixTextStyle(weight: labelWeight))
    }
}

/// What a `PantrixChip` is painted with, for one that does not take the theme's: a colour that is set is used, and one
/// that is left out stays the theme's role.
public struct PantrixChipColors: Hashable, Sendable {
    /// The fill: none unless given.
    public var container: Color?
    /// The label's colour: the theme's `textPrimary`, or the colour that reads on a `container` that is given.
    public var content: Color?
    /// The icon's and the cross's colour: the theme's `textSecondary`, or the colour that reads on a `container` that
    /// is given.
    public var icon: Color?
    /// The edge's colour: the theme's `border`.
    public var border: Color?
    /// The fill of a chip that is on: the primary role's `container`.
    public var selectedContainer: Color?
    /// The label's and the icon's colour on it: the primary role's `onContainer`, or the colour that reads on a
    /// `selectedContainer` that is given.
    public var selectedContent: Color?
    /// The edge of a chip that is on: none unless given.
    public var selectedBorder: Color?

    /// Colours that set what they are given of `container`, `content`, `icon`, `border`, `selectedContainer`,
    /// `selectedContent` and `selectedBorder`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        icon: Color? = nil,
        border: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        selectedBorder: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.icon = icon
        self.border = border
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.selectedBorder = selectedBorder
    }
}

/// What a chip is painted with in the state it is in. A colour that is nil is not drawn.
struct ChipPaint: Hashable {
    let container: Color?
    let content: Color
    let icon: Color
    let border: Color?

    init(_ own: PantrixChipColors?, in theme: PantrixColors, isSelected: Bool, isEnabled: Bool) {
        switch (isEnabled, isSelected) {
        case (false, true):
            (container, border) = (theme.disabledContainer, nil)
            (content, icon) = (theme.disabledContent, theme.disabledContent)
        case (false, false):
            (container, border) = (nil, theme.border)
            (content, icon) = (theme.textDisabled, theme.textDisabled)
        case (true, true):
            let usual = theme.primary.container
            container = own?.selectedContainer ?? usual
            content =
                own?.selectedContent
                ?? theme.contentColor(
                    on: own?.selectedContainer,
                    usual: usual,
                    otherwise: theme.primary.onContainer
                )
            icon = content
            border = own?.selectedBorder
        case (true, false):
            container = own?.container
            content =
                own?.content
                ?? theme.contentColor(on: own?.container, usual: .clear, otherwise: theme.textPrimary)
            icon =
                own?.icon ?? theme.contentColor(on: own?.container, usual: .clear, otherwise: theme.textSecondary)
            border = own?.border ?? theme.border
        }
    }
}
