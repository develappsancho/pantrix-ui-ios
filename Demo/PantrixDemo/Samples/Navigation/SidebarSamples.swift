import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The column of destinations down the side of an app: groups, sections with destinations inside them, and the rail of
/// icons it takes when room runs short. It is the navigation of a wide window: this app's own side menu, in a window at
/// least 600 points wide, is a `PantrixSidebar` too.
///
/// A sidebar is as tall as the room it is given. On a real screen it is the `sideBar` or the `navigation` of a
/// `PantrixScaffold`: it is as tall as the window, and its rows stay in the safe area. Here it stands inside a page
/// that scrolls, so each example is in a box of a set height; the area beside it says which destination is open.
///
/// - **Two levels.** Rows are given in groups (`PantrixSidebarGroup`) and a line is drawn between groups; a group with
///   a title has it written over its rows. A row with `children` is a section, not a destination: a press opens or
///   closes it in place. There is nothing deeper: a child's children are not drawn.
/// - **The state is the app's.** The current destination (`selected`) and the open sections (`expanded`) are bindings
///   to the app's state; a press on a row only writes there what is asked for. A sidebar that kept its own state would
///   not know of a page that a link or a back button opened.
/// - **One section open.** With `singleExpanded`, which is the default, opening a section closes the one that was open:
///   a sidebar of six sections stays the height of six rows. Given false, more than one section can stay open.
/// - **Icon rail.** `collapsed` reduces the sidebar to a rail of icons: a destination's icon carries its name, and
///   shows a tooltip. A section opens what it holds beside the rail (`flyout`): in a card, or in a column that moves
///   the page over. A top-level row without an icon stands on the rail as the first letter of its name.
/// - **Narrows by itself.** With `adaptive`, which is the default, the sidebar takes the rail by itself in a window, a
///   `PantrixScaffold` or a pane where its column would leave the page less than 840 points.
/// - **Header, pinned destinations, footer.** `header` stands above the rows, `footerItems` and `footer` below them;
///   none of them scrolls. The closures of the header and the footer are given `collapsed`: whether the sidebar is a
///   rail.
/// - **Where the app is.** The current destination is told three ways: its fill, its heavier label, and its selected
///   state for VoiceOver. The name of the section that holds it is written heavier too; on the rail that section
///   carries the fill and the bar on the edge.
/// - **Height and scrolling.** The rows take the room left between the header and the pinned destinations, and scroll
///   inside it when they do not fit. A row is never lower than the 44 points a finger needs, and grows with Dynamic
///   Type.
/// - **Colours and style.** `PantrixSidebarColors` paints the fill, the text, the selected row, the lines and the bar
///   on the rail; `PantrixSidebarStyle` gives the width, the rows and the corners. The column is 248 points wide unless
///   a style says otherwise. `textStyle` gives the rows' type and `titleTextStyle` the groups' titles'; the current
///   destination is a step heavier than the type given.
/// - **VoiceOver and keyboard.** A section says whether it is open; a closed one has none of its rows on the screen.
///   What a rail opens, the card or the column, closes with Escape and with VoiceOver's two-finger scrub. With Full
///   Keyboard Access the up and down arrows go from row to row, Home and End to the first and the last, and none of
///   them chooses; a column that was opened with the keyboard has the focus, and gives it back to its section as it
///   closes.
enum SidebarSamples: DemoSamples {
    static let api = [
        "PantrixSidebar", "PantrixSidebarGroup", "PantrixSidebarItem", "PantrixSidebarFlyout", "PantrixSidebarStyle",
        "PantrixSidebarColors"
    ]

    static let examples = [
        DemoExample("Groups and sections") { SidebarGroupsAndSectionsSample() },
        DemoExample("More than one section can stay open") { SidebarManySectionsSample() },
        DemoExample("Groups with names") { SidebarTitledGroupsSample() },
        DemoExample("Rows that cannot be pressed") { SidebarDisabledRowsSample() },
        DemoExample("Header, pinned destinations and footer") { SidebarHeaderAndFooterSample() },
        DemoExample("Icon rail: a section opens a card beside it") { SidebarRailSample() },
        DemoExample("Icon rail: a section opens a column beside it") { SidebarPanelSample() },
        DemoExample("Narrows by itself: a rail in a narrow window, a column in a wide one") { SidebarAdaptiveSample() },
        DemoExample("The selected row in a role's colour") { SidebarRoleColorsSample() },
        DemoExample("In its own colours") { SidebarOwnColorsSample() },
        DemoExample("Style: width, rows and corners") { SidebarStylesSample() },
        DemoExample("In a type of its own") { SidebarOwnTextSample() },
        DemoExample("Behind the status bar") { SidebarInsetsSample() },
        DemoExample("A row's count") { SidebarBadgesSample() }
    ]
}

/// At its plainest: the rows in groups (`groups`), a binding to the key of the current destination (`selected`), and
/// one to the keys of the open sections (`expanded`). The sidebar keeps neither by itself; here both are in the
/// example's `@State`.
///
/// "Quality" and "Releases" are sections: a press opens them in place, and opening one closes the other. Pick "Crashes"
/// and close "Quality": the section's name stays heavier, so even closed it says where the app is. "Archive" and
/// "Invoices" cannot be pressed.
///
/// `adaptive: false` is given: the sidebar stands inside a box here, and with the default it would take the rail on a
/// phone; the "Narrows by itself" example shows that. The box is 480 points tall: a sidebar is as tall as the room it
/// is given.
private struct SidebarGroupsAndSectionsSample: View {
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                tagKey: "plain"
            )
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

extension [PantrixSidebarGroup] {
    /// The destinations of a product: three rows, and past a line two sections and a row that cannot be pressed.
    fileprivate static var productGroups: [PantrixSidebarGroup] {
        [
            PantrixSidebarGroup(
                PantrixSidebarItem(key: "overview", label: String(localized: "Overview"), icon: .star),
                PantrixSidebarItem(key: "projects", label: String(localized: "Projects"), icon: .folder),
                PantrixSidebarItem(key: "inbox", label: String(localized: "Inbox"), icon: .inbox)
            ),
            PantrixSidebarGroup(
                PantrixSidebarItem(
                    key: "quality",
                    label: String(localized: "Quality"),
                    icon: .search,
                    children: [
                        PantrixSidebarItem(
                            key: "crashes",
                            label: String(localized: "Crashes"),
                            detail: String(localized: "87 open")
                        ),
                        PantrixSidebarItem(
                            key: "networks",
                            label: String(localized: "Network requests"),
                            detail: String(localized: "48.2M")
                        ),
                        PantrixSidebarItem(key: "archive", label: String(localized: "Archive"), enabled: false)
                    ],
                    detail: String(localized: "3 warnings")
                ),
                PantrixSidebarItem(
                    key: "releases",
                    label: String(localized: "Releases"),
                    icon: .calendar,
                    children: [
                        PantrixSidebarItem(key: "planned", label: String(localized: "Planned")),
                        PantrixSidebarItem(key: "shipped", label: String(localized: "Shipped"))
                    ]
                ),
                PantrixSidebarItem(
                    key: "billing",
                    label: String(localized: "Invoices"),
                    icon: .person,
                    enabled: false
                )
            )
        ]
    }
}

/// A sidebar and the page beside it, in a bordered box of a set height: the sidebar is as tall as the box. The box is
/// as wide as its place unless it is given a width.
private struct SidebarFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    let height: CGFloat
    var width: CGFloat?
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(color: theme.colors.background, border: theme.colors.border) {
            HStack(alignment: .top, spacing: 0) { content }
                // No least width: a page that is moved over goes past the box's edge, and the box stays as it is.
                .frame(minWidth: width ?? 0, maxWidth: width ?? .infinity, alignment: .leading)
        }
        .frame(height: height)
    }
}

/// The page beside a sidebar: a line, and the name of the destination that is open.
private struct OpenPage: View {
    @Environment(\.pantrixTheme) private var theme
    let page: String?
    let groups: [PantrixSidebarGroup]
    var pinned: [PantrixSidebarItem] = []

    var body: some View {
        let rows = groups.flatMap(\.items) + pinned
        let name = (rows + rows.flatMap(\.children)).first { $0.key == page }?.label ?? ""
        HStack(alignment: .top, spacing: 0) {
            PantrixVerticalDivider()
            PantrixText(
                String(localized: "Open page: \(name)"),
                style: theme.typography.caption,
                color: theme.colors.textSecondary
            )
            .padding(theme.spacing.sm)
        }
        .frame(minWidth: 72, alignment: .leading)
    }
}

/// `singleExpanded: false`: opening one section does not close the other. Open "Releases": "Quality" stays open too.
///
/// When its rows do not fit in its box, the sidebar scrolls them inside itself: that is what happens in this box of 480
/// points once both sections are open.
private struct SidebarManySectionsSample: View {
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                singleExpanded: false,
                tagKey: "many"
            )
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

/// A group's name stands over its rows: `PantrixSidebarGroup(items:title:)`. The name is written small, in capitals and
/// in the quiet colour, and VoiceOver hears it as a heading: as a documentation's "Getting started" and "Guides"
/// sections are. A group without a name is set apart by a line alone.
///
/// A rail has no room for names: press "Switch to rail", and the groups are still set apart by a line.
private struct SidebarTitledGroupsSample: View {
    @State private var isRail = false
    @State private var page: String? = "installation"

    var body: some View {
        PantrixButton(
            isRail ? String(localized: "Switch to column") : String(localized: "Switch to rail"),
            variant: .outline,
            size: .small,
            tagKey: "titled_shape"
        ) {
            isRail.toggle()
        }
        SidebarFrame(height: 400) {
            PantrixSidebar(
                groups: .guideGroups,
                selected: $page,
                expanded: .constant([]),
                collapsed: isRail,
                adaptive: false,
                tagKey: "titled"
            )
            OpenPage(page: page, groups: .guideGroups)
        }
    }
}

extension [PantrixSidebarGroup] {
    /// Two groups as a documentation has them, each with its name over it.
    fileprivate static var guideGroups: [PantrixSidebarGroup] {
        [
            PantrixSidebarGroup(
                items: [
                    PantrixSidebarItem(key: "installation", label: String(localized: "Installation"), icon: .download),
                    PantrixSidebarItem(key: "theming", label: String(localized: "Theme"), icon: .star)
                ],
                title: String(localized: "Getting started")
            ),
            PantrixSidebarGroup(
                items: [
                    PantrixSidebarItem(key: "forms", label: String(localized: "Forms"), icon: .file),
                    PantrixSidebarItem(key: "testing", label: String(localized: "Testing"), icon: .check)
                ],
                title: String(localized: "Guides")
            )
        ]
    }
}

/// `enabled: false` writes the row in the theme's disabled text colour; the row takes no press. "Invoices" is a
/// destination that cannot be pressed.
///
/// "Reports" is a section that cannot be pressed: it does not open or close, and stays as `expanded` has it; here it is
/// open. Each destination inside it follows its own `enabled`: "Weekly" can be pressed, "Monthly" cannot.
private struct SidebarDisabledRowsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "overview"

    private var groups: [PantrixSidebarGroup] {
        [
            PantrixSidebarGroup(
                PantrixSidebarItem(key: "overview", label: String(localized: "Overview"), icon: .star),
                PantrixSidebarItem(
                    key: "invoices",
                    label: String(localized: "Invoices"),
                    icon: .person,
                    enabled: false
                ),
                PantrixSidebarItem(
                    key: "reports",
                    label: String(localized: "Reports"),
                    icon: .calendar,
                    children: [
                        PantrixSidebarItem(key: "weekly", label: String(localized: "Weekly")),
                        PantrixSidebarItem(key: "monthly", label: String(localized: "Monthly"), enabled: false)
                    ],
                    enabled: false
                )
            )
        ]
    }

    var body: some View {
        SidebarFrame(height: 320) {
            PantrixSidebar(
                groups: groups,
                selected: $page,
                expanded: .constant(["reports"]),
                adaptive: false,
                tagKey: "disabled"
            )
            PantrixVerticalDivider()
            PantrixText(
                String(localized: "Key of the open page: \(page ?? "")"),
                style: theme.typography.caption,
                color: theme.colors.textSecondary
            )
            .padding(theme.spacing.sm)
        }
    }
}

/// `header` stands above the rows and does not scroll: the app's mark, a workspace switcher. `footerItems` are
/// destinations pinned under the rows: settings, help. They are no sections: one that has children is refused. `footer`
/// stands at the very bottom: an account, a plan. A line sets each of them off; the rows in between take the room that
/// is left.
///
/// The header and the footer are the caller's. The text in them is in the sidebar's text colour unless it gives a
/// colour of its own. The closure of each is given `collapsed`, and learns from it which shape the sidebar is in: here
/// a name in the column, and only initials on the rail. The next example shows the rail.
private struct SidebarHeaderAndFooterSample: View {
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 740) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                footerItems: .pinnedRows,
                tagKey: "main"
            ) { collapsed in
                WorkspaceHeader(collapsed: collapsed)
            } footer: { collapsed in
                AccountFooter(collapsed: collapsed)
            }
            OpenPage(page: page, groups: .productGroups, pinned: .pinnedRows)
        }
    }
}

extension [PantrixSidebarItem] {
    /// The destinations that stay in view under the rows.
    fileprivate static var pinnedRows: [PantrixSidebarItem] {
        [
            PantrixSidebarItem(key: "settings", label: String(localized: "Settings"), icon: .settings),
            PantrixSidebarItem(key: "help", label: String(localized: "Help"), icon: .info)
        ]
    }
}

/// The workspace's name. A rail has room for its first letter alone.
private struct WorkspaceHeader: View {
    @Environment(\.pantrixTheme) private var theme
    let collapsed: Bool

    var body: some View {
        if collapsed {
            RailLetters(letters: "A")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText("Acme", style: theme.typography.title)
                PantrixText(String(localized: "Production environment"), style: theme.typography.caption)
            }
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The person who is signed in. On a rail the initials are left.
private struct AccountFooter: View {
    @Environment(\.pantrixTheme) private var theme
    let collapsed: Bool

    var body: some View {
        if collapsed {
            RailLetters(letters: "AL")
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

/// A header or a footer on the rail: a letter or two in its middle.
private struct RailLetters: View {
    @Environment(\.pantrixTheme) private var theme
    let letters: String

    var body: some View {
        PantrixText(letters, style: theme.typography.label)
            .padding(.vertical, theme.spacing.lg)
    }
}

/// `collapsed` reduces the sidebar to a rail of icons. A destination's icon carries its name: a pointer resting on it
/// or a long press shows the name in a tooltip. A press on a section opens what it holds beside the rail; with
/// `.popup`, the default, that is a card. It stays until a press outside it or Escape puts it away, and closes once a
/// destination in it is chosen. On an iPad with a pointer the card is up while the pointer rests on the section or on
/// the card, with no press.
///
/// A row's `detail` ("87 open") is written only in what a rail opens, where there is room for it; the section's ("3
/// warnings") is at the top of the card, beside its name. It is not written in the column: the column is a list of
/// places to go, and a run of figures down its side would read as data.
///
/// "Switch to column" turns the same sidebar into a column: its width changes over the theme's motion, and the page
/// beside it moves with it. On the rail the header and the footer draw only a letter or two.
private struct SidebarRailSample: View {
    @State private var isRail = true
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        PantrixButton(
            isRail ? String(localized: "Switch to column") : String(localized: "Switch to rail"),
            variant: .outline,
            size: .small,
            tagKey: "sidebar_shape"
        ) {
            isRail.toggle()
        }
        SidebarFrame(height: 740) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                collapsed: isRail,
                adaptive: false,
                flyout: .popup,
                footerItems: .pinnedRows,
                tagKey: "rail"
            ) { collapsed in
                WorkspaceHeader(collapsed: collapsed)
            } footer: { collapsed in
                AccountFooter(collapsed: collapsed)
            }
            OpenPage(page: page, groups: .productGroups, pinned: .pinnedRows)
        }
    }
}

/// With `flyout: .panel` the section's destinations open beside the rail, in a column of their own: the column's width
/// and the rail's height. The sidebar grows wider by that much; the page is not covered but moved over.
///
/// Press "Quality". Pressing the section again, choosing a destination and Escape close the column; pressing another
/// section shows that one's.
private struct SidebarPanelSample: View {
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                collapsed: true,
                adaptive: false,
                flyout: .panel,
                tagKey: "panel"
            )
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

/// `adaptive`, whose default is true, makes the sidebar take the rail by itself where its column would crowd the page:
/// where the window's width, less the column's 248 points, is under 840 points. 840 is the width below which a page has
/// no room for two panes. So in a window narrower than 1088 points the rail shows, and otherwise the column.
///
/// The selector changes the width of the window the sidebar stands in: in the 1200-point one it is the column, in the
/// 700-point one the rail. In a `PantrixScaffold` or in a pane of the library's the sidebar looks at that one's room. A
/// box of the app's own tells it nothing, so here `PantrixWindowFrame` says that the box is its window. When the box
/// does not fit on the page it scrolls sideways.
///
/// The app's own side menu is an `adaptive` `PantrixSidebar` too: make the window narrower on an iPad and it takes the
/// rail; under 600 points the bar along the bottom edge takes its place.
///
/// In most of the other examples `adaptive: false` is given: `collapsed` alone decides the shape. That is right for a
/// sidebar in a drawer too: a drawer covers the page and does not crowd it.
private struct SidebarAdaptiveSample: View {
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]
    @State private var width: CGFloat = 1200

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 1200, label: String(localized: "Wide · 1200"), tagKey: "wide"),
                PantrixSegmentOption(value: 700, label: String(localized: "Narrow · 700"), tagKey: "narrow")
            ],
            selected: $width,
            fullWidth: false,
            accessibilityLabel: String(localized: "The window's width"),
            tagKey: "room"
        )
        ScrollView(.horizontal) {
            PantrixWindowFrame(PantrixWindow(size: CGSize(width: width, height: 480))) {
                SidebarFrame(height: 480, width: width) {
                    PantrixSidebar(
                        groups: .productGroups,
                        selected: $page,
                        expanded: $open,
                        adaptive: true,
                        tagKey: "adaptive"
                    )
                    OpenPage(page: page, groups: .productGroups)
                }
            }
        }
    }
}

/// Only the selected row's fill is given: `selectedContainer`. It is the colour of one of the theme's roles, so the
/// theme knows what reads on it: the role's paired colour comes without `selectedContent` being given. Every colour
/// that is not given stays the theme's.
private struct SidebarRoleColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                colors: PantrixSidebarColors(selectedContainer: theme.colors.success.container),
                tagKey: "role"
            )
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

/// A sidebar filled with the app's own colour. The theme does not know this colour and cannot tell what reads on it:
/// along with the fill (`container`), the colour of the text (`content`) and the colours of the selected row's fill and
/// text are given too.
///
/// The lines are not given: on the fill they are drawn as a share of the text's colour. Rows that cannot be pressed are
/// written in a share of that colour too. The card and the column a rail opens are drawn in the same colours.
private struct SidebarOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        let own = theme.ownColor
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                colors: PantrixSidebarColors(
                    container: own.color,
                    content: own.onColor,
                    selectedContainer: own.container,
                    selectedContent: own.onContainer
                ),
                tagKey: "own"
            )
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

/// `style` changes the sidebar's geometry; only the fields that are set change, and the rest come from the preset
/// style. Here the column is 216 points wide, the rows 52 points tall, the rows inside a section 48 points, and the
/// corners of a row's fill are fully rounded.
///
/// In the preset style the column is 248 points wide and the rows 44 points tall. A row is never lower than the 44
/// points a finger needs, whatever a style says. The colours are not part of the style: the theme and
/// `PantrixSidebarColors` give them.
///
/// The line under the header is the style's too: `headerDivider: false` takes it away, and the lines over the pinned
/// rows and the footer stay.
private struct SidebarStylesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 540) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                style: PantrixSidebarStyle(
                    width: 216,
                    rowHeight: 52,
                    childRowHeight: 48,
                    shape: .full,
                    headerDivider: false
                ),
                tagKey: "styled"
            ) { _ in
                PantrixText("Pantrix", style: theme.typography.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.lg)
            }
            OpenPage(page: page, groups: .productGroups)
        }
    }
}

/// The rows are in the theme's `body` type, semibold (`textStyle`), the groups' titles in `footnote`, heavy
/// (`titleTextStyle`). The current destination is set a step heavier than the type given; the text's colour is its
/// row's.
private struct SidebarOwnTextSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "installation"

    var body: some View {
        SidebarFrame(height: 360) {
            PantrixSidebar(
                groups: .guideGroups,
                selected: $page,
                expanded: .constant([]),
                adaptive: false,
                textStyle: theme.typography.body.merged(with: PantrixTextStyle(weight: .semibold)),
                titleTextStyle: theme.typography.footnote.merged(with: PantrixTextStyle(weight: .heavy)),
                tagKey: "own_text"
            )
            OpenPage(page: page, groups: .guideGroups)
        }
    }
}

/// The sidebar keeps its header and its rows in the safe area, and its fill runs on behind what the system takes at the
/// window's edges. On a real screen the sidebar is the `sideBar` or the `navigation` of a `PantrixScaffold`, and the
/// status bar lies over its fill. The app's own side menu stands so too.
///
/// There is no scaffold here: `.safeAreaPadding(.top, 24)` takes 24 points in its place, and the strip in them stands
/// in for the status bar. The sidebar's fill runs on behind the strip, and its header starts below the strip.
private struct SidebarInsetsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: String? = "overview"
    @State private var open: Set = ["quality"]

    var body: some View {
        SidebarFrame(height: 480) {
            PantrixSidebar(
                groups: .productGroups,
                selected: $page,
                expanded: $open,
                adaptive: false,
                tagKey: "insets"
            ) { collapsed in
                WorkspaceHeader(collapsed: collapsed)
            }
            .safeAreaPadding(.top, 24)
            OpenPage(page: page, groups: .productGroups).padding(.top, 24)
        }
        // The status bar: a strip over the sidebar's fill.
        .overlay(alignment: .top) { theme.colors.textSecondary.opacity(0.16).frame(height: 24) }
        .clipShape(theme.shapes.md)
    }
}

/// A row's count (`PantrixSidebarItem(badge:)`, a `PantrixItemBadge`): at the row's end in the column, on its icon's
/// corner on the rail. VoiceOver hears it with the row, by its `accessibilityLabel`. This sidebar is left `adaptive`:
/// it is a rail on a phone, and a column in a wide window.
private struct SidebarBadgesSample: View {
    @State private var page: String? = "overview"

    private var groups: [PantrixSidebarGroup] {
        [
            PantrixSidebarGroup(
                PantrixSidebarItem(key: "overview", label: String(localized: "Overview"), icon: .inbox),
                PantrixSidebarItem(
                    key: "crashes",
                    label: String(localized: "Crashes"),
                    icon: .warning,
                    badge: PantrixItemBadge(accessibilityLabel: String(localized: "87 new crashes"), count: 87)
                ),
                PantrixSidebarItem(
                    key: "network",
                    label: String(localized: "Network"),
                    icon: .refresh,
                    badge: PantrixItemBadge(
                        accessibilityLabel: String(localized: "12 new errors"),
                        count: 12,
                        compact: true
                    )
                )
            )
        ]
    }

    var body: some View {
        PantrixSidebar(groups: groups, selected: $page, expanded: .constant([]), tagKey: "badged")
            .frame(height: 240)
    }
}
