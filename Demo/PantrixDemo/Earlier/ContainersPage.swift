import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What holds other things, and what leads from page to page.
struct ContainersPage: View {
    var body: some View {
        Page("Containers") {
            Part("Screens") { Screens() }
            Part("Cards") { Cards() }
            Part("Accordions") { Accordions() }
            Part("Alerts") { Alerts() }
            Part("Tabs") { TabRows() }
            Part("Bars") { Bars() }
            Part("Breadcrumbs") { Breadcrumbs() }
            Part("Empty states") { EmptyStates() }
        }
    }
}

private struct Cards: View {
    @State private var isLoading = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixButton(String(localized: "Load"), variant: .outline, tagKey: "load") { isLoading.toggle() }
        if isLoading {
            PantrixCardSkeleton(footerButtons: 1, tagKey: "loading")
        } else {
            PantrixCard(tagKey: "plan") {
                PantrixText(String(localized: "The order leaves once the payment is in."))
            } header: {
                PantrixText(String(localized: "Order 1042"), style: theme.typography.title, role: .heading(level: 2))
            } footer: {
                PantrixButton(String(localized: "Details"), variant: .text, tagKey: "card_details") {}
            }
        }
        PantrixCard(variant: .outlined, tagKey: "pressed", action: { isLoading = true }) {
            PantrixText(String(localized: "The whole card is a button."))
        }
        PantrixCard(variant: .filled) { PantrixText(String(localized: "A filled card.")) }
    }
}

private struct Accordions: View {
    @State private var open: Set<String> = ["delivery"]

    var body: some View {
        ForEach(PantrixAccordionVariant.allCases, id: \.self) { variant in
            PantrixAccordion(
                sections: [
                    .init(
                        key: "delivery",
                        title: String(localized: "Delivery"),
                        subtitle: String(localized: "Two to three days"),
                        icon: .calendar
                    ) { PantrixText(String(localized: "The order leaves once the payment is in.")) },
                    .init(key: "returns", title: String(localized: "Returns")) {
                        PantrixText(String(localized: "It cannot be brought back."))
                    }
                ],
                expanded: $open,
                variant: variant,
                singleExpanded: true,
                tagKey: "accordion_\(variant)"
            )
        }
    }
}

private struct Alerts: View {
    @State private var isShown = true

    var body: some View {
        ForEach(PantrixAlertTone.allCases, id: \.self) { tone in
            PantrixAlert(
                String(localized: "The order leaves once the payment is in."),
                tone: tone,
                title: tone == .info ? String(localized: "Delivery") : nil,
                announce: false
            )
        }
        if isShown {
            PantrixAlert(
                String(localized: "Your session is about to end."),
                tone: .warning,
                variant: .outline,
                tagKey: "session"
            ) {
                PantrixButton(String(localized: "Stay"), variant: .outline, size: .small, tagKey: "stay") {
                    isShown = false
                }
            } onDismiss: {
                isShown = false
            }
        }
    }
}

private struct TabRows: View {
    @State private var chosen = 0
    @State private var open = 0
    @State private var files = ["main.swift", "Package.swift", "README.md", "Theme.swift", "Tokens.swift"]

    var body: some View {
        PantrixTabs(
            tabs: [
                .init(label: String(localized: "All")),
                .init(label: String(localized: "Orders"), icon: .inbox, badge: threeNew),
                .init(label: String(localized: "Archived"), enabled: false)
            ],
            selectedIndex: $chosen,
            tagKey: "orders"
        )
        PantrixTabs(
            tabs: files.enumerated().map { index, file in
                PantrixTabItem(label: file, icon: .file, unsaved: index == 1, onClose: { close(index) })
            },
            selectedIndex: $open,
            scrollable: true,
            tagKey: "files"
        ) {
            PantrixIconButton(.plus, accessibilityLabel: String(localized: "New file"), tagKey: "new_file") {
                files.append("File\(files.count).swift")
            }
        }
    }

    private func close(_ index: Int) {
        files.remove(at: index)
        open = min(open, max(0, files.count - 1))
    }
}

private struct Bars: View {
    @State private var isBold = false
    @State private var destination = "home"
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixToolbar(
            start: [
                .button(key: "copy", label: String(localized: "Copy"), icon: .copy) {},
                .button(key: "bold", label: String(localized: "Bold"), icon: .star, selected: isBold) {
                    isBold.toggle()
                },
                .divider(key: "line"),
                .iconButton(key: "delete", icon: .delete, label: String(localized: "Delete")) {},
                .menu(
                    key: "sort",
                    label: String(localized: "Sort"),
                    items: [.init(key: "name", label: String(localized: "Name")) {}],
                    icon: .history
                )
            ],
            end: [.button(key: "save", label: String(localized: "Save"), variant: .solid) {}],
            tagKey: "editor"
        )
        PantrixStatusBar(
            start: [.text(key: "state", String(localized: "Saved"), priority: 1)],
            end: [
                .text(key: "line", "12:4"), .button(key: "language", "Swift", icon: .file) {},
                .text(key: "encoding", "UTF-8", priority: -1)
            ],
            tagKey: "editor"
        )
        PantrixNavigationBar(items: destinations, selected: $destination, tagKey: "main").clipShape(theme.shapes.lg)
        PantrixNavigationBar(items: destinations, selected: $destination, labels: .selected, tagKey: "quiet")
            .clipShape(theme.shapes.lg)
        HStack(alignment: .top) {
            PantrixNavigationBar(
                items: destinations,
                selected: $destination,
                orientation: .vertical,
                tagKey: "upright"
            )
            PantrixNavigationRail(
                items: destinations,
                selected: $destination,
                alignment: .center,
                labels: .selected,
                tagKey: "rail"
            ) {
                PantrixIconButton(
                    .plus,
                    accessibilityLabel: String(localized: "New order"),
                    variant: .solid,
                    tagKey: "rail_new_order"
                ) {}
            } footer: {
                PantrixAvatar(accessibilityLabel: "Ada Lovelace", initials: "AL")
            }
            .frame(height: 380)
        }
    }
}

private struct Breadcrumbs: View {
    @State private var opened = "—"

    var body: some View {
        let pages = [
            PantrixBreadcrumbItem(key: "home", label: String(localized: "Home"), icon: .folder, iconOnly: true),
            .init(key: "orders", label: String(localized: "Orders")),
            .init(key: "archive", label: String(localized: "Archived")),
            .init(key: "december", label: String(localized: "December")),
            .init(key: "1042", label: String(localized: "Order 1042"))
        ]
        PantrixBreadcrumb(items: pages, tagKey: "trail") { opened = $0 }
        PantrixBreadcrumb(items: pages, maxItems: 3, style: .init(separator: .slash), tagKey: "short") { opened = $0 }
        PantrixText(verbatim(opened))
    }

    private func verbatim(_ key: String) -> String { key }
}

private struct EmptyStates: View {
    var body: some View {
        PantrixEmptyState(
            String(localized: "No order yet"),
            description: String(localized: "What you order is listed here."),
            icon: .inbox,
            tagKey: "orders"
        ) {
            PantrixButton(String(localized: "New order"), tagKey: "new_order") {
            } leadingIcon: {
                PantrixIcon(.plus)
            }
        }
    }
}

var threeNew: PantrixItemBadge { .init(accessibilityLabel: String(localized: "3 new"), count: 3) }

/// The app's destinations, for a bar and for a rail.
var destinations: [PantrixNavigationItem] {
    [
        .init(key: "home", label: String(localized: "Home"), icon: .home, selectedIcon: .homeFilled, badge: threeNew),
        .init(key: "search", label: String(localized: "Search"), icon: .search),
        .init(
            key: "settings",
            label: String(localized: "Settings"),
            icon: .settings,
            selectedIcon: .settingsFilled
        )
    ]
}
