import PantrixFoundation
import SwiftUI

/// How a bar or a rail marks the destination that is shown.
public enum PantrixNavigationIndicator: CaseIterable, Hashable, Sendable {
    /// A pill behind the destination's icon.
    case pill
    /// Nothing but its colour.
    case none
    /// A short line under its label, and its colour.
    case underline
}

/// What a `PantrixNavigationBar` or a `PantrixNavigationRail` is painted with, for one that does not take the theme's
/// colours: a colour that is set is used, and one that is left out stays the theme's.
public struct PantrixNavigationColors: Hashable, Sendable {
    /// The bar's fill: the theme's `surface`.
    public var container: Color?
    /// The label of the current destination, under its pill: the theme's `textPrimary`. Given, the other destinations
    /// are drawn in it too.
    public var content: Color?
    /// The pill behind the current destination's icon: the primary role's `container`.
    public var selectedContainer: Color?
    /// The current destination's icon on the pill, and its label where a rail's pill goes round that too: the primary
    /// role's `onContainer`.
    public var selectedContent: Color?
    /// The current destination where there is no pill: the primary role's `color`.
    public var selectedTint: Color?
    /// The line at the bar's edge: the theme's `divider`.
    public var divider: Color?

    /// Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`,
    /// `selectedTint` and `divider`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        selectedTint: Color? = nil,
        divider: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.selectedTint = selectedTint
        self.divider = divider
    }
}

/// What one destination is painted with.
struct DestinationPaint: Hashable {
    /// The pill behind its icon, or nil for none.
    let pill: Color?
    let icon: Color
    let label: Color
}

/// What a bar or a rail is painted with, every colour of it.
struct NavigationPaint: Hashable {
    let container: Color
    let quiet: Color
    let pill: Color?
    let selectedIcon: Color
    let selectedLabel: Color
    /// Whether the pill goes round the label too.
    let holdsLabel: Bool
    let disabled: Color
    let divider: Color
    /// What stands in a rail's header is drawn in, or nil where each thing has a colour of its own.
    let slots: Color?
    let disabledPill: Color
    let disabledOnPill: Color
    let ring: Color

    init(_ own: PantrixNavigationColors?, hasPill: Bool, holdsLabel: Bool = false, in theme: PantrixColors) {
        let primary = theme.primary
        let fill = own?.container ?? theme.surface
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        // The theme writes a second and a disabled text, and draws its line, for its own grounds alone. On another
        // fill, and where the caller chose a colour, the destinations are told by the one.
        let isOnAGround = theme.isGround(fill)
        let isTheThemes = isOnAGround && own?.content == nil
        let onPill =
            own?.selectedContent
            ?? theme.contentColor(
                on: own?.selectedContainer,
                usual: primary.container,
                otherwise: primary.onContainer
            )
        // Colour alone marks the current destination where there is no pill.
        let tint = own?.selectedTint ?? (isTheThemes ? primary.color : content)
        container = fill
        quiet = isTheThemes ? theme.textSecondary : hasPill ? content : content.opacity(PantrixOpacity.quietOnFill)
        pill = hasPill ? own?.selectedContainer ?? primary.container : nil
        selectedIcon = hasPill ? onPill : tint
        selectedLabel = hasPill ? holdsLabel ? onPill : content : tint
        self.holdsLabel = hasPill && holdsLabel
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        slots = isTheThemes ? nil : content
        disabledPill = theme.disabledContainer
        disabledOnPill = theme.disabledContent
        ring = isOnAGround ? theme.focusRing : content
    }

    func destination(isCurrent: Bool, isEnabled: Bool) -> DestinationPaint {
        switch (isCurrent, isEnabled) {
        case (true, true): DestinationPaint(pill: pill, icon: selectedIcon, label: selectedLabel)
        case (true, false) where pill != nil:
            DestinationPaint(pill: disabledPill, icon: disabledOnPill, label: holdsLabel ? disabledOnPill : disabled)
        case (false, true): DestinationPaint(pill: nil, icon: quiet, label: quiet)
        default: DestinationPaint(pill: nil, icon: disabled, label: disabled)
        }
    }
}
