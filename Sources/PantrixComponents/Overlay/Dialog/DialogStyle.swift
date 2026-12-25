import PantrixFoundation
import SwiftUI

/// The geometry of a dialog, which `pantrixDialog` shows.
///
/// The padding and the gaps between the title, the message and the actions are the theme's spacing.
public struct PantrixDialogStyle: PantrixStyleKey {
    /// The dialog's corners.
    public var shape: PantrixShapeSpec?
    /// The narrowest the dialog gets, however short what it says is.
    public var minWidth: CGFloat?
    /// The widest the dialog gets: longer text wraps. A dialog that holds content of the caller's is this wide.
    public var maxWidth: CGFloat?
    /// What is kept clear between the dialog and the window's edges, so that the scrim still shows around it in a small
    /// window.
    public var margin: CGFloat?
    /// How high the dialog floats over the scrim, which is how large its shadow is.
    public var elevation: CGFloat?
    /// The size of the icon above the title.
    public var iconSize: PantrixIconSizeSpec?
    /// The dialog's shadow, drawn as a web page draws one, in place of `elevation`.
    public var shadow: PantrixShadowSpec?
    /// How large the tile is that the icon stands in the middle of: none unless given.
    public var iconContainerSize: CGFloat?
    /// The corners of that tile: the medium step of the shape scale unless given.
    public var iconShape: PantrixShapeSpec?
    /// Where the icon, the title and the message stand across the dialog: in the middle under an icon and at the start
    /// without one, unless `leading` sets them at the start.
    public var headerAlignment: HorizontalAlignment?

    /// A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `margin`, `elevation`, `iconSize`,
    /// `shadow`, `iconContainerSize`, `iconShape` and `headerAlignment`.
    public init(
        shape: PantrixShapeSpec? = nil,
        minWidth: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        margin: CGFloat? = nil,
        elevation: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        shadow: PantrixShadowSpec? = nil,
        iconContainerSize: CGFloat? = nil,
        iconShape: PantrixShapeSpec? = nil,
        headerAlignment: HorizontalAlignment? = nil
    ) {
        self.shape = shape
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.margin = margin
        self.elevation = elevation
        self.iconSize = iconSize
        self.shadow = shadow
        self.iconContainerSize = iconContainerSize
        self.iconShape = iconShape
        self.headerAlignment = headerAlignment
    }

    public static let name = "dialog"

    public static let preset = PantrixDialogStyle(
        shape: .large,
        minWidth: 270,
        maxWidth: 400,
        margin: 24,
        elevation: 0,
        iconSize: .extraLarge
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixDialogStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixDialogStyle(
            shape: overrides.shape("dialog.shape"),
            minWidth: overrides.dimension("dialog.minWidth"),
            maxWidth: overrides.dimension("dialog.maxWidth"),
            margin: overrides.dimension("dialog.margin"),
            elevation: overrides.dimension("dialog.elevation"),
            iconSize: overrides.iconSize("dialog.iconSize")
        )
    }

    public func merged(with other: PantrixDialogStyle?) -> PantrixDialogStyle {
        PantrixDialogStyle(
            shape: other?.shape ?? shape,
            minWidth: other?.minWidth ?? minWidth,
            maxWidth: other?.maxWidth ?? maxWidth,
            margin: other?.margin ?? margin,
            elevation: other?.elevation ?? elevation,
            iconSize: other?.iconSize ?? iconSize,
            shadow: other?.shadow ?? shadow,
            iconContainerSize: other?.iconContainerSize ?? iconContainerSize,
            iconShape: other?.iconShape ?? iconShape,
            headerAlignment: other?.headerAlignment ?? headerAlignment
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixDialogStyle {
        var style = self
        style.minWidth = minWidth.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        return style
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(shape)
        hasher.combine(minWidth)
        hasher.combine(maxWidth)
        hasher.combine(margin)
    }
}

/// What a dialog is painted with, for one that does not take the theme's colours: a colour that is set is used, and one
/// that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the title, the
/// message and the icon, unless those are given too. A fill no role has does not: what reads on it is the caller's to
/// give.
public struct PantrixDialogColors: Hashable, Sendable {
    /// The dialog's fill: the theme's `surface`.
    public var container: Color?
    /// The title: the theme's `textPrimary`.
    public var title: Color?
    /// The message under the title: the theme's `textSecondary`.
    public var message: Color?
    /// The icon above the title: the primary role's `color`.
    public var icon: Color?
    /// The dimming laid over the app behind the dialog, with its own opacity: the theme's `scrim`.
    public var scrim: Color?
    /// The tile under the icon, where the style gives one: the primary role's `container`.
    public var iconContainer: Color?

    /// What the dialog holds is written in, where it gives no colour of its own. On the theme's own grounds each thing
    /// in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role
    /// has that fill.
    public var content: Color?

    /// Colours that set what they are given of `container`, `title`, `message`, `icon`, `scrim`, `iconContainer` and
    /// `content`.
    public init(
        container: Color? = nil,
        title: Color? = nil,
        message: Color? = nil,
        icon: Color? = nil,
        scrim: Color? = nil,
        iconContainer: Color? = nil,
        content: Color? = nil
    ) {
        self.container = container
        self.title = title
        self.message = message
        self.icon = icon
        self.scrim = scrim
        self.iconContainer = iconContainer
        self.content = content
    }
}

/// What a dialog is painted with, every colour of it.
struct DialogPaint: Hashable {
    let container: Color
    let title: Color
    let message: Color
    let icon: Color
    let scrim: Color
    let iconContainer: Color
    /// What the dialog holds is written in, or nil where each thing has the theme's default.
    let content: Color?

    init(_ own: PantrixDialogColors?, in theme: PantrixColors) {
        let onGiven = own?.container.flatMap(theme.contentColor(for:))
        container = own?.container ?? theme.surface
        title = own?.title ?? onGiven ?? theme.textPrimary
        message = own?.message ?? onGiven ?? theme.textSecondary
        icon = own?.icon ?? onGiven ?? theme.primary.color
        scrim = own?.scrim ?? theme.scrim
        iconContainer = own?.iconContainer ?? theme.primary.container
        content = own?.content ?? theme.written(on: own?.container, otherwise: title)
    }
}
