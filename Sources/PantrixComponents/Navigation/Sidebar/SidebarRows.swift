import PantrixFoundation
import SwiftUI

/// What the rows of a sidebar are drawn with.
struct SidebarLook {
    let style: PantrixSidebarStyle
    let paint: SidebarPaint
    let text: PantrixTextStyle
    let title: PantrixTextStyle
    let tag: String?
    /// The row that has the keyboard's focus, by its key, or nil where the rows are walked in another way.
    var focused: FocusState<String?>.Binding?

    var padding: CGFloat { style.horizontalPadding ?? 0 }
}

/// Makes a row one that the keyboard's focus is taken to by its key.
struct SidebarStop: ViewModifier {
    let key: String
    let focused: FocusState<String?>.Binding?

    func body(content: Content) -> some View {
        if let focused { content.focused(focused, equals: key) } else { content }
    }
}

/// Makes a row one of those a card's arrows walk, where it stands in a card that has the keyboard.
struct SidebarStep: ViewModifier {
    let isEnabled: Bool
    let shape: PantrixShape
    let ring: Color
    let press: () -> Void
    @Environment(\.rowWalk) private var walk

    func body(content: Content) -> some View {
        if walk == nil {
            content
        } else {
            content.walkedRow(isEnabled: isEnabled, shape: shape, ring: ring, press: press)
        }
    }
}

/// What a group of rows is called, in capitals.
struct SidebarGroupTitle: View {
    let title: String
    let look: SidebarLook
    let isFirst: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(
            title.uppercased(with: Locale(identifier: theme.locale.languageTag)),
            style: look.title,
            color: look.paint.quiet,
            maxLines: 1,
            role: .heading(level: 2)
        )
        // A screen reader would spell capitals out.
        .accessibilityLabel(title)
        .padding(.horizontal, look.padding * 2)
        .padding(.top, isFirst ? theme.spacing.xs : theme.spacing.lg)
        .padding(.bottom, theme.spacing.xs)
    }
}

/// A row of the column: its name with what stands beside it, on the fill of the row that is shown.
struct SidebarRow<End: View>: View {
    let item: PantrixSidebarItem
    let part: String
    let fill: Color?
    let ink: Color
    /// Whether the row's name is a step heavier than the others'.
    var isHeavier = false
    var isInside = false
    let look: SidebarLook
    let press: () -> Void
    @ViewBuilder let end: End
    private var around = Surroundings()

    init(
        item: PantrixSidebarItem,
        part: String,
        fill: Color?,
        ink: Color,
        isHeavier: Bool = false,
        isInside: Bool = false,
        look: SidebarLook,
        press: @escaping () -> Void,
        @ViewBuilder end: () -> End
    ) {
        self.item = item
        self.part = part
        self.fill = fill
        self.ink = ink
        self.isHeavier = isHeavier
        self.isInside = isInside
        self.look = look
        self.press = press
        self.end = end()
    }

    var body: some View {
        let theme = around.theme
        let style = look.style
        let shape = theme.shape(style.shape ?? .medium)
        let height = (isInside ? style.childRowHeight : style.rowHeight) ?? 0
        Button(action: press) {
            HStack(spacing: style.iconGap) {
                if let icon = item.icon {
                    PantrixIcon(icon, size: theme.iconSize(style.iconSize ?? .large), tint: ink)
                }
                PantrixText(
                    item.label,
                    style: isHeavier ? look.text.aStepHeavier : look.text,
                    color: ink,
                    maxLines: 1,
                    role: .label
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                end
            }
            .padding(.leading, look.padding + (isInside ? style.childIndent ?? 0 : 0))
            .padding(.trailing, look.padding)
            .frame(minHeight: max(height, theme.platform.minTouchTarget))
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background(fill ?? .clear)
                    .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
                    .clipShape(shape)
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
        .modifier(
            SidebarStep(
                isEnabled: item.enabled,
                shape: shape,
                ring: look.paint.ring(isFilled: fill != nil, ink: ink),
                press: press
            )
        )
        .checkContrast("Sidebar") { [ink, fill, container = look.paint.container, isEnabled = item.enabled] in
            isEnabled ? [.init("content on its fill", ink, on: fill ?? container, need: .text)] : []
        }
        .pantrixTestTag(around.partTag(part, item.tagKey ?? item.key, at: 0, in: look.tag))
        .padding(.horizontal, look.padding)
    }
}

/// A row that leads to a page.
struct SidebarDestination: View {
    let item: PantrixSidebarItem
    let isCurrent: Bool
    var isInside = false
    /// Whether the word at the row's end is shown.
    var hasDetail = false
    let look: SidebarLook
    let select: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let (fill, ink) = look.paint.destination(isCurrent: isCurrent, isEnabled: item.enabled)
        SidebarRow(
            item: item,
            part: "Item",
            fill: fill,
            ink: ink,
            isHeavier: isCurrent,
            isInside: isInside,
            look: look,
            press: select
        ) {
            if hasDetail, let detail = item.detail {
                PantrixText(detail, style: theme.typography.footnote, color: ink, maxLines: 1)
            }
            if let badge = item.badge { ItemBadgeMark(badge: badge) }
        }
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .background(alignment: .leading) { if isInside { SidebarGuide(look: look, isTick: true) } }
        .background(alignment: .leading) {
            if isCurrent, look.style.columnMarker == true { SidebarMarker(look: look) }
        }
    }
}

/// A row that opens its own destinations under it.
struct SidebarSection: View {
    let section: PantrixSidebarItem
    let isOpen: Bool
    let holdsTheCurrent: Bool
    let selected: String?
    let look: SidebarLook
    let toggle: () -> Void
    let select: (PantrixSidebarItem) -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let paint = look.paint
        VStack(spacing: 0) {
            SidebarRow(
                item: section,
                part: "Section",
                fill: nil,
                ink: section.enabled ? paint.content : paint.disabled,
                isHeavier: holdsTheCurrent,
                look: look,
                press: toggle
            ) {
                if let badge = section.badge { ItemBadgeMark(badge: badge) }
                PantrixIcon(
                    .chevronDown,
                    size: theme.iconSize(look.style.iconSize ?? .large),
                    tint: section.enabled ? paint.quiet : paint.disabled
                )
                .rotationEffect(.degrees(isOpen ? 180 : 0))
                .animation(theme.motion.animation(theme.motion.normal), value: isOpen)
            }
            .accessibilityValue(isOpen ? theme.strings.expanded : theme.strings.collapsed)
            if isOpen {
                VStack(spacing: 0) {
                    ForEach(section.children) { child in
                        SidebarDestination(item: child, isCurrent: child.key == selected, isInside: true, look: look) {
                            select(child)
                        }
                    }
                }
                .background(alignment: .leading) { SidebarGuide(look: look, isTick: false) }
                .transition(.opacity)
            }
        }
        .clipped()
    }
}

/// The line that ties a section's destinations to it, under its icon's middle, or the tick from the line to one of
/// them.
private struct SidebarGuide: View {
    let look: SidebarLook
    let isTick: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let thickness = look.style.guideWidth ?? 0
        let icon = theme.iconSize(look.style.iconSize ?? .large)
        look.paint.divider
            .frame(width: isTick ? look.style.iconGap : thickness, height: isTick ? thickness : nil)
            .padding(.leading, look.padding * 2 + icon / 2 - (isTick ? 0 : thickness / 2))
            .accessibilityHidden(true)
    }
}

/// The bar at the sidebar's edge that marks the row that is shown.
struct SidebarMarker: View {
    let look: SidebarLook

    var body: some View {
        Capsule()
            .fill(look.paint.marker)
            .frame(width: look.style.markerSize)
            .padding(.vertical, look.padding / 2)
            .accessibilityHidden(true)
    }
}

extension PantrixTextStyle {
    /// This style a step heavier.
    var aStepHeavier: PantrixTextStyle {
        let steps: [Font.Weight] = [
            .ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black
        ]
        let place = steps.firstIndex(of: weight ?? .regular) ?? 3
        return merged(with: PantrixTextStyle(weight: steps[min(place + 1, steps.count - 1)]))
    }
}
