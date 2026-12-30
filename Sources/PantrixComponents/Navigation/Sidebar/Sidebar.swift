import PantrixFoundation
import SwiftUI

/// How a section of a sidebar that is a rail shows its destinations.
public enum PantrixSidebarFlyout: CaseIterable, Hashable, Sendable {
    /// In a card beside the rail, over the page: while a pointer rests on the section, or from a press on until it is
    /// closed.
    case popup
    /// In a column of its own beside the rail, which moves the page.
    case panel
}

/// The column at the start of a wide window with all of the app's destinations, in groups and sections that open.
///
/// Where the room beside it would be narrower than an expanded window the sidebar is a rail of icons, unless `adaptive`
/// is false: a section of the rail shows its destinations in a card or in a column of its own. The room is that of the
/// window, or of the `PantrixScaffold` or the pane the sidebar stands in. In a box of the app's own a
/// `PantrixWindowFrame` says how large that is.
///
/// The up and the down arrow of a keyboard take the focus from one row to the next, the ones that stay in view after
/// the rest, and Home and End to the first and the last. None of them chooses a row.
///
/// ```swift
/// PantrixSidebar(
///     groups: [
///         .init(items: [.init(key: "home", label: String(localized: "Home"), icon: .inbox)]),
///         .init(items: [.init(key: "reports", label: String(localized: "Reports"), children: reports)])
///     ],
///     selected: $destination,
///     expanded: $openSections,
///     tagKey: "main"
/// )
/// ```
public struct PantrixSidebar<Header: View, Footer: View>: View {
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    /// The section whose column stands beside the rail.
    @State private var panel: String?
    /// The row that has the keyboard's focus.
    @FocusState private var focused: String?
    @Binding private var selected: String?
    @Binding private var expanded: Set<String>
    private let groups: [PantrixSidebarGroup]
    private let collapsed: Bool
    private let adaptive: Bool
    private let flyout: PantrixSidebarFlyout
    private let singleExpanded: Bool
    private let style: PantrixSidebarStyle?
    private let colors: PantrixSidebarColors?
    private let footerItems: [PantrixSidebarItem]
    private let textStyle: PantrixTextStyle?
    private let titleTextStyle: PantrixTextStyle?
    private let tagKey: String?
    private let header: (Bool) -> Header
    private let footer: (Bool) -> Footer

    /// - Parameters:
    ///   - groups: The rows, in groups.
    ///   - selected: The key of the destination that is shown, or nil while none of them is.
    ///   - expanded: The keys of the sections that are open.
    ///   - collapsed: Whether the sidebar is a rail of icons whatever its room.
    ///   - adaptive: Whether it becomes a rail by itself where the room beside it would be too narrow.
    ///   - flyout: How a section of the rail shows its destinations.
    ///   - singleExpanded: Whether opening a section closes whichever was open.
    ///   - style: This sidebar's own changes to the theme's `PantrixSidebarStyle`.
    ///   - colors: The sidebar's own colours, in place of the theme's.
    ///   - footerItems: Destinations that stay in view under the rows, such as the settings. None of them is a section.
    ///   - textStyle: What the rows are set in: the theme's `label` unless given.
    ///   - titleTextStyle: What the groups' titles are set in: the theme's `caption` in bold unless given.
    ///   - tagKey: The sidebar's automation key: it is `Sidebar_<tagKey>`, its destinations `Item_<key>` inside it and
    ///     its sections `Section_<key>`.
    ///   - header: What stands over the rows, given whether the sidebar is a rail: the app's name, a picker of the
    ///     workspace. A line sets it off, unless the style's `headerDivider` says no.
    ///   - footer: What stands under them, given the same: who is signed in.
    public init(
        groups: [PantrixSidebarGroup],
        selected: Binding<String?>,
        expanded: Binding<Set<String>>,
        collapsed: Bool = false,
        adaptive: Bool = true,
        flyout: PantrixSidebarFlyout = .popup,
        singleExpanded: Bool = true,
        style: PantrixSidebarStyle? = nil,
        colors: PantrixSidebarColors? = nil,
        footerItems: [PantrixSidebarItem] = [],
        textStyle: PantrixTextStyle? = nil,
        titleTextStyle: PantrixTextStyle? = nil,
        tagKey: String? = nil,
        @ViewBuilder header: @escaping (_ collapsed: Bool) -> Header = emptySlot,
        @ViewBuilder footer: @escaping (_ collapsed: Bool) -> Footer = emptySlot
    ) {
        precondition(footerItems.allSatisfy(\.children.isEmpty), "A row under the others is no section")
        self.groups = groups
        _selected = selected
        _expanded = expanded
        self.collapsed = collapsed
        self.adaptive = adaptive
        self.flyout = flyout
        self.singleExpanded = singleExpanded
        self.style = style
        self.colors = colors
        self.footerItems = footerItems
        self.textStyle = textStyle
        self.titleTextStyle = titleTextStyle
        self.tagKey = tagKey
        self.header = header
        self.footer = footer
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixSidebarStyle.self, override: style)
        let width = resolved.width ?? 0
        let crowds = adaptive && window.size.width - width < window.breakpoints.expanded
        let isRail = collapsed || crowds
        let look = SidebarLook(
            style: resolved,
            paint: SidebarPaint(colors, in: theme.colors),
            text: textStyle ?? theme.typography.label,
            title: titleTextStyle ?? theme.typography.caption.merged(with: PantrixTextStyle(weight: .bold)),
            tag: around.tag("Sidebar", tagKey),
            focused: $focused
        )
        let motion = theme.motion
        HStack(spacing: 0) {
            column(look, isRail: isRail)
                .walkedByArrows(
                    $focused,
                    among: groups.walked(expanded: expanded, pinned: footerItems, isRail: isRail),
                    along: .vertical
                )
                .frame(width: isRail ? resolved.collapsedWidth : width)
                .clearOfWindowControls(.top)
                .background(look.paint.container)
            if isRail, flyout == .panel, let section = section(panel) { panelColumn(section, look) }
        }
        .animation(motion.animation(motion.normal, motion.emphasizedEasing), value: isRail)
        .animation(motion.animation(motion.normal, motion.emphasizedEasing), value: panel)
        .onChange(of: isRail) { panel = nil }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag)
    }

    private func section(_ key: String?) -> PantrixSidebarItem? {
        groups.lazy.flatMap(\.items).first { $0.key == key }
    }

    // MARK: The column

    private func column(_ look: SidebarLook, isRail: Bool) -> some View {
        VStack(spacing: 0) {
            if Header.self != EmptyView.self {
                header(isRail).environment(\.pantrixContentColor, look.paint.slots)
                if look.style.headerDivider != false { PantrixDivider(color: look.paint.divider) }
            }
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 0) { rows(look, isRail) }
                    .padding(.vertical, around.theme.spacing.sm)
            }
            .scrollBounceBehavior(.basedOnSize)
            if !footerItems.isEmpty {
                PantrixDivider(color: look.paint.divider)
                VStack(spacing: 0) { ForEach(footerItems) { row($0, look, isRail) } }
                    .padding(.vertical, around.theme.spacing.sm)
            }
            if Footer.self != EmptyView.self {
                PantrixDivider(color: look.paint.divider)
                footer(isRail).environment(\.pantrixContentColor, look.paint.slots)
            }
        }
    }

    private func rows(_ look: SidebarLook, _ isRail: Bool) -> some View {
        let shown = groups.filter { !$0.items.isEmpty }
        return ForEach(Array(shown.enumerated()), id: \.offset) { index, group in
            if let title = group.title, !isRail {
                SidebarGroupTitle(title: title, look: look, isFirst: index == 0)
            } else if index > 0 {
                PantrixDivider(color: look.paint.divider).padding(.vertical, around.theme.spacing.sm)
            }
            ForEach(group.items) { row($0, look, isRail) }
        }
    }

    @ViewBuilder
    private func row(_ item: PantrixSidebarItem, _ look: SidebarLook, _ isRail: Bool) -> some View {
        let isCurrent = item.key == selected
        let holds = groups.section(of: selected)?.key == item.key
        switch (item.children.isEmpty, isRail) {
        case (true, false):
            SidebarDestination(item: item, isCurrent: isCurrent, look: look) { select(item, look, isRail) }
        case (true, true):
            SidebarRailRow(item: item, part: "Item", isCurrent: isCurrent, isMarked: isCurrent, look: look) {
                select(item, look, isRail)
            }
        case (false, false):
            SidebarSection(
                section: item,
                isOpen: expanded.contains(item.key),
                holdsTheCurrent: holds,
                selected: selected,
                look: look,
                toggle: { toggle(item, look) },
                select: { select($0, look, isRail) }
            )
        case (false, true): railSection(item, look, holds: holds)
        }
    }

    @ViewBuilder
    private func railSection(_ item: PantrixSidebarItem, _ look: SidebarLook, holds: Bool) -> some View {
        if flyout == .panel {
            let isOpen = panel == item.key
            SidebarRailRow(item: item, part: "Section", isCurrent: holds || isOpen, isMarked: holds, look: look) {
                told(item, isOpen: !isOpen, look)
                panel = isOpen ? nil : item.key
            }
            .accessibilityValue(isOpen ? around.theme.strings.expanded : around.theme.strings.collapsed)
        } else {
            SidebarRailPopup(section: item, holdsTheCurrent: holds, selected: selected, look: look) { isOpen in
                told(item, isOpen: isOpen, look)
            } select: {
                select($0, look, true)
            }
        }
    }

    private func panelColumn(_ section: PantrixSidebarItem, _ look: SidebarLook) -> some View {
        SidebarPanel(section: section, selected: selected, look: look) {
            close(section)
            select($0, look, true)
        }
        .walkedByArrows($focused, among: section.children.walked, along: .vertical)
        .onShortcut(PantrixShortcut(.escape)) { close(section) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(section.label)
        .accessibilityAction(.escape) { close(section) }
        // Opened by the keyboard, the column has the focus. A finger leaves it where it was.
        .task(id: section.key) { if focused == section.key { focused = section.children.walked.first } }
        .pantrixTestTag(around.partTag("Panel", section.tagKey ?? section.key, at: 0, in: look.tag))
        .transition(.opacity.combined(with: .move(edge: .leading)))
        .zIndex(-1)
    }

    /// Closes the column a section has beside the rail, and gives the section's row the focus the column had.
    private func close(_ section: PantrixSidebarItem) {
        if let focused, section.children.contains(where: { $0.key == focused }) { self.focused = section.key }
        panel = nil
    }

    // MARK: What happens

    private func select(_ item: PantrixSidebarItem, _ look: SidebarLook, _ isRail: Bool) {
        around.track(
            "Sidebar",
            "select",
            tag: look.tag,
            props: ["destination": item.key, "collapsed": "\(isRail)"]
        )
        selected = item.key
    }

    private func toggle(_ section: PantrixSidebarItem, _ look: SidebarLook) {
        let wasOpen = expanded.contains(section.key)
        told(section, isOpen: !wasOpen, look)
        let motion = around.theme.motion
        withAnimation(motion.animation(motion.normal)) {
            if wasOpen {
                expanded.remove(section.key)
            } else if singleExpanded {
                expanded = [section.key]
            } else {
                expanded.insert(section.key)
            }
        }
    }

    private func told(_ section: PantrixSidebarItem, isOpen: Bool, _ look: SidebarLook) {
        around.track(
            "Sidebar",
            isOpen ? "expand" : "collapse",
            tag: look.tag,
            props: ["section": section.key]
        )
    }
}
