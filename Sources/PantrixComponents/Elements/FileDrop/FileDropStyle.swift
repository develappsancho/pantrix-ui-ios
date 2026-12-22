import PantrixFoundation
import SwiftUI

/// `PantrixFileDrop`'s geometry.
public struct PantrixFileDropStyle: PantrixStyleKey {
    /// The zone's shape.
    public var shape: PantrixShapeSpec?
    /// The least the zone is tall.
    public var minHeight: CGFloat?
    /// The room round what the zone says.
    public var padding: CGFloat?
    /// How thick the zone's dashed edge is.
    public var borderWidth: CGFloat?
    /// How long each dash is.
    public var dashLength: CGFloat?
    /// How long the room after each dash is.
    public var dashGap: CGFloat?
    /// The width and height of the icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between the icon and the words, and between their two lines.
    public var gap: CGFloat?

    /// A style that sets what it is given of `shape`, `minHeight`, `padding`, `borderWidth`, `dashLength`, `dashGap`,
    /// `iconSize` and `gap`.
    public init(
        shape: PantrixShapeSpec? = nil,
        minHeight: CGFloat? = nil,
        padding: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        dashLength: CGFloat? = nil,
        dashGap: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        gap: CGFloat? = nil
    ) {
        self.shape = shape
        self.minHeight = minHeight
        self.padding = padding
        self.borderWidth = borderWidth
        self.dashLength = dashLength
        self.dashGap = dashGap
        self.iconSize = iconSize
        self.gap = gap
    }

    public static let name = "fileDrop"

    public static let preset = PantrixFileDropStyle(
        shape: .medium,
        minHeight: 140,
        padding: 16,
        borderWidth: 1,
        dashLength: 6,
        dashGap: 4,
        iconSize: .fixed(32),
        gap: 8
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixFileDropStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixFileDropStyle(
            shape: overrides.shape("fileDrop.shape"),
            minHeight: overrides.dimension("fileDrop.minHeight"),
            padding: overrides.dimension("fileDrop.padding"),
            borderWidth: overrides.dimension("fileDrop.borderWidth"),
            dashLength: overrides.dimension("fileDrop.dashLength"),
            dashGap: overrides.dimension("fileDrop.dashGap"),
            iconSize: overrides.iconSize("fileDrop.iconSize"),
            gap: overrides.dimension("fileDrop.gap")
        )
    }

    public func merged(with other: PantrixFileDropStyle?) -> PantrixFileDropStyle {
        PantrixFileDropStyle(
            shape: other?.shape ?? shape,
            minHeight: other?.minHeight ?? minHeight,
            padding: other?.padding ?? padding,
            borderWidth: other?.borderWidth ?? borderWidth,
            dashLength: other?.dashLength ?? dashLength,
            dashGap: other?.dashGap ?? dashGap,
            iconSize: other?.iconSize ?? iconSize,
            gap: other?.gap ?? gap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixFileDropStyle {
        var style = self
        style.minHeight = minHeight.map { $0 * scale }
        style.padding = padding.map { $0 * scale }
        style.dashGap = dashGap.map { $0 * scale }
        style.gap = gap.map { $0 * scale }
        return style
    }

    var dash: PantrixDividerDash? {
        guard let dashLength, let dashGap, dashLength > 0, dashGap > 0 else { return nil }
        return PantrixDividerDash(dashLength, gap: dashGap)
    }
}

/// What a `PantrixFileDrop` is painted with, for one that does not take the theme's: a colour that is set is used, and
/// one that is left out stays the theme's role.
public struct PantrixFileDropColors: Hashable, Sendable {
    /// The zone's fill: the theme's `surface`.
    public var container: Color?
    /// The icon's and the first line's colour: the theme's `textPrimary`, or the colour that reads on a `container`
    /// that is given.
    public var content: Color?
    /// The second line's colour: the theme's `primary`.
    public var action: Color?
    /// The edge's colour: the theme's `border`.
    public var border: Color?
    /// The fill while files are held over the zone: the primary role's `container`.
    public var overContainer: Color?
    /// The icon's and the words' colour then.
    public var overContent: Color?
    /// The edge's colour then: the theme's `primary`.
    public var overBorder: Color?
    /// The edge's and the message's colour while there is an error: the theme's `danger`.
    public var error: Color?
    /// The help's colour under the zone: the theme's `textSecondary`.
    public var supporting: Color?

    /// Colours that set what they are given of `container`, `content`, `action`, `border`, `overContainer`,
    /// `overContent`, `overBorder`, `error` and `supporting`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        action: Color? = nil,
        border: Color? = nil,
        overContainer: Color? = nil,
        overContent: Color? = nil,
        overBorder: Color? = nil,
        error: Color? = nil,
        supporting: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.action = action
        self.border = border
        self.overContainer = overContainer
        self.overContent = overContent
        self.overBorder = overBorder
        self.error = error
        self.supporting = supporting
    }
}

/// What a zone is painted with in the state it is in.
struct FileDropPaint: Hashable {
    let fill: Color
    let content: Color
    let action: Color
    let edge: Color

    /// - Parameters:
    ///   - isOver: Whether files are held over the zone.
    ///   - isHovered: Whether a pointer is over it.
    init(
        _ own: PantrixFileDropColors?,
        in theme: PantrixColors,
        isEnabled: Bool,
        isOver: Bool,
        isInError: Bool,
        isHovered: Bool
    ) {
        let container = own?.container ?? theme.surface
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        // The theme draws its lines, its links and its quieter texts for its own grounds. On another fill they are told
        // by what is written there.
        let isOnAGround = [theme.surface, theme.background].contains(container)
        guard isEnabled else {
            let faded = isOnAGround ? theme.textDisabled : content.disabledOnAFill
            (fill, self.content, action, edge) = (container, faded, faded, faded)
            return
        }
        fill = isOver ? own?.overContainer ?? theme.primary.container : container
        self.content =
            isOver
            ? own?.overContent
                ?? theme.contentColor(
                    on: own?.overContainer,
                    usual: theme.primary.container,
                    otherwise: theme.primary.onContainer
                ) : content
        action = own?.action ?? (isOnAGround ? theme.primary.color : content)
        edge =
            isOver
            ? own?.overBorder ?? theme.primary.color
            : isInError
                ? own?.error ?? theme.danger.color
                : own?.border
                    ?? (isHovered
                        ? isOnAGround ? theme.borderHover : content
                        : isOnAGround ? theme.border : content.asLineOnAFill)
    }
}

/// `PantrixFileItem`'s geometry.
public struct PantrixFileItemStyle: PantrixStyleKey {
    /// The row's shape.
    public var shape: PantrixShapeSpec?
    /// The least the row is tall.
    public var minHeight: CGFloat?
    /// The room at the row's sides.
    public var horizontalPadding: CGFloat?
    /// The room over and under what the row says.
    public var verticalPadding: CGFloat?
    /// How thick the row's edge is.
    public var borderWidth: CGFloat?
    /// The width and height of the file's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between the icon, the words and the cross.
    public var gap: CGFloat?
    /// How thick the line that shows the progress is.
    public var progressHeight: CGFloat?

    /// A style that sets what it is given of `shape`, `minHeight`, `horizontalPadding`, `verticalPadding`,
    /// `borderWidth`, `iconSize`, `gap` and `progressHeight`.
    public init(
        shape: PantrixShapeSpec? = nil,
        minHeight: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        gap: CGFloat? = nil,
        progressHeight: CGFloat? = nil
    ) {
        self.shape = shape
        self.minHeight = minHeight
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.borderWidth = borderWidth
        self.iconSize = iconSize
        self.gap = gap
        self.progressHeight = progressHeight
    }

    public static let name = "fileItem"

    public static let preset = PantrixFileItemStyle(
        shape: .small,
        minHeight: 56,
        horizontalPadding: 12,
        verticalPadding: 8,
        borderWidth: 1,
        iconSize: .extraLarge,
        gap: 12,
        progressHeight: 4
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixFileItemStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixFileItemStyle(
            shape: overrides.shape("fileItem.shape"),
            minHeight: overrides.dimension("fileItem.minHeight"),
            horizontalPadding: overrides.dimension("fileItem.horizontalPadding"),
            verticalPadding: overrides.dimension("fileItem.verticalPadding"),
            borderWidth: overrides.dimension("fileItem.borderWidth"),
            iconSize: overrides.iconSize("fileItem.iconSize"),
            gap: overrides.dimension("fileItem.gap"),
            progressHeight: overrides.dimension("fileItem.progressHeight")
        )
    }

    public func merged(with other: PantrixFileItemStyle?) -> PantrixFileItemStyle {
        PantrixFileItemStyle(
            shape: other?.shape ?? shape,
            minHeight: other?.minHeight ?? minHeight,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            borderWidth: other?.borderWidth ?? borderWidth,
            iconSize: other?.iconSize ?? iconSize,
            gap: other?.gap ?? gap,
            progressHeight: other?.progressHeight ?? progressHeight
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixFileItemStyle {
        var style = self
        style.minHeight = minHeight.map { $0 * scale }
        style.horizontalPadding = horizontalPadding.map { $0 * scale }
        style.verticalPadding = verticalPadding.map { $0 * scale }
        style.gap = gap.map { $0 * scale }
        style.progressHeight = progressHeight.map { $0 * scale }
        return style
    }
}
