import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The scaffolds that go by their window, to be tried until each has a page of its own.
struct ScreensPage: View {
    var body: some View {
        Page("Screens") { Part("Screens") { Screens() } }
    }
}

/// What frames a whole screen, each in windows of several kinds drawn small, and in the app's own window.
struct Screens: View {
    @State private var screen = Sample.scaffold
    @State private var device = Device.phone
    @State private var isWhole = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSelect(
            options: Sample.allCases.map { .init(value: $0, label: $0.name) },
            selected: $screen,
            label: String(localized: "Screen"),
            tagKey: "screen"
        )
        PantrixSelect(
            options: Device.allCases.map { .init(value: $0, label: $0.name) },
            selected: $device,
            label: String(localized: "Window"),
            tagKey: "window"
        )
        PantrixButton(String(localized: "Open it whole"), variant: .outline, tagKey: "whole") { isWhole = true }
        GeometryReader { room in
            let size = device.window.size
            let scale = min(room.size.width / size.width, 1)
            PantrixWindowFrame(device.window) { SampleView(sample: screen) }
                .frame(width: size.width, height: size.height)
                .background(theme.colors.background)
                .clipShape(theme.shapes.lg)
                .overlay { theme.shapes.lg.stroke(theme.colors.border) }
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading)
        }
        .aspectRatio(device.window.size.width / device.window.size.height, contentMode: .fit)
        .id(device)
        .fullScreenCover(isPresented: $isWhole) {
            SampleView(sample: screen, close: { isWhole = false })
        }
    }
}

private enum Device: CaseIterable {
    case phone, outerScreen, tablet, wide, book, tabletop

    var name: String {
        switch self {
        case .phone: String(localized: "Phone")
        case .outerScreen: String(localized: "Folding iPhone, closed")
        case .tablet: String(localized: "Tablet")
        case .wide: String(localized: "Wide window")
        case .book: String(localized: "Folded like a book")
        case .tabletop: String(localized: "Folded on a table")
        }
    }

    var window: PantrixWindow {
        switch self {
        case .phone: PantrixWindow(size: CGSize(width: 390, height: 700))
        case .outerScreen:
            PantrixWindow(
                size: CGSize(width: 480, height: 660),
                verticalBar: PantrixWindowVerticalBar(
                    bounds: CGRect(x: 408, y: 0, width: 72, height: 660),
                    barBounds: CGRect(x: 408, y: 60, width: 72, height: 560)
                )
            )
        case .tablet: PantrixWindow(size: CGSize(width: 900, height: 640))
        case .wide: PantrixWindow(size: CGSize(width: 1280, height: 800))
        case .book:
            PantrixWindow(
                size: CGSize(width: 880, height: 700),
                posture: PantrixWindowPosture(folds: [
                    PantrixWindowFold(
                        bounds: CGRect(x: 430, y: 0, width: 20, height: 700),
                        orientation: .vertical,
                        isHalfOpened: true,
                        isSeparating: true,
                        isOccluding: false
                    )
                ])
            )
        case .tabletop:
            PantrixWindow(
                size: CGSize(width: 700, height: 880),
                posture: PantrixWindowPosture(folds: [
                    PantrixWindowFold(
                        bounds: CGRect(x: 0, y: 430, width: 700, height: 20),
                        orientation: .horizontal,
                        isHalfOpened: true,
                        isSeparating: true,
                        isOccluding: false
                    )
                ])
            )
        }
    }
}

enum Sample: CaseIterable {
    case scaffold, largeTitle, inContent, sidebar, rail, listDetail, supporting, twoPane, tabletop, showcase

    var name: String {
        switch self {
        case .scaffold: String(localized: "A scaffold with its navigation")
        case .largeTitle: String(localized: "A page with a large title")
        case .inContent: String(localized: "A page with its title in the content")
        case .sidebar: String(localized: "A sidebar")
        case .rail: String(localized: "A sidebar as a rail")
        case .listDetail: String(localized: "A list and its detail")
        case .supporting: String(localized: "A supporting pane")
        case .twoPane: String(localized: "Two panes")
        case .tabletop: String(localized: "A player")
        case .showcase: String(localized: "Signing in")
        }
    }
}

struct SampleView: View {
    let sample: Sample
    var close: (() -> Void)?

    var body: some View {
        switch sample {
        case .scaffold: ScaffoldSample(close: close)
        case .largeTitle: LargeTitleSample(close: close)
        case .inContent: InContentSample(close: close)
        case .sidebar: SidebarSample(close: close, flyout: .popup)
        case .rail: SidebarSample(close: close, isRail: true, flyout: .panel)
        case .listDetail: ListDetailSample(close: close)
        case .supporting: SupportingSample(close: close)
        case .twoPane: TwoPaneSample(close: close)
        case .tabletop: PlayerSample(close: close)
        case .showcase: SignInSample(close: close)
        }
    }
}

private let actions = [
    PantrixPageAction(key: "new", label: String(localized: "New order"), icon: .plus, primary: true),
    .init(key: "download", label: String(localized: "Download"), icon: .download),
    .init(key: "share", label: String(localized: "Share"), icon: .share),
    .init(key: "print", label: String(localized: "Print"))
]

private struct Orders: View {
    var count = 24
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach(1..<count + 1, id: \.self) { number in
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(String(localized: "Order \(String(1000 + number))")).padding(.vertical, theme.spacing.md)
                PantrixDivider()
            }
        }
    }
}

private struct ScaffoldSample: View {
    let close: (() -> Void)?
    @State private var destination = "home"
    @State private var snackbars = PantrixSnackbarState()
    @State private var note = ""

    var body: some View {
        PantrixScaffold(snackbars: snackbars) {
            PantrixLazyPageScaffold(
                String(localized: "Orders"),
                subtitle: String(localized: "This week"),
                onBack: close,
                actions: actions,
                onAction: { action in Task { await snackbars.show(action) } },
                tagKey: "orders"
            ) {
                PantrixTextField(text: $note, label: String(localized: "Note"), tagKey: "note")
                Orders()
            }
        } navigation: { placement in
            if placement == .start {
                PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "main")
            } else {
                PantrixNavigationBar(
                    items: destinations,
                    selected: $destination,
                    orientation: placement == .verticalBar ? .vertical : .horizontal,
                    tagKey: "main"
                )
            }
        }
    }
}

private struct LargeTitleSample: View {
    let close: (() -> Void)?
    @State private var query = ""

    var body: some View {
        PantrixLazyPageScaffold(
            String(localized: "Orders"),
            subtitle: String(localized: "This week"),
            onBack: close,
            actions: actions,
            largeTitle: true,
            tagKey: "large"
        ) {
            Orders()
        } stickyHeader: {
            PantrixTextField(text: $query, label: String(localized: "Search"), tagKey: "query")
        }
    }
}

private struct InContentSample: View {
    let close: (() -> Void)?

    var body: some View {
        PantrixPageScaffold(
            String(localized: "Orders"),
            subtitle: String(localized: "What you order is listed here."),
            onBack: close,
            actions: actions,
            titlePlacement: .content,
            width: .centered,
            tagKey: "content"
        ) {
            Orders(count: 12)
        } overline: {
            PantrixBreadcrumb(
                items: [
                    .init(key: "home", label: String(localized: "Home")),
                    .init(key: "orders", label: String(localized: "Orders"))
                ],
                tagKey: "orders_path"
            ) { _ in }
        }
    }
}

private struct SidebarSample: View {
    let close: (() -> Void)?
    var isRail = false
    let flyout: PantrixSidebarFlyout
    @State private var destination: String? = "stock"
    @State private var open: Set<String> = ["reports"]

    var body: some View {
        let groups: [PantrixSidebarGroup] = [
            .init(.init(key: "home", label: String(localized: "Home"), icon: .inbox, badge: threeNew)),
            .init(
                items: [
                    .init(
                        key: "reports",
                        label: String(localized: "Reports"),
                        icon: .file,
                        children: [
                            .init(key: "stock", label: String(localized: "Stock"), detail: "12"),
                            .init(key: "sales", label: String(localized: "Sales"), detail: "4")
                        ]
                    ),
                    .init(key: "people", label: String(localized: "People"), icon: .person),
                    .init(key: "archive", label: String(localized: "Archived"), enabled: false)
                ],
                title: String(localized: "Work")
            )
        ]
        PantrixScaffold {
            PantrixPageScaffold(destination ?? "", onBack: close, tagKey: "page") { Orders(count: 6) }
        } sideBar: {
            PantrixSidebar(
                groups: groups,
                selected: $destination,
                expanded: $open,
                collapsed: isRail,
                flyout: flyout,
                footerItems: [.init(key: "settings", label: String(localized: "Settings"), icon: .settings)],
                tagKey: "main"
            )
        }
    }
}

private struct ListDetailSample: View {
    let close: (() -> Void)?
    @State private var state = PantrixListDetailState()

    var body: some View {
        PantrixListDetailScaffold(
            state: state,
            listTitle: String(localized: "Orders"),
            detailTitle: { $0 },
            extraTitle: String(localized: "Details"),
            resizable: true,
            tagKey: "orders"
        ) { _ in
            PantrixPageScaffold(String(localized: "Orders"), onBack: close) {
                ForEach(1..<9, id: \.self) { number in
                    let name = String(localized: "Order \(String(1000 + number))")
                    PantrixButton(
                        name,
                        variant: state.selectedKey == name ? .soft : .text,
                        fullWidth: true,
                        tagKey: name
                    ) {
                        state.select(name)
                    }
                }
            }
        } detail: { key, scaffold in
            PantrixPageScaffold(
                key,
                onBack: scaffold.isSinglePane ? { state.back() } : nil,
                actions: [.init(key: "details", label: String(localized: "Details"), icon: .info)],
                onAction: { _ in state.showExtra() }
            ) { Orders(count: 4) }
        } emptyDetail: { _ in
            PantrixEmptyState(String(localized: "Choose an order"), icon: .inbox)
        } extra: { key, _ in
            PantrixText(key).padding(.horizontal, 16)
        }
    }
}

private struct SupportingSample: View {
    let close: (() -> Void)?
    @State private var state = PantrixSupportingPaneState()

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: state,
            mainTitle: String(localized: "Orders"),
            supportingTitle: String(localized: "Details"),
            resizable: true,
            tagKey: "orders"
        ) { _ in
            PantrixPageScaffold(
                String(localized: "Orders"),
                onBack: close,
                actions: [.init(key: "details", label: String(localized: "Details"), icon: .info)],
                onAction: { _ in state.isShown ? state.hide() : state.show() }
            ) { Orders(count: 8) }
        } supporting: { _ in
            PantrixText(String(localized: "What you order is listed here.")).padding(16)
        }
    }
}

private struct TwoPaneSample: View {
    let close: (() -> Void)?
    @State private var size = PantrixPaneSize.fraction(0.4)

    var body: some View {
        PantrixTwoPane(firstSize: $size, tagKey: "panes") {
            PantrixPageScaffold(String(localized: "Orders"), onBack: close) { Orders(count: 8) }
        } second: {
            PantrixPageScaffold(String(localized: "Details")) { Orders(count: 3) }
        }
    }
}

private struct PlayerSample: View {
    let close: (() -> Void)?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixTabletopLayout(tagKey: "player") { _ in
            theme.colors.primary.color.overlay { PantrixText(String(localized: "A film")) }
                .environment(\.pantrixContentColor, theme.colors.primary.onColor)
        } controls: { _ in
            HStack {
                if let close { PantrixBackButton(tagKey: "back", action: close) }
                PantrixButton(String(localized: "Play"), fullWidth: true, tagKey: "play") {}
            }
            .padding(theme.spacing.lg)
        }
    }
}

private struct SignInSample: View {
    let close: (() -> Void)?
    @State private var email = ""
    @State private var password = ""
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixShowcaseScaffold(
            title: String(localized: "Signing in"),
            formLayout: .spread,
            scrim: .bottom,
            tagKey: "sign_in"
        ) { _ in
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixTextField(text: $email, label: String(localized: "Email"), tagKey: "email")
                PantrixSecureTextField(text: $password, label: String(localized: "Password"), tagKey: "password")
                PantrixButton(String(localized: "Sign in"), fullWidth: true, tagKey: "go") { close?() }
            }
        } showcase: {
            PantrixText(String(localized: "What there is to show"), style: theme.typography.headline)
                .frame(maxHeight: .infinity, alignment: .bottom)
        } topBar: { _ in
            if let close { PantrixBackButton(tagKey: "back", action: close) }
            Spacer(minLength: 0)
        } header: { isShown in
            PantrixText(isShown ? String(localized: "Welcome") : "Pantrix", style: theme.typography.headline)
        } footer: { _ in
            PantrixText(String(localized: "Accept the terms of use to go on."), style: theme.typography.footnote)
        } bottomBar: { _ in
            PantrixButton(String(localized: "No account yet?"), variant: .text, tagKey: "no_account") {}
        }
    }
}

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

var threeNew: PantrixItemBadge { .init(accessibilityLabel: String(localized: "3 new"), count: 3) }
