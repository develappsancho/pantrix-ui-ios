import PantrixFoundation
import SwiftUI

/// What a `PantrixStatusBar` holds: words, a button, or something of the app's own.
///
/// Each has a key, the same in every language and one to a bar, and a priority: as the room runs short the items of the
/// lowest go into the bar's menu first.
public struct PantrixStatusBarItem {
    enum Kind {
        case words(String, isLive: Bool)
        case button(Press)
        case own(label: String, content: @MainActor () -> AnyView)
    }

    struct Press {
        let text: String
        let icon: PantrixVector?
        let isSelected: Bool
        let isEnabled: Bool
        let accessibilityLabel: String?
        let action: @MainActor () -> Void
    }

    let key: String
    let priority: Int
    let tagKey: String?
    let kind: Kind

    /// Words that say how something stands: a caret's line and column, a text's encoding.
    ///
    /// - Parameters:
    ///   - key: What names the item.
    ///   - text: Its words.
    ///   - priority: How long it stays in the bar as the room runs short.
    ///   - live: Whether a screen reader is told the words each time they change: for what the person waits on.
    ///   - tagKey: Its automation key, where it is not `key`.
    public static func text(
        key: String,
        _ text: String,
        priority: Int = 0,
        live: Bool = false,
        tagKey: String? = nil
    ) -> PantrixStatusBarItem {
        PantrixStatusBarItem(key: key, priority: priority, tagKey: tagKey, kind: .words(text, isLive: live))
    }

    /// A button with words, and an icon before them: a document's size that shows its summary.
    ///
    /// - Parameters:
    ///   - key: What names the item.
    ///   - text: Its words.
    ///   - icon: What stands before the words, or nil for nothing.
    ///   - selected: Whether what it shows is shown now.
    ///   - enabled: Whether it can be pressed now.
    ///   - accessibilityLabel: What a screen reader calls it, where its words alone do not say what it does.
    ///   - priority: How long it stays in the bar as the room runs short.
    ///   - tagKey: Its automation key, where it is not `key`.
    ///   - action: What a press does, in the bar or in the menu.
    public static func button(
        key: String,
        _ text: String,
        icon: PantrixVector? = nil,
        selected: Bool = false,
        enabled: Bool = true,
        accessibilityLabel: String? = nil,
        priority: Int = 0,
        tagKey: String? = nil,
        action: @escaping @MainActor () -> Void
    ) -> PantrixStatusBarItem {
        PantrixStatusBarItem(
            key: key,
            priority: priority,
            tagKey: tagKey,
            kind: .button(
                Press(
                    text: text,
                    icon: icon,
                    isSelected: selected,
                    isEnabled: enabled,
                    accessibilityLabel: accessibilityLabel,
                    action: action
                )
            )
        )
    }

    /// Something of the app's own, as a tag that says a document is valid.
    ///
    /// - Parameters:
    ///   - key: What names the item.
    ///   - label: What it says, in words, where it is folded into the menu.
    ///   - priority: How long it stays in the bar as the room runs short.
    ///   - tagKey: Its automation key, where it is not `key`.
    ///   - content: What the bar draws.
    public static func item(
        key: String,
        label: String,
        priority: Int = 0,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping @MainActor () -> some View
    ) -> PantrixStatusBarItem {
        PantrixStatusBarItem(
            key: key,
            priority: priority,
            tagKey: tagKey,
            kind: .own(label: label, content: { AnyView(content()) })
        )
    }
}

/// The bar at the bottom of a window or of a pane that says how things stand: a document's validity and size at its
/// start, the caret's line and the text's encoding at its end.
///
/// Its buttons keep to the bar's height and are pressed past it. Where the bar is too narrow for its items, the ones of
/// the lowest priority go into a menu behind a "…" at its end.
///
/// ```swift
/// PantrixStatusBar(
///     start: [.text(key: "state", String(localized: "Valid"), priority: 2)],
///     end: [.button(key: "encoding", "UTF-8") { chooseEncoding() }],
///     tagKey: "document"
/// )
/// ```
public struct PantrixStatusBar: View {
    private var around = Surroundings()
    private let start: [PantrixStatusBarItem]
    private let end: [PantrixStatusBarItem]
    private let accessibilityLabel: String?
    private let style: PantrixStatusBarStyle?
    private let colors: PantrixStatusBarColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - start: The items at the bar's start.
    ///   - end: The items at the bar's end, before the "…".
    ///   - accessibilityLabel: What a screen reader calls the bar: the theme's words for a status bar unless given.
    ///   - style: This bar's own changes to the theme's `PantrixStatusBarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - tagKey: The bar's automation key: it is `StatusBar_<tagKey>`, its items `Item_<key>` inside it and its "…"
    ///     `More_items`.
    public init(
        start: [PantrixStatusBarItem],
        end: [PantrixStatusBarItem] = [],
        accessibilityLabel: String? = nil,
        style: PantrixStatusBarStyle? = nil,
        colors: PantrixStatusBarColors? = nil,
        tagKey: String? = nil
    ) {
        let keys = (start + end).map(\.key)
        assert(Set(keys).count == keys.count, "No two items of a status bar have one key")
        self.start = start
        self.end = end
        self.accessibilityLabel = accessibilityLabel
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixStatusBarStyle.self, override: style)
        let tag = around.tag("StatusBar", tagKey)
        let look = StatusLook(
            style: resolved,
            content: colors?.content ?? theme.colors.textSecondary,
            selected: colors?.selected ?? theme.colors.primary.color,
            // The items are tagged inside the bar where it has a key, and where it has none inside what it stands in.
            scope: tag ?? around.scope
        )
        VStack(spacing: 0) {
            PantrixHorizontalDivider(color: colors?.line ?? theme.colors.divider)
            FoldingRow(start: start.map { entry($0, look) }, end: end.map { entry($0, look) }, gap: resolved.gap ?? 0) {
                folded in
                StatusMore(
                    items: (start + end).filter { folded.contains($0.key) },
                    look: look,
                    menuKey: tagKey.map { derivedTagKey($0, part: "items") }
                )
            } trailing: {
                EmptyView()
            }
            .padding(.horizontal, resolved.horizontalPadding)
            .frame(height: resolved.height)
        }
        .background(colors?.container ?? theme.colors.background)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel ?? theme.strings.statusBar)
        .pantrixTestTag(tag)
    }

    private func entry(_ item: PantrixStatusBarItem, _ look: StatusLook) -> FoldEntry {
        FoldEntry(key: item.key, priority: item.priority) { _ in AnyView(StatusItemView(item: item, look: look)) }
    }
}

/// What the items of a status bar are drawn with.
private struct StatusLook {
    let style: PantrixStatusBarStyle
    let content: Color
    let selected: Color
    let scope: String?

    func tag(_ item: PantrixStatusBarItem) -> String {
        pantrixTestTagOf("Item", tagKey: item.tagKey ?? item.key, scope: scope)
    }

    /// How far past its edges a button may be pressed: up to the next item, and out of the bar.
    var beyond: CGSize { CGSize(width: (style.gap ?? 0) / 2, height: style.height ?? 0) }

    func colors(isSelected: Bool) -> PantrixButtonColors {
        PantrixButtonColors(container: .clear, content: isSelected ? selected : content, border: .clear)
    }
}

private struct StatusItemView: View {
    let item: PantrixStatusBarItem
    let look: StatusLook
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        switch item.kind {
        case .words(let text, let isLive):
            PantrixText(
                text,
                style: theme.typography.footnote.merged(with: PantrixTextStyle(weight: .medium)),
                color: look.content,
                maxLines: 1
            )
            .pantrixTestTag(look.tag(item))
            .onChange(of: text) { if isLive { announce(text, isUrgent: false, waits: true) } }
        case .button(let press):
            let style = theme.style(PantrixButtonStyle.self)
            ButtonCore(
                accessibilityLabel: press.accessibilityLabel,
                variant: .text,
                size: .extraSmall,
                loading: false,
                fill: [],
                style: style,
                shape: theme.shape(style.shape ?? .medium),
                colors: look.colors(isSelected: press.isSelected),
                tag: look.tag(item),
                touchTarget: 0,
                action: press.action
            ) { _ in
                ButtonLabel(text: press.text, size: .extraSmall, style: style, isLoading: false) {
                    if let icon = press.icon {
                        PantrixIcon(icon, size: theme.iconSize(style[.extraSmall].iconSize ?? .medium))
                    }
                } trailing: {
                    EmptyView()
                }
            }
            .pressReach(min: theme.platform.minTouchTarget, beyond: look.beyond)
            // What the diagnostics find too small is this item, and not the bar.
            .environment(\.pantrixTestTag, look.tag(item))
            .disabled(!press.isEnabled)
            .accessibilityAddTraits(press.isSelected ? .isSelected : [])
        case .own(_, let content):
            content().accessibilityElement(children: .contain).pantrixTestTag(look.tag(item))
        }
    }
}

/// The "…" at a status bar's end, and the menu of the items the bar has no room for.
private struct StatusMore: View {
    let items: [PantrixStatusBarItem]
    let look: StatusLook
    let menuKey: String?
    @State private var isOpen = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        // As large as the bar's text buttons.
        let style = theme.style(PantrixButtonStyle.self).iconButtons
        PantrixMenu(visible: $isOpen, side: .top, alignment: .end, tagKey: menuKey) {
            IconButtonCore(
                accessibilityLabel: theme.strings.moreActions,
                variant: .text,
                size: .extraSmall,
                shape: theme.shapes.full,
                colors: look.colors(isSelected: false),
                tag: pantrixTestTagOf("More", tagKey: "items", scope: look.scope),
                touchTarget: 0,
                style: style,
                action: { isOpen = true }
            ) {
                PantrixIcon(.moreHorizontal, size: theme.iconSize(style[.extraSmall].iconSize ?? .medium))
            }
            .frame(minWidth: theme.platform.minTouchTarget - 2 * look.beyond.width)
            .pressReach(min: theme.platform.minTouchTarget, beyond: look.beyond)
        } content: {
            ForEach(items, id: \.key) { item in
                switch item.kind {
                case .words(let text, _), .own(let text, _):
                    MenuRow(MenuRowTraits(text: text, ownTag: look.tag(item)), action: nil)
                case .button(let press):
                    MenuRow(
                        MenuRowTraits(
                            text: press.text,
                            icon: press.icon,
                            isSelected: press.isSelected,
                            ownTag: look.tag(item)
                        ),
                        action: press.action
                    )
                    .disabled(!press.isEnabled)
                }
            }
        }
    }
}
