import PantrixFoundation
import SwiftUI

/// A row of a sidebar that is a rail: an icon, or the name's first letter, with the name in a tooltip.
struct SidebarRailRow: View {
    let item: PantrixSidebarItem
    let part: String
    let isCurrent: Bool
    /// Whether the bar at the edge marks the row.
    let isMarked: Bool
    /// Whether the name comes up in a tooltip: not where a card that has it comes up instead.
    let hasTooltip: Bool
    let look: SidebarLook
    let press: () -> Void
    private var around = Surroundings()

    init(
        item: PantrixSidebarItem,
        part: String,
        isCurrent: Bool,
        isMarked: Bool,
        hasTooltip: Bool = true,
        look: SidebarLook,
        press: @escaping () -> Void
    ) {
        self.item = item
        self.part = part
        self.isCurrent = isCurrent
        self.isMarked = isMarked
        self.hasTooltip = hasTooltip
        self.look = look
        self.press = press
    }

    private func tag(_ part: String) -> String? {
        around.partTag(part, item.tagKey ?? item.key, at: 0, in: look.tag)
    }

    var body: some View {
        let theme = around.theme
        let (fill, ink) = look.paint.destination(isCurrent: isCurrent, isEnabled: item.enabled)
        let shape = theme.shape(look.style.shape ?? .medium)
        let square = max(look.style.rowHeight ?? 0, theme.platform.minTouchTarget)
        Button(action: press) {
            PantrixBadgedBox {
                mark(ink)
            } badge: {
                if let badge = item.badge {
                    let icon = theme.iconSize(look.style.collapsedIconSize ?? .extraLarge)
                    KeptInTheRail(room: max(0, ((look.style.collapsedWidth ?? 0) - icon) / 2)) {
                        ItemBadgeMark(badge: badge)
                    }
                }
            }
            .frame(width: square, height: square)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background {
                        shape.fill(fill ?? .clear).overlay { PressCover(state: state, ink: ink, shape: shape) }
                    }
                    .focusRing(
                        state.isFocused,
                        shape: shape,
                        color: look.paint.ring(isFilled: fill != nil, ink: ink),
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
                    .contentShape(.rect)
            }
        )
        .disabled(!item.enabled)
        .modifier(SidebarStop(key: item.key, focused: look.focused))
        .accessibilityLabel(theme.strings.listed(item.label, item.badge?.accessibilityLabel))
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .checkContrast("Sidebar") { [container = look.paint.container, isEnabled = item.enabled] in
            isEnabled ? [.init("icon on its fill", ink, on: fill ?? container, need: .mark)] : []
        }
        .pantrixTestTag(tag(part))
        .modifier(TooltipModifier(text: item.label, side: .end, isEnabled: hasTooltip, tag: tag("Tooltip")))
        .frame(maxWidth: .infinity, minHeight: square + theme.spacing.xs)
        .background(alignment: .leading) { if isMarked { SidebarMarker(look: look) } }
    }

    @ViewBuilder
    private func mark(_ ink: Color) -> some View {
        let theme = around.theme
        let size = theme.iconSize(look.style.collapsedIconSize ?? .extraLarge)
        if let icon = item.icon {
            PantrixIcon(icon, size: size, tint: ink)
        } else {
            let initial = item.label.trimmingCharacters(in: .whitespaces).prefix(1)
            PantrixText(
                initial.uppercased(with: Locale(identifier: theme.locale.languageTag)),
                style: theme.typography.label.merged(
                    with: PantrixTextStyle(weight: .semibold, size: size * 0.8, lineHeight: size * 0.8)
                ),
                color: ink,
                maxLines: 1,
                role: .decorative
            )
            .frame(width: size, height: size)
        }
    }
}

/// Keeps a badge on the corner of a rail's icon inside the rail, which has some room past the icon's end: a badged box
/// puts the badge's round end on the corner, and a count so long that it would run over the rail's edge from there is
/// drawn nearer the icon's start by as much.
struct KeptInTheRail: Layout {
    let room: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews.first?.sizeThatFits(.unspecified) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let over = max(0, bounds.width - min(bounds.width, bounds.height) / 2 - room)
        subviews.first?.place(at: CGPoint(x: bounds.minX - over, y: bounds.minY), proposal: .unspecified)
    }
}

extension Substring {
    fileprivate func uppercased(with locale: Locale) -> String { String(self).uppercased(with: locale) }
}

/// A section of the rail whose destinations stand in a card beside it.
///
/// A pointer that rests on the section brings the card up, and it stays while the pointer is on either. It is in no
/// one's way then: it takes no keys, and a press beside it is the page's. A press of a finger, a key or a screen reader
/// opens the card for itself, with the keys in it, until it is closed.
struct SidebarRailPopup: View {
    let section: PantrixSidebarItem
    let holdsTheCurrent: Bool
    let selected: String?
    let look: SidebarLook
    let told: (_ isOpen: Bool) -> Void
    let select: (PantrixSidebarItem) -> Void
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @Environment(\.isUnderPantrixModal) private var isUnderModal
    /// Whether the card was pressed for.
    @State private var isOpen = false
    /// Whether it is up for a pointer, which comes and goes as it does with a tooltip.
    @State private var hover = PantrixTooltipState()
    @State private var pointer = PointerOver()
    @State private var isOverTheRow = false

    init(
        section: PantrixSidebarItem,
        holdsTheCurrent: Bool,
        selected: String?,
        look: SidebarLook,
        told: @escaping (_ isOpen: Bool) -> Void,
        select: @escaping (PantrixSidebarItem) -> Void
    ) {
        self.section = section
        self.holdsTheCurrent = holdsTheCurrent
        self.selected = selected
        self.look = look
        self.told = told
        self.select = select
    }

    var body: some View {
        let theme = around.theme
        let popover = theme.style(PantrixPopoverStyle.self)
        // Under a layer nothing is believed of a pointer.
        let isHeard = section.enabled && !isUnderModal
        let isUp = hover.visible && isHeard && !isOpen
        SidebarRailRow(
            item: section,
            part: "Section",
            isCurrent: holdsTheCurrent,
            isMarked: holdsTheCurrent,
            // One that cannot be pressed has no card to say its name in.
            hasTooltip: !section.enabled,
            look: look,
            press: press
        )
        .accessibilityValue(isOpen ? theme.strings.expanded : theme.strings.collapsed)
        .onHover {
            isOverTheRow = $0
            pointer.over(.control, $0, rest: 0, state: hover)
        }
        .anchoredOverlay(isShown: isUp, traits: traits(popover, isLabel: true), onDismiss: putAwayByAPress) { _ in
            card(popover, isWalked: false)
                .onHover { pointer.over(.label, $0, rest: 0, state: hover) }
                .onDisappear { pointer.labelGone() }
        }
        // It is the window's one card then: the next section's puts it away, and so does the Escape key.
        .pantrixTransient(isUp, onDismiss: putAway)
        .onChange(of: isHeard) { if !isHeard { putAway() } }
        .onChange(of: window.size) { putAway() }
        .anchoredOverlay(isShown: isOpen, traits: traits(popover), onDismiss: { isOpen = false }) { _ in
            card(popover, isWalked: true)
        }
    }

    private func traits(_ popover: PantrixPopoverStyle, isLabel: Bool = false) -> AnchoredTraits {
        AnchoredTraits(
            placement: AnchoredPlacement(
                side: .end,
                alignment: .start,
                gap: popover.gap ?? 0,
                margin: popover.margin ?? 0
            ),
            isLabel: isLabel,
            paneTitle: section.label,
            tag: around.partTag("Flyout", section.tagKey ?? section.key, at: 0, in: look.tag)
        )
    }

    private func card(_ popover: PantrixPopoverStyle, isWalked: Bool) -> some View {
        SidebarFlyoutCard(section: section, selected: selected, look: look, popover: popover, isWalked: isWalked) {
            isOpen = false
            putAway()
            select($0)
        }
    }

    /// A press of the pointer that brought the card up changes nothing. A key on the section presses it for itself.
    private func press() {
        guard !hover.visible || look.focused?.wrappedValue == section.key else { return }
        putAway()
        told(true)
        isOpen = true
    }

    private func putAway() {
        pointer.stop()
        hover.dismiss()
    }

    /// A press beside the card puts it away, but for the pointer's own on the section.
    private func putAwayByAPress() { if !isOverTheRow { putAway() } }
}

/// The card a section of the rail opens.
struct SidebarFlyoutCard: View {
    let section: PantrixSidebarItem
    let selected: String?
    let look: SidebarLook
    let popover: PantrixPopoverStyle
    /// Whether the card has the keyboard, whose arrows walk its rows.
    var isWalked = false
    let select: (PantrixSidebarItem) -> Void
    @Environment(\.pantrixTheme) private var theme
    @State private var walk = RowWalk()

    var body: some View {
        if isWalked { surface.walkedByKeys(walk) } else { surface }
    }

    /// The rows in the card have no focus of the rail's: the card has it, and walks them itself.
    private var rows: some View {
        var look = look
        look.focused = nil
        return SidebarFlyoutRows(section: section, selected: selected, look: look, select: select)
    }

    private var surface: some View {
        PantrixSurface(
            color: look.paint.container,
            shape: theme.shape(popover.shape ?? .medium),
            border: look.paint.divider,
            elevation: popover.elevation ?? 0
        ) {
            HuggingFrame(
                minWidth: popover.minWidth ?? 0,
                maxWidth: look.style.width ?? .infinity,
                takesIdealWidth: true
            ) {
                HuggingColumn { rows }
            }
        }
    }
}

/// The column a section of the rail has beside it, as tall as the rail.
struct SidebarPanel: View {
    let section: PantrixSidebarItem
    let selected: String?
    let look: SidebarLook
    let select: (PantrixSidebarItem) -> Void

    var body: some View {
        HStack(spacing: 0) {
            PantrixVerticalDivider(color: look.paint.divider).ignoresSafeArea(edges: .vertical)
            VStack(spacing: 0) {
                SidebarFlyoutRows(section: section, selected: selected, look: look, fills: true, select: select)
            }
            .frame(width: look.style.width)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(look.paint.container)
        }
    }
}

/// A section's name and its destinations, in a card or in a column beside the rail.
struct SidebarFlyoutRows: View {
    let section: PantrixSidebarItem
    let selected: String?
    let look: SidebarLook
    /// Whether the destinations take the height that is left.
    var fills = false
    let select: (PantrixSidebarItem) -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.rowWalk) private var walk

    var body: some View {
        let spacing = theme.spacing
        HStack(spacing: spacing.lg) {
            PantrixText(section.label, style: look.text, color: look.paint.content, maxLines: 1, role: .label)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let detail = section.detail {
                PantrixText(detail, style: theme.typography.footnote, color: look.paint.quiet, maxLines: 1)
            }
        }
        .padding(.horizontal, look.padding * 2)
        .padding(.vertical, spacing.xs)
        .padding(.top, spacing.xs)
        PantrixDivider(color: look.paint.divider).padding(.vertical, spacing.xs)
        let rows = VStack(spacing: 0) {
            ForEach(section.children) { child in
                SidebarDestination(item: child, isCurrent: child.key == selected, hasDetail: true, look: look) {
                    select(child)
                }
            }
        }
        .padding(.bottom, spacing.xs)
        if fills {
            ScrollView(.vertical) { rows }.scrollBounceBehavior(.basedOnSize)
        } else if let walk {
            WalkedScroll(walk: walk) { rows }.layoutPriority(-1)
        } else {
            HuggingScroll { rows }.layoutPriority(-1)
        }
    }
}
