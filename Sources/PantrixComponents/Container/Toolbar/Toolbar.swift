import PantrixFoundation
import SwiftUI

/// A row of what a screen or a part of it can do: buttons with words, buttons with an icon, buttons that open a menu,
/// and lines between their groups. What has no room goes into a menu behind a "…" at its end.
///
/// The arrows of a keyboard go from one of its buttons to the next, and Home and End to the first and the last.
///
/// ```swift
/// PantrixToolbar(
///     start: [
///         .button(key: "copy", label: String(localized: "Copy"), icon: .copy, priority: 1) { copy() },
///         .divider(key: "line"),
///         .iconButton(key: "refresh", icon: .refresh, label: String(localized: "Refresh")) { reload() }
///     ],
///     tagKey: "document"
/// )
/// ```
public struct PantrixToolbar: View {
    private var around = Surroundings()
    private let start: [PantrixToolbarItem]
    private let end: [PantrixToolbarItem]
    private let menuItems: [PantrixToolbarMenuItem]
    private let buttonSize: PantrixButtonSize
    private let accessibilityLabel: String?
    private let style: PantrixToolbarStyle?
    private let colors: PantrixToolbarColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - start: The items at the bar's start.
    ///   - end: The items at the bar's end, before the "…".
    ///   - menuItems: The rows the "…" holds whatever the room, under the items that had none.
    ///   - buttonSize: How large the bar's buttons are.
    ///   - accessibilityLabel: What a screen reader calls the bar, or nil for one it hears only the buttons of.
    ///   - style: This bar's own changes to the theme's `PantrixToolbarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - tagKey: The bar's automation key: it is `Toolbar_<tagKey>`, its items `Action_<key>` inside it, in the bar
    ///     and in the menu alike, and its "…" `More_actions`.
    public init(
        start: [PantrixToolbarItem],
        end: [PantrixToolbarItem] = [],
        menuItems: [PantrixToolbarMenuItem] = [],
        buttonSize: PantrixButtonSize = .medium,
        accessibilityLabel: String? = nil,
        style: PantrixToolbarStyle? = nil,
        colors: PantrixToolbarColors? = nil,
        tagKey: String? = nil
    ) {
        let keys = (start + end).map(\.key)
        assert(Set(keys).count == keys.count, "No two items of a toolbar have one key")
        self.start = start
        self.end = end
        self.menuItems = menuItems
        self.buttonSize = buttonSize
        self.accessibilityLabel = accessibilityLabel
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixToolbarStyle.self, override: style)
        let tag = around.tag("Toolbar", tagKey)
        let look = ToolbarLook(
            dividerHeight: resolved.dividerHeight ?? 0,
            divider: colors?.divider ?? theme.colors.divider,
            size: buttonSize,
            tagKey: tagKey,
            // The items are tagged inside the bar where it has a key, and where it has none inside what it stands in.
            scope: tag ?? around.scope
        )
        FoldingRow(
            start: start.map { entry($0, look) },
            end: end.map { entry($0, look) },
            gap: resolved.gap ?? 0,
            hasOwnMenu: !menuItems.isEmpty,
            fills: !end.isEmpty,
            isWalked: true
        ) { folded in
            ToolbarMore(items: (start + end).filter { folded.contains($0.key) }, own: menuItems, look: look)
        } trailing: {
            EmptyView()
        }
        .accessibilityElement(children: .contain)
        .modifier(PaneTitle(title: accessibilityLabel))
        .pantrixTestTag(tag)
    }

    private func entry(_ item: PantrixToolbarItem, _ look: ToolbarLook) -> FoldEntry {
        FoldEntry(
            key: item.key,
            priority: item.priority,
            forms: item.forms,
            isDivider: item.isDivider,
            isEnabled: item.isEnabled
        ) { form in
            AnyView(ToolbarEntry(item: item, isWorded: form == 0, look: look))
        }
    }
}

/// What the items of a toolbar are drawn with.
struct ToolbarLook {
    let dividerHeight: CGFloat
    let divider: Color
    let size: PantrixButtonSize
    let tagKey: String?
    let scope: String?

    func tag(_ item: PantrixToolbarItem) -> String {
        pantrixTestTagOf("Action", tagKey: item.tagKey ?? item.key, scope: scope)
    }
}

/// An item in the bar, with its words or by its icon alone.
struct ToolbarEntry: View {
    let item: PantrixToolbarItem
    let isWorded: Bool
    let look: ToolbarLook
    @State private var isOpen = false

    var body: some View {
        switch item.kind {
        case .divider: PantrixVerticalDivider(color: look.divider).frame(height: look.dividerHeight)
        case .button(let press, let variant, let isSelected):
            ToolbarButton(
                press: press,
                isWorded: isWorded,
                variant: isSelected ? .soft : variant,
                size: look.size,
                tag: look.tag(item),
                action: press.action
            )
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        case .iconButton(let press):
            ToolbarButton(
                press: press,
                isWorded: false,
                variant: .text,
                size: look.size,
                tag: look.tag(item),
                action: press.action
            )
        case .menu(let press, let variant, let items):
            PantrixMenu(
                visible: $isOpen,
                tagKey: look.tagKey.map { derivedTagKey($0, part: item.tagKey ?? item.key) }
            ) {
                ToolbarButton(
                    press: press,
                    isWorded: isWorded,
                    variant: variant,
                    hasChevron: true,
                    size: look.size,
                    tag: look.tag(item),
                    action: { isOpen = true }
                )
            } content: {
                ToolbarMenuRows(items: items)
            }
        }
    }
}

/// A button of the bar.
struct ToolbarButton: View {
    let press: PantrixToolbarItem.Press
    let isWorded: Bool
    let variant: PantrixButtonVariant
    var hasChevron = false
    let size: PantrixButtonSize
    let tag: String?
    let action: () -> Void
    private var around = Surroundings()

    init(
        press: PantrixToolbarItem.Press,
        isWorded: Bool,
        variant: PantrixButtonVariant,
        hasChevron: Bool = false,
        size: PantrixButtonSize,
        tag: String?,
        action: @escaping () -> Void
    ) {
        self.press = press
        self.isWorded = isWorded
        self.variant = variant
        self.hasChevron = hasChevron
        self.size = size
        self.tag = tag
        self.action = action
    }

    var body: some View {
        Group {
            if let icon = press.icon, !isWorded { byIcon(icon) } else { worded }
        }
        .disabled(!press.isEnabled)
    }

    private var worded: some View {
        let theme = around.theme
        let style = theme.style(PantrixButtonStyle.self)
        let iconSize = theme.iconSize(style[size].iconSize ?? .medium)
        return ButtonCore(
            accessibilityLabel: press.accessibilityLabel,
            variant: variant,
            size: size,
            loading: false,
            fill: [],
            style: style,
            shape: theme.shape(style.shape ?? .medium),
            colors: variant.colors(in: around.colors, on: around.written),
            tag: tag,
            touchTarget: theme.platform.minTouchTarget,
            action: action
        ) { _ in
            ButtonLabel(text: press.label, size: size, style: style, isLoading: false) {
                if let icon = press.icon { PantrixIcon(icon, size: iconSize) }
            } trailing: {
                if hasChevron { PantrixIcon(.chevronDown, size: iconSize) }
            }
        }
    }

    private func byIcon(_ icon: PantrixVector) -> some View {
        ToolbarIconButton(
            icon: icon,
            label: press.label,
            accessibilityLabel: press.accessibilityLabel,
            variant: variant,
            size: size,
            tag: tag,
            action: action
        )
    }
}

/// A button by its icon alone, as large as the bar's buttons with words, named by a tooltip.
struct ToolbarIconButton: View {
    let icon: PantrixVector
    let label: String
    var accessibilityLabel: String?
    var variant = PantrixButtonVariant.text
    let size: PantrixButtonSize
    let tag: String?
    let action: () -> Void
    private var around = Surroundings()

    init(
        icon: PantrixVector,
        label: String,
        accessibilityLabel: String? = nil,
        variant: PantrixButtonVariant = .text,
        size: PantrixButtonSize,
        tag: String?,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.label = label
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.tag = tag
        self.action = action
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixButtonStyle.self).iconButtons
        IconButtonCore(
            accessibilityLabel: accessibilityLabel ?? label,
            variant: variant,
            size: size,
            shape: theme.shapes.full,
            colors: variant.colors(in: around.colors, on: around.written),
            tag: tag,
            touchTarget: theme.platform.minTouchTarget,
            style: style,
            action: action
        ) {
            PantrixIcon(icon, size: theme.iconSize(style[size].iconSize ?? .medium))
        }
        .modifier(TooltipModifier(text: label))
    }
}

/// The rows a button of the bar, or the bar's own menu, opens.
struct ToolbarMenuRows: View {
    let items: [PantrixToolbarMenuItem]

    var body: some View {
        ForEach(items, id: \.key) { item in
            MenuRow(
                MenuRowTraits(
                    text: item.label,
                    icon: item.icon,
                    isDestructive: item.destructive,
                    isSelected: item.selected,
                    tagKey: item.tagKey ?? item.key
                ),
                action: item.action
            )
            .disabled(!item.enabled)
        }
    }
}

/// The "…" at the bar's end, and the menu of what the bar has no room for.
private struct ToolbarMore: View {
    let items: [PantrixToolbarItem]
    let own: [PantrixToolbarMenuItem]
    let look: ToolbarLook
    @State private var isOpen = false
    /// The item whose own menu stands in this one's place.
    @State private var opened: String?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixMenu(
            visible: $isOpen,
            alignment: .end,
            tagKey: look.tagKey.map { derivedTagKey($0, part: "actions") }
        ) {
            ToolbarIconButton(
                icon: .moreHorizontal,
                label: theme.strings.moreActions,
                size: look.size,
                tag: pantrixTestTagOf("More", tagKey: "actions", scope: look.scope),
                action: { isOpen = true }
            )
        } content: {
            if let item = items.first(where: { $0.key == opened }), case .menu(let press, _, let rows) = item.kind {
                MenuRow(
                    MenuRowTraits(text: press.label, icon: .chevronBack, closes: false, tagKey: "back"),
                    action: { opened = nil }
                )
                PantrixDivider()
                ToolbarMenuRows(items: rows)
            } else {
                ForEach(items, id: \.key) { folded($0) }
                if !items.isEmpty, !own.isEmpty { PantrixDivider() }
                ToolbarMenuRows(items: own)
            }
        }
        .onChange(of: isOpen) { if isOpen { opened = nil } }
    }

    @ViewBuilder
    private func folded(_ item: PantrixToolbarItem) -> some View {
        switch item.kind {
        case .button(let press, let variant, let isSelected):
            row(item, press, isDestructive: variant == .destructive, isSelected: isSelected)
        case .iconButton(let press): row(item, press)
        case .menu(let press, _, _):
            MenuRow(
                MenuRowTraits(
                    text: press.label,
                    icon: press.icon,
                    trailingIcon: .chevronForward,
                    accessibilityLabel: press.accessibilityLabel,
                    closes: false,
                    ownTag: look.tag(item)
                ),
                action: { opened = item.key }
            )
            .disabled(!press.isEnabled)
        case .divider: EmptyView()
        }
    }

    private func row(
        _ item: PantrixToolbarItem,
        _ press: PantrixToolbarItem.Press,
        isDestructive: Bool = false,
        isSelected: Bool = false
    ) -> some View {
        MenuRow(
            MenuRowTraits(
                text: press.label,
                icon: press.icon,
                isDestructive: isDestructive,
                isSelected: isSelected,
                accessibilityLabel: press.accessibilityLabel,
                ownTag: look.tag(item)
            ),
            action: press.action
        )
        .disabled(!press.isEnabled)
    }
}
