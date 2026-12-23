import PantrixFoundation
import SwiftUI

/// How a command palette is shown.
public enum PantrixCommandPalettePresentation: CaseIterable, Hashable, Sendable {
    /// A panel near the top of the window, over a scrim.
    case panel
    /// Over the whole window, the field at its top with a button beside it that closes the palette.
    case fullScreen
    /// Over the whole window where that is as narrow as a phone, and a panel in every wider one. The window is asked as
    /// the palette opens.
    case adaptive

    @MainActor
    func fillsTheWindow(_ overlay: PantrixOverlayWindow) -> Bool {
        self == .fullScreen || (self == .adaptive && overlay.window.isNarrow)
    }
}

/// The geometry of a command palette: the panel, where it stands, and the rows of its list.
public struct PantrixCommandPaletteStyle: PantrixStyleKey {
    /// The panel's corners.
    public var shape: PantrixShapeSpec?
    /// The widest the panel grows in a wide window.
    public var maxWidth: CGFloat?
    /// The tallest the panel grows in a tall window. A lower window, and the keyboard, make it less.
    public var maxHeight: CGFloat?
    /// The panel's shadow.
    public var elevation: CGFloat?
    /// The least room between the panel and the window's safe area.
    public var margin: CGFloat?
    /// The room above the panel, past `margin`.
    public var topSpace: CGFloat?
    /// The least height of a command's row, where a finger does not need more.
    public var itemHeight: CGFloat?
    /// The room between a row's sides and what it holds, and a heading's.
    public var itemHorizontalPadding: CGFloat?
    /// The size of a command's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between a command's icon, its label and its shortcut.
    public var iconGap: CGFloat?

    /// A style that sets what it is given of `shape`, `maxWidth`, `maxHeight`, `elevation`, `margin`, `topSpace`,
    /// `itemHeight`, `itemHorizontalPadding`, `iconSize` and `iconGap`.
    public init(
        shape: PantrixShapeSpec? = nil,
        maxWidth: CGFloat? = nil,
        maxHeight: CGFloat? = nil,
        elevation: CGFloat? = nil,
        margin: CGFloat? = nil,
        topSpace: CGFloat? = nil,
        itemHeight: CGFloat? = nil,
        itemHorizontalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        iconGap: CGFloat? = nil
    ) {
        self.shape = shape
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.elevation = elevation
        self.margin = margin
        self.topSpace = topSpace
        self.itemHeight = itemHeight
        self.itemHorizontalPadding = itemHorizontalPadding
        self.iconSize = iconSize
        self.iconGap = iconGap
    }

    public static let name = "commandPalette"

    public static let preset = PantrixCommandPaletteStyle(
        shape: .large,
        maxWidth: 400,
        maxHeight: 420,
        elevation: 0,
        margin: 24,
        topSpace: 0,
        itemHeight: 44,
        itemHorizontalPadding: 16,
        iconSize: .extraLarge,
        iconGap: 12
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCommandPaletteStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCommandPaletteStyle(
            shape: overrides.shape("commandPalette.shape"),
            maxWidth: overrides.dimension("commandPalette.maxWidth"),
            maxHeight: overrides.dimension("commandPalette.maxHeight"),
            elevation: overrides.dimension("commandPalette.elevation"),
            margin: overrides.dimension("commandPalette.margin"),
            topSpace: overrides.dimension("commandPalette.topSpace"),
            itemHeight: overrides.dimension("commandPalette.itemHeight"),
            itemHorizontalPadding: overrides.dimension("commandPalette.itemHorizontalPadding"),
            iconSize: overrides.iconSize("commandPalette.iconSize"),
            iconGap: overrides.dimension("commandPalette.iconGap")
        )
    }

    public func merged(with other: PantrixCommandPaletteStyle?) -> PantrixCommandPaletteStyle {
        PantrixCommandPaletteStyle(
            shape: other?.shape ?? shape,
            maxWidth: other?.maxWidth ?? maxWidth,
            maxHeight: other?.maxHeight ?? maxHeight,
            elevation: other?.elevation ?? elevation,
            margin: other?.margin ?? margin,
            topSpace: other?.topSpace ?? topSpace,
            itemHeight: other?.itemHeight ?? itemHeight,
            itemHorizontalPadding: other?.itemHorizontalPadding ?? itemHorizontalPadding,
            iconSize: other?.iconSize ?? iconSize,
            iconGap: other?.iconGap ?? iconGap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixCommandPaletteStyle {
        var style = self
        style.margin = margin.scaled(by: scale)
        style.topSpace = topSpace.scaled(by: scale)
        style.itemHeight = itemHeight.scaled(by: scale)
        style.itemHorizontalPadding = itemHorizontalPadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        return style
    }
}

/// What a command palette is painted with, in place of the theme's colours: a colour that is set is used, and one that
/// is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for what is written
/// on the panel, unless `content` is given too, and a `highlightedContainer` brings its pair for the highlighted row.
public struct PantrixCommandPaletteColors: Hashable, Sendable {
    /// The panel's fill: the theme's `surface`.
    public var container: Color?
    /// A command's label and its icon: the theme's `textPrimary`.
    public var content: Color?
    /// The fill behind the command the return key runs: the primary role's `container`.
    public var highlightedContainer: Color?
    /// That command's label, icon and shortcut: the primary role's `onContainer`.
    public var highlightedContent: Color?
    /// A group's heading, a shortcut, and what stands in the list's place where nothing matches: the theme's
    /// `textSecondary` on the theme's own grounds, and `content` on another fill.
    public var heading: Color?
    /// The dimming laid over the app behind the palette, with its own opacity: the theme's `scrim`.
    public var scrim: Color?

    /// Colours that set what they are given of `container`, `content`, `highlightedContainer`, `highlightedContent`,
    /// `heading` and `scrim`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        highlightedContainer: Color? = nil,
        highlightedContent: Color? = nil,
        heading: Color? = nil,
        scrim: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.highlightedContainer = highlightedContainer
        self.highlightedContent = highlightedContent
        self.heading = heading
        self.scrim = scrim
    }
}

/// What a command palette is painted with, every colour of it.
struct CommandPalettePaint: Hashable {
    let container: Color
    let content: Color
    let highlightedContainer: Color
    let highlightedContent: Color
    let heading: Color
    let scrim: Color
    let disabled: Color
    let line: Color

    init(_ own: PantrixCommandPaletteColors?, in theme: PantrixColors) {
        let fill = own?.container ?? theme.surface
        let isOnAGround = theme.isGround(fill)
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        container = fill
        self.content = content
        highlightedContainer = own?.highlightedContainer ?? theme.primary.container
        highlightedContent =
            own?.highlightedContent
            ?? theme.contentColor(
                on: own?.highlightedContainer,
                usual: theme.primary.container,
                otherwise: theme.primary.onContainer
            )
        // The theme writes its quieter texts and draws its lines for its own grounds.
        heading = own?.heading ?? (isOnAGround ? theme.textSecondary : content)
        scrim = own?.scrim ?? theme.scrim
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        line = isOnAGround ? theme.divider : content.asLineOnAFill
    }
}
