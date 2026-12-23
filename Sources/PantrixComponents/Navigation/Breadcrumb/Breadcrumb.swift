import PantrixFoundation
import SwiftUI

/// A page of a `PantrixBreadcrumb`'s trail.
public struct PantrixBreadcrumbItem: Hashable, Sendable, Identifiable {
    /// What names the page, the same in every language and one to a trail.
    public let key: String
    /// The page's name.
    public let label: String
    /// What stands before the name, or nil for nothing.
    public let icon: PantrixVector?
    /// Whether the icon stands for the name, which a screen reader still says: the home page's house.
    public let iconOnly: Bool
    /// The page's automation key, where it is not `key`: it is `Item_<tagKey>` inside the tag of a trail with a key.
    public let tagKey: String?

    /// The page's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: What names the page.
    ///   - label: The page's name.
    ///   - icon: What stands before the name, or nil for nothing.
    ///   - iconOnly: Whether the icon stands for the name.
    ///   - tagKey: The page's automation key, where it is not `key`.
    public init(
        key: String,
        label: String,
        icon: PantrixVector? = nil,
        iconOnly: Bool = false,
        tagKey: String? = nil
    ) {
        self.key = key
        self.label = label
        self.icon = icon
        self.iconOnly = iconOnly
        self.tagKey = tagKey
    }
}

/// The trail of pages that leads to the one that is shown, each a link back but the last.
///
/// Where the trail is wider than its room the pages after the first go into a menu behind a "…", and names are cut
/// short once only the first and the last are left.
///
/// ```swift
/// PantrixBreadcrumb(
///     items: [.init(key: "orders", label: String(localized: "Orders")), .init(key: "1042", label: "1042")],
///     tagKey: "trail"
/// ) { page in open(page) }
/// ```
public struct PantrixBreadcrumb: View {
    private var around = Surroundings()
    private let items: [PantrixBreadcrumbItem]
    private let maxItems: Int
    private let textStyle: PantrixTextStyle?
    private let style: PantrixBreadcrumbStyle?
    private let colors: PantrixBreadcrumbColors?
    private let tagKey: String?
    private let onSelect: (String) -> Void

    /// - Parameters:
    ///   - items: The pages, from the first to the one that is shown.
    ///   - maxItems: The most pages the trail shows, two at the least.
    ///   - textStyle: What the names are set in: the theme's `label` unless given.
    ///   - style: This trail's own changes to the theme's `PantrixBreadcrumbStyle`.
    ///   - colors: The trail's own colours, in place of the theme's.
    ///   - tagKey: The trail's automation key: it is `Breadcrumb_<tagKey>`, its pages `Item_<key>` inside it and its
    ///     "…" `More_pages`.
    ///   - onSelect: Goes to the page whose key it is given.
    public init(
        items: [PantrixBreadcrumbItem],
        maxItems: Int = .max,
        textStyle: PantrixTextStyle? = nil,
        style: PantrixBreadcrumbStyle? = nil,
        colors: PantrixBreadcrumbColors? = nil,
        tagKey: String? = nil,
        onSelect: @escaping (_ key: String) -> Void
    ) {
        precondition(maxItems >= 2, "A trail shows its first page and its last at the least, and was given \(maxItems)")
        assert(Set(items.map(\.key)).count == items.count, "No two pages of a trail have one key")
        self.items = items
        self.maxItems = maxItems
        self.textStyle = textStyle
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.onSelect = onSelect
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixBreadcrumbStyle.self, override: style)
        let look = BreadcrumbLook(
            style: resolved,
            iconSize: theme.iconSize(resolved.iconSize ?? .medium),
            textStyle: textStyle ?? theme.typography.label,
            link: colors?.link ?? around.written ?? theme.colors.primary.color,
            current: colors?.current ?? around.written ?? theme.colors.textPrimary,
            separator: colors?.separator ?? around.written ?? theme.colors.textSecondary,
            tag: around.tag("Breadcrumb", tagKey)
        )
        let most = max(2, min(maxItems, items.count))
        ViewThatFits(in: .horizontal) {
            ForEach(Array((2...most).reversed()), id: \.self) { shown in
                TrailView(trail: BreadcrumbTrail(items, most: shown), look: look, menuKey: menuKey) { key, isFolded in
                    around.track(
                        "Breadcrumb",
                        "select",
                        tag: look.tag,
                        props: ["page": key, "folded": "\(isFolded)"]
                    )
                    onSelect(key)
                }
            }
        }
        .frame(minHeight: resolved.minHeight ?? theme.platform.minTouchTarget)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(theme.strings.breadcrumb)
        .checkContrast("Breadcrumb") {
            [
                .init("link on its ground", look.link, on: .clear, need: .text),
                .init("current on its ground", look.current, on: .clear, need: .text)
            ]
        }
        .pantrixTestTag(look.tag)
    }

    private var menuKey: String? { tagKey.map { derivedTagKey($0, part: "more") } }
}

/// What of a trail is shown, and what is in its menu.
struct BreadcrumbTrail: Equatable {
    let shown: [PantrixBreadcrumbItem]
    let folded: [PantrixBreadcrumbItem]

    /// The first page and as many of the last as there is room for.
    init(_ items: [PantrixBreadcrumbItem], most: Int) {
        guard items.count > most else {
            (shown, folded) = (items, [])
            return
        }
        let kept = items.count - (most - 1)
        shown = [items[0]] + items[kept...]
        folded = Array(items[1..<kept])
    }
}

private struct BreadcrumbLook {
    let style: PantrixBreadcrumbStyle
    let iconSize: CGFloat
    let textStyle: PantrixTextStyle
    let link: Color
    let current: Color
    let separator: Color
    let tag: String?

    var gap: CGFloat { style.itemGap ?? 0 }
    var beyond: CGSize { CGSize(width: gap * 2 + (style.separatorSize ?? 0), height: CGFloat.greatestFiniteMagnitude) }
}

private struct TrailView: View {
    let trail: BreadcrumbTrail
    let look: BreadcrumbLook
    let menuKey: String?
    let follow: (_ key: String, _ isFolded: Bool) -> Void
    private var around = Surroundings()

    init(
        trail: BreadcrumbTrail,
        look: BreadcrumbLook,
        menuKey: String?,
        follow: @escaping (_ key: String, _ isFolded: Bool) -> Void
    ) {
        self.trail = trail
        self.look = look
        self.menuKey = menuKey
        self.follow = follow
    }

    var body: some View {
        HStack(spacing: look.gap) {
            ForEach(Array(trail.shown.enumerated()), id: \.element.key) { place, item in
                if place > 0 { mark }
                if place == 1, !trail.folded.isEmpty {
                    FoldedPages(
                        pages: trail.folded,
                        look: look,
                        tag: around.partTag("More", "pages", at: 0, in: look.tag),
                        menuKey: menuKey
                    ) { follow($0, true) }
                    mark
                }
                let tag = around.partTag("Item", item.tagKey ?? item.key, at: 0, in: look.tag)
                if place == trail.shown.count - 1 {
                    name(item, look.current)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(item.label)
                        .accessibilityValue(around.theme.strings.currentPage)
                        .pantrixTestTag(tag)
                } else {
                    link(item).pantrixTestTag(tag)
                }
            }
        }
    }

    @ViewBuilder
    private var mark: some View {
        let size = look.style.separatorSize ?? 0
        Group {
            if look.style.separator == .slash {
                PantrixText("/", style: look.textStyle, color: look.separator, maxLines: 1, role: .decorative)
                    .fixedSize()
                    .frame(width: size)
            } else {
                PantrixIcon(.chevronForward, size: size, tint: look.separator)
            }
        }
        .accessibilityHidden(true)
    }

    private func name(_ item: PantrixBreadcrumbItem, _ ink: Color, isLink: Bool = false) -> some View {
        HStack(spacing: look.gap) {
            if let icon = item.icon { PantrixIcon(icon, size: look.iconSize, tint: ink) }
            if !item.iconOnly || item.icon == nil {
                PantrixText(item.label, style: look.textStyle, color: ink, maxLines: 1, role: .label)
                    .underline(isLink)
            }
        }
    }

    private func link(_ item: PantrixBreadcrumbItem) -> some View {
        Button {
            follow(item.key, false)
        } label: {
            name(item, look.link, isLink: true)
        }
        .trailPress(look, ink: look.link, ring: around.ring, theme: around.theme)
        .accessibilityLabel(item.label)
        .accessibilityRemoveTraits(.isButton)
        .accessibilityAddTraits(.isLink)
        .checkName("BreadcrumbItem", name: item.label)
    }
}

extension View {
    /// How a part of the trail is drawn as it is pressed: it is pressed in the whole of the trail's height, and up to
    /// the middle of the marks beside it.
    fileprivate func trailPress(
        _ look: BreadcrumbLook,
        ink: Color,
        ring: Color,
        theme: PantrixThemeValues
    ) -> some View {
        buttonStyle(
            PressStyle { label, state in
                label
                    .overlay { PressCover(state: state, ink: ink, shape: theme.shapes.sm) }
                    .focusRing(
                        state.isFocused,
                        shape: theme.shapes.sm,
                        color: ring,
                        width: theme.platform.focusRingWidth
                    )
                    .pressReach(min: theme.platform.minTouchTarget, beyond: look.beyond)
            }
        )
    }
}

/// The "…" in a trail, and the menu of the pages it stands for.
private struct FoldedPages: View {
    let pages: [PantrixBreadcrumbItem]
    let look: BreadcrumbLook
    let tag: String?
    let menuKey: String?
    let follow: (String) -> Void
    @State private var isOpen = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixMenu(visible: $isOpen, tagKey: menuKey) {
            Button {
                isOpen = true
            } label: {
                PantrixIcon(.moreHorizontal, size: look.style.separatorSize, tint: look.separator)
            }
            .trailPress(look, ink: look.separator, ring: look.separator, theme: theme)
            .accessibilityLabel(theme.strings.showFullPath)
            .pantrixTestTag(tag)
        } content: {
            ForEach(pages) { page in
                PantrixMenuItem(page.label, icon: page.icon, tagKey: page.tagKey ?? page.key) { follow(page.key) }
            }
        }
    }
}
