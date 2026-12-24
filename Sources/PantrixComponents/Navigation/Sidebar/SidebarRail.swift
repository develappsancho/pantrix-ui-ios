import PantrixFoundation
import SwiftUI

/// A row of a sidebar that is a rail: an icon, or the name's first letter, with the name in a tooltip.
struct SidebarRailRow: View {
    let item: PantrixSidebarItem
    let part: String
    let isCurrent: Bool
    /// Whether the bar at the edge marks the row.
    let isMarked: Bool
    let look: SidebarLook
    let press: () -> Void
    private var around = Surroundings()

    init(
        item: PantrixSidebarItem,
        part: String,
        isCurrent: Bool,
        isMarked: Bool,
        look: SidebarLook,
        press: @escaping () -> Void
    ) {
        self.item = item
        self.part = part
        self.isCurrent = isCurrent
        self.isMarked = isMarked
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
        .accessibilityLabel(theme.strings.listed(item.label, item.badge?.accessibilityLabel))
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .checkContrast("Sidebar") { [container = look.paint.container, isEnabled = item.enabled] in
            isEnabled ? [.init("icon on its fill", ink, on: fill ?? container, need: .mark)] : []
        }
        .pantrixTestTag(tag(part))
        .modifier(TooltipModifier(text: item.label, side: .end, tag: tag("Tooltip")))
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
struct SidebarRailPopup: View {
    let section: PantrixSidebarItem
    let holdsTheCurrent: Bool
    let selected: String?
    let look: SidebarLook
    let told: (_ isOpen: Bool) -> Void
    let select: (PantrixSidebarItem) -> Void
    private var around = Surroundings()
    @State private var isOpen = false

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
        SidebarRailRow(
            item: section,
            part: "Section",
            isCurrent: holdsTheCurrent,
            isMarked: holdsTheCurrent,
            look: look
        ) {
            told(true)
            isOpen = true
        }
        .accessibilityValue(isOpen ? theme.strings.expanded : theme.strings.collapsed)
        .anchoredOverlay(
            isShown: isOpen,
            traits: AnchoredTraits(
                placement: AnchoredPlacement(
                    side: .end,
                    alignment: .start,
                    gap: popover.gap ?? 0,
                    margin: popover.margin ?? 0
                ),
                paneTitle: section.label,
                tag: around.partTag("Flyout", section.tagKey ?? section.key, at: 0, in: look.tag)
            ),
            onDismiss: { isOpen = false }
        ) { _ in
            SidebarFlyoutCard(section: section, selected: selected, look: look, popover: popover) {
                isOpen = false
                select($0)
            }
        }
    }
}

/// The card a section of the rail opens.
struct SidebarFlyoutCard: View {
    let section: PantrixSidebarItem
    let selected: String?
    let look: SidebarLook
    let popover: PantrixPopoverStyle
    let select: (PantrixSidebarItem) -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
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
                HuggingColumn {
                    SidebarFlyoutRows(section: section, selected: selected, look: look, select: select)
                }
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
        } else {
            HuggingScroll { rows }.layoutPriority(-1)
        }
    }
}
