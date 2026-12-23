import PantrixFoundation
import SwiftUI

/// What the rows of a menu read of it.
struct OpenMenu: Equatable {
    let style: PantrixMenuStyle
    let paint: MenuPaint
    let tag: String?
    let isSheet: Bool
    let door: Door

    /// The way to close the menu.
    @MainActor
    final class Door {
        var close: () -> Void = {}
    }

    static func == (lhs: OpenMenu, rhs: OpenMenu) -> Bool {
        lhs.style == rhs.style && lhs.paint == rhs.paint && lhs.tag == rhs.tag && lhs.isSheet == rhs.isSheet
            && lhs.door === rhs.door
    }
}

extension EnvironmentValues {
    /// The menu a row stands in, or nil outside one.
    @Entry var openMenu: OpenMenu?
}

/// What a row of a menu says.
struct MenuRowTraits {
    var text: String
    var icon: PantrixVector?
    var shortcut: String?
    var isDestructive = false
    var isSelected = false
    var supportingText: String?
    var supportingTextStyle: PantrixTextStyle?
    var trailingText: String?
    var trailingTextStyle: PantrixTextStyle?
    var textStyle: PantrixTextStyle?
    var trailingIcon: PantrixVector?
    var accessibilityLabel: String?
    /// Whether the row closes the menu as it is chosen.
    var closes = true
    var tagKey: String?
    /// The row's whole tag, for one of another component's that is drawn as a menu's.
    var ownTag: String?
}

/// A row of a menu, for the library's other lists as well.
struct MenuRow<Leading: View, Trailing: View>: View {
    let row: MenuRowTraits
    /// What choosing the row does, or nil for words alone.
    let action: (() -> Void)?
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing
    private var around = Surroundings()
    @Environment(\.openMenu) private var menu

    init(
        _ row: MenuRowTraits,
        action: (() -> Void)?,
        @ViewBuilder leading: @escaping () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.row = row
        self.action = action
        self.leading = leading
        self.trailing = trailing
    }

    /// A row outside a menu is drawn as the theme draws a menu's.
    private var style: PantrixMenuStyle { menu?.style ?? around.theme.style(PantrixMenuStyle.self) }
    private var paint: MenuPaint { menu?.paint ?? MenuPaint(nil, in: around.colors) }
    private var isSheet: Bool { menu?.isSheet == true }

    private var tag: String? {
        if let own = row.ownTag { return own }
        guard let key = row.tagKey else { return nil }
        return around.partTag("MenuItem", key, at: 0, in: menu?.tag)
    }

    private var ink: Color {
        if !around.isEnabled { return paint.disabled }
        if row.isDestructive { return paint.destructive }
        return row.isSelected ? paint.selectedContent : paint.content
    }

    private var quietInk: Color { around.isEnabled ? paint.shortcut : paint.disabled }

    var body: some View {
        let shape = style.itemShape.map(around.theme.shape) ?? .rectangle
        pressed(in: shape)
            .checkName("MenuItem", name: row.accessibilityLabel ?? row.text)
            .pantrixTestTag(tag)
    }

    @ViewBuilder
    private func pressed(in shape: PantrixShape) -> some View {
        if let action {
            let press = {
                around.track("MenuItem", "click", tag: tag, props: ["destructive": "\(row.isDestructive)"])
                if row.closes { menu?.door.close() }
                action()
            }
            Button(action: press) { line }
                .buttonStyle(PressStyle { label, state in look(label, in: shape, state) })
                .modifier(AccessibilityName(row.accessibilityLabel))
                .accessibilityAddTraits(row.isSelected ? .isSelected : [])
                .walkedRow(isEnabled: around.isEnabled, shape: shape, ring: around.ring, press: press)
        } else {
            look(line, in: shape, PressState()).accessibilityElement(children: .combine)
        }
    }

    private func look(_ label: some View, in shape: PantrixShape, _ state: PressState) -> some View {
        label
            .background(row.isSelected ? paint.selectedContainer ?? .clear : .clear)
            .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
            .clipShape(shape)
            .focusRing(
                state.isFocused,
                shape: shape,
                color: around.ring,
                width: around.theme.platform.focusRingWidth,
                inset: true
            )
            .contentShape(.rect)
    }

    private var line: some View {
        let theme = around.theme
        let iconSize = theme.iconSize(style.iconSize ?? .extraLarge)
        return HStack(spacing: style.iconGap ?? 0) {
            if Leading.self != EmptyView.self {
                leading().environment(\.pantrixContentColor, ink)
            } else if let icon = row.icon {
                PantrixIcon(icon, size: iconSize, tint: ink)
            }
            // The label takes the room that is left, which makes the row as wide as the panel.
            RowLabel(
                text: row.text,
                color: labelInk,
                style: row.textStyle ?? style.label(in: theme.typography),
                supportingText: row.supportingText,
                supportingColor: quietInk,
                supportingStyle: row.supportingTextStyle ?? theme.typography.footnote
            )
            if let text = row.trailingText {
                PantrixText(
                    text,
                    style: row.trailingTextStyle ?? theme.typography.footnote,
                    color: quietInk,
                    maxLines: 1
                )
                .layoutPriority(1)
            }
            if Trailing.self != EmptyView.self {
                trailing().environment(\.pantrixContentColor, quietInk).layoutPriority(1)
            }
            // A sheet is used by touch: its rows have no keys to tell of.
            if let shortcut = row.shortcut, !isSheet {
                PantrixText(shortcut, style: theme.typography.footnote, color: quietInk, maxLines: 1)
                    .layoutPriority(1)
            }
            if row.isSelected, style.checksSelected != false { PantrixIcon(.check, size: iconSize, tint: ink) }
            if let icon = row.trailingIcon { PantrixIcon(icon, size: iconSize, tint: ink) }
        }
        // In a sheet the row reaches the sheet's edges, and what it says stands as far in as a sheet's content.
        .padding(.horizontal, isSheet ? theme.spacing.lg : style.itemHorizontalPadding ?? 0)
        .padding(.vertical, row.supportingText == nil ? 0 : theme.spacing.xs)
        .frame(minHeight: max(style.itemHeight ?? 0, theme.platform.minTouchTarget))
    }

    /// The label's colour: one the caller's type has, on a row that is as usual as can be.
    private var labelInk: Color {
        guard let own = row.textStyle?.color, around.isEnabled, !row.isDestructive, !row.isSelected else { return ink }
        return own
    }
}

/// What a row of a list says, on one line, or over a second one in smaller letters.
struct RowLabel: View {
    let text: String
    let color: Color
    let style: PantrixTextStyle
    var supportingText: String?
    var supportingColor: Color?
    var supportingStyle: PantrixTextStyle?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(text, style: style, color: color, maxLines: 1, role: .label)
            if let supportingText {
                PantrixText(supportingText, style: supportingStyle, color: supportingColor, maxLines: 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
