import PantrixFoundation
import SwiftUI

/// `PantrixTooltip`'s geometry: how large the label is, how far it stands from what it names, how close it comes to the
/// edges of the window, and how long a pointer rests on a control before its tooltip appears.
public struct PantrixTooltipStyle: PantrixStyleKey {
    /// The label's corners.
    public var shape: PantrixShapeSpec?
    /// The room between the text and the label's leading and trailing edges.
    public var horizontalPadding: CGFloat?
    /// The room between the text and the label's top and bottom edges.
    public var verticalPadding: CGFloat?
    /// The widest the label gets: longer text wraps.
    public var maxWidth: CGFloat?
    /// The room between what the tooltip names and the tooltip.
    public var gap: CGFloat?
    /// What is kept clear between the tooltip and the edges of the window, its bars and the keyboard.
    public var margin: CGFloat?
    /// How high the label floats over the app, which is how large its shadow is.
    public var elevation: CGFloat?
    /// How long a pointer rests on a control before its tooltip appears, in milliseconds.
    public var pointerRestMillis: Int?

    /// A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `maxWidth`, `gap`,
    /// `margin`, `elevation` and `pointerRestMillis`.
    public init(
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        gap: CGFloat? = nil,
        margin: CGFloat? = nil,
        elevation: CGFloat? = nil,
        pointerRestMillis: Int? = nil
    ) {
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.maxWidth = maxWidth
        self.gap = gap
        self.margin = margin
        self.elevation = elevation
        self.pointerRestMillis = pointerRestMillis
    }

    public static let name = "tooltip"

    public static let preset = PantrixTooltipStyle(
        shape: .small,
        horizontalPadding: 10,
        verticalPadding: 6,
        maxWidth: 240,
        gap: 6,
        margin: 8,
        elevation: 0,
        pointerRestMillis: 400
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTooltipStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTooltipStyle(
            shape: overrides.shape("tooltip.shape"),
            horizontalPadding: overrides.dimension("tooltip.horizontalPadding"),
            verticalPadding: overrides.dimension("tooltip.verticalPadding"),
            maxWidth: overrides.dimension("tooltip.maxWidth"),
            gap: overrides.dimension("tooltip.gap"),
            margin: overrides.dimension("tooltip.margin"),
            elevation: overrides.dimension("tooltip.elevation"),
            pointerRestMillis: overrides.millis("tooltip.pointerRestMillis")
        )
    }

    public func merged(with other: PantrixTooltipStyle?) -> PantrixTooltipStyle {
        PantrixTooltipStyle(
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            maxWidth: other?.maxWidth ?? maxWidth,
            gap: other?.gap ?? gap,
            margin: other?.margin ?? margin,
            elevation: other?.elevation ?? elevation,
            pointerRestMillis: other?.pointerRestMillis ?? pointerRestMillis
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixTooltipStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        return style
    }
}

/// What a `PantrixTooltip` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the text, unless
/// `content` is given too.
public struct PantrixTooltipColors: Hashable, Sendable {
    /// The label's fill: the theme's `onSurface`, the tone opposite the theme's grounds.
    public var container: Color?
    /// The label's text: the theme's `textInverse`, which reads on that tone.
    public var content: Color?

    /// Colours that set what they are given of `container` and `content`.
    public init(container: Color? = nil, content: Color? = nil) {
        self.container = container
        self.content = content
    }
}

/// What a tooltip is painted with, every colour of it.
struct TooltipPaint: Hashable {
    let container: Color
    let content: Color

    init(_ own: PantrixTooltipColors?, in theme: PantrixColors) {
        container = own?.container ?? theme.onSurface
        content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.onSurface, otherwise: theme.textInverse)
    }
}
