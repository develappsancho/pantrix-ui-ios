import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var containers: [Scene] {
        [
            Scene("PantrixTwoPane", hasFields: true) { TwoPaneScene() },
            Scene("PantrixTwoPaneHandle", hasFields: true) { TwoPaneHandleScene() },
            Scene("PantrixListDetailScaffold", hasFields: true) { ListDetailScaffoldScene() },
            Scene("PantrixSupportingPaneScaffold", hasFields: true) { SupportingPaneScaffoldScene() },
            Scene("PantrixTabletopLayout", hasFields: true) { TabletopLayoutScene() },
            Scene("PantrixScaffold", hasFields: true) {
                InboxScaffold(size: CGSize(width: 360, height: 640), top: 24, bottom: 16)
            },
            Scene("PantrixScaffoldWide", hasFields: true, width: 840) {
                InboxScaffold(size: CGSize(width: 840, height: 480), top: 0, bottom: 0)
            }, Scene("PantrixPageScaffold", hasFields: true) { PageScaffoldScene() },
            Scene("PantrixShowcaseScaffold", hasFields: true, gaps: 6) { ShowcaseScaffoldScene() },
            Scene("PantrixToolbar") { ToolbarScene() },
            Scene("PantrixStatusBar", differs: "It has no tag yet", hasFields: true) { StatusBarScene() },
            Scene("PantrixCard") { CardScene() }, Scene("PantrixCardSkeleton") { CardSkeletonScene() },
            Scene("PantrixEmptyState") { EmptyStateScene() }, Scene("PantrixAlert", gaps: 2) { AlertScene() },
            Scene("PantrixTopBar") { TopBarScene() },
            Scene("PantrixTopBarCollapsing", hasFields: true) { TopBarCollapsingScene() },
            Scene("PantrixAccordion") { AccordionScene() }, Scene("PantrixTabs", hasFields: true) { TabsScene() }
        ]
    }
}

// MARK: Panes

private struct Pane: View {
    let name: String
    @Environment(\.pantrixTheme) private var theme

    init(_ name: String) { self.name = name }

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            PantrixText(name).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private func folded(_ size: CGSize, _ orientation: PantrixFoldOrientation) -> PantrixWindow {
    let isUpright = orientation == .vertical
    let (x, y) = (isUpright ? size.width / 2 : 0, isUpright ? 0 : size.height / 2)
    let line = CGRect(x: x, y: y, width: isUpright ? 0 : size.width, height: isUpright ? size.height : 0)
    let fold = PantrixWindowFold(
        bounds: line,
        orientation: orientation,
        isHalfOpened: true,
        isSeparating: true,
        isOccluding: false,
        clearance: line.insetBy(dx: isUpright ? -20 : 0, dy: isUpright ? 0 : -20)
    )
    return PantrixWindow(size: size, posture: PantrixWindowPosture(folds: [fold]))
}

private let book = folded(CGSize(width: 328, height: 56), .vertical)
private let table = folded(CGSize(width: 328, height: 136), .horizontal)

private func narrowRoom(_ expanded: CGFloat) -> PantrixWindow {
    PantrixWindow(
        size: CGSize(width: 328, height: 72),
        breakpoints: PantrixBreakpoints(
            medium: expanded / 2,
            expanded: expanded,
            large: expanded * 1.5,
            extraLarge: expanded * 2
        )
    )
}

private struct TwoPaneScene: View {
    var body: some View {
        SceneFrame { theme in
            let gap = theme.spacing.sm
            PantrixTwoPane(gap: gap) {
                Pane("Half")
            } second: {
                Pane("Half")
            }.frame(height: 56)
            PantrixTwoPane(firstSize: .fixed(96), gap: gap) {
                Pane("96dp")
            } second: {
                Pane("The rest")
            }
            .frame(height: 56)
            PantrixTwoPane(orientation: .stacked, firstSize: .fraction(0.4), gap: gap) {
                Pane("Above")
            } second: {
                Pane("Below")
            }
            .frame(height: 112)
            PantrixWindowFrame(book) {
                PantrixTwoPane(gap: gap) {
                    Pane("Left")
                } second: {
                    Pane("Right")
                }.frame(height: 56)
            }
        }
    }
}

private struct TwoPaneHandleScene: View {
    var body: some View {
        SceneFrame { theme in
            let gap = theme.spacing.md
            PantrixTwoPane(firstSize: .constant(.fraction(0.5)), gap: gap) {
                Pane("Start")
            } second: {
                Pane("End")
            }
            .frame(height: 56)
            PantrixTwoPane(orientation: .stacked, firstSize: .constant(.fraction(0.4)), gap: gap) {
                Pane("Text")
            } second: {
                Pane("Tree")
            }
            .frame(height: 112)
        }
    }
}

private struct ListDetailScaffoldScene: View {
    var body: some View {
        SceneFrame { theme in
            let style = PantrixListDetailScaffoldStyle(
                listWidth: 112,
                minListWidth: 64,
                minDetailWidth: 64,
                extraWidth: 88,
                gap: theme.spacing.sm
            )
            var wider: PantrixListDetailScaffoldStyle {
                var wider = style
                wider.extraWidth = 200
                return wider
            }
            ListDetail(style: style).frame(height: 72)
            ListDetail(opened: "a", style: style).frame(height: 72)
            PantrixWindowFrame(narrowRoom(300)) {
                ListDetail(opened: "a", style: style, resizable: true).frame(height: 72)
            }
            PantrixWindowFrame(narrowRoom(200)) {
                ListDetailWithExtra(style: style).frame(height: 72)
            }
            PantrixWindowFrame(narrowRoom(300)) {
                ListDetailWithExtra(style: wider, title: "History").frame(height: 128)
            }
            PantrixWindowFrame(book) { ListDetail(opened: "a", style: style, resizable: true).frame(height: 72) }
        }
    }
}

private struct ListDetail: View {
    var opened: String?
    let style: PantrixListDetailScaffoldStyle
    var resizable = false
    @State private var state = PantrixListDetailState()

    var body: some View {
        PantrixListDetailScaffold(state: state, resizable: resizable, style: style) { _ in
            Pane("List")
        } detail: { key, _ in
            Pane("Detail \(key)")
        } emptyDetail: { _ in
            Pane("Nothing open")
        }
        .onAppear { if let opened { state.select(opened) } }
    }
}

private struct ListDetailWithExtra: View {
    let style: PantrixListDetailScaffoldStyle
    var title: String?
    @State private var state = PantrixListDetailState(initialSelectedKey: "a")

    var body: some View {
        PantrixListDetailScaffold(state: state, extraTitle: title, style: style) { _ in
            Pane("List")
        } detail: { key, _ in
            Pane("Detail \(key)")
        } emptyDetail: { _ in
            Pane("Nothing open")
        } extra: { _, _ in
            Pane("Extra")
        }
        .onAppear { state.showExtra() }
    }
}

private struct SupportingPaneScaffoldScene: View {
    var body: some View {
        SceneFrame { theme in
            let style = PantrixSupportingPaneScaffoldStyle(
                supportingWidth: 112,
                minSupportingWidth: 64,
                minMainWidth: 64,
                gap: theme.spacing.sm
            )
            var wider: PantrixSupportingPaneScaffoldStyle {
                var wider = style
                wider.supportingWidth = 200
                return wider
            }
            PantrixWindowFrame(narrowRoom(300)) { Supporting(style: style, resizable: true).frame(height: 72) }
            Supporting(isOpen: true, style: style, title: "Comments").frame(height: 168)
            PantrixWindowFrame(narrowRoom(400)) {
                Supporting(isOpen: true, style: wider, title: "Comments").frame(height: 168)
            }
            Supporting(isOpen: true, style: style, presentation: .pane).frame(height: 72)
            PantrixWindowFrame(book) { Supporting(style: style, resizable: true).frame(height: 72) }
            PantrixWindowFrame(table) { Supporting(style: style).frame(height: 136) }
        }
    }
}

private struct Supporting: View {
    var isOpen = false
    let style: PantrixSupportingPaneScaffoldStyle
    var resizable = false
    var presentation = PantrixSupportingPanePresentation.sheet
    var title: String?
    @State private var state = PantrixSupportingPaneState()

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: state,
            supportingTitle: title,
            presentation: presentation,
            resizable: resizable,
            style: style
        ) { _ in
            Pane("Main")
        } supporting: { _ in
            Pane("Supporting")
        }
        .onAppear { if isOpen { state.show() } }
    }
}

private struct TabletopLayoutScene: View {
    var body: some View {
        SceneFrame { _ in
            Tabletop().frame(height: 144)
            Tabletop(flatControls: .overlay).frame(height: 144)
            PantrixWindowFrame(table) { Tabletop().frame(height: 136) }
            PantrixWindowFrame(book) { Tabletop().frame(height: 56) }
        }
    }
}

private struct Tabletop: View {
    var flatControls = PantrixTabletopControls.below
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixTabletopLayout(flatControls: flatControls) { _ in
            Pane("Content")
        } controls: { arrangement in
            PantrixSurface(color: theme.colors.primary.container, border: theme.colors.border) {
                PantrixText("Controls")
                    .frame(maxWidth: .infinity, minHeight: 40, maxHeight: arrangement == .flat ? nil : .infinity)
            }
        }
    }
}

// MARK: Scaffolds

private struct InboxScaffold: View {
    let size: CGSize
    let top: CGFloat
    let bottom: CGFloat
    @State private var snackbars = PantrixSnackbarState()
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixScaffold(snackbars: snackbars) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                ForEach(1..<11) { PantrixText("Conversation \($0)") }
            }
            .padding(theme.spacing.lg)
        } navigation: { placement in
            if placement == .start { sideBar } else { InboxBottomBar() }
        } topBar: {
            VStack(spacing: 0) {
                PantrixText("Inbox", style: theme.typography.title)
                    .padding(.horizontal, theme.spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 56)
                PantrixDivider()
            }
            .background(theme.colors.surface)
        }
        .safeAreaPadding(.top, top)
        .safeAreaPadding(.bottom, bottom)
        .frame(width: size.width, height: size.height)
        .task { await snackbars.show("Conversation archived", actionLabel: "Undo") }
    }

    private var sideBar: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                InboxDestinations()
                Spacer(minLength: 0)
            }
            .padding(theme.spacing.lg)
            .frame(width: 200, alignment: .leading)
            .background(theme.colors.surface)
            PantrixVerticalDivider()
        }
    }
}

private struct InboxBottomBar: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            PantrixDivider()
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                InboxDestinations(isSpread: true)
            }
            .frame(height: 56)
        }
        .background(theme.colors.surface)
    }
}

private struct InboxDestinations: View {
    var isSpread = false
    private let destinations: [(PantrixVector, String)] = [(.inbox, "Inbox"), (.star, "Starred"), (.folder, "Folders")]
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach(destinations, id: \.1) { icon, name in
            let color = name == "Inbox" ? theme.colors.primary.color : theme.colors.textSecondary
            HStack(spacing: theme.spacing.sm) {
                PantrixIcon(icon, tint: color)
                PantrixText(name, style: theme.typography.label, color: color)
            }
            if isSpread { Spacer(minLength: 0) }
        }
    }
}

private struct PageScaffoldScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixScaffold {
            PantrixPageScaffold(
                "Orders",
                subtitle: "12 open",
                onBack: {},
                actions: [
                    .init(key: "new", label: "New order", icon: .plus, primary: true),
                    .init(key: "export", label: "Export", icon: .download), .init(key: "archive", label: "Archive")
                ],
                tagKey: "orders"
            ) {
                ForEach(1040..<1044, id: \.self) { order in
                    PantrixCard { PantrixText("Order #\(String(order))").padding(theme.spacing.lg).filling() }
                        .padding(.top, theme.spacing.sm)
                }
            } header: {
                PantrixText("Orders of the last 30 days", color: theme.colors.textSecondary)
            } stickyHeader: {
                PantrixTabs(
                    tabs: [.init(label: "All"), .init(label: "Open"), .init(label: "Shipped")],
                    selectedIndex: .constant(0)
                )
            }
        } bottomBar: {
            InboxBottomBar()
        }
        .safeAreaPadding(.top, 24)
        .safeAreaPadding(.bottom, 16)
        .frame(height: 640)
        // The Compose Multiplatform library draws the page in a window of its tests, which is wider than the page.
        .environment(\.pantrixWindow, PantrixWindow(size: CGSize(width: 700, height: 900)))
    }
}

private struct ShowcaseScaffoldScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let size = CGSize(width: 360, height: 344)
        VStack(spacing: 0) {
            PantrixWindowFrame(
                PantrixWindow(
                    size: size,
                    breakpoints: PantrixBreakpoints(medium: 160, expanded: 240, large: 900, extraLarge: 1200)
                )
            ) { SignInScreen() }
            .frame(height: size.height)
            PantrixWindowFrame(PantrixWindow(size: size)) { SignInScreen() }.frame(height: size.height)
        }
        .background(theme.colors.background)
    }
}

private struct SignInScreen: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixShowcaseScaffold(
            style: PantrixShowcaseScaffoldStyle(formPadding: 12, sectionGap: 12, showcasePadding: 16),
            tagKey: "sign_in"
        ) { _ in
            VStack(spacing: 0) {
                PantrixText("Welcome back", style: theme.typography.title, role: .heading(level: 1))
                PantrixTextField(text: .constant("ada@example.com"), label: "Email").padding(.top, theme.spacing.sm)
                PantrixButton("Sign in", fullWidth: true) {}.padding(.top, theme.spacing.md)
            }
        } showcase: {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText("Pantrix", style: theme.typography.title)
                Spacer(minLength: 0)
                PantrixText("“It changed how we read our users.”", style: theme.typography.callout)
                Spacer(minLength: 0)
                PantrixText("10M+", style: theme.typography.headline)
                PantrixText("events tracked", style: theme.typography.footnote)
            }
        } topBar: { isShown in
            if !isShown { PantrixText("Pantrix", style: theme.typography.title) }
            Spacer(minLength: 0)
            PantrixButton("EN", variant: .text, size: .small) {}
        } footer: { _ in
            PantrixLink("Create an account") {}.frame(maxWidth: .infinity)
        } bottomBar: { isShown in
            if !isShown {
                PantrixText("© 2026 Pantrix", style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
    }
}

// MARK: Bars

private struct ToolbarScene: View {
    private let start: [PantrixToolbarItem] = [
        .menu(
            key: "kind",
            label: "JSON",
            items: [.init(key: "json", label: "JSON", selected: true) {}, .init(key: "yaml", label: "YAML") {}],
            priority: 2
        ), .divider(key: "kind_line"),
        .button(key: "format", label: "Format", variant: .solid, priority: 3) {},
        .button(key: "minify", label: "Minify", icon: .minus) {}, .divider(key: "made_line"),
        .button(key: "convert", label: "Convert", icon: .code, enabled: false) {}
    ]

    var body: some View {
        SceneFrame { _ in
            ForEach([nil, 220, 110] as [CGFloat?], id: \.self) { width in
                PantrixToolbar(
                    start: start,
                    end: [.iconButton(key: "copy", icon: .copy, label: "Copy", priority: 5) {}],
                    buttonSize: .small
                )
                .frame(width: width)
            }
        }
    }
}

private struct StatusBarScene: View {
    var body: some View {
        SceneFrame { _ in
            bar
            bar.frame(width: 220)
        }
    }

    private var bar: some View {
        PantrixStatusBar(
            start: [
                .item(key: "valid", label: "Valid", priority: 3) { PantrixText("Valid") },
                .button(key: "size", "742 B", selected: true, priority: 2) {},
                .button(key: "lines", "41 lines", priority: 2) {}
            ],
            end: [.text(key: "caret", "Ln 12, Col 4", priority: 1), .text(key: "layout", "UTF-8 · LF")]
        )
    }
}

private struct TopBarAction: View {
    let icon: PantrixVector
    let name: String

    var body: some View { PantrixIconButton(icon, accessibilityLabel: name) {} }
}

private struct TopBarScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let primary = theme.colors.primary
        VStack(spacing: theme.spacing.md) {
            PantrixTopBar("Inbox")
            PantrixTopBar("Conversation", scrolled: true) {
                PantrixBackButton {}
            } actions: {
                TopBarAction(icon: .search, name: "Search")
                TopBarAction(icon: .moreHorizontal, name: "More")
            }
            PantrixTopBar("Projects", subtitle: "12 open") { TopBarAction(icon: .menu, name: "Menu") }
            PantrixTopBar("The reports of the third quarter") {
                PantrixBackButton {}
            } actions: {
                TopBarAction(icon: .star, name: "Favourite")
            }
            PantrixTopBar("Settings", style: PantrixTopBarStyle(titleAlignment: .start)) { PantrixBackButton {} }
            PantrixTopBar(
                "Inbox",
                subtitle: "3 unread",
                scrolled: true,
                colors: PantrixTopBarColors(container: primary.color)
            ) {
                PantrixBackButton {}
            } actions: {
                PantrixIconButton(
                    .search,
                    accessibilityLabel: "Search",
                    colors: PantrixButtonColors(container: .clear, content: primary.onColor)
                ) {}
            }
        }
        .background(theme.colors.background)
    }
}

private struct TopBarCollapsingScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.md) {
            ForEach([0, 0.4, 1] as [CGFloat], id: \.self) { CollapsingBar(collapsed: $0) }
        }
        .background(theme.colors.background)
    }
}

/// A bar over the room its band takes, which the content's own top takes in an app.
private struct CollapsingBar: View {
    let collapsed: CGFloat
    @State private var state = PantrixTopBarState()

    var body: some View {
        VStack(spacing: 0) {
            PantrixTopBar("Inbox", subtitle: "3 unread", scrolled: collapsed == 1, state: state) {
                PantrixBackButton {}
            } actions: {
                TopBarAction(icon: .search, name: "Search")
            }
            Color.clear.frame(height: (state.collapseRange * (1 - state.collapsedFraction)).rounded())
        }
        .onAppear { state.collapsedFraction = collapsed }
    }
}

// MARK: Cards and what is like them

extension View {
    /// As wide as the card may be, which the card is then as well.
    fileprivate func filling() -> some View { frame(maxWidth: .infinity, alignment: .leading) }
}

private struct CardMedia: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        LinearGradient(
            colors: [theme.colors.primary.color, theme.colors.danger.color],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(height: 96)
    }
}

private struct CardScene: View {
    var body: some View {
        PageFrame { theme in
            let title = theme.typography.title
            PantrixCard {
                PantrixText("Two items, arriving on Thursday").filling()
            } header: {
                PantrixText("Order #1042", style: title, role: .heading(level: 3))
            } footer: {
                PantrixButton("Details", variant: .text) {}
                PantrixButton("Track") {}
            }
            PantrixCard(variant: .filled) {
                PantrixText("Filled", style: title)
                PantrixText("Tinted rather than lifted").filling()
            }
            PantrixCard(variant: .outlined, action: {}) {
                PantrixText("Outlined", style: title)
                PantrixText("The whole card is one button", color: theme.colors.textSecondary).filling()
            }
            PantrixCard(variant: .outlined, action: {}) {
                PantrixText("Unavailable", style: title)
                PantrixText("A card that cannot be pressed").filling()
            }
            .disabled(true)
            PantrixCard {
                PantrixText("With media", style: title)
            } media: {
                CardMedia()
            }
        }
    }
}

private struct CardSkeletonScene: View {
    var body: some View {
        PageFrame { theme in
            PantrixCard {
                PantrixText("Two lines of text that the skeleton\nbelow stands in for.").filling()
            } header: {
                PantrixText("Loaded", style: theme.typography.title)
            }
            PantrixCardSkeleton(lines: 2)
            PantrixCardSkeleton(variant: .outlined, lines: 2, footerButtons: 2, mediaHeight: 96)
        }
    }
}

private struct EmptyStateScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixEmptyState(
                "Nothing opened yet",
                description: "Paste a document, or open a file, and it is kept here.",
                icon: .folder
            )
            PantrixEmptyState("No orders match", description: "Try another word.", icon: .search) {
                PantrixButton("Clear the filter", variant: .outline) {}
            }
            PantrixEmptyState("No messages")
        }
    }
}

private struct AlertScene: View {
    private var help: AttributedString {
        var link = AttributedString("the help page")
        link.link = URL(string: "https://example.com/help")
        return AttributedString("Check the address, or read ") + link + AttributedString(", and try again")
    }

    var body: some View {
        PageFrame { theme in
            PantrixAlert("A new version is ready to install")
            PantrixAlert("Your changes were saved", tone: .success)
            PantrixAlert("Your storage is almost full", tone: .warning)
            PantrixAlert("The message could not be sent", tone: .danger)
            PantrixAlert("Try the new editor", tone: .primary)
            PantrixAlert("Last opened yesterday", tone: .neutral)
            PantrixAlert("Archived records cannot be changed", variant: .outline, title: "Read only")
            PantrixAlert("The backup finished", tone: .success, variant: .accent)
            PantrixAlert("Your storage is almost full", tone: .warning, variant: .accent) {
                ForEach(["Later", "Manage"], id: \.self) { name in
                    PantrixButton(
                        name,
                        variant: .text,
                        size: .small,
                        colors: theme.colors.warning.buttonColors(.text)
                    ) {}
                }
            } onDismiss: {
            }
            PantrixAlert(help, tone: .danger, variant: .outline, title: "Not sent", onDismiss: {})
        }
    }
}

private struct AccordionScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let footnote = theme.typography.footnote
        let delivery = PantrixAccordionSection(
            key: "delivery",
            title: "When will it arrive?",
            subtitle: "Two working days",
            icon: .calendar
        ) {
            PantrixText("Within two working days.")
        } trailing: {
            PantrixText("3", style: footnote)
        }
        let returns = PantrixAccordionSection(key: "returns", title: "How do I return it?") {
            PantrixText("Within thirty days, in its box.")
        }
        let invoices = PantrixAccordionSection(key: "invoices", title: "Invoices", enabled: false) {
            PantrixText("Not open yet.")
        }
        VStack(spacing: theme.spacing.lg) {
            PantrixAccordion(sections: [delivery, returns, invoices], expanded: .constant(["delivery"]))
            PantrixAccordion(sections: [returns, invoices], expanded: .constant(["returns"]), variant: .bordered)
            PantrixAccordion(sections: [delivery, returns], expanded: .constant([]), variant: .separated)
            PantrixAccordion(
                sections: [delivery],
                expanded: .constant(["delivery"]),
                variant: .separated,
                colors: PantrixAccordionColors(container: theme.colors.primary.container)
            )
        }
        .padding(theme.spacing.lg)
        .background(theme.colors.background)
    }
}

private struct TabsScene: View {
    private let views: [PantrixTabItem] = ["Overview", "Activity", "Settings"].map { .init(label: $0) }

    var body: some View {
        SceneFrame { _ in
            PantrixTabs(tabs: views, selectedIndex: .constant(2), style: PantrixTabsStyle(indicator: .top))
            PantrixTabs(tabs: views, selectedIndex: .constant(0))
            PantrixTabs(
                tabs: [
                    .init(label: "Mail", icon: .inbox), .init(label: "Files", icon: .folder),
                    .init(label: "Team", icon: .person, enabled: false)
                ],
                selectedIndex: .constant(1)
            )
            PantrixTabs(
                tabs: ["Day", "Week", "Month"].map { .init(label: $0) },
                selectedIndex: .constant(1),
                style: PantrixTabsStyle(indicator: .pill)
            )
            PantrixTabs(
                tabs: views,
                selectedIndex: .constant(1),
                style: PantrixTabsStyle(indicator: PantrixTabIndicator.none)
            )
            PantrixTabs(
                tabs: (1..<10).map { .init(label: "Category \($0)") },
                selectedIndex: .constant(4),
                scrollable: true
            )
            PantrixTabs(
                tabs: [
                    .init(label: "Inbox", badge: .init(accessibilityLabel: nil, count: 128)),
                    .init(label: "Unread", badge: .init(accessibilityLabel: nil, count: 3)),
                    .init(label: "Flagged", badge: .init(accessibilityLabel: nil, tone: .primary))
                ],
                selectedIndex: .constant(1)
            )
        }
    }
}
