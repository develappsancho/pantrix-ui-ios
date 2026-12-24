import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's navigation: along the bottom of a phone the three parts of the app, and in a wider window a side menu with
/// all of the pages. `PantrixScaffold` chooses which.
struct DemoNavigation: View {
    @Environment(DemoNavigator.self) private var navigator
    let placement: PantrixScaffoldNavigationPlacement

    var body: some View {
        switch placement {
        case .bottom: PantrixNavigationBar(items: items, selected: section, tagKey: "demo")
        case .verticalBar:
            PantrixNavigationBar(items: items, selected: section, orientation: .vertical, tagKey: "demo")
        case .start: DemoSidebar()
        }
    }

    private var items: [PantrixNavigationItem] {
        DemoSection.allCases.map { PantrixNavigationItem(key: $0.rawValue, label: $0.title, icon: $0.icon) }
    }

    private var section: Binding<String> {
        Binding {
            navigator.route.section.rawValue
        } set: { key in
            if let section = DemoSection(rawValue: key) { navigator.go(section.route) }
        }
    }
}

/// The side menu: the parts of the app at its top, the sections with their pages under them, and "Settings" at its
/// foot.
private struct DemoSidebar: View {
    @Environment(DemoNavigator.self) private var navigator
    @State private var expanded: Set<String> = []

    var body: some View {
        PantrixSidebar(
            groups: groups,
            selected: selected,
            expanded: $expanded,
            style: PantrixSidebarStyle(width: 288),
            footerItems: [item(.settings)],
            tagKey: "demo"
        ) { collapsed in
            Brand(isAlone: collapsed)
        }
        // The section of the page that was opened is open, however the page was.
        .onChange(of: category, initial: true) { if let category { expanded = [category] } }
    }

    /// The section the open page is in.
    private var category: String? {
        switch navigator.route {
        case .page(let page): page.category.key
        case .earlier: EarlierPage.key
        case .overview, .components, .settings: nil
        }
    }

    private var selected: Binding<String?> {
        Binding {
            navigator.route.key
        } set: { key in
            if let route = key.flatMap(DemoRoute.init(key:)) { navigator.go(route) }
        }
    }

    private var groups: [PantrixSidebarGroup] {
        let sections = DemoCategory.allCases.filter { !$0.pages.isEmpty }.map { category in
            PantrixSidebarItem(
                key: category.key,
                label: category.title,
                icon: category.icon,
                children: category.pages.map { PantrixSidebarItem(key: $0.key, label: $0.title) }
            )
        }
        let earlier = PantrixSidebarItem(
            key: EarlierPage.key,
            label: EarlierPage.title,
            icon: .history,
            children: EarlierPage.allCases.map { PantrixSidebarItem(key: $0.key, label: $0.title) }
        )
        return [
            PantrixSidebarGroup(item(.overview), item(.components)),
            PantrixSidebarGroup(items: sections + [earlier])
        ]
    }

    private func item(_ section: DemoSection) -> PantrixSidebarItem {
        PantrixSidebarItem(key: section.route.key, label: section.title, icon: section.icon)
    }
}

/// The library's mark at the top of the side menu, and its name where there is room for it.
private struct Brand: View {
    @Environment(\.pantrixTheme) private var theme
    let isAlone: Bool

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixText("P", style: theme.typography.title, color: theme.colors.primary.onColor)
                .frame(width: 36, height: 36)
                .background(theme.colors.primary.color, in: theme.shapes.md)
            if !isAlone {
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText(
                        "Pantrix UI",
                        style: theme.typography.callout.merged(with: PantrixTextStyle(weight: .semibold)),
                        maxLines: 1
                    )
                    PantrixText(
                        "SwiftUI",
                        style: theme.typography.caption,
                        color: theme.colors.textSecondary,
                        maxLines: 1
                    )
                }
            }
        }
        .accessibilityElement(children: .combine)
        .padding(.horizontal, theme.spacing.lg)
        .padding(.vertical, theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: isAlone ? .center : .leading)
    }
}
