import PantrixFoundation
import SwiftUI

/// The edge of the window a sheet lies along.
public enum PantrixSheetEdge: CaseIterable, Hashable, Sendable {
    /// The bottom edge. The sheet is as wide as the window up to the style's `maxWidth` and as tall as what it holds,
    /// and a drag down closes it.
    case bottom
    /// The edge a line of text ends at. The sheet is as tall as the window and the style's `sideWidth` wide, and a drag
    /// towards the edge closes it.
    case end
    /// The edge a line of text starts at: an app's menu, which a narrow window keeps in a sheet rather than beside its
    /// content.
    case start
    /// The bottom edge in a window as narrow as a phone, as a sheet that fills it, and the end edge in every wider one:
    /// a form, or the details of what was pressed. The window is asked as the sheet opens, and the sheet stays as it is
    /// while it is open.
    case adaptive
}

/// The geometry of a sheet, which `pantrixSheet` shows.
///
/// The space between the handle, the title and the content is the theme's spacing, and so is the title's from the
/// sheet's sides unless `horizontalPadding` is given.
public struct PantrixSheetStyle: PantrixStyleKey {
    /// The corners that face the app: the top two of a sheet along the bottom edge. The ones at the window's edge are
    /// square.
    public var shape: PantrixShapeSpec?
    /// The widest a sheet along the bottom edge gets. In a wider window it stays in the middle of the edge.
    public var maxWidth: CGFloat?
    /// How wide a sheet along a side is, where the window leaves it that room.
    public var sideWidth: CGFloat?
    /// What is kept clear between the sheet and the far side of the window, so that the scrim shows there and a tap on
    /// it closes the sheet.
    public var margin: CGFloat?
    /// How high the sheet floats over the scrim, which is how large its shadow is.
    public var elevation: CGFloat?
    /// How long the handle is, which a sheet along the bottom edge draws while a drag can move it.
    public var handleWidth: CGFloat?
    /// How thick the handle is.
    public var handleHeight: CGFloat?
    /// The room above and below the handle.
    public var handlePadding: CGFloat?
    /// The sheet's shadow, drawn as a web page draws one, in place of `elevation`.
    public var shadow: PantrixShadowSpec?
    /// How far the title and the cross stand from the sheet's sides: the theme's `lg` spacing unless given. What the
    /// sheet holds has its own.
    public var horizontalPadding: CGFloat?
    /// The shape of the button a side sheet's cross stands in, drawn as an outlined `PantrixIconButton` is and as large
    /// as the theme's: none unless given, and the cross stands alone.
    public var closeButtonShape: PantrixShapeSpec?

    /// A style that sets what it is given of `shape`, `maxWidth`, `sideWidth`, `margin`, `elevation`, `handleWidth`,
    /// `handleHeight`, `handlePadding`, `shadow`, `horizontalPadding` and `closeButtonShape`.
    public init(
        shape: PantrixShapeSpec? = nil,
        maxWidth: CGFloat? = nil,
        sideWidth: CGFloat? = nil,
        margin: CGFloat? = nil,
        elevation: CGFloat? = nil,
        handleWidth: CGFloat? = nil,
        handleHeight: CGFloat? = nil,
        handlePadding: CGFloat? = nil,
        shadow: PantrixShadowSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        closeButtonShape: PantrixShapeSpec? = nil
    ) {
        self.shape = shape
        self.maxWidth = maxWidth
        self.sideWidth = sideWidth
        self.margin = margin
        self.elevation = elevation
        self.handleWidth = handleWidth
        self.handleHeight = handleHeight
        self.handlePadding = handlePadding
        self.shadow = shadow
        self.horizontalPadding = horizontalPadding
        self.closeButtonShape = closeButtonShape
    }

    public static let name = "sheet"

    public static let preset = PantrixSheetStyle(
        shape: .large,
        maxWidth: 640,
        sideWidth: 400,
        margin: 44,
        elevation: 0,
        handleWidth: 36,
        handleHeight: 5,
        handlePadding: 5
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSheetStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSheetStyle(
            shape: overrides.shape("sheet.shape"),
            maxWidth: overrides.dimension("sheet.maxWidth"),
            sideWidth: overrides.dimension("sheet.sideWidth"),
            margin: overrides.dimension("sheet.margin"),
            elevation: overrides.dimension("sheet.elevation"),
            handleWidth: overrides.dimension("sheet.handleWidth"),
            handleHeight: overrides.dimension("sheet.handleHeight"),
            handlePadding: overrides.dimension("sheet.handlePadding")
        )
    }

    public func merged(with other: PantrixSheetStyle?) -> PantrixSheetStyle {
        PantrixSheetStyle(
            shape: other?.shape ?? shape,
            maxWidth: other?.maxWidth ?? maxWidth,
            sideWidth: other?.sideWidth ?? sideWidth,
            margin: other?.margin ?? margin,
            elevation: other?.elevation ?? elevation,
            handleWidth: other?.handleWidth ?? handleWidth,
            handleHeight: other?.handleHeight ?? handleHeight,
            handlePadding: other?.handlePadding ?? handlePadding,
            shadow: other?.shadow ?? shadow,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            closeButtonShape: other?.closeButtonShape ?? closeButtonShape
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSheetStyle {
        var style = self
        style.handlePadding = handlePadding.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        return style
    }
}

/// What a sheet is painted with, for one that does not take the theme's colours: a colour that is set is used, and one
/// that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the title, the
/// handle and the close icon, unless those are given too.
public struct PantrixSheetColors: Hashable, Sendable {
    /// The sheet's fill: the theme's `surface`.
    public var container: Color?
    /// The title: the theme's `textPrimary`.
    public var title: Color?
    /// The handle, as it is drawn, with its own opacity: the theme's `textSecondary` at 40 %.
    public var handle: Color?
    /// The icon of a side sheet's close button: the theme's `onSurface`.
    public var closeIcon: Color?
    /// The dimming laid over the app behind the sheet, with its own opacity: the theme's `scrim`.
    public var scrim: Color?

    /// What the sheet holds is written in, where it gives no colour of its own. On the theme's own grounds each thing
    /// in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role
    /// has that fill.
    public var content: Color?
    /// The fill of the button the cross stands in, where the style has a `closeButtonShape`: none unless given.
    public var closeContainer: Color?
    /// The edge of that button: the theme's `border`, or the colour the theme pairs with a `container` that is one of
    /// its role colours.
    public var closeBorder: Color?

    /// Colours that set what they are given of `container`, `title`, `handle`, `closeIcon`, `scrim`, `content`,
    /// `closeContainer` and `closeBorder`.
    public init(
        container: Color? = nil,
        title: Color? = nil,
        handle: Color? = nil,
        closeIcon: Color? = nil,
        scrim: Color? = nil,
        content: Color? = nil,
        closeContainer: Color? = nil,
        closeBorder: Color? = nil
    ) {
        self.container = container
        self.title = title
        self.handle = handle
        self.closeIcon = closeIcon
        self.scrim = scrim
        self.content = content
        self.closeContainer = closeContainer
        self.closeBorder = closeBorder
    }
}

/// What a sheet is painted with, every colour of it.
struct SheetPaint: Hashable {
    let container: Color
    let title: Color
    let handle: Color
    let closeIcon: Color
    let closeContainer: Color
    let closeBorder: Color
    let scrim: Color
    /// What the sheet holds is written in, or nil where each thing has the theme's default.
    let content: Color?

    init(_ own: PantrixSheetColors?, in theme: PantrixColors) {
        let onGiven = own?.container.flatMap(theme.contentColor(for:))
        container = own?.container ?? theme.surface
        title = own?.title ?? onGiven ?? theme.textPrimary
        handle = own?.handle ?? (onGiven ?? theme.textSecondary).opacity(0.4)
        closeIcon = own?.closeIcon ?? onGiven ?? theme.onSurface
        closeContainer = own?.closeContainer ?? .clear
        closeBorder = own?.closeBorder ?? onGiven ?? theme.border
        scrim = own?.scrim ?? theme.scrim
        content = own?.content ?? theme.written(on: own?.container, otherwise: title)
    }
}
