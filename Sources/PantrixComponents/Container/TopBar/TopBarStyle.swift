import PantrixFoundation
import SwiftUI

/// Where a `PantrixTopBar` puts its title.
public enum PantrixTopBarTitleAlignment: CaseIterable, Hashable, Sendable {
    /// At the start, after the navigation icon.
    case start
    /// In the middle of the bar, whatever stands beside it, while it fits there: the navigation bar of iOS.
    case center
}

/// The icon a `PantrixBackButton` draws.
public enum PantrixBackButtonIcon: CaseIterable, Hashable, Sendable {
    /// An arrow.
    case arrow
    /// A chevron: the back button of iOS.
    case chevron
}

/// `PantrixTopBar`'s geometry, and the icon `PantrixBackButton` draws.
public struct PantrixTopBarStyle: PantrixStyleKey {
    /// How tall the bar is, under the status bar.
    public var height: CGFloat?
    /// How tall a bar with a collapsing title is before it collapses: `height`, and under it the band that holds the
    /// title in a large type.
    public var expandedHeight: CGFloat?
    /// The room between the bar's edges and the navigation icon and the actions.
    public var horizontalPadding: CGFloat?
    /// How far the title stands from an edge of the bar that has nothing beside it.
    public var titleInset: CGFloat?
    /// The room between the navigation icon and the title, and between the title and the actions.
    public var titleGap: CGFloat?
    /// Where the title stands.
    public var titleAlignment: PantrixTopBarTitleAlignment?
    /// What a `PantrixBackButton` draws.
    public var backIcon: PantrixBackButtonIcon?

    /// A style that sets what it is given of `height`, `expandedHeight`, `horizontalPadding`, `titleInset`, `titleGap`,
    /// `titleAlignment` and `backIcon`.
    public init(
        height: CGFloat? = nil,
        expandedHeight: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        titleInset: CGFloat? = nil,
        titleGap: CGFloat? = nil,
        titleAlignment: PantrixTopBarTitleAlignment? = nil,
        backIcon: PantrixBackButtonIcon? = nil
    ) {
        self.height = height
        self.expandedHeight = expandedHeight
        self.horizontalPadding = horizontalPadding
        self.titleInset = titleInset
        self.titleGap = titleGap
        self.titleAlignment = titleAlignment
        self.backIcon = backIcon
    }

    public static let name = "topBar"

    public static let preset = PantrixTopBarStyle(
        height: 54,
        expandedHeight: 106,
        horizontalPadding: 8,
        titleInset: 16,
        titleGap: 8,
        titleAlignment: .center,
        backIcon: .chevron
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTopBarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTopBarStyle(
            height: overrides.dimension("topBar.height"),
            expandedHeight: overrides.dimension("topBar.expandedHeight"),
            horizontalPadding: overrides.dimension("topBar.horizontalPadding"),
            titleInset: overrides.dimension("topBar.titleInset"),
            titleGap: overrides.dimension("topBar.titleGap")
        )
    }

    public func merged(with other: PantrixTopBarStyle?) -> PantrixTopBarStyle {
        PantrixTopBarStyle(
            height: other?.height ?? height,
            expandedHeight: other?.expandedHeight ?? expandedHeight,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            titleInset: other?.titleInset ?? titleInset,
            titleGap: other?.titleGap ?? titleGap,
            titleAlignment: other?.titleAlignment ?? titleAlignment,
            backIcon: other?.backIcon ?? backIcon
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixTopBarStyle {
        var style = self
        style.height = height.scaled(by: scale)
        style.expandedHeight = expandedHeight.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.titleInset = titleInset.scaled(by: scale)
        style.titleGap = titleGap.scaled(by: scale)
        return style
    }

    /// How far the title stands inside the bar's own padding, beside an edge with nothing at it.
    var innerInset: CGFloat { max(0, (titleInset ?? 0) - (horizontalPadding ?? 0)) }
}

/// What a `PantrixTopBar` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
public struct PantrixTopBarColors: Hashable, Sendable {
    /// The bar's fill, which runs behind the status bar: the theme's `surface`.
    public var container: Color?
    /// The title, the subtitle, and the icons that give no colour of their own: the theme's `textPrimary`, with the
    /// subtitle in `textSecondary`, or what the theme pairs with a role's fill.
    public var content: Color?
    /// The line along the bar's bottom edge while content is scrolled under it: the theme's `divider`.
    public var divider: Color?

    /// Colours that set what they are given of `container`, `content` and `divider`.
    public init(container: Color? = nil, content: Color? = nil, divider: Color? = nil) {
        self.container = container
        self.content = content
        self.divider = divider
    }
}

/// What a top bar is painted with, every colour of it.
struct TopBarPaint: Hashable {
    let container: Color
    let title: Color
    let subtitle: Color
    /// What stands beside the title is drawn in, or nil where each thing has a colour of its own.
    let slots: Color?
    let divider: Color

    init(_ own: PantrixTopBarColors?, in theme: PantrixColors) {
        let fill = own?.container ?? theme.surface
        let isOnAGround = theme.isGround(fill)
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        let isTheThemes = isOnAGround && own?.content == nil
        container = fill
        title = content
        subtitle = isTheThemes ? theme.textSecondary : content
        slots = isTheThemes ? nil : content
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
    }
}
