import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A screen inside an app's shell: its name and what it can do at its top, and under them what it shows. The shell is
/// built once with a `PantrixScaffold`, its navigation along the bottom of a narrow window and down the side of a wide
/// one; this frames each of its screens. The pages on this page stand inside a bordered surface, so that their edges
/// show. The card's window picker shows the same page narrow and wide.
///
/// - **Bar.** The page draws its own `PantrixTopBar`, the scaffold none: as the page changes, the title goes with it.
///   The bar holds the title, `subtitle`, a back button where `onBack` is given, and the actions. The bar's title
///   starts where the content does, at the page's margin. When the content scrolls under the bar, a line is drawn along
///   the bar's bottom edge.
/// - **Swipe back.** In a `NavigationStack` whose own bar is hidden, a page that is given `onBack` is also left with a
///   swipe from the edge, and one without it is not. The swipe is the stack's own and does not call `onBack`: a page
///   that asks something first, such as a form with changes that are not saved, turns it off with
///   `swipeBackDisabled(_:)`.
/// - **The title in a wide page.** With `titlePlacement: .adaptive` there is no bar from Expanded on: the title is
///   written large at the top of the content, the subtitle under it, and the actions beside it are buttons with their
///   labels. In a narrower page they are in the bar. With `.content` the title is in the content at every width and the
///   page has no bar at all: a page of a shell that draws its own bar.
/// - **Large title.** With `largeTitle` the title is written large under the bar, and goes up into the bar as the
///   content scrolls.
/// - **Over the title.** `overline` stands over the title, as far from it as the subtitle: the trail back to where the
///   page was opened, what the page belongs to. With the title in the bar it leads the content, over the `header`.
/// - **The page's own heading.** `heading` stands in the place of the title and the subtitle while the title is in the
///   content: a project's mark before its name, its status beside it, lines of its details under it. The `overline`
///   stays over it, the back button before it, the actions after it. The title still names the page for VoiceOver; the
///   heading makes its own name the page's heading with `PantrixTextRole.heading(level:)`. While the title is in the
///   bar, the bar writes the title and `heading` is not drawn.
/// - **The head's ground.** `head` in `colors` is the ground, from edge to edge, of what stands still at the top of a
///   page with no bar: the heading and the `header` over content that scrolls itself (`scroll: .none`), and the sticky
///   header. The page's ground where it is not given.
/// - **Under the title.** `header` stands under the title and scrolls with the content: a description, a notice.
///   `stickyHeader` stays under the bar: tabs, a search, filters. The line is under it then.
/// - **Actions.** `actions` are laid out by the room: buttons with their labels in a wide page, the primary one filled;
///   icons in a Compact one, their names in a tooltip and for VoiceOver. What has no room, and in a Compact page what
///   has no icon, is in the "…" menu, in the order given. `onAction` is told the key of the one pressed. `trailing`
///   stands after them all the time: the app's own buttons.
/// - **Scroll.** With `scroll: .page` the title, `header` and the content scroll together. With `.none` the content
///   fills the room under the bar and scrolls itself: the page's margins are its safe area, so a `ScrollView` runs to
///   the page's edges and keeps the margins round what it shows. A list's page is `PantrixLazyPageScaffold`: its
///   `header` scrolls with its rows, and the rows are made as they come into view.
/// - **Width.** By default (`width: .full`) the page takes its whole width, in a wide window too: cards, a table, a
///   dashboard. `.content` keeps a page that is read to the theme's content width, in line with the title, and
///   `.centered` puts that column in the page's middle.
/// - **Room and keyboard.** The bars of the `PantrixScaffold` around it are the page's safe area: what it holds ends
///   over the bottom bar without being told of it. The page ends above the keyboard, and a field that takes the focus
///   is not left behind a bar.
/// - **VoiceOver, event and tags.** The title is the page's heading and its name for VoiceOver. A page given a `tagKey`
///   reports a `show` event each time it opens, with its tag, not its title; what is put inside it is in
///   `PantrixTestScope(tagKey)`.
enum PageScaffoldSamples: DemoSamples {
    static let api = [
        "PantrixPageScaffold", "PantrixLazyPageScaffold", "PantrixPageAction", "PantrixPageTitlePlacement",
        "PantrixPageWidth", "PantrixPageScroll", "PantrixPageScaffoldStyle", "PantrixPageScaffoldColors",
        "View.swipeBackDisabled"
    ]

    static let examples = [
        DemoExample("A page of an admin", windowed: true) { PageScaffoldOrdersSample() },
        DemoExample("Tabs under the bar, a list that scrolls itself", windowed: true) { PageScaffoldProductsSample() },
        DemoExample("A large title and a list") { PageScaffoldInboxSample() },
        DemoExample("Inside a shell, with measures of its own") { PageScaffoldInShellSample() },
        DemoExample("Inside a shell with a bar of its own", windowed: true) { PageScaffoldTitleInContentSample() },
        DemoExample("A form with the way back over its title", windowed: true) { PageScaffoldWayBackSample() },
        DemoExample("A form with a column width of its own", windowed: true) { PageScaffoldColumnWidthSample() },
        DemoExample("A page with a heading of its own", windowed: true) { PageScaffoldOwnHeadingSample() }
    ]
}

/// The orders page of an admin panel. `titlePlacement: .adaptive`: choose "Wide" in the card's picker, and the title
/// and the actions go down to the top of the content and the bar goes; in "Narrow" they are in the bar and the actions
/// turn into icons. "Archive" has no icon: in a narrow page it is in the "…" menu. The key of the action pressed is
/// written in the page.
private struct PageScaffoldOrdersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var pressed: String?

    var body: some View {
        PageExampleFrame {
            PantrixPageScaffold(
                String(localized: "Orders"),
                subtitle: String(localized: "12 open"),
                actions: [
                    PantrixPageAction(key: "new", label: String(localized: "New order"), icon: .plus, primary: true),
                    PantrixPageAction(key: "export", label: String(localized: "Export"), icon: .download),
                    PantrixPageAction(key: "archive", label: String(localized: "Archive"))
                ],
                onAction: { pressed = $0 },
                titlePlacement: .adaptive,
                tagKey: "orders"
            ) {
                PantrixText(
                    pressed.map { String(localized: "Last pressed: \($0)") }
                        ?? String(localized: "No action pressed yet")
                )
                ForEach(1040..<1045) { number in
                    PantrixCard {
                        PantrixText(String(localized: "Order #\(String(number))"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.top, theme.spacing.sm)
                }
            } header: {
                PantrixText(String(localized: "Orders of the last 30 days"), color: theme.colors.textSecondary)
            }
        }
    }
}

/// The place of an example's page: a bordered surface with a height of its own, as a window has.
private struct PageExampleFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(border: theme.colors.divider) { content.frame(height: 420) }
    }
}

/// The tabs stand under the bar (`stickyHeader`), and the list scrolls itself (`scroll: .none`). The page's margins are
/// the list's safe area: the list runs to the page's edges, and its rows keep the margins, the last one at the foot
/// too. Scroll the list: the line shows under the tabs. Press the back button and the subtitle counts.
private struct PageScaffoldProductsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var tab = 0
    @State private var backs = 0

    var body: some View {
        let tabs = [String(localized: "All"), String(localized: "On sale"), String(localized: "Sold out")]
        PageExampleFrame {
            PantrixPageScaffold(
                String(localized: "Products"),
                subtitle: backs == 0 ? nil : String(localized: "Back presses: \(backs)"),
                onBack: { backs += 1 },
                scroll: .none,
                tagKey: "products"
            ) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: theme.spacing.md) {
                        ForEach(1..<21) { number in
                            PantrixText(String(localized: "\(tabs[tab]): product \(number)"))
                        }
                    }
                }
            } stickyHeader: {
                PantrixTabs(tabs: tabs.map { PantrixTabItem(label: $0) }, selectedIndex: $tab, tagKey: "stock")
            }
        }
    }
}

/// A list's page: `PantrixLazyPageScaffold`. Its rows are made as they come into view, `spacing` apart; `header`
/// scrolls with them. `largeTitle: true`: the title is written large under the bar and goes up into it as the list
/// scrolls. `trailing` puts the app's own button at the bar's end. `width: .content`: a list that is read stays at the
/// theme's content width in a wide window.
private struct PageScaffoldInboxSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PageExampleFrame {
            PantrixLazyPageScaffold(
                String(localized: "Inbox"),
                largeTitle: true,
                width: .content,
                spacing: theme.spacing.md,
                tagKey: "inbox"
            ) {
                ForEach(1..<31) { number in
                    PantrixText(String(localized: "Message \(number)"))
                }
            } trailing: {
                PantrixIconButton(.search, accessibilityLabel: String(localized: "Search"), tagKey: "search") {}
            } header: {
                PantrixText(String(localized: "4 unread messages"), color: theme.colors.textSecondary)
            }
        }
    }
}

/// A page inside a shell: the `PantrixScaffold` has a bottom bar, which is part of the page's safe area, and the page
/// leaves its last row above the bar. Nothing is passed from the one to the other. `style` changes the page's margin
/// and the room between its sections.
private struct PageScaffoldInShellSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PageExampleFrame {
            PantrixScaffold {
                PantrixPageScaffold(
                    String(localized: "Settings"),
                    style: PantrixPageScaffoldStyle(horizontalPadding: 24, sectionGap: 8),
                    tagKey: "settings"
                ) {
                    ForEach(1..<13) { number in
                        PantrixText(String(localized: "Setting \(number)")).padding(.vertical, theme.spacing.sm)
                    }
                } header: {
                    PantrixText(String(localized: "A margin of 24 points, 8 points between the sections"))
                }
            } bottomBar: {
                PageShellBar(title: String(localized: "Bottom bar"), height: 56)
            }
        }
    }
}

/// A bar of the shell's own: a line of text on the theme's surface.
private struct PageShellBar: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let height: CGFloat

    var body: some View {
        PantrixText(title)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(theme.colors.surface)
    }
}

/// A page inside a shell that draws its own bar: the shell's bar holds the app's name and its documents' tabs, and the
/// page has no second bar. `titlePlacement: .content`: the title is at the top of the content at every width, in a
/// large type, with its action beside it as a button; its name for VoiceOver, the `show` event and the room it leaves
/// the keyboard stay the page's. In a wide window the title stands in the theme's display type with `titleStyle`, and
/// the line under it in callout with `subtitleStyle`, as on a start screen. `width: .centered`: the page stands at the
/// theme's content width, in the middle with its heading; only a Large window shows it, since the content's width is
/// bounded from there. `headingGap` in `PantrixPageScaffoldStyle` puts 8 points between the title and the line under
/// it, and `subtitleMaxWidth` keeps that line to 720 points at the most. Switch to "Narrow" in the card's picker: the
/// title is still in the content, in the theme's headline.
private struct PageScaffoldTitleInContentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let isWide = window.widthClass != .compact
        PageExampleFrame {
            PantrixScaffold {
                PantrixPageScaffold(
                    String(localized: "Paste anything"),
                    subtitle: String(localized: "JSON, CSV, YAML or plain text"),
                    actions: [
                        PantrixPageAction(
                            key: "open",
                            label: String(localized: "Open a file"),
                            icon: .folder,
                            primary: true
                        )
                    ],
                    titlePlacement: .content,
                    width: .centered,
                    style: PantrixPageScaffoldStyle(headingGap: 8, subtitleMaxWidth: 720),
                    titleStyle: isWide ? theme.typography.display : nil,
                    subtitleStyle: isWide ? theme.typography.callout : nil,
                    tagKey: "start"
                ) {
                    PantrixText(String(localized: "The text pasted is read here."), color: theme.colors.textSecondary)
                }
            } topBar: {
                PageShellBar(title: String(localized: "The app's own bar"), height: 48)
            }
        }
    }
}

/// A form opened from a list: over its title stands a trail back to where it was opened (`overline`). The trail starts
/// in line with the title and stands as far from it as the subtitle does: the room between them is the `headingGap` of
/// `PantrixPageScaffoldStyle`. With the title in the content (`titlePlacement: .content`) the trail is over the title;
/// with the title in the bar it leads the content. What is put in `overline` is in the page's `PantrixTestScope`: the
/// trail is tagged `new_project.Breadcrumb_trail`.
///
/// Press "Projects" in the trail: the page writes how many times it went back. Switch to "Narrow" in the card's picker:
/// the title is still in the content, and the trail over it.
private struct PageScaffoldWayBackSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var backs = 0

    var body: some View {
        PageExampleFrame {
            PantrixPageScaffold(
                String(localized: "New project"),
                subtitle: String(localized: "A project is the data an app collects"),
                titlePlacement: .content,
                style: PantrixPageScaffoldStyle(headingGap: 4),
                tagKey: "new_project"
            ) {
                PantrixText(
                    backs == 0
                        ? String(localized: "Not gone back yet")
                        : String(localized: "Gone back to the projects: \(backs)")
                )
            } overline: {
                PantrixBreadcrumb(
                    items: [
                        PantrixBreadcrumbItem(key: "projects", label: String(localized: "Projects")),
                        PantrixBreadcrumbItem(key: "new", label: String(localized: "New project"))
                    ],
                    textStyle: theme.typography.footnote,
                    style: PantrixBreadcrumbStyle(separatorSize: 12, minHeight: 20, separator: .slash),
                    tagKey: "trail"
                ) { _ in
                    backs += 1
                }
            }
        }
    }
}

/// A form with a column width of its own: `width: .centered` puts the column in the middle of the page, and
/// `maxContentWidth` in `PantrixPageScaffoldStyle` says how wide it runs at most; here 480 points, in place of the
/// theme's content width. The heading stands in the middle with the column. Where the room is narrower than the column,
/// the column takes the room and the page's margins stay around it.
///
/// Switch to "Wide" in the card's picker: the card stays at 480 points and in the middle; in "Narrow" it takes the
/// page's width.
private struct PageScaffoldColumnWidthSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PageExampleFrame {
            PantrixPageScaffold(
                String(localized: "Profile"),
                subtitle: String(localized: "Your name and email address"),
                titlePlacement: .content,
                width: .centered,
                style: PantrixPageScaffoldStyle(maxContentWidth: 480),
                tagKey: "profile"
            ) {
                PantrixCard(tagKey: "form") {
                    PantrixText("Ada Lovelace").frame(maxWidth: .infinity, alignment: .leading)
                    PantrixText("ada@example.com", color: theme.colors.textSecondary)
                }
            }
        }
    }
}

/// A project's page with a heading of its own (`heading`): its mark before its name, its status beside it, its app id
/// and platform under it. The heading stands in the place of a plain title and subtitle; the action stays after it. The
/// page's name is still its title, which VoiceOver says; the name in the heading is the page's heading with `role:
/// .heading(level: 1)`. What is put in the heading is in the page's `PantrixTestScope`: the status's tag is
/// `project.Tag_status`. With `scroll: .none` the heading stays over the content and does not scroll with it; the
/// head's ground is the cards' surface (`PantrixPageScaffoldColors`), apart from the ground under it.
///
/// Press the status's tag: the project goes between active and inactive.
private struct PageScaffoldOwnHeadingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isActive = true

    var body: some View {
        PageExampleFrame {
            PantrixPageScaffold(
                "Pantrix Pay",
                actions: [
                    PantrixPageAction(key: "key", label: String(localized: "New key"), icon: .plus, primary: true)
                ],
                titlePlacement: .content,
                scroll: .none,
                colors: PantrixPageScaffoldColors(head: theme.colors.surface),
                tagKey: "project"
            ) {
                PantrixText(
                    isActive
                        ? String(localized: "The project takes data") : String(localized: "The project takes no data")
                )
            } heading: {
                HStack(alignment: .top, spacing: theme.spacing.md) {
                    PantrixAvatar(accessibilityLabel: nil, initials: "P", size: 40)
                    VStack(alignment: .leading, spacing: theme.spacing.xs) {
                        FlowRow(spacing: theme.spacing.sm) {
                            PantrixText("Pantrix Pay", style: theme.typography.title, role: .heading(level: 1))
                            PantrixTag(
                                isActive ? String(localized: "Active") : String(localized: "Inactive"),
                                tone: isActive ? .success : .neutral,
                                dot: true,
                                tagKey: "status"
                            ) {
                                isActive.toggle()
                            }
                        }
                        PantrixText(
                            "io.pantrix.pay · iOS",
                            style: theme.typography.footnote,
                            color: theme.colors.textSecondary
                        )
                    }
                }
            }
        }
    }
}
