import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct ContainerTests {
    @Test func `a section of an accordion opens, and closes the one that was open`() async throws {
        let open = Box<Set<String>>(["delivery"])
        let stage = try await Stage {
            PantrixAccordion(
                sections: [
                    .init(key: "delivery", title: "Delivery", subtitle: "Two days") {
                        PantrixText("Soon", tagKey: "soon")
                    },
                    .init(key: "returns", title: "Returns") { PantrixText("In its box", tagKey: "box") },
                    .init(key: "old", title: "Old", enabled: false) { PantrixText("Gone") }
                ],
                expanded: Bindable(open).value,
                variant: .bordered,
                singleExpanded: true,
                tagKey: "faq"
            )
        }
        #expect(stage.has("Text_soon") && !stage.has("Text_box"))
        let returns = try #require(stage.tags.first { $0.hasSuffix("returns") })
        try await stage.activate(returns)
        #expect(open.value == ["returns"])
        try await stage.view.settle { stage.has("Text_box") }
        try await stage.activate(returns)
        #expect(open.value.isEmpty)
        #expect(stage.told.count == 2)
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `an alert is read as a whole and is put away`() async throws {
        let isShown = Box(true)
        let stage = try await Stage {
            if isShown.value {
                PantrixAlert(
                    "Almost full",
                    tone: .warning,
                    title: "Storage",
                    tagKey: "storage"
                ) {
                    PantrixButton("Manage", variant: .text, size: .small, tagKey: "manage") {}
                } onDismiss: {
                    isShown.value = false
                }
            }
            PantrixAlert("Saved", tone: .success, variant: .accent, actionPlacement: .end) {
                PantrixButton("View", variant: .text, size: .small) {}
            }
        }
        #expect(stage.said.contains("Storage, Almost full"), "\(stage.said)")
        #expect(stage.has("Button_manage"))
        try await stage.activate("AlertClose_storage")
        #expect(!isShown.value)
        #expect(stage.told.contains("Alert.dismiss(Alert_storage)"))
        #expect(!stage.has("Alert_storage"))
    }

    @Test func `an alert is left with a screen reader's own gesture, and a link in it is reached`() async throws {
        let isShown = Box(true)
        var message = AttributedString("Read the ")
        var link = AttributedString("terms")
        link.link = URL(string: "https://example.com/terms")
        message += link
        let stage = try await Stage {
            if isShown.value {
                PantrixAlert(message, title: "New", tagKey: "terms", onDismiss: { isShown.value = false })
            }
        }
        #expect(stage.said.contains("New"))
        let alert = try stage.element("AlertClose_terms")
        #expect(alert.isEnabled)
        try await stage.view.escape("Alert_terms")
        #expect(!isShown.value)
    }

    @Test func `a card is a button where it has an action`() async throws {
        let count = Box(0)
        let stage = try await Stage {
            PantrixCard(accessibilityLabel: "Open the order", tagKey: "order", action: { count.value += 1 }) {
                PantrixText("Order 1042")
            }
            PantrixCard(variant: .filled, tagKey: "still") { PantrixText("Still", tagKey: "still") }
            PantrixCardSkeleton(footerButtons: 1, tagKey: "loading")
        }
        try await stage.activate("Card_order")
        #expect(count.value == 1)
        #expect(try stage.element("Card_order").label == "Open the order")
        #expect(try stage.element("Card_order").traits.contains(.button))
        #expect(stage.has("Text_still"))
        #expect(stage.has("CardSkeleton_loading"))
        #expect(stage.told == ["Card.click(Card_order)"])
    }

    @Test func `a tab is chosen, and one that is closed is not`() async throws {
        let chosen = Box(0)
        let closed = Box(-1)
        let stage = try await Stage {
            PantrixTabs(
                tabs: [
                    .init(label: "All", tagKey: "all"),
                    .init(label: "Open", badge: .init(accessibilityLabel: "3 new", count: 3), tagKey: "open"),
                    .init(label: "Old", enabled: false, tagKey: "old")
                ],
                selectedIndex: Bindable(chosen).value,
                tagKey: "orders"
            )
            PantrixTabs(
                tabs: (0..<3).map { index in
                    PantrixTabItem(label: "File \(index)", unsaved: index == 1, tagKey: "file_\(index)") {
                        closed.value = index
                    }
                },
                selectedIndex: .constant(1),
                scrollable: true,
                tagKey: "files"
            )
        }
        try await stage.activate("Tabs_orders.Tab_open")
        #expect(chosen.value == 1)
        #expect(try stage.element("Tabs_orders.Tab_open").traits.contains(.selected))
        #expect(try !stage.element("Tabs_orders.Tab_old").isEnabled)
        #expect(stage.told == ["Tabs.select(Tabs_orders)"])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a tab's slots stand beside its label, in its colour and its type`() async throws {
        let theme = EnvironmentValues().pantrixTheme
        let seen = Heard<(ink: Color?, type: PantrixTextStyle)>()
        let dot = Box(CGSize.zero)
        let stage = try await Stage {
            PantrixTabs(
                tabs: [
                    PantrixTabItem(
                        label: "All",
                        icon: .inbox,
                        tagKey: "all",
                        leading: { Color.red.sized { dot.value = $0 } },
                        trailing: {
                            Probe { seen.append(($0.pantrixContentColor, $0.pantrixTextStyle)) }
                                .frame(width: 6, height: 6)
                        }
                    )
                ],
                selectedIndex: .constant(0),
                tagKey: "orders"
            )
        }
        let icon = theme.iconSize(theme.style(PantrixTabsStyle.self).iconSize ?? .extraLarge)
        #expect(abs(dot.value.width - icon) < 0.1 && abs(dot.value.height - icon) < 0.1, "\(dot.value)")
        #expect(seen.last?.ink == theme.colors.primary.color)
        #expect(
            seen.last?.type.weight
                == theme.style(PantrixTabsStyle.self).label(isSelected: true, in: theme.typography).weight
        )
        #expect(stage.has("Tabs_orders.Tab_all"))
    }

    @Test func `what a filled card holds is told that it stands on a fill`() {
        let theme = PantrixColors.light
        func paint(_ container: Color?, _ variant: PantrixCardVariant = .filled) -> CardPaint {
            CardPaint(container.map { PantrixCardColors(container: $0) }, variant, hasHairline: false, in: theme)
        }
        #expect(paint(theme.primary.color).content == theme.primary.onColor)
        #expect(paint(.purple).content == theme.neutral.onContainer, "a fill no role has")
        #expect(theme.written(on: theme.surface, otherwise: .red) == nil)
        #expect(theme.written(on: nil, otherwise: .red) == nil)
        #expect(theme.written(on: .purple, otherwise: .red) == .red)
        #expect(theme.written(on: theme.primary.color, otherwise: .red) == theme.primary.onColor)
    }

    @Test(arguments: [0, 1]) func `a collapsing bar's title is heard, open and closed, and once`(
        _ fraction: CGFloat
    ) async throws {
        let bar = PantrixTopBarState(collapsedFraction: fraction)
        let stage = try await Stage { PantrixTopBar("Inbox", state: bar, tagKey: "inbox") }
        bar.collapsedFraction = fraction
        await stage.view.settle()
        let titles = stage.view.elements.filter { $0.label == "Inbox" }
        #expect(titles.count == 1 && titles.first?.traits.contains(.header) == true)
        #expect(stage.has("TopBar_inbox.Title_large") == (fraction == 0))
    }

    @Test func `a slot of a bar that gives nothing takes no room from the title`() async throws {
        let isDeep = Box(false)
        let style = PantrixTopBarStyle(titleGap: 20, titleAlignment: .start)
        let stage = try await Stage {
            PantrixTopBar(style: style) { PantrixText("Orders", tagKey: "plain") }
            PantrixTopBar(style: style) {
                PantrixText("Orders", tagKey: "given")
            } navigationIcon: {
                if isDeep.value { PantrixBackButton(tagKey: "back") {} }
            } actions: {
                if isDeep.value { PantrixIconButton(.share, accessibilityLabel: "Share") {} }
            }
        }
        let start = try stage.element("Text_plain").frame.minX
        #expect(try stage.element("Text_given").frame.minX == start)
        isDeep.value = true
        try await stage.view.settle { stage.has("IconButton_back") }
        #expect(try stage.element("Text_given").frame.minX >= start + 44)
    }

    @Test func `the large title of a collapsing bar is set in what it is given`() async throws {
        func height(_ style: PantrixTextStyle?) async throws -> CGFloat {
            let state = PantrixTopBarState()
            let stage = try await Stage {
                PantrixTopBar("Orders", state: state, expandedTitleStyle: style, tagKey: "orders")
            }
            await stage.view.settle()
            return state.collapseRange
        }
        let (usual, tall) = (try await height(nil), try await height(PantrixTextStyle(size: 60, lineHeight: 90)))
        #expect(usual > 0 && tall > usual, "\(usual) \(tall)")
    }

    /// Where a row of nine tabs has its fifth, in a window as wide as three.
    private func placeOfTheChosen(_ index: Int, _ locale: PantrixLocale) async throws -> CGRect {
        let stage = try await Stage(locale: locale) {
            PantrixTabs(
                tabs: (0..<9).map { .init(label: "Category \($0)", tagKey: "\($0)") },
                selectedIndex: .constant(index),
                scrollable: true,
                tagKey: "many"
            )
        }
        await stage.view.settle()
        return try stage.element("Tabs_many.Tab_\(index)").frame
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `the chosen tab stays in view as its row gets narrower`(_ locale: PantrixLocale) async throws {
        let stage = try await Stage(locale: locale, size: CGSize(width: 1000, height: 600)) {
            PantrixTabs(
                tabs: (0..<9).map { .init(label: "Category \($0)", tagKey: "\($0)") },
                selectedIndex: .constant(5),
                scrollable: true,
                tagKey: "many"
            )
        }
        await stage.view.settle()
        await stage.view.resize(to: CGSize(width: 320, height: 600))
        try await stage.view.settle {
            guard let frame = try? stage.element("Tabs_many.Tab_5").frame else { return false }
            return frame.minX >= 0 && frame.maxX <= 320
        }
        let frame = try stage.element("Tabs_many.Tab_5").frame
        #expect(frame.minX >= 0 && frame.maxX <= 320, "\(frame)")
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `the chosen tab is in view, whichever way the text reads`(_ locale: PantrixLocale) async throws {
        for index in [0, 4, 8] {
            let frame = try await placeOfTheChosen(index, locale)
            #expect(frame.minX >= 0 && frame.maxX <= 402, "\(index): \(frame)")
        }
    }

    @Test func `a toolbar folds what there is no room for into its menu`() async throws {
        let done = Box("")
        func items(_ keys: [String]) -> [PantrixToolbarItem] {
            keys.map { key in .button(key: key, label: key.capitalized, variant: .outline) { done.value = key } }
        }
        let stage = try await Stage {
            PantrixToolbar(start: items(["copy", "paste"]), tagKey: "wide")
            PantrixToolbar(start: items(["one", "two", "three", "four"]), tagKey: "narrow").frame(width: 180)
        }
        #expect(stage.has("Toolbar_wide.Action_paste"))
        #expect(!stage.has("Toolbar_wide.More_actions"))
        try await stage.activate("Toolbar_wide.Action_copy")
        #expect(done.value == "copy")
        #expect(!stage.has("Toolbar_narrow.Action_four"))
        try await stage.activate("Toolbar_narrow.More_actions")
        // In the menu as well an item has its own tag.
        try await stage.view.settle { stage.has("Toolbar_narrow.Action_four") }
        try await stage.activate("Toolbar_narrow.Action_four")
        #expect(done.value == "four")
    }

    @Test func `an item of a status bar that is pressed in too little is found by its own name`() async throws {
        let stage = try await Stage {
            PantrixStatusBar(
                start: [
                    .button(key: "zoom", "8%", tagKey: "zoom") {}, .button(key: "line", "1", tagKey: "line") {}
                ],
                style: PantrixStatusBarStyle(gap: 4),
                tagKey: "editor"
            )
        }
        let found = await stage.findings.settled().filter { $0.check == .smallTouchTarget }
        #expect(!found.isEmpty && found.allSatisfy { $0.testTag?.contains("Item_") == true }, "\(found)")
    }

    @Test func `a status bar has its texts and buttons`() async throws {
        let count = Box(0)
        let stage = try await Stage {
            PantrixStatusBar(
                start: [.text(key: "state", "Saved", live: true, tagKey: "state")],
                end: [
                    .button(key: "language", "Swift", selected: true, tagKey: "language") { count.value += 1 },
                    .item(key: "own", label: "Own") { PantrixText("Own", tagKey: "own") }
                ],
                accessibilityLabel: "Editor",
                tagKey: "editor"
            )
        }
        #expect(stage.said.contains("Saved") && stage.has("Text_own"))
        try await stage.activate(try #require(stage.tags.first { $0.hasSuffix("language") }))
        #expect(count.value == 1)
    }

    @Test func `an empty state says what is missing and offers the way on`() async throws {
        let stage = try await Stage {
            PantrixEmptyState("No orders", description: "They are listed here.", icon: .inbox, tagKey: "orders") {
                PantrixButton("New order", tagKey: "new") {}
            }
        }
        #expect(stage.said.contains("No orders, They are listed here."))
        #expect(stage.has("Button_new"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `the handle between two panes is moved without a drag`() async throws {
        let size = Box(PantrixPaneSize.fixed(150))
        let stage = try await Stage {
            PantrixTwoPane(firstSize: Bindable(size).value, gap: 12, tagKey: "panes") {
                PantrixText("First", tagKey: "first")
                PantrixText("under it")
            } second: {
                PantrixText("Second", tagKey: "second")
            }
            .frame(height: 200)
        }
        #expect(stage.has("Text_first") && stage.has("Text_second"))
        try await stage.view.adjust("TwoPaneHandle_panes", larger: true)
        guard case .fixed(let wider) = size.value else { return #expect(Bool(false), "it stays a width in points") }
        #expect(wider > 150)
        try await stage.view.adjust("TwoPaneHandle_panes", larger: false)
        #expect(size.value == .fixed(150))
    }

    @Test func `a list gives way to its detail in a narrow window, and stands beside it in a wide one`() async throws {
        let state = PantrixListDetailState()
        let scaffold = {
            PantrixListDetailScaffold(state: state, listTitle: "Orders", extraTitle: "More", tagKey: "orders") {
                scope in
                PantrixButton("One", tagKey: "one") { scope.state.select("one") }
            } detail: { key, scope in
                PantrixText(key, tagKey: "detail")
                PantrixButton("More", tagKey: "more") { scope.state.showExtra() }
            } emptyDetail: { _ in
                PantrixText("Choose one", tagKey: "empty")
            } extra: { key, _ in
                PantrixText("More of \(key)", tagKey: "extra")
            }
        }
        let narrow = try await Stage { scaffold() }
        #expect(narrow.has("Button_one") && !narrow.has("Text_empty"))
        try await narrow.activate("Button_one")
        try await narrow.view.settle { narrow.has("Text_detail") }
        try await narrow.activate("Button_more")
        try await narrow.view.settle { narrow.has("Text_extra") }
        try await narrow.activate("ListDetailClose_orders")
        #expect(!state.isExtraVisible)
        state.back()
        let wide = try await Stage(size: CGSize(width: 900, height: 700)) { scaffold() }
        #expect(wide.has("Button_one") && wide.has("Text_empty"))
        try await wide.activate("Button_one")
        #expect(wide.has("Button_one") && wide.has("Text_detail"))
    }

    @Test func `a list stands beside its detail on a folding iPhone opened flat`() async throws {
        let state = PantrixListDetailState(initialSelectedKey: "one")
        let count = Box(0)
        let fold = PantrixWindowFold(
            bounds: CGRect(x: 395, y: 0, width: 0, height: 669),
            orientation: .vertical,
            isHalfOpened: false,
            isSeparating: false,
            isOccluding: false
        )
        let flat = PantrixWindow(
            size: CGSize(width: 787, height: 669),
            posture: PantrixWindowPosture(folds: [fold])
        )
        let stage = try await Stage(size: CGSize(width: 1000, height: 700)) {
            PantrixWindowFrame(flat) {
                PantrixListDetailScaffold(state: state, tagKey: "orders") { scope in
                    PantrixText("Orders", tagKey: "list")
                        .onChange(of: scope.paneCount, initial: true) { count.value = scope.paneCount }
                } detail: { key, _ in
                    PantrixText(key, tagKey: "detail")
                }
                .frame(width: 787, height: 669)
            }
        }
        await stage.view.settle()
        #expect(count.value == 2)
        let (list, detail) = (try stage.element("Text_list").frame, try stage.element("Text_detail").frame)
        #expect(detail.minX - list.minX > 360, "the list is as wide as it asks to be: the flat fold places nothing")
    }

    @Test func `a supporting pane is a sheet in a narrow window`() async throws {
        let state = PantrixSupportingPaneState()
        let stage = try await Stage {
            PantrixSupportingPaneScaffold(state: state, supportingTitle: "Comments", tagKey: "text") { scope in
                PantrixButton("Comments", tagKey: "comments") { scope.state.show() }
            } supporting: { _ in
                PantrixText("None yet", tagKey: "none")
            }
        }
        #expect(!stage.has("Text_none"))
        try await stage.activate("Button_comments")
        try await stage.view.settle { stage.has("Text_none") }
        try await stage.activate("SupportingPaneClose_text")
        #expect(!state.isShown)
    }

    @Test func `a film and its controls stand on their halves of a table`() async throws {
        let places = Box<[PantrixTabletopArrangement]>([])
        let table = PantrixWindow(
            size: CGSize(width: 402, height: 600),
            posture: PantrixWindowPosture(folds: [
                PantrixWindowFold(
                    bounds: CGRect(x: 0, y: 290, width: 402, height: 20),
                    orientation: .horizontal,
                    isHalfOpened: true,
                    isSeparating: true,
                    isOccluding: false
                )
            ])
        )
        let stage = try await Stage {
            PantrixWindowFrame(table) {
                PantrixTabletopLayout(tagKey: "player") { _ in
                    PantrixText("A film", tagKey: "film")
                } controls: { arrangement in
                    PantrixText("Controls", tagKey: "controls").onAppear { places.value.append(arrangement) }
                }
                .frame(width: 402, height: 600)
            }
        }
        await stage.view.settle()
        let (film, controls) = (try stage.element("Text_film").frame, try stage.element("Text_controls").frame)
        #expect(controls.minY - film.minY > 250)
    }

    // MARK: Bars and pages

    @Test func `a page's actions stand in its bar, and what has no icon in the bar's menu`() async throws {
        let ran = Box<[String]>([])
        let stage = try await Stage {
            PantrixPageScaffold(
                "Orders",
                subtitle: "Two open",
                onBack: { ran.value.append("back") },
                actions: [
                    .init(key: "new", label: "New order", icon: .plus, primary: true),
                    .init(key: "archive", label: "Archive")
                ],
                onAction: { ran.value.append($0) },
                tagKey: "orders"
            ) {
                PantrixText("One", tagKey: "one")
            } trailing: {
                PantrixText("Synced", tagKey: "synced")
            } header: {
                PantrixText("This week", tagKey: "header")
            } stickyHeader: {
                PantrixText("Filter", tagKey: "filter")
            }
        }
        try await stage.activate("PageScaffold_orders.Action_new")
        try await stage.activate("PageScaffold_orders.More_actions")
        try await stage.view.settle { stage.tags.contains { $0.hasSuffix("MenuItem_archive") } }
        try await stage.activate(try #require(stage.tags.first { $0.hasSuffix("MenuItem_archive") }))
        try await stage.activate(try #require(stage.tags.first { $0.contains("IconButton") && $0.contains("back") }))
        #expect(ran.value == ["new", "archive", "back"])
        for name in ["one", "synced", "header", "filter"] {
            #expect(stage.has("orders.Text_\(name)"), "\(name) is tagged after the page: \(stage.tags)")
        }
        #expect(stage.told.first == "PageScaffold.show(PageScaffold_orders)")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a page's actions leave its title the room beside the window's buttons`() async throws {
        let parts = PageParts(
            title: "Orders",
            subtitle: nil,
            onBack: nil,
            actions: ["new", "share", "print", "copy"].map { .init(key: $0, label: $0, icon: .plus) },
            onAction: { _ in },
            titlePlacement: .bar,
            largeTitle: false,
            width: .full,
            style: nil,
            titleStyle: nil,
            subtitleStyle: nil,
            colors: nil,
            tagKey: nil
        )
        func row(_ key: String, _ room: CGFloat) -> some View {
            PageActionRow(parts: parts, form: .icon, gap: 8, room: room, tag: key)
        }
        // The narrowest window of an iPad, and what is left of it beside the buttons of iPadOS.
        let stage = try await Stage {
            row("whole", 375)
            row("beside", 375 - 66)
        }
        #expect(stage.has("whole.Action_copy") && !stage.has("whole.More_actions"))
        #expect(stage.has("beside.Action_share") && !stage.has("beside.Action_print"))
        #expect(stage.has("beside.More_actions"))
    }

    @Test func `a page's title stands in its content in a wide window`() async throws {
        let page = {
            PantrixLazyPageScaffold(
                "Orders",
                actions: [.init(key: "new", label: "New order", icon: .plus)],
                titlePlacement: .adaptive,
                width: .centered,
                tagKey: "orders"
            ) {
                ForEach(0..<3) { PantrixText("Row \($0)", tagKey: "row_\($0)") }
            } overline: {
                PantrixText("Home", tagKey: "overline")
            }
        }
        let narrow = try await Stage { page() }
        #expect(narrow.has("TopBar_orders") && narrow.has("orders.Text_row_2") && narrow.has("orders.Text_overline"))
        let wide = try await Stage(size: CGSize(width: 1000, height: 700)) { page() }
        #expect(!wide.has("TopBar_orders") && wide.has("PageScaffold_orders.Action_new"))
        #expect(wide.has("orders.Text_row_2") && wide.has("orders.Text_overline"))
    }

    @Test func `a page that stands still gives its content the room that is left`() async throws {
        let room = Box(CGSize.zero)
        let stage = try await Stage {
            PantrixPageScaffold("Table", scroll: .none, colors: .init(head: .red), tagKey: "table") {
                Color.clear.sized { room.value = $0 }
            } header: {
                PantrixText("Header").frame(height: 40)
            }
        }
        await stage.view.settle()
        #expect(room.value.height > 500)
        #expect(room.value.width < 402, "it keeps the page's margins")
    }

    @Test func `a scaffold stands its navigation where the window has room for it`() async throws {
        let scaffold = {
            PantrixScaffold {
                PantrixTopBar("Inbox", tagKey: "inbox") {
                    PantrixBackButton(tagKey: "back") {}
                } actions: {
                    PantrixIconButton(.search, accessibilityLabel: "Search", tagKey: "search") {}
                }
                Spacer()
            } navigation: { placement in
                PantrixText("\(placement)", tagKey: "navigation")
            }
        }
        let phone = try await Stage { scaffold() }
        #expect(try phone.element("Text_navigation").label == "bottom")
        #expect(try phone.element("Text_navigation").frame.minY > 700)
        let tablet = try await Stage(size: CGSize(width: 900, height: 700)) { scaffold() }
        #expect(try tablet.element("Text_navigation").label == "start")
        let size = CGSize(width: 402, height: 600)
        let bar = PantrixWindowVerticalBar(
            bounds: CGRect(x: 338, y: 0, width: 64, height: 600),
            barBounds: CGRect(x: 338, y: 60, width: 64, height: 500)
        )
        let outer = try await Stage {
            PantrixWindowFrame(PantrixWindow(size: size, verticalBar: bar)) {
                scaffold().frame(width: size.width, height: size.height)
            }
        }
        try await outer.view.settle { (try? outer.element("Text_navigation").label) == "verticalBar" }
        try await outer.view.settle { outer.has("IconButton_search") }
        let (search, title) = (try outer.element("IconButton_search").frame, try outer.element("Text_navigation").frame)
        #expect(search.minX > 330 && search.minY < title.minY, "the bar's buttons are over the navigation")
        #expect(outer.has("IconButton_back"))
    }

    @Test func `a scaffold has its bars, its snackbars and what it holds`() async throws {
        let snackbars = PantrixSnackbarState()
        let stage = try await Stage {
            PantrixScaffold(snackbars: snackbars) {
                Reader()
            } topBar: {
                PantrixText("Top", tagKey: "top")
            } bottomBar: {
                PantrixText("Bottom", tagKey: "bottom")
            } sideBar: {
                PantrixText("Side", tagKey: "side")
            }
        }
        let (top, bottom) = (try stage.element("Text_top").frame, try stage.element("Text_bottom").frame)
        #expect(top.minY < 100 && bottom.minY > 780)
        #expect(try stage.element("Text_side").frame.minX < top.minX)
        try await stage.activate("Button_archive")
        try await stage.view.settle { stage.said.contains("Archived") }
        #expect(snackbars.current?.message == "Archived")
    }

    /// Shows a snackbar in the scaffold it is in.
    private struct Reader: View {
        @Environment(\.pantrixSnackbars) private var snackbars

        var body: some View {
            PantrixButton("Archive", tagKey: "archive") { Task { await snackbars?.show("Archived") } }
        }
    }

    @Test func `a showcase is shown where there is room, and its form says so`() async throws {
        let scaffold = {
            PantrixShowcaseScaffold(title: "Sign in", formLayout: .spread, scrim: .full, tagKey: "sign_in") { isShown in
                PantrixText(isShown ? "Beside" : "Alone", tagKey: "form")
            } showcase: {
                PantrixText("Welcome", tagKey: "welcome")
            } topBar: { _ in
                PantrixText("Language", tagKey: "top")
            } header: { _ in
                PantrixText("Header", tagKey: "header")
            } footer: { _ in
                PantrixText("Footer", tagKey: "footer")
            } bottomBar: { isShown in
                if !isShown { PantrixText("Terms", tagKey: "terms") }
            }
        }
        let phone = try await Stage { scaffold() }
        #expect(try phone.element("sign_in.Text_form").label == "Alone")
        #expect(!phone.has("sign_in.Text_welcome") && phone.has("sign_in.Text_terms"))
        #expect(phone.told == ["ShowcaseScaffold.show(ShowcaseScaffold_sign_in)"])
        let tablet = try await Stage(size: CGSize(width: 1000, height: 700)) { scaffold() }
        #expect(try tablet.element("sign_in.Text_form").label == "Beside")
        #expect(!tablet.has("sign_in.Text_terms"))
        #expect(try tablet.element("sign_in.Text_welcome").frame.minX < 500)
        #expect(try tablet.element("sign_in.Text_form").frame.minX > 500)
        #expect(tablet.has("ShowcaseScaffold_sign_in.Pane_showcase") && tablet.has("ShowcaseScaffold_sign_in.Bar_top"))
        let screen = try await Stage(size: CGSize(width: 1400, height: 900)) { scaffold() }
        #expect(try screen.element("sign_in.Text_welcome").frame.minX > 130, "in a card")
        #expect(await tablet.findings.settled().isEmpty)
    }
}
