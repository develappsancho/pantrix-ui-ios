import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's top-level destinations along the bottom of the screen: three to five of them, one of them where the app is
/// now. It is the navigation of a phone and of a narrow window. This app's own navigation is a `PantrixNavigationBar`
/// too, in a window narrower than 600 points.
///
/// Here the bars stand inside the page, in a bordered frame. On a real screen the bar is the navigation of a
/// `PantrixScaffold`: the scaffold puts it at the bottom, and its fill runs on behind the home indicator.
///
/// - **The state is the screen's.** The bar is given a binding to the key of the current destination (`selected`), and
///   writes the key of a destination that is pressed there. A press on the current destination writes its key once
///   more: an app commonly takes that destination back to its top. Where the binding may hold nil and does, no
///   destination is marked.
/// - **A pill, or colour alone.** The current destination is marked by a pill behind its icon; by its colour alone
///   where the `indicator` of `PantrixNavigationBarStyle` is `PantrixNavigationIndicator.none`.
/// - **Badge.** `PantrixItemBadge` puts a count or a dot on the destination's icon. The badge's top is level with the
///   icon's: it does not run out of the bar. The count is capped as a badge's is: "99+".
/// - **Another icon while selected.** `PantrixNavigationItem(selectedIcon:)` is drawn in place of `icon` while the app
///   is at that destination.
/// - **A destination that cannot be pressed.** `enabled: false` draws the destination in the theme's disabled text
///   colour; the destination takes no press.
/// - **Size.** 64 points tall, under a hairline; a pill of 56×28 points, a 20-point icon and a label set in `footnote`.
///   `style` changes the sizes, `labelStyle` the label's type.
/// - **Colours.** `PantrixNavigationColors` takes the fill, what is written on it, the pill, the icon on the pill and
///   the colour that marks where there is no pill, each on its own. `PantrixNavigationRail` takes the same colours and
///   the same list of destinations.
/// - **Safe area.** The destinations stay in the safe area and the fill runs on behind it: there is nothing to give the
///   bar for the home indicator.
/// - **Upright bar.** `orientation: .vertical` lays the destinations one above another in a capsule of the bar's fill,
///   as the tabs in the system's vertical bar on the iPhone Duo's outer screen. `PantrixScaffold` keeps a place for it
///   there, in that column.
/// - **Labels.** `labels` says which destinations write their name: every one in a horizontal bar (`.always`), none in
///   an upright one (`.never`). `.selected` writes the name of the destination the app is at alone; the others stand
///   with their icons, and no destination changes its place.
/// - **Destination without a label.** VoiceOver says its name, and a tooltip shows it while a pointer rests on it and
///   after a long press: above the destination along the bottom, at its start in an upright bar.
/// - **Keyboard.** With Full Keyboard Access every destination is a stop of its own. The focus goes from one to the
///   next and chooses nothing; the space bar does.
/// - **VoiceOver.** The bar is a tab bar, and a destination in it is read by its name, by what its badge says, and by
///   whether it is selected: "Inbox, 3 unread".
/// - **Automation.** The destinations of a bar that is given a `tagKey` are named inside it:
///   `NavigationBar_main.Item_inbox`.
enum NavigationBarSamples: DemoSamples {
    static let api = [
        "PantrixNavigationBar", "PantrixNavigationItem", "PantrixItemBadge", "PantrixNavigationIndicator",
        "PantrixNavigationBarStyle", "PantrixNavigationBarOrientation", "PantrixNavigationLabels",
        "PantrixNavigationColors"
    ]

    static let examples = [
        DemoExample("Three destinations") { NavigationBarThreeDestinationsSample() },
        DemoExample("Three destinations, with a count on one") { NavigationBarBadgeSample() },
        DemoExample("With a pill: five destinations, one that cannot be pressed") { NavigationBarPillSample() },
        DemoExample("By colour alone") { NavigationBarTintSample() },
        DemoExample("Style: other sizes and the label's type") { NavigationBarStylesSample() },
        DemoExample("The current destination in a role's colours") { NavigationBarRoleColorsSample() },
        DemoExample("In its own colours") { NavigationBarOwnColorsSample() },
        DemoExample("Behind the home indicator") { NavigationBarInsetsSample() },
        DemoExample("Upright bar") { NavigationBarUprightSample() },
        DemoExample("Only the name of the destination the app is at") { NavigationBarSelectedLabelSample() }
    ]
}

/// At its plainest: the list of destinations (`items`) and a binding to the key of the current one (`selected`), where
/// the bar writes the key of the destination that is pressed. The bar keeps nothing by itself; the screen holds where
/// the app is. The destinations share the bar's width.
///
/// Press a destination, then press the same one again: its key is written once more, and the binding here counts that.
/// The line above shows the count; a real app takes that destination back to its top.
private struct NavigationBarThreeDestinationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "files"
    @State private var timesPressedAgain = 0

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(key: "files", label: String(localized: "Files"), icon: .folder),
            PantrixNavigationItem(key: "search", label: String(localized: "Search"), icon: .search),
            PantrixNavigationItem(key: "profile", label: String(localized: "Profile"), icon: .person)
        ]
    }

    private var selected: Binding<String> {
        Binding {
            destination
        } set: { key in
            if key == destination { timesPressedAgain += 1 } else { destination = key }
        }
    }

    var body: some View {
        let name = destinations.first { $0.key == destination }?.label ?? ""
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(
                    String(
                        localized: """
                            Open destination: \(name). Times the same destination was pressed again: \
                            \(timesPressedAgain).
                            """
                    ),
                    color: theme.colors.textSecondary
                )
                .padding(theme.spacing.lg)
                PantrixNavigationBar(items: destinations, selected: selected, tagKey: "plain")
            }
        }
    }
}

/// The three destinations of a mail app. The badge on "Inbox" counts the unread:
/// `PantrixItemBadge(accessibilityLabel:count:)`. When the destination is opened the count goes to zero and the badge
/// goes away: with nothing left to count, `badge` is given nil. "Starred" has a `selectedIcon`: while it is selected,
/// that is drawn in place of the star. An app gives the icon's filled form there: here `.starFilled`.
///
/// The badge's `accessibilityLabel` is required and is read after the destination's name: "Inbox, 3 unread". A number
/// alone does not say what it counts; giving nil is a decision, made where the name says it already.
private struct NavigationBarBadgeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "starred"
    @State private var unread = 3

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(
                key: "starred",
                label: String(localized: "Starred"),
                icon: .star,
                selectedIcon: .starFilled
            ),
            PantrixNavigationItem(
                key: "inbox",
                label: String(localized: "Inbox"),
                icon: .inbox,
                badge: unread > 0
                    ? PantrixItemBadge(accessibilityLabel: String(localized: "\(unread) unread"), count: unread) : nil
            ),
            PantrixNavigationItem(key: "profile", label: String(localized: "Profile"), icon: .person)
        ]
    }

    private var openPage: String {
        switch destination {
        case "starred": String(localized: "Starred messages")
        case "inbox": String(localized: "Inbox: nothing left unread")
        default: String(localized: "Profile and settings")
        }
    }

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(openPage, color: theme.colors.textSecondary).padding(theme.spacing.lg)
                PantrixNavigationBar(items: destinations, selected: $destination, tagKey: "mail")
            }
        }
        .onChange(of: destination) { if destination == "inbox" { unread = 0 } }
    }
}

/// Five destinations: the most a bar takes. The current destination is marked by the pill behind its icon (`.pill`):
/// that is the preset, written out here. The press and the focus ring are drawn in the pill's room too, not over the
/// whole destination.
///
/// The badge on "Folders" is a dot (`count` was not given); the 128 on "Profile" is more than the largest number that
/// is written, and becomes "99+". "Calendar" cannot be pressed: `enabled: false`.
private struct NavigationBarPillSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                style: PantrixNavigationBarStyle(indicator: .pill),
                tagKey: "pill"
            )
        }
    }
}

extension [PantrixNavigationItem] {
    /// Five destinations: a dot, a count past the largest number that is written, and one that cannot be pressed.
    fileprivate static var fiveDestinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(key: "starred", label: String(localized: "Starred"), icon: .star),
            PantrixNavigationItem(
                key: "folders",
                label: String(localized: "Folders"),
                icon: .folder,
                badge: PantrixItemBadge(accessibilityLabel: String(localized: "New files"))
            ),
            PantrixNavigationItem(key: "search", label: String(localized: "Search"), icon: .search),
            PantrixNavigationItem(
                key: "calendar",
                label: String(localized: "Calendar"),
                icon: .calendar,
                enabled: false
            ),
            PantrixNavigationItem(
                key: "profile",
                label: String(localized: "Profile"),
                icon: .person,
                badge: PantrixItemBadge(accessibilityLabel: String(localized: "128 notifications"), count: 128)
            )
        ]
    }
}

/// The same bar with `PantrixNavigationIndicator.none`: no pill is drawn, the current destination's icon and label are
/// in the theme's `primary` colour, and the others in the secondary text colour. iOS's own tab bar marked its
/// destination this way up to iOS 18; the preset does not choose it, and whoever wants it gives a style.
///
/// The name is written with its type: a style's fields are optional, and a bare `.none` there is Swift's nil, which
/// changes nothing.
private struct NavigationBarTintSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                style: PantrixNavigationBarStyle(indicator: PantrixNavigationIndicator.none),
                tagKey: "tint"
            )
        }
    }
}

/// `style` changes the bar's sizes, `labelStyle` the type the labels are set in. The preset bar is 64 points tall. A
/// style can ask for a taller one with a larger pill, and for one as low as iOS's own tab bar was up to iOS 18: 49
/// points, with no pill.
///
/// The bar above is 80 points tall, with a pill of 64×32 points and a 24-point icon. The one below is 49 points tall,
/// has no pill, has its labels set in `caption` and less room between an icon and its label (`labelGap: 2`). Only the
/// fields that are given change. A destination is never lower than the 44 points a finger needs.
private struct NavigationBarStylesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                style: PantrixNavigationBarStyle(
                    height: 80,
                    indicatorWidth: 64,
                    indicatorHeight: 32,
                    iconSize: .extraLarge
                ),
                tagKey: "tall"
            )
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                labelStyle: theme.typography.caption,
                style: PantrixNavigationBarStyle(
                    height: 49,
                    labelGap: 2,
                    indicator: PantrixNavigationIndicator.none
                ),
                tagKey: "low"
            )
        }
    }
}

/// Only the current destination's colour has changed; the rest is the theme's. `selectedContainer` paints the pill;
/// given one of the theme's role colours, the colour of the icon on it comes from that role too, unless
/// `selectedContent` is given as well. `selectedTint` is the colour that marks the destination in a style that draws no
/// pill.
///
/// Each has its own place: giving the one changes nothing where the other is drawn. The same `colors` were given to two
/// bars, one with a pill and one without.
private struct NavigationBarRoleColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        let success = theme.colors.success
        let colors = PantrixNavigationColors(selectedContainer: success.container, selectedTint: success.color)
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                colors: colors,
                tagKey: "role"
            )
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                style: PantrixNavigationBarStyle(indicator: PantrixNavigationIndicator.none),
                colors: colors,
                tagKey: "role_tint"
            )
        }
    }
}

/// A bar in a colour the theme does not have: the app's own purple. The theme cannot know what reads on this fill; with
/// the fill (`container`), the colour on it (`content`) is given too. The other destinations are written in that
/// colour, the one that cannot be pressed in a share of it, and the line along the top comes from it as well.
///
/// The pill and the icon on it were given too (`selectedContainer`, `selectedContent`). A style that draws no pill does
/// not use them: the current destination is in the bar's text colour, and the others in a share of it.
private struct NavigationBarOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "folders"

    var body: some View {
        let own = theme.ownColor
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                colors: PantrixNavigationColors(
                    container: own.color,
                    content: own.onColor,
                    selectedContainer: own.container,
                    selectedContent: own.onContainer
                ),
                tagKey: "own"
            )
        }
    }
}

/// The bar keeps its destinations in the safe area, and its fill runs on behind what the system takes along the bottom
/// edge. On a real screen the bar is the `navigation` or the `bottomBar` of a `PantrixScaffold`, and the home indicator
/// lies over its fill. That is how this app's own bar stands.
///
/// There is no scaffold here: `.safeAreaPadding(.bottom, 24)` takes 24 points in its place, and the line in them stands
/// in for the home indicator. The destinations stay above the line, and the bar's fill goes down under it.
private struct NavigationBarInsetsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(items: .fiveDestinations, selected: $destination, tagKey: "insets")
                .safeAreaPadding(.bottom, 24)
                // The home indicator: over the bar's fill, under the destinations.
                .overlay(alignment: .bottom) {
                    Capsule()
                        .fill(theme.colors.textSecondary)
                        .frame(width: 120, height: 4)
                        .padding(.bottom, 10)
                }
        }
    }
}

/// The bar stands upright: the destinations one above another, in a capsule of the bar's fill with a thin line around
/// it. On the iPhone Duo's outer screen the system keeps a column for such bars; `PantrixScaffold` puts the navigation
/// in that column and tells it `PantrixScaffoldNavigationPlacement.verticalBar` (the "Scaffold" page has an example).
///
/// The first one has its icons alone, as UIKit's tabs in that column: rest a pointer on a destination or press it long,
/// and its name is shown in a tooltip at its start; VoiceOver says the name too. The second writes the names as well,
/// with `labels: .always`, and is as wide as the longest of them. The two share one state: a press on a destination in
/// one marks it in the other too.
private struct NavigationBarUprightSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.xxl) {
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                orientation: .vertical,
                tagKey: "upright_icons"
            )
            PantrixNavigationBar(
                items: .fiveDestinations,
                selected: $destination,
                orientation: .vertical,
                labels: .always,
                tagKey: "upright_labels"
            )
        }
    }
}

/// `labels: .selected` writes the name of the destination the app is at alone: its icon moves up and the name comes in
/// under it. The others stand with their icons; no destination grows or shrinks. Rest a pointer on one whose name is
/// not written, or press it long: a tooltip shows the name, and VoiceOver says it.
///
/// The icon of the destination the app is at is filled: `selectedIcon` was given the library's filled icons, such as
/// `.homeFilled`.
private struct NavigationBarSelectedLabelSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "home"

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(
                key: "home",
                label: String(localized: "Home"),
                icon: .home,
                selectedIcon: .homeFilled
            ),
            PantrixNavigationItem(
                key: "all",
                label: String(localized: "All"),
                icon: .grid,
                selectedIcon: .gridFilled
            ),
            PantrixNavigationItem(
                key: "alerts",
                label: String(localized: "Alerts"),
                icon: .bell,
                selectedIcon: .bellFilled
            ),
            PantrixNavigationItem(
                key: "profile",
                label: String(localized: "Profile"),
                icon: .person,
                selectedIcon: .personFilled
            )
        ]
    }

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixNavigationBar(
                items: destinations,
                selected: $destination,
                labels: .selected,
                tagKey: "selected_label"
            )
        }
    }
}
