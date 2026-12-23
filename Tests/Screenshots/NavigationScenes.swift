import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var navigation: [Scene] {
        [
            Scene("PantrixNavigationBar") { NavigationBarScene() },
            // The title of its window is in the middle of the room beside the column.
            Scene("PantrixNavigationBarUpright", hasFields: true, gaps: 2) { NavigationBarUprightScene() },
            Scene("PantrixNavigationRail", hasFields: true) { NavigationRailScene() },
            Scene("PantrixBreadcrumb") { BreadcrumbScene() },
            Scene("PantrixSidebar", hasFields: true, width: 248) { SidebarScene() },
            Scene("PantrixSidebarOnAFill", hasFields: true, width: 248) { SidebarOnAFillScene() },
            Scene("PantrixSidebarRail", hasFields: true, width: 263) { SidebarRailScene() },
            Scene("PantrixSidebarRailPanel", hasFields: true, width: 325) { SidebarRailPanelScene() }
        ]
    }
}

private let three: [PantrixNavigationItem] = [
    .init(key: "starred", label: "Starred", icon: .star),
    .init(key: "inbox", label: "Inbox", icon: .inbox, badge: .init(accessibilityLabel: "3 unread", count: 3)),
    .init(key: "profile", label: "Profile", icon: .person)
]

private let five: [PantrixNavigationItem] = [
    .init(key: "starred", label: "Starred", icon: .star),
    .init(key: "folders", label: "Folders", icon: .folder, badge: .init(accessibilityLabel: "New files")),
    .init(key: "search", label: "Search", icon: .search),
    .init(key: "calendar", label: "Calendar", icon: .calendar, enabled: false),
    .init(key: "profile", label: "Profile", icon: .person, badge: .init(accessibilityLabel: "128 notices", count: 128))
]

private struct NavigationBarScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        VStack(spacing: theme.spacing.md) {
            PantrixNavigationBar(items: three, selected: .constant("starred"))
            PantrixNavigationBar(items: five, selected: .constant("search"))
            PantrixNavigationBar(
                items: three,
                selected: .constant("inbox"),
                colors: PantrixNavigationColors(selectedContainer: colors.success.container)
            )
            PantrixNavigationBar(
                items: three,
                selected: .constant("profile"),
                colors: PantrixNavigationColors(container: colors.primary.color)
            )
            PantrixNavigationBar(
                items: three,
                selected: .constant("inbox"),
                style: PantrixNavigationBarStyle(indicator: PantrixNavigationIndicator.none)
            )
        }
        .background(colors.background)
    }
}

private struct NavigationBarUprightScene: View {
    var body: some View {
        SceneFrame { theme in
            HStack(alignment: .top, spacing: theme.spacing.lg) {
                PantrixNavigationBar(items: five, selected: .constant("search"), orientation: .vertical)
                PantrixNavigationBar(
                    items: three,
                    selected: .constant("starred"),
                    orientation: .vertical,
                    showLabels: true
                )
                PantrixNavigationBar(
                    items: three,
                    selected: .constant("profile"),
                    orientation: .vertical,
                    colors: PantrixNavigationColors(container: theme.colors.primary.color)
                )
            }
            WindowWithAVerticalBar()
        }
    }
}

private struct WindowWithAVerticalBar: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let size = CGSize(width: 328, height: 360)
        let bar = PantrixWindowVerticalBar(
            bounds: CGRect(x: size.width - 64, y: 0, width: 64, height: size.height),
            barBounds: CGRect(x: size.width - 68, y: 64, width: 64, height: size.height - 80)
        )
        PantrixWindowFrame(PantrixWindow(size: size, verticalBar: bar)) {
            PantrixScaffold {
                VStack(spacing: 0) {
                    PantrixTopBar("Inbox") {
                        PantrixBackButton {}
                    } actions: {
                        PantrixIconButton(.search, accessibilityLabel: "Search") {}
                    }
                    Spacer(minLength: 0)
                }
            } navigation: { placement in
                PantrixNavigationBar(
                    items: three,
                    selected: .constant("inbox"),
                    orientation: placement == .verticalBar ? .vertical : .horizontal
                )
            }
        }
        .frame(width: size.width, height: size.height)
        .overlay { Rectangle().strokeBorder(theme.colors.divider, lineWidth: 1) }
    }
}

private struct NavigationRailScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        HStack(alignment: .top, spacing: theme.spacing.sm) {
            PantrixNavigationRail(items: three, selected: .constant("starred")) { PantrixIcon(.menu) }
            PantrixNavigationRail(
                items: five,
                selected: .constant("search"),
                colors: PantrixNavigationColors(selectedContainer: colors.success.container)
            )
            PantrixNavigationRail(
                items: three,
                selected: .constant("profile"),
                colors: PantrixNavigationColors(container: colors.primary.color)
            ) { PantrixIcon(.menu) }
            PantrixNavigationRail(
                items: three,
                selected: .constant("inbox"),
                style: PantrixNavigationRailStyle(indicator: PantrixNavigationIndicator.none)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 340)
        .background(colors.background)
    }
}

private struct BreadcrumbScene: View {
    private let trail: [PantrixBreadcrumbItem] = [
        .init(key: "home", label: "Home"), .init(key: "components", label: "Components"),
        .init(key: "breadcrumb", label: "Breadcrumb")
    ]
    private let deep: [PantrixBreadcrumbItem] = [
        .init(key: "home", label: "Home"), .init(key: "library", label: "Library"),
        .init(key: "components", label: "Components"), .init(key: "navigation", label: "Navigation"),
        .init(key: "breadcrumb", label: "Breadcrumb")
    ]
    private let icons: [PantrixBreadcrumbItem] = [
        .init(key: "files", label: "Files", icon: .folder, iconOnly: true),
        .init(key: "starred", label: "Starred", icon: .star),
        .init(key: "schedule", label: "Schedule", icon: .calendar)
    ]
    private let long: [PantrixBreadcrumbItem] = [
        .init(key: "home", label: "Home"),
        .init(key: "systems", label: "Design systems and component libraries"),
        .init(key: "navigation", label: "Navigation for wide and narrow windows")
    ]

    var body: some View {
        PageFrame { theme in
            let colors = theme.colors
            PantrixBreadcrumb(items: trail) { _ in }
            PantrixBreadcrumb(items: deep, maxItems: 3) { _ in }
            PantrixBreadcrumb(items: icons) { _ in }
            PantrixBreadcrumb(items: long) { _ in }
            PantrixSurface(color: colors.primary.color) {
                PantrixBreadcrumb(items: deep, maxItems: 3) { _ in }
                    .padding(.horizontal, theme.spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixBreadcrumb(
                items: trail,
                textStyle: theme.typography.footnote,
                style: PantrixBreadcrumbStyle(itemGap: 8, separatorSize: 12),
                colors: PantrixBreadcrumbColors(
                    link: colors.success.color,
                    current: colors.danger.color,
                    separator: colors.warning.color
                )
            ) { _ in }
            PantrixBreadcrumb(items: deep, maxItems: 3) { _ in }
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .rightToLeft)
            PantrixBreadcrumb(
                items: trail,
                textStyle: theme.typography.footnote,
                style: PantrixBreadcrumbStyle(minHeight: 20)
            ) { _ in }
        }
    }
}

private let quality = PantrixSidebarItem(
    key: "quality",
    label: "Quality",
    icon: .search,
    children: [
        .init(key: "crashes", label: "Crashes", detail: "87 open"),
        .init(key: "networks", label: "Networks", detail: "48.2M"),
        .init(key: "archive", label: "Archive", enabled: false)
    ],
    detail: "3 alerts"
)

private func groups(title: String? = nil) -> [PantrixSidebarGroup] {
    [
        PantrixSidebarGroup(
            .init(key: "overview", label: "Overview", icon: .star),
            .init(key: "projects", label: "Projects", icon: .folder),
            .init(key: "inbox", label: "Inbox", icon: .inbox)
        ),
        PantrixSidebarGroup(
            items: [
                quality,
                .init(
                    key: "releases",
                    label: "Releases",
                    icon: .calendar,
                    children: [.init(key: "planned", label: "Planned"), .init(key: "shipped", label: "Shipped")]
                ), .init(key: "billing", label: "Billing", icon: .person, enabled: false)
            ],
            title: title
        )
    ]
}

private let pinned: [PantrixSidebarItem] = [
    .init(key: "settings", label: "Settings", icon: .menu), .init(key: "help", label: "Help", icon: .info)
]

private struct Workspace: View {
    let collapsed: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if collapsed {
            Letter(letter: "A")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText("Acme", style: theme.typography.title)
                PantrixText("Production", style: theme.typography.caption)
            }
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct Account: View {
    let collapsed: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if collapsed {
            Letter(letter: "AL")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText("Ada Lovelace", style: theme.typography.label)
                PantrixText("ada@acme.example", style: theme.typography.caption, color: theme.colors.textSecondary)
            }
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct Letter: View {
    let letter: String
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(letter, style: theme.typography.label).padding(.vertical, theme.spacing.lg)
    }
}

private struct SidebarScene: View {
    var body: some View {
        PantrixSidebar(
            groups: groups(title: "Monitoring"),
            selected: .constant("crashes"),
            expanded: .constant(["quality"]),
            adaptive: false,
            footerItems: pinned
        ) {
            Workspace(collapsed: $0)
        } footer: {
            Account(collapsed: $0)
        }
        .frame(height: 760)
    }
}

private struct SidebarOnAFillScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSidebar(
            groups: groups(),
            selected: .constant("overview"),
            expanded: .constant([]),
            adaptive: false,
            colors: PantrixSidebarColors(
                container: theme.colors.neutral.color,
                selectedContainer: theme.colors.primary.color
            ),
            footerItems: pinned
        ) { Workspace(collapsed: $0) }
        .frame(height: 520)
    }
}

private struct Rail: View {
    var flyout = PantrixSidebarFlyout.popup

    var body: some View {
        PantrixSidebar(
            groups: groups(),
            selected: .constant("crashes"),
            expanded: .constant([]),
            collapsed: true,
            adaptive: false,
            flyout: flyout,
            footerItems: pinned
        ) {
            Workspace(collapsed: $0)
        } footer: {
            Account(collapsed: $0)
        }
    }
}

private struct SidebarRailScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Rail()
            SidebarFlyoutCard(
                section: quality,
                selected: "crashes",
                look: .plain(theme),
                popover: theme.style(PantrixPopoverStyle.self)
            ) { _ in }
            .padding(theme.spacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 600)
        .background(theme.colors.background)
    }
}

private struct SidebarRailPanelScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Rail(flyout: .panel)
            SidebarPanel(section: quality, selected: "crashes", look: .plain(theme)) { _ in }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 600)
        .background(theme.colors.background)
    }
}

extension SidebarLook {
    fileprivate static func plain(_ theme: PantrixThemeValues) -> SidebarLook {
        SidebarLook(
            style: theme.style(PantrixSidebarStyle.self),
            paint: SidebarPaint(nil, in: theme.colors),
            text: theme.typography.label,
            title: theme.typography.caption,
            tag: nil
        )
    }
}
