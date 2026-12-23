import PantrixFoundation
import SwiftUI

/// A list of actions for one thing, in a panel beside it: what a "more" button opens, or the actions of a row.
///
/// In a window as narrow as a phone the menu is a sheet from the bottom edge unless `presentation` says otherwise. The
/// panel stands on `side` of its anchor while the window has room for it there and on the opposite side otherwise. It
/// is as wide as its widest row, between the style's narrowest and widest, and scrolls where it has more rows than fit.
/// A press outside it, Escape and choosing a row close it.
///
/// ```swift
/// PantrixMenu(visible: $isOpen, tagKey: "file") {
///     PantrixIconButton(.moreHorizontal, accessibilityLabel: String(localized: "More")) { isOpen = true }
/// } content: {
///     PantrixMenuItem(String(localized: "Copy"), icon: .copy, tagKey: "copy") { copy() }
///     PantrixDivider()
///     PantrixMenuItem(String(localized: "Delete"), icon: .delete, destructive: true, tagKey: "delete") { delete() }
/// }
/// ```
public struct PantrixMenu<Anchor: View, Content: View, TitleTrailing: View>: View {
    private var around = Surroundings()
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<Bool>()
    @State private var door = OpenMenu.Door()
    @Binding private var visible: Bool
    private let side: PantrixPopoverSide
    private let alignment: PantrixPopoverAlignment
    private let style: PantrixMenuStyle?
    private let colors: PantrixMenuColors?
    private let presentation: PantrixOverlayPresentation
    private let title: String?
    private let tagKey: String?
    private let anchor: Anchor
    private let content: () -> Content
    private let titleTrailing: () -> TitleTrailing

    /// - Parameters:
    ///   - visible: Whether the menu is shown. It is set to false as the person closes it, as a row is chosen, and as
    ///     the anchor is scrolled out of view.
    ///   - side: The side of the anchor the panel prefers.
    ///   - alignment: How the panel lines up with the anchor along that side.
    ///   - style: This menu's own changes to the theme's `PantrixMenuStyle`, which its rows are drawn with too.
    ///   - colors: The menu's own colours, in place of the theme's.
    ///   - presentation: How the menu is shown: a sheet in a narrow window and a panel beside its anchor in a wider
    ///     one, or always the one or the other.
    ///   - title: What the menu's rows are for: a line over them in the panel, and the sheet's title. A screen reader
    ///     says it as the menu opens. Nil for none.
    ///   - tagKey: The menu's automation key: it is `Menu_<tagKey>`, and its rows are named inside it:
    ///     `Menu_<tagKey>.MenuItem_<the row's key>`. Without one it has no tag.
    ///   - anchor: What the menu belongs to: usually the button that opens it.
    ///   - content: The rows, with a `PantrixDivider` between groups of them.
    ///   - titleTrailing: What stands at the end of the title's line: how many there are of what the rows choose from.
    public init(
        visible: Binding<Bool>,
        side: PantrixPopoverSide = .bottom,
        alignment: PantrixPopoverAlignment = .start,
        style: PantrixMenuStyle? = nil,
        colors: PantrixMenuColors? = nil,
        presentation: PantrixOverlayPresentation = .adaptive,
        title: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder anchor: () -> Anchor,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder titleTrailing: @escaping () -> TitleTrailing = { EmptyView() }
    ) {
        _visible = visible
        self.side = side
        self.alignment = alignment
        self.style = style
        self.colors = colors
        self.presentation = presentation
        self.title = title
        self.tagKey = tagKey
        self.anchor = anchor()
        self.content = content
        self.titleTrailing = titleTrailing
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixMenuStyle.self, override: style)
        let paint = MenuPaint(colors, in: around.colors)
        let tag = around.tag("Menu", tagKey)
        let isSheet = kept.taking(presentation.isSheet(in: overlay), isOpen: visible)
        let binding = _visible
        // A row that is chosen is no dismissal: nothing is told of the menu but the row.
        door.close = { binding.wrappedValue = false }
        let menu = OpenMenu(style: resolved, paint: paint, tag: tag, isSheet: isSheet, door: door)
        let dismiss = {
            around.track("Menu", "dismiss", tag: tag)
            visible = false
        }
        return
            anchor
            .anchoredOverlay(
                isShown: visible && !isSheet,
                traits: AnchoredTraits(
                    placement: AnchoredPlacement(
                        side: side,
                        alignment: alignment,
                        gap: resolved.gap ?? 0,
                        margin: resolved.margin ?? 0
                    ),
                    paneTitle: title,
                    tag: tag
                ),
                onDismiss: dismiss
            ) { _ in
                MenuPanel(style: resolved, paint: paint, title: title, titleTrailing: titleTrailing, content: content)
                    .environment(\.openMenu, menu)
            }
            .modifier(
                SheetHost(
                    isShown: visible && isSheet,
                    sheet: SheetTraits(
                        title: title,
                        colors: PantrixSheetColors(container: paint.container),
                        tag: tag
                    ),
                    onDismiss: { _ in dismiss() },
                    titleTrailing: titleTrailing
                ) {
                    MenuRows(content: content).environment(\.openMenu, menu)
                }
            )
            .onChange(of: visible, initial: true) { if visible { around.track("Menu", "open", tag: tag) } }
    }
}

/// One action in a `PantrixMenu`: a label, with an icon before it and a shortcut after it where it has them. Among rows
/// that each choose one thing, a language or an order, the one in effect is `selected`, with a check at its end.
public struct PantrixMenuItem<Leading: View, Trailing: View>: View {
    private let row: MenuRowTraits
    private let action: () -> Void
    private let leading: () -> Leading
    private let trailing: () -> Trailing

    /// - Parameters:
    ///   - text: What the action does, in a word or two.
    ///   - icon: What stands before the label, or nil for nothing.
    ///   - shortcut: The keys that do the same thing, such as `⌘K`, after the label. It is shown and read, and never
    ///     bound: that is the app's to do. A menu that is a sheet leaves it out.
    ///   - destructive: Whether the action deletes, or cannot be undone: the row is drawn in the menu's destructive
    ///     colour.
    ///   - selected: Whether the row is the choice in effect.
    ///   - supportingText: A second line under the label, smaller and quieter: what the choice leads to.
    ///   - supportingTextStyle: What that line is set in: the theme's `footnote` unless given.
    ///   - trailingText: A word or two at the row's end, in the quieter colour: what the choice gives.
    ///   - trailingTextStyle: What that is set in: the theme's `footnote` unless given.
    ///   - textStyle: What the label is set in: the style's unless given.
    ///   - closes: Whether choosing the row closes the menu. One that opens a part of the menu in its place keeps it
    ///     open.
    ///   - tagKey: The row's automation key: it is `MenuItem_<tagKey>`, inside the tag of a menu that has a key.
    ///   - action: What choosing the row does, once the menu has been closed.
    ///   - leading: What leads the row in place of an icon: a workspace's logo, a person's face.
    ///   - trailing: What stands at the row's end, before the shortcut and the check: a count.
    public init(
        _ text: String,
        icon: PantrixVector? = nil,
        shortcut: String? = nil,
        destructive: Bool = false,
        selected: Bool = false,
        supportingText: String? = nil,
        supportingTextStyle: PantrixTextStyle? = nil,
        trailingText: String? = nil,
        trailingTextStyle: PantrixTextStyle? = nil,
        textStyle: PantrixTextStyle? = nil,
        closes: Bool = true,
        tagKey: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder leading: @escaping () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        row = MenuRowTraits(
            text: text,
            icon: icon,
            shortcut: shortcut,
            isDestructive: destructive,
            isSelected: selected,
            supportingText: supportingText,
            supportingTextStyle: supportingTextStyle,
            trailingText: trailingText,
            trailingTextStyle: trailingTextStyle,
            textStyle: textStyle,
            closes: closes,
            tagKey: tagKey
        )
        self.action = action
        self.leading = leading
        self.trailing = trailing
    }

    public var body: some View { MenuRow(row, action: action, leading: leading, trailing: trailing) }
}

/// The rows of a menu that is a sheet, walked by a keyboard's arrows.
private struct MenuRows<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @State private var walk = RowWalk()

    var body: some View { VStack(alignment: .leading, spacing: 0) { content() }.walkedByKeys(walk) }
}

/// The panel of a menu, as it stands beside its anchor.
struct MenuPanel<TitleTrailing: View, Content: View>: View {
    let style: PantrixMenuStyle
    let paint: MenuPaint
    var title: String?
    @ViewBuilder let titleTrailing: () -> TitleTrailing
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme
    @State private var walk = RowWalk()

    var body: some View {
        let sides = hairline + (style.horizontalPadding ?? 0)
        PantrixSurface(
            color: paint.container,
            // A line between two groups of rows is given no colour by who puts it there: on a fill it takes the rows'.
            contentColor: paint.amongTheRows,
            shape: theme.shape(style.shape ?? .medium),
            border: paint.border,
            elevation: style.shadow == nil ? style.elevation ?? 0 : 0,
            shadow: style.shadow.map(theme.shadow) ?? .none
        ) {
            HuggingFrame(
                minWidth: style.minWidth ?? 0,
                maxWidth: style.maxWidth ?? .infinity,
                maxHeight: style.maxHeight ?? .infinity,
                takesIdealWidth: true
            ) {
                WalkedScroll(walk: walk) {
                    VStack(alignment: .leading, spacing: 0) {
                        if let title { head(title) }
                        content()
                    }
                }
                // The rows stand inside the hairline round the panel, which is drawn over what the panel holds.
                .padding(.horizontal, sides)
                .padding(.vertical, style.verticalPadding)
            }
        }
        .walkedByKeys(walk)
        .checkContrast("Menu") { [paint] in
            [
                .init("content on container", paint.content, on: paint.container, need: .text),
                .init("destructive on container", paint.destructive, on: paint.container, need: .text)
            ]
        }
    }

    private func head(_ title: String) -> some View {
        HStack(spacing: style.iconGap ?? 0) {
            PantrixText(title, style: theme.typography.footnote, color: paint.shortcut, maxLines: 2)
                .frame(maxWidth: .infinity, alignment: .leading)
            titleTrailing()
                .environment(\.pantrixContentColor, paint.shortcut)
                .environment(\.pantrixTextStyle, theme.typography.footnote)
        }
        .padding(.horizontal, style.itemHorizontalPadding)
        .padding(.vertical, style.verticalPadding)
    }
}
