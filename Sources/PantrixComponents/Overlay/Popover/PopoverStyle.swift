import PantrixFoundation
import SwiftUI

/// Which side of its anchor a popover prefers. It takes the opposite side where the window has no room for it.
public enum PantrixPopoverSide: CaseIterable, Hashable, Sendable {
    /// Over the anchor.
    case top
    /// Under the anchor.
    case bottom
    /// Where a line of text starts: on the left in English, on the right in Arabic.
    case start
    /// Where a line of text ends.
    case end
}

/// How a popover lines up with its anchor along the side it stands on.
public enum PantrixPopoverAlignment: CaseIterable, Hashable, Sendable {
    /// Their leading edges meet, or their top edges where the popover is beside its anchor.
    case start
    /// In the middle of the anchor.
    case center
    /// Their trailing edges meet, or their bottom edges where the popover is beside its anchor.
    case end
}

/// `PantrixPopover`'s geometry: how wide and tall it gets, how far it stands from its anchor and how close it comes to
/// the edges of the window.
public struct PantrixPopoverStyle: PantrixStyleKey {
    /// The popover's corners.
    public var shape: PantrixShapeSpec?
    /// The narrowest the popover gets, however little it holds.
    public var minWidth: CGFloat?
    /// The widest the popover gets: longer text wraps.
    public var maxWidth: CGFloat?
    /// The tallest the popover gets: what it holds scrolls beyond this, under the title.
    public var maxHeight: CGFloat?
    /// How high the popover floats over the app, which is how large its shadow is.
    public var elevation: CGFloat?
    /// The room between the anchor and the popover.
    public var gap: CGFloat?
    /// What is kept clear between the popover and the edges of the window, its bars and the keyboard.
    public var margin: CGFloat?
    /// The room inside the popover's edge: the theme's `lg` unless given. A popover that holds a list of its own takes
    /// less.
    public var padding: CGFloat?
    /// The popover's shadow, drawn as a web page draws one, in place of `elevation`.
    public var shadow: PantrixShadowSpec?

    /// A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`,
    /// `margin`, `padding` and `shadow`.
    public init(
        shape: PantrixShapeSpec? = nil,
        minWidth: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        elevation: CGFloat? = nil,
        gap: CGFloat? = nil,
        margin: CGFloat? = nil,
        padding: CGFloat? = nil,
        shadow: PantrixShadowSpec? = nil
    ) {
        self.shape = shape
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.elevation = elevation
        self.gap = gap
        self.margin = margin
        self.padding = padding
        self.shadow = shadow
    }

    public static let name = "popover"

    public static let preset = PantrixPopoverStyle(
        shape: .medium,
        minWidth: 112,
        maxWidth: 320,
        maxHeight: 320,
        elevation: 8,
        gap: 8,
        margin: 8
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixPopoverStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixPopoverStyle(
            shape: overrides.shape("popover.shape"),
            minWidth: overrides.dimension("popover.minWidth"),
            maxWidth: overrides.dimension("popover.maxWidth"),
            maxHeight: overrides.dimension("popover.maxHeight"),
            elevation: overrides.dimension("popover.elevation"),
            gap: overrides.dimension("popover.gap"),
            margin: overrides.dimension("popover.margin"),
            padding: overrides.dimension("popover.padding")
        )
    }

    public func merged(with other: PantrixPopoverStyle?) -> PantrixPopoverStyle {
        PantrixPopoverStyle(
            shape: other?.shape ?? shape,
            minWidth: other?.minWidth ?? minWidth,
            maxWidth: other?.maxWidth ?? maxWidth,
            maxHeight: other?.maxHeight ?? maxHeight,
            elevation: other?.elevation ?? elevation,
            gap: other?.gap ?? gap,
            margin: other?.margin ?? margin,
            padding: other?.padding ?? padding,
            shadow: other?.shadow ?? shadow
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixPopoverStyle {
        var style = self
        style.minWidth = minWidth.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        style.margin = margin.scaled(by: scale)
        style.padding = padding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixPopover` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for what the popover
/// holds, and for the title unless that is given too.
public struct PantrixPopoverColors: Hashable, Sendable {
    /// The popover's fill: the theme's `surface`.
    public var container: Color?
    /// The title: the theme's `textPrimary`.
    public var title: Color?
    /// The hairline round the popover, which tells it from a surface of its own colour under it: the theme's `divider`
    /// on the theme's own grounds, and a share of `title` on a fill, where that line would not read. A clear colour
    /// draws none.
    public var border: Color?

    /// What the popover holds is written in, where it gives no colour of its own. On the theme's own grounds each thing
    /// in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role
    /// has that fill.
    public var content: Color?

    /// Colours that set what they are given of `container`, `title`, `border` and `content`.
    public init(
        container: Color? = nil,
        title: Color? = nil,
        border: Color? = nil,
        content: Color? = nil
    ) {
        self.container = container
        self.title = title
        self.border = border
        self.content = content
    }
}

/// What a popover is painted with, every colour of it.
struct PopoverPaint: Hashable {
    let container: Color
    let title: Color
    let border: Color
    /// What the popover holds is written in, or nil where each thing has the theme's default.
    let content: Color?

    init(_ own: PantrixPopoverColors?, in theme: PantrixColors) {
        container = own?.container ?? theme.surface
        title =
            own?.title ?? own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        border = own?.border ?? (theme.isGround(container) ? theme.divider : title.asLineOnAFill)
        content = own?.content ?? theme.written(on: own?.container, otherwise: title)
    }
}
