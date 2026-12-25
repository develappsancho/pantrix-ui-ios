import PantrixFoundation
import SwiftUI

/// `PantrixSwitchButton`'s track and its thumb.
///
/// The thumb has a size for each state, for a design whose thumb grows as it is turned on and while it is held. iOS's
/// own never changes its size, and neither does Pantrix's here.
public struct PantrixSwitchStyle: PantrixStyleKey {
    /// The track's width, its edge included.
    public var trackWidth: CGFloat?
    /// The track's height, its edge included. The track's ends are as round as it is tall.
    public var trackHeight: CGFloat?
    /// The thumb's width and height while the switch is off.
    public var thumbSizeOff: CGFloat?
    /// The thumb's width and height while the switch is on.
    public var thumbSizeOn: CGFloat?
    /// The thumb's width and height while it is pressed or dragged.
    public var thumbSizePressed: CGFloat?
    /// How thick the edge of a track that is off is. Nought draws none.
    public var strokeWidth: CGFloat?
    /// Whether the thumb is white whatever the theme and the state, as iOS has it, and not in the colour paired with
    /// its track.
    public var thumbAlwaysLight: Bool?
    /// How far the thumb stands above the track, which its shadow shows. Nought draws none.
    public var thumbShadow: CGFloat?

    /// A style that sets what it is given of `trackWidth`, `trackHeight`, `thumbSizeOff`, `thumbSizeOn`,
    /// `thumbSizePressed`, `strokeWidth`, `thumbAlwaysLight` and `thumbShadow`.
    public init(
        trackWidth: CGFloat? = nil,
        trackHeight: CGFloat? = nil,
        thumbSizeOff: CGFloat? = nil,
        thumbSizeOn: CGFloat? = nil,
        thumbSizePressed: CGFloat? = nil,
        strokeWidth: CGFloat? = nil,
        thumbAlwaysLight: Bool? = nil,
        thumbShadow: CGFloat? = nil
    ) {
        self.trackWidth = trackWidth
        self.trackHeight = trackHeight
        self.thumbSizeOff = thumbSizeOff
        self.thumbSizeOn = thumbSizeOn
        self.thumbSizePressed = thumbSizePressed
        self.strokeWidth = strokeWidth
        self.thumbAlwaysLight = thumbAlwaysLight
        self.thumbShadow = thumbShadow
    }

    public static let name = "switch"

    public static let preset = PantrixSwitchStyle(
        trackWidth: 51,
        trackHeight: 31,
        thumbSizeOff: 27,
        thumbSizeOn: 27,
        thumbSizePressed: 27,
        strokeWidth: 0,
        thumbAlwaysLight: true,
        thumbShadow: 2
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSwitchStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSwitchStyle(
            trackWidth: overrides.dimension("switch.trackWidth"),
            trackHeight: overrides.dimension("switch.trackHeight"),
            thumbSizeOff: overrides.dimension("switch.thumbSizeOff"),
            thumbSizeOn: overrides.dimension("switch.thumbSizeOn"),
            thumbSizePressed: overrides.dimension("switch.thumbSizePressed"),
            strokeWidth: overrides.dimension("switch.strokeWidth"),
            thumbAlwaysLight: overrides.flag("switch.thumbAlwaysLight"),
            thumbShadow: overrides.dimension("switch.thumbShadow")
        )
    }

    public func merged(with other: PantrixSwitchStyle?) -> PantrixSwitchStyle {
        PantrixSwitchStyle(
            trackWidth: other?.trackWidth ?? trackWidth,
            trackHeight: other?.trackHeight ?? trackHeight,
            thumbSizeOff: other?.thumbSizeOff ?? thumbSizeOff,
            thumbSizeOn: other?.thumbSizeOn ?? thumbSizeOn,
            thumbSizePressed: other?.thumbSizePressed ?? thumbSizePressed,
            strokeWidth: other?.strokeWidth ?? strokeWidth,
            thumbAlwaysLight: other?.thumbAlwaysLight ?? thumbAlwaysLight,
            thumbShadow: other?.thumbShadow ?? thumbShadow
        )
    }

    /// Nothing here is air: the track, its thumb and its edge stay as they are.
    public func scaled(by scale: CGFloat) -> PantrixSwitchStyle { self }

    func thumbSize(isHeld: Bool, isOn: Bool) -> CGFloat {
        (isHeld ? thumbSizePressed : isOn ? thumbSizeOn : thumbSizeOff) ?? 0
    }

    /// What the thumb's shadow is drawn in.
    static let shadow = Color.black.opacity(0.24)
    /// The colour of a thumb that is always light.
    static let light = Color.white
}

/// What a `PantrixSwitchButton` is painted with, for one that does not take the theme's: a colour that is set is used,
/// and one that is left out stays the theme's role.
public struct PantrixSwitchColors: Hashable, Sendable {
    /// The track's fill when the switch is on: the theme's `primary`.
    public var checkedTrack: Color?
    /// The thumb when the switch is on: white where the style keeps it light, or else the colour that stands out on
    /// `checkedTrack`.
    public var checkedThumb: Color?
    /// The track's fill when the switch is off: a tint of the theme's `borderStrong`.
    public var uncheckedTrack: Color?
    /// The thumb when the switch is off: white where the style keeps it light, or else the colour that stands out on
    /// `uncheckedTrack`.
    public var uncheckedThumb: Color?
    /// The edge of a track that is off, where the style draws one: the theme's `borderStrong`.
    public var border: Color?

    /// Colours that set what they are given of `checkedTrack`, `checkedThumb`, `uncheckedTrack`, `uncheckedThumb` and
    /// `border`.
    public init(
        checkedTrack: Color? = nil,
        checkedThumb: Color? = nil,
        uncheckedTrack: Color? = nil,
        uncheckedThumb: Color? = nil,
        border: Color? = nil
    ) {
        self.checkedTrack = checkedTrack
        self.checkedThumb = checkedThumb
        self.uncheckedTrack = uncheckedTrack
        self.uncheckedThumb = uncheckedThumb
        self.border = border
    }
}

/// What a switch is painted with in the state it is in.
struct SwitchPaint: Hashable {
    let on: Color
    let off: Color
    let thumbOn: Color
    let thumbOff: Color
    /// The edge of a track that is off, or nil for none.
    let edge: Color?

    init(_ own: PantrixSwitchColors?, in theme: PantrixColors, isLight: Bool, isEnabled: Bool) {
        guard isEnabled else {
            (on, off) = (theme.disabledContainer, theme.disabledContainer)
            (thumbOn, thumbOff, edge) = (theme.disabledContent, theme.disabledContent, nil)
            return
        }
        // The strong edge, and not a box's soft one: a switch that is off has to be seen before it is turned on.
        let mark = theme.borderStrong
        let tint = mark.opacity(PantrixOpacity.switchOff)
        let light = isLight ? PantrixSwitchStyle.light : nil
        on = own?.checkedTrack ?? theme.primary.color
        off = own?.uncheckedTrack ?? tint
        thumbOn =
            own?.checkedThumb ?? light
            ?? theme.contentColor(on: own?.checkedTrack, usual: theme.primary.color, otherwise: theme.primary.onColor)
        thumbOff =
            own?.uncheckedThumb ?? light
            ?? theme.contentColor(on: own?.uncheckedTrack, usual: tint, otherwise: mark)
        edge = own?.border ?? mark
    }
}
