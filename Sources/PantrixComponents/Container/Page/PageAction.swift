import PantrixFoundation
import SwiftUI

/// An action of a `PantrixPageScaffold`: a button in its bar, or a row of the bar's menu where there is no room for it.
public struct PantrixPageAction: Hashable, Sendable, Identifiable {
    /// What names the action, the same in every language and one to a page.
    public let key: String
    /// The action's name: a button's words, a row's in the menu, and what a screen reader says of an icon.
    public let label: String
    /// The action's icon. In a bar as narrow as a phone's an action is its icon alone, and one without an icon stands
    /// in the menu.
    public let icon: PantrixVector?
    /// Whether it is what the page is for, and filled where it is written out.
    public let primary: Bool
    /// Whether it can be pressed.
    public let enabled: Bool
    /// Whether it takes something away, and is drawn in the destructive colours.
    public let destructive: Bool
    /// The action's automation key, where it is not `key`: it is `Action_<tagKey>` inside the tag of a page that has a
    /// key.
    public let tagKey: String?

    /// The action's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: What names the action.
    ///   - label: Its name.
    ///   - icon: Its icon, or nil for none.
    ///   - primary: Whether it is what the page is for.
    ///   - enabled: Whether it can be pressed.
    ///   - destructive: Whether it takes something away.
    ///   - tagKey: The action's automation key, where it is not `key`.
    public init(
        key: String,
        label: String,
        icon: PantrixVector? = nil,
        primary: Bool = false,
        enabled: Bool = true,
        destructive: Bool = false,
        tagKey: String? = nil
    ) {
        self.key = key
        self.label = label
        self.icon = icon
        self.primary = primary
        self.enabled = enabled
        self.destructive = destructive
        self.tagKey = tagKey
    }
}

/// Where a page's title stands.
public enum PantrixPageTitlePlacement: CaseIterable, Hashable, Sendable {
    /// In a bar at its top.
    case bar
    /// In a bar, and in a page as wide as an expanded window over what it holds.
    case adaptive
    /// Over what the page holds, which it scrolls with.
    case content
}

/// How wide what a page holds is.
public enum PantrixPageWidth: CaseIterable, Hashable, Sendable {
    /// As wide as the theme's content width at the most, at the page's leading edge.
    case content
    /// As wide as the page.
    case full
    /// As wide as the theme's content width at the most, in the page's middle.
    case centered
}

/// Whether a page scrolls what it holds.
public enum PantrixPageScroll: CaseIterable, Hashable, Sendable {
    /// The page scrolls.
    case page
    /// The page stands still, and what it holds is as tall as the room: a list or a table that scrolls by itself, which
    /// runs to the page's edges and keeps the page's margins round what it shows.
    case none
}

/// How a page's action stands in the page: by its icon alone, or written out.
enum PageActionForm { case icon, labelled }

/// A page's actions and what stands after them: as many as there is room for, and the rest in a menu.
struct PageActionRow: View {
    let parts: PageParts
    let form: PageActionForm
    /// Whether they stand beside a title over the page's content, where they are larger.
    var isInHeading = false
    let gap: CGFloat
    let room: CGFloat
    let tag: String?
    private var around = Surroundings()
    @Environment(\.pantrixBarUpright) private var isUpright

    init(parts: PageParts, form: PageActionForm, isInHeading: Bool = false, gap: CGFloat, room: CGFloat, tag: String?) {
        self.parts = parts
        self.form = form
        self.isInHeading = isInHeading
        self.gap = gap
        self.room = room
        self.tag = tag
    }

    var body: some View {
        if isUpright {
            upright
        } else {
            HuggingFrame(maxWidth: room * 0.6) {
                FoldingRow(start: entries, gap: gap, fills: false) {
                    menu($0)
                } trailing: {
                    trailing
                }
            }
        }
    }

    /// The first actions given are the last to go into the menu.
    private var entries: [FoldEntry] {
        parts.actions.enumerated().map { index, action in
            FoldEntry(
                key: action.key,
                priority: -index,
                isAlwaysFolded: form == .icon && action.icon == nil
            ) { _ in AnyView(button(action, form)) }
        }
    }

    /// The icons one under the other, in the column a folding iPhone keeps for bars.
    private var upright: some View {
        let actions = parts.actions
        let withIcons = actions.filter { $0.icon != nil }
        return VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                ForEach(Array((0...withIcons.count).reversed()), id: \.self) { count in
                    let shown = Array(withIcons.prefix(count))
                    let folded = actions.filter { !shown.contains($0) }.map(\.key)
                    VStack(spacing: 0) {
                        ForEach(shown) { button($0, .icon) }
                        if !folded.isEmpty { menu(folded) }
                    }
                }
            }
            trailing
        }
    }

    @ViewBuilder
    private var trailing: some View {
        if let trailing = parts.trailing { trailing().scoped(by: parts.tagKey) }
    }

    @ViewBuilder
    private func button(_ action: PantrixPageAction, _ form: PageActionForm) -> some View {
        let isIcon = form == .icon && action.icon != nil
        let variant: PantrixButtonVariant =
            if isIcon {
                .text
            } else if action.destructive {
                .destructive
            } else if action.primary {
                .solid
            } else {
                isInHeading ? .outline : .text
            }
        ToolbarButton(
            press: PantrixToolbarItem.Press(label: action.label, icon: action.icon, isEnabled: action.enabled),
            isWorded: !isIcon,
            variant: variant,
            size: isIcon || isInHeading ? .medium : .small,
            tag: around.partTag("Action", action.tagKey ?? action.key, at: 0, in: tag)
        ) { parts.onAction(action.key) }
    }

    private func menu(_ folded: [String]) -> some View {
        PageActionMenu(
            actions: parts.actions.filter { folded.contains($0.key) },
            tag: around.partTag("More", "actions", at: 0, in: tag),
            tagKey: parts.tagKey.map { derivedTagKey($0, part: "actions") },
            onAction: parts.onAction
        )
    }
}

/// The menu of the actions a page has no room for.
private struct PageActionMenu: View {
    let actions: [PantrixPageAction]
    let tag: String?
    let tagKey: String?
    let onAction: (String) -> Void
    @State private var isOpen = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixMenu(visible: $isOpen, alignment: .end, tagKey: tagKey) {
            ToolbarIconButton(icon: .moreHorizontal, label: theme.strings.moreActions, size: .medium, tag: tag) {
                isOpen = true
            }
        } content: {
            ToolbarMenuRows(
                items: actions.map { action in
                    PantrixToolbarMenuItem(
                        key: action.key,
                        label: action.label,
                        icon: action.icon,
                        enabled: action.enabled,
                        destructive: action.destructive,
                        tagKey: action.tagKey
                    ) { onAction(action.key) }
                }
            )
        }
    }
}
