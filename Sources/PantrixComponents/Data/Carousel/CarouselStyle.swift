import PantrixFoundation
import SwiftUI

/// What says where a carousel is, under its slides.
public enum PantrixCarouselIndicator: CaseIterable, Hashable, Sendable {
    /// A dot for each slide, the current one in the brand's colour. More slides than a row of dots tells at a glance,
    /// more than ten, are counted instead.
    case dots
    /// The slide's number and how many there are, as `3 / 12`.
    case count
    /// Nothing. The slides say where they are themselves, or what the caller puts beside them does.
    case none
}

/// When a carousel shows its two buttons, which turn it back a slide and on a slide.
public enum PantrixCarouselControls: CaseIterable, Hashable, Sendable {
    /// Always.
    case always
    /// While a pointer is over the carousel, on an iPad with a mouse or a trackpad, or the keyboard's focus is in it:
    /// with no swipe, the buttons are how the slides are turned.
    case withoutTouch
    /// Never: the slides are turned by a swipe, by the arrow keys, and by what the caller puts beside them.
    case never
}

/// Where what says where a carousel is, and its buttons, stand.
public enum PantrixCarouselPlacement: CaseIterable, Hashable, Sendable {
    /// Under the slides, in a row of their own.
    case below
    /// Over the slides, as on a gallery of pictures: the two buttons at the slides' sides, half way up, and what says
    /// where the carousel is at their foot. Each stands on a fill of the carousel's own and takes no room.
    case overlaid
}

/// `PantrixCarousel`'s geometry and what it shows under its slides.
public struct PantrixCarouselStyle: PantrixStyleKey {
    /// The room between two slides.
    public var pageSpacing: CGFloat?
    /// How much room is kept at each side of the current slide, in which its neighbours show.
    public var peek: CGFloat?
    /// How large a dot of the indicator is.
    public var indicatorSize: CGFloat?
    /// The room between two dots.
    public var indicatorGap: CGFloat?
    /// The room between the slides and what is under them, or between what stands over the slides and their edges.
    public var indicatorSpacing: CGFloat?
    /// What says where the carousel is.
    public var indicator: PantrixCarouselIndicator?
    /// When the two buttons are shown.
    public var controls: PantrixCarouselControls?
    /// Whether those stand under the slides or over them.
    public var placement: PantrixCarouselPlacement?

    /// A style that sets what it is given of `pageSpacing`, `peek`, `indicatorSize`, `indicatorGap`,
    /// `indicatorSpacing`, `indicator`, `controls` and `placement`.
    public init(
        pageSpacing: CGFloat? = nil,
        peek: CGFloat? = nil,
        indicatorSize: CGFloat? = nil,
        indicatorGap: CGFloat? = nil,
        indicatorSpacing: CGFloat? = nil,
        indicator: PantrixCarouselIndicator? = nil,
        controls: PantrixCarouselControls? = nil,
        placement: PantrixCarouselPlacement? = nil
    ) {
        self.pageSpacing = pageSpacing
        self.peek = peek
        self.indicatorSize = indicatorSize
        self.indicatorGap = indicatorGap
        self.indicatorSpacing = indicatorSpacing
        self.indicator = indicator
        self.controls = controls
        self.placement = placement
    }

    public static let name = "carousel"

    public static let preset = PantrixCarouselStyle(
        pageSpacing: 8,
        peek: 0,
        indicatorSize: 8,
        indicatorGap: 8,
        indicatorSpacing: 12,
        indicator: .dots,
        controls: .withoutTouch,
        placement: .below
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCarouselStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCarouselStyle(
            pageSpacing: overrides.dimension("carousel.pageSpacing"),
            peek: overrides.dimension("carousel.peek"),
            indicatorSize: overrides.dimension("carousel.indicatorSize"),
            indicatorGap: overrides.dimension("carousel.indicatorGap"),
            indicatorSpacing: overrides.dimension("carousel.indicatorSpacing")
        )
    }

    public func merged(with other: PantrixCarouselStyle?) -> PantrixCarouselStyle {
        PantrixCarouselStyle(
            pageSpacing: other?.pageSpacing ?? pageSpacing,
            peek: other?.peek ?? peek,
            indicatorSize: other?.indicatorSize ?? indicatorSize,
            indicatorGap: other?.indicatorGap ?? indicatorGap,
            indicatorSpacing: other?.indicatorSpacing ?? indicatorSpacing,
            indicator: other?.indicator ?? indicator,
            controls: other?.controls ?? controls,
            placement: other?.placement ?? placement
        )
    }

    /// The rooms follow the density. A dot does not.
    public func scaled(by scale: CGFloat) -> PantrixCarouselStyle {
        var style = self
        style.pageSpacing = pageSpacing.scaled(by: scale)
        style.peek = peek.scaled(by: scale)
        style.indicatorGap = indicatorGap.scaled(by: scale)
        style.indicatorSpacing = indicatorSpacing.scaled(by: scale)
        return style
    }
}

/// What a `PantrixCarousel` is painted with under its slides, for a carousel that does not take the theme's colours: a
/// colour that is set is used, and one that is left out stays the theme's. The slides are the caller's own.
///
/// On a fill the current dot and the buttons are in what is written there, and the other dots in a share of it.
public struct PantrixCarouselColors: Hashable, Sendable {
    /// The dot of the current slide: the primary role's `color`.
    public var indicator: Color?
    /// The dots of the other slides: the theme's `borderStrong`.
    public var indicatorTrack: Color?
    /// The buttons: the theme's `onSurface`.
    public var control: Color?
    /// The fill behind the dots and behind each button where they stand over the slides: the theme's `onSurface`,
    /// thinned so that the slide shows through it. A role's colour brings the colour the theme pairs with it for what
    /// is written on it.
    public var overlay: Color?

    /// Colours that set what they are given of `indicator`, `indicatorTrack`, `control` and `overlay`.
    public init(indicator: Color? = nil, indicatorTrack: Color? = nil, control: Color? = nil, overlay: Color? = nil) {
        self.indicator = indicator
        self.indicatorTrack = indicatorTrack
        self.control = control
        self.overlay = overlay
    }
}

/// What is under a carousel's slides, or over them, is painted with, each colour settled.
struct CarouselPaint: Hashable {
    let indicator: Color
    let track: Color
    let control: Color
    let disabledControl: Color
    /// The fill the parts stand on over the slides, or nil under them.
    let overlay: Color?
    /// What is written on the fill the parts stand on, or nil on the theme's own grounds.
    let written: Color?

    /// - Parameter around: What is written on the fill the carousel stands on, or nil on the theme's own grounds.
    init(_ own: PantrixCarouselColors?, isOverlaid: Bool, around: Color?, in theme: PantrixColors) {
        let written =
            isOverlaid
            ? theme.contentColor(on: own?.overlay, usual: theme.onSurface, otherwise: theme.textInverse) : around
        self.written = written
        control = own?.control ?? written ?? theme.onSurface
        // The theme's disabled colour is one for its own grounds. On a fill, and where the caller chose the buttons'
        // colour, a button that cannot be pressed keeps a share of that colour.
        disabledControl =
            own?.control == nil && written == nil ? theme.disabledContent : control.disabledOnAFill
        indicator = own?.indicator ?? written ?? theme.primary.color
        track = own?.indicatorTrack ?? written?.asLineOnAFill ?? theme.borderStrong
        overlay = isOverlaid ? own?.overlay ?? theme.onSurface.opacity(0.6) : nil
    }
}
