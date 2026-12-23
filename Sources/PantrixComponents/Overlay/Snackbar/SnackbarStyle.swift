import PantrixFoundation
import SwiftUI

/// Where a `PantrixSnackbarHost` shows its snackbars.
public enum PantrixSnackbarPlacement: CaseIterable, Hashable, Sendable {
    /// Along the top edge, in the middle.
    case top
    /// In the bottom corner a line of text starts at.
    case bottomStart
    /// Along the bottom edge, in the middle.
    case bottomCenter
    /// In the bottom corner a line of text ends at.
    case bottomEnd

    var alignment: Alignment {
        switch self {
        case .top: .top
        case .bottomStart: .bottomLeading
        case .bottomCenter: .bottom
        case .bottomEnd: .bottomTrailing
        }
    }
}

/// Where a `PantrixSnackbarHost` shows its snackbars, and their geometry.
public struct PantrixSnackbarStyle: PantrixStyleKey {
    /// Where the host shows its snackbars: along the top edge.
    public var placement: PantrixSnackbarPlacement?
    /// The snackbar's corners.
    public var shape: PantrixShapeSpec?
    /// The widest a snackbar gets. In a narrower host it spans the host, less the margin.
    public var maxWidth: CGFloat?
    /// The height of a snackbar whose message fits on one line.
    public var minHeight: CGFloat?
    /// What is kept clear between a snackbar and the host's edges, inside the window's safe area.
    public var margin: CGFloat?
    /// How high the snackbar floats over the app, which is how large its shadow is.
    public var elevation: CGFloat?

    /// A style that sets what it is given of `placement`, `shape`, `maxWidth`, `minHeight`, `margin` and `elevation`.
    public init(
        placement: PantrixSnackbarPlacement? = nil,
        shape: PantrixShapeSpec? = nil,
        maxWidth: CGFloat? = nil,
        minHeight: CGFloat? = nil,
        margin: CGFloat? = nil,
        elevation: CGFloat? = nil
    ) {
        self.placement = placement
        self.shape = shape
        self.maxWidth = maxWidth
        self.minHeight = minHeight
        self.margin = margin
        self.elevation = elevation
    }

    public static let name = "snackbar"

    public static let preset = PantrixSnackbarStyle(
        placement: .top,
        shape: .large,
        maxWidth: 600,
        minHeight: 48,
        margin: 12,
        elevation: 6
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSnackbarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSnackbarStyle(
            shape: overrides.shape("snackbar.shape"),
            maxWidth: overrides.dimension("snackbar.maxWidth"),
            minHeight: overrides.dimension("snackbar.minHeight"),
            margin: overrides.dimension("snackbar.margin"),
            elevation: overrides.dimension("snackbar.elevation")
        )
    }

    public func merged(with other: PantrixSnackbarStyle?) -> PantrixSnackbarStyle {
        PantrixSnackbarStyle(
            placement: other?.placement ?? placement,
            shape: other?.shape ?? shape,
            maxWidth: other?.maxWidth ?? maxWidth,
            minHeight: other?.minHeight ?? minHeight,
            margin: other?.margin ?? margin,
            elevation: other?.elevation ?? elevation
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSnackbarStyle {
        var style = self
        style.minHeight = minHeight.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        return style
    }
}

/// What the snackbars of a `PantrixSnackbarHost` are painted with, for a host that does not take their tones' colours:
/// a colour that is set is used on every snackbar of the host, and one that is left out stays the tone's.
public struct PantrixSnackbarColors: Hashable, Sendable {
    /// The snackbar's fill: the `color` of its tone's role.
    public var container: Color?
    /// The message, the icon, the action's label and the cross: what the theme pairs with `container`, or the `onColor`
    /// of the tone's role.
    public var content: Color?

    /// Colours that set what they are given of `container` and `content`.
    public init(container: Color? = nil, content: Color? = nil) {
        self.container = container
        self.content = content
    }
}

/// What a snackbar is painted with, every colour of it.
struct SnackbarPaint: Hashable {
    let container: Color
    let content: Color

    init(_ own: PantrixSnackbarColors?, tone: PantrixSnackbarTone, in theme: PantrixColors) {
        let role = tone.role(in: theme)
        container = own?.container ?? role.color
        content =
            own?.content ?? theme.contentColor(on: own?.container, usual: role.color, otherwise: role.onColor)
    }
}
