import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct NavigationTests {
    private let items: [PantrixNavigationItem] = [
        .init(key: "home", label: "Home", icon: .inbox, badge: .init(accessibilityLabel: "3 new", count: 3)),
        .init(key: "search", label: "Search", icon: .search),
        .init(key: "old", label: "Old", icon: .history, enabled: false)
    ]

    @Test func `a destination is chosen, and asked for again`() async throws {
        let destination = Box("home")
        let stage = try await Stage { [items] in
            PantrixNavigationBar(items: items, selected: Bindable(destination).value, tagKey: "main")
            PantrixNavigationBar(
                items: items,
                selected: Bindable(destination).value,
                orientation: .vertical,
                tagKey: "upright"
            )
            PantrixNavigationRail(items: items, selected: Bindable(destination).value, tagKey: "rail") {
                PantrixText("Header", tagKey: "header")
            }
        }
        #expect(try stage.element("NavigationBar_main.Item_home").label.contains("Home"))
        #expect(try stage.element("NavigationBar_main.Item_home").label.contains("3 new"))
        #expect(try stage.element("NavigationBar_main.Item_home").traits.contains(.selected))
        #expect(try stage.element("NavigationBar_upright.Item_search").label == "Search", "though it is not written")
        try await stage.activate("NavigationBar_main.Item_search")
        #expect(destination.value == "search")
        try await stage.activate("NavigationBar_upright.Item_search")
        try await stage.activate("NavigationRail_rail.Item_home")
        #expect(destination.value == "home")
        #expect(try !stage.element("NavigationRail_rail.Item_old").isEnabled)
        #expect(stage.analytics.events.map { $0.props["reselected"] } == ["false", "true", "false"])
        #expect(stage.has("Text_header"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `the room of a name is kept while only the page that is shown writes its own`() async throws {
        let destination = Box("home")
        let heights = Box<[String: CGFloat]>([:])
        let stage = try await Stage { [items] in
            ForEach(PantrixNavigationLabels.allCases, id: \.self) { labels in
                PantrixNavigationBar(
                    items: items,
                    selected: Bindable(destination).value,
                    labels: labels,
                    tagKey: "\(labels)"
                )
                .sized { heights.value["\(labels)"] = $0.height }
            }
        }
        #expect(heights.value["always"] == heights.value["selected"])
        for labels in PantrixNavigationLabels.allCases {
            #expect(
                try stage.element("NavigationBar_\(labels).Item_search").label == "Search",
                "a name is heard always"
            )
        }
        #expect(PantrixNavigationLabels.selected.writes(true) && !PantrixNavigationLabels.selected.writes(false))
        #expect(PantrixNavigationLabels.always.writes(false) && !PantrixNavigationLabels.never.writes(true))
        try await stage.activate("NavigationBar_selected.Item_search")
        #expect(destination.value == "search")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test(arguments: [(VerticalAlignment.top, 0.0), (.center, 0.5), (.bottom, 1.0)])
    func `a rail's pages stand where they are told between its header and its footer`(
        _ alignment: VerticalAlignment,
        _ share: CGFloat
    ) async throws {
        let stage = try await Stage { [items] in
            PantrixNavigationRail(
                items: items,
                selected: .constant("home"),
                alignment: alignment,
                labels: .selected,
                tagKey: "rail"
            ) {
                PantrixText("Header", tagKey: "header")
            } footer: {
                PantrixText("Footer", tagKey: "footer")
            }
            .frame(height: 700)
        }
        let (header, footer) = (try stage.element("Text_header").frame, try stage.element("Text_footer").frame)
        let (first, last) = (
            try stage.element("NavigationRail_rail.Item_home").frame,
            try stage.element("NavigationRail_rail.Item_old").frame
        )
        let (above, below) = (first.minY - header.maxY, footer.minY - last.maxY)
        #expect(above > 0 && below > 0, "\(header) \(first) \(last) \(footer)")
        #expect(abs((above - below) / (above + below) - (2 * share - 1)) < 0.2, "\(above) over, \(below) under")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a trail leads back, and has a menu for what does not fit`() async throws {
        let opened = Box<[String]>([])
        let pages = ["home", "library", "components", "navigation", "trail"]
        let stage = try await Stage {
            PantrixBreadcrumb(items: pages.map { .init(key: $0, label: $0.capitalized) }, maxItems: 3, tagKey: "path") {
                opened.value.append($0)
            }
        }
        #expect(!stage.has("Breadcrumb_path.Item_library"))
        #expect(try stage.element("Breadcrumb_path.Item_home").traits.contains(.link))
        #expect(try stage.element("Breadcrumb_path.Item_trail").value == PantrixStrings.english.currentPage)
        try await stage.activate("Breadcrumb_path.Item_home")
        try await stage.activate("Breadcrumb_path.More_pages")
        try await stage.view.settle { stage.tags.contains { $0.hasSuffix("MenuItem_library") } }
        try await stage.activate(try #require(stage.tags.first { $0.hasSuffix("MenuItem_library") }))
        #expect(opened.value == ["home", "library"])
        let told = stage.analytics.events.filter { $0.component == "Breadcrumb" }.map { $0.props["folded"] }
        #expect(told == ["false", "true"])
        #expect(await stage.findings.settled().isEmpty)
    }

    private let groups: [PantrixSidebarGroup] = [
        .init(.init(key: "home", label: "Home", icon: .inbox, badge: .init(accessibilityLabel: "3 new", count: 3))),
        .init(
            items: [
                .init(
                    key: "reports",
                    label: "Reports",
                    icon: .file,
                    children: [.init(key: "sales", label: "Sales", detail: "4"), .init(key: "stock", label: "Stock")]
                ),
                .init(key: "people", label: "People", children: [.init(key: "team", label: "Team")])
            ],
            title: "Work"
        )
    ]

    @Test func `a sidebar's section opens, and its page is chosen`() async throws {
        let page = Box<String?>("home")
        let open = Box<Set<String>>(["people"])
        let stage = try await Stage { [groups] in
            PantrixSidebar(
                groups: groups,
                selected: Bindable(page).value,
                expanded: Bindable(open).value,
                adaptive: false,
                footerItems: [.init(key: "settings", label: "Settings", icon: .settings)],
                tagKey: "main"
            ) { isRail in
                PantrixText(isRail ? "P" : "Pantrix", tagKey: "header")
            }
        }
        #expect(stage.has("Sidebar_main.Item_team") && !stage.has("Sidebar_main.Item_sales"))
        #expect(stage.said.contains("Work"), "a title is read as it is written, not letter by letter")
        #expect(try stage.element("Text_header").label == "Pantrix")
        try await stage.activate("Sidebar_main.Section_reports")
        #expect(open.value == ["reports"])
        try await stage.view.settle { stage.has("Sidebar_main.Item_sales") }
        #expect(try stage.element("Sidebar_main.Section_reports").value == PantrixStrings.english.expanded)
        try await stage.activate("Sidebar_main.Item_sales")
        #expect(page.value == "sales")
        #expect(try stage.element("Sidebar_main.Item_sales").traits.contains(.selected))
        try await stage.activate("Sidebar_main.Section_reports")
        #expect(open.value.isEmpty)
        try await stage.activate("Sidebar_main.Item_settings")
        #expect(page.value == "settings")
        #expect(
            stage.told == ["expand", "select", "collapse", "select"].map { "Sidebar.\($0)(Sidebar_main)" }
        )
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a rail shows a section's pages in a card or in a column`() async throws {
        for flyout in PantrixSidebarFlyout.allCases {
            let page = Box<String?>("home")
            let stage = try await Stage { [groups] in
                PantrixSidebar(
                    groups: groups,
                    selected: Bindable(page).value,
                    expanded: .constant([]),
                    flyout: flyout,
                    tagKey: "main"
                ) { isRail in
                    PantrixText(isRail ? "P" : "Pantrix", tagKey: "header")
                }
            }
            #expect(try stage.element("Text_header").label == "P", "a phone has no room for the whole of it")
            #expect(try stage.element("Sidebar_main.Item_home").label == "Home, 3 new")
            try await stage.activate("Sidebar_main.Section_reports")
            try await stage.view.settle { stage.has("Sidebar_main.Item_sales") }
            #expect(stage.has(flyout == .panel ? "Sidebar_main.Panel_reports" : "Sidebar_main.Flyout_reports"))
            try await stage.activate("Sidebar_main.Item_sales")
            #expect(page.value == "sales")
            try await stage.view.settle { !stage.has("Sidebar_main.Item_sales") }
            #expect(stage.told == ["expand", "select"].map { "Sidebar.\($0)(Sidebar_main)" })
        }
    }

    @Test func `a sidebar narrows by the room of the scaffold or the pane it stands in`() async throws {
        func sidebar(_ key: String) -> some View {
            PantrixSidebar(groups: groups, selected: .constant("home"), expanded: .constant([])) { isRail in
                PantrixText(isRail ? "rail" : "column", tagKey: key)
            }
        }
        let stage = try await Stage(size: CGSize(width: 1800, height: 800)) {
            PantrixScaffold {
                Color.clear
            } sideBar: {
                sidebar("wide")
            }
            PantrixScaffold {
                Color.clear
            } sideBar: {
                sidebar("narrow")
            }
            .frame(width: 700)
            PantrixScaffold {
                Color.clear
            } navigation: { _ in
                sidebar("navigation")
            }
            .frame(width: 700)
            PantrixTwoPane(firstSize: .fixed(900)) {
                sidebar("pane")
            } second: {
                sidebar("half")
            }
        }
        try await stage.view.settle { (try? stage.element("Text_pane").label) == "rail" }
        #expect(try stage.element("Text_wide").label == "column")
        #expect(try stage.element("Text_narrow").label == "rail")
        #expect(try stage.element("Text_navigation").label == "rail")
        #expect(try stage.element("Text_half").label == "rail")
    }

    @Test func `a long count on a rail's icon stays in the rail`() async throws {
        let (outside, inside) = (Box(CGRect.zero), Box(CGRect.zero))
        func badge(_ width: CGFloat) -> some View {
            KeptInTheRail(room: 12) {
                Color.clear.frame(width: width, height: 16)
                    .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { inside.value = $0 }
            }
            .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { outside.value = $0 }
        }
        let short = try await Stage { badge(20) }
        #expect(inside.value == outside.value, "it ends 12 points past the corner")
        let long = try await Stage { badge(44) }
        // Its round end stands on the icon's corner, 8 points in: 36 are past it, and there is room for 12.
        #expect(inside.value.minX == outside.value.minX - 24)
        _ = (short, long)
    }

    @Test func `a rail's pill goes round the name too where its style says so, and the name takes the icon's colour`() {
        let theme = PantrixColors.light
        let round = NavigationPaint(nil, hasPill: true, holdsLabel: true, in: theme)
        let current = round.destination(isCurrent: true, isEnabled: true)
        #expect(current.label == theme.primary.onContainer && current.label == current.icon)
        #expect(round.destination(isCurrent: false, isEnabled: true).label == theme.textSecondary)
        #expect(round.destination(isCurrent: true, isEnabled: false).label == theme.disabledContent)
        let given = NavigationPaint(.init(selectedContent: .red), hasPill: true, holdsLabel: true, in: theme)
        #expect(given.destination(isCurrent: true, isEnabled: true).label == .red)
        let behind = NavigationPaint(nil, hasPill: true, in: theme)
        #expect(behind.destination(isCurrent: true, isEnabled: true).label == theme.textPrimary)
        // Without a pill there is nothing to go round, and the colour alone marks it.
        let none = NavigationPaint(nil, hasPill: false, holdsLabel: true, in: theme)
        #expect(none.destination(isCurrent: true, isEnabled: true).label == theme.primary.color)
    }

    @Test func `the pill is as large as its style says, and grows with a longer name`() throws {
        func drawn(_ label: String, holdsLabel: Bool, size: CGSize) throws -> CGRect {
            let colors = PantrixNavigationColors(container: .white, selectedContainer: .black, selectedContent: .black)
            let look = DestinationLook(
                pillSize: size,
                pillShape: PantrixShapes().lg,
                pillHoldsLabel: holdsLabel,
                iconSize: 24,
                labelGap: 4,
                minHeight: 80,
                paint: NavigationPaint(colors, hasPill: true, holdsLabel: holdsLabel, in: .light),
                labelStyle: PantrixTextStyle(size: 12, lineHeight: 16)
            )
            let item = PantrixNavigationItem(key: "a", label: label, icon: .search)
            let ink = try #require(
                Ink {
                    NavigationDestination(item: item, isCurrent: true, look: look, tag: nil) {}.frame(width: 120)
                }
            )
            return ink.bounds
        }
        let size = CGSize(width: 72, height: 60)
        #expect(try drawn("Cart", holdsLabel: true, size: size) == CGRect(x: 24, y: 10, width: 72, height: 60))
        #expect(try drawn("Notifications", holdsLabel: true, size: size).width > 72)
        let behind = try drawn("Cart", holdsLabel: false, size: CGSize(width: 56, height: 28))
        #expect(behind.width == 56 && behind.height > 28 && behind.height < 60, "\(behind)")
    }
}
