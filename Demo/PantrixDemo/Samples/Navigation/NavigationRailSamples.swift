import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's top-level destinations down the start edge of a wide window, one under another: the navigation bar's place
/// on an iPad and on an open folding iPhone. The rail takes a bar's destinations and its colours: a screen that shows
/// the bar in a narrow window and the rail in a wide one gives both the same list.
///
/// Here the rails stand inside the page, in a bordered frame of a set height. On a real screen the rail is the
/// navigation of a `PantrixScaffold`: it is as tall as the window, and its fill runs on behind the system's bars.
///
/// - **The same destinations as a bar.** `items` is a list of `PantrixNavigationItem`: the icon, the label, the badge,
///   another icon while selected and a destination that cannot be pressed are as in a bar. A rail takes three to seven
///   destinations.
/// - **The state is the screen's.** `selected` is a binding to the key of the current destination, and the rail writes
///   there that of the one that is pressed; a press on the current destination writes its key once more. Where the
///   binding may hold nil and does, no destination is marked.
/// - **Header.** `header` stands over the destinations, in the middle of the rail: a button that opens the menu, or the
///   screen's main action.
/// - **Footer.** `footer` stands at the rail's bottom: what is no destination of the app's, its settings or the person
///   who is signed in.
/// - **Alignment.** `alignment` says whether the destinations stand at the top, in the middle or at the bottom of the
///   room between the header and the footer.
/// - **Labels.** `labels: .selected` writes the name of the destination the app is at alone, `.never` none.
/// - **Keyboard.** With Full Keyboard Access every destination is a stop of its own. The focus goes from one to the
///   next and chooses nothing; the space bar does.
/// - **Destinations that scroll.** Where the destinations are taller than the rail they scroll inside it; the header
///   and the footer stay.
/// - **Height.** The rail is as tall as the room it is given, and that room has to have an end: a scaffold has one;
///   inside a page that scrolls the rail takes a frame of a set height.
/// - **A pill, or colour alone.** The current destination is marked by the pill behind its icon; by its colour alone
///   where the `indicator` of `PantrixNavigationRailStyle` is `PantrixNavigationIndicator.none`. With
///   `indicatorHoldsLabel` the pill goes round the icon and the label.
/// - **Size.** 80 points wide, with a hairline along its end edge; the destinations are 56 points tall and 4 points
///   apart. `style` changes the sizes, `labelStyle` the label's type.
/// - **Colours.** `PantrixNavigationColors` is the same type as the bar's: one set of colours paints both components.
/// - **Safe area.** The header, the destinations and the footer stay in the safe area and the fill runs on behind it:
///   there is nothing to give the rail for the status bar or the home indicator.
/// - **VoiceOver and right to left.** The rail is a tab bar, and a destination in it is read by its name, by what its
///   badge says, and by whether it is selected. In languages read from right to left a scaffold puts the rail at the
///   right edge, and its line is then at its left.
enum NavigationRailSamples: DemoSamples {
    static let api = [
        "PantrixNavigationRail", "PantrixNavigationItem", "PantrixItemBadge", "PantrixNavigationIndicator",
        "PantrixNavigationRailStyle", "PantrixNavigationLabels", "PantrixNavigationColors"
    ]

    static let examples = [
        DemoExample("Three destinations") { NavigationRailThreeDestinationsSample() },
        DemoExample("Three destinations under a menu button") { NavigationRailHeaderSample() },
        DemoExample("Destinations in the middle, and a footer") { NavigationRailFooterSample() },
        DemoExample("The destinations scroll in a short rail") { NavigationRailScrollsSample() },
        DemoExample("By colour alone") { NavigationRailTintSample() },
        DemoExample("Style: width, gaps and the label's type") { NavigationRailStylesSample() },
        DemoExample("The pill goes round the label too") { NavigationRailRoundLabelSample() },
        DemoExample("On a role's fill, with its header") { NavigationRailOnARoleSample() },
        DemoExample("In its own colours") { NavigationRailOwnColorsSample() },
        DemoExample("Behind the status bar") { NavigationRailInsetsSample() }
    ]
}

/// At its plainest: the list of destinations (`items`) and a binding to the key of the current one (`selected`), where
/// the rail writes the key of the destination that is pressed. The destinations stand one under another from the top;
/// each is as wide as the rail, so a press beside the icon is a press on the destination too.
///
/// The rail is as tall as the frame, 240 points: in a place that has no height of its own, inside a page that scrolls,
/// it has to be given one.
private struct NavigationRailThreeDestinationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "files"

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(key: "files", label: String(localized: "Files"), icon: .folder),
            PantrixNavigationItem(key: "search", label: String(localized: "Search"), icon: .search),
            PantrixNavigationItem(key: "profile", label: String(localized: "Profile"), icon: .person)
        ]
    }

    var body: some View {
        let name = destinations.first { $0.key == destination }?.label ?? ""
        RailFrame(height: 240) {
            PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "plain")
            PantrixText(String(localized: "Open destination: \(name)"), color: theme.colors.textSecondary)
                .padding(theme.spacing.lg)
        }
    }
}

/// A rail and the page beside it, in a bordered frame of a set height: the rail is as tall as the frame.
private struct RailFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    let height: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            HStack(alignment: .top, spacing: 0) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: height)
    }
}

/// `header` stands over the destinations, in the middle of the rail: here, a button that opens the menu. Press it and
/// the area beside the rail counts.
///
/// The destinations are a mail app's. The badge on "Inbox" counts the unread: when the destination is opened the count
/// goes to zero and the badge goes away. VoiceOver reads the badge after the destination's name: "Inbox, 3 unread".
private struct NavigationRailHeaderSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "starred"
    @State private var unread = 3
    @State private var timesOpened = 0

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(key: "starred", label: String(localized: "Starred"), icon: .star),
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
        RailFrame(height: 440) {
            PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "mail") {
                PantrixIconButton(.menu, accessibilityLabel: String(localized: "Open menu"), tagKey: "rail_menu") {
                    timesOpened += 1
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(openPage, color: theme.colors.textSecondary)
                if timesOpened > 0 {
                    PantrixText(
                        String(localized: "Times the menu was opened: \(timesOpened)"),
                        color: theme.colors.textSecondary
                    )
                }
            }
            .padding(theme.spacing.lg)
        }
        .onChange(of: destination) { if destination == "inbox" { unread = 0 } }
    }
}

/// `footer` stands at the rail's bottom: here the person who is signed in. `alignment` puts the destinations in the
/// middle of the room between, or at its bottom, near the thumb of someone who holds an iPad in two hands. Change their
/// place with the buttons above; the header and the footer stay.
///
/// With `labels: .selected` only the destination the app is at has its name written. Rest a pointer on another, or
/// press it long: its name is shown in a tooltip beside the rail.
private struct NavigationRailFooterSample: View {
    @State private var destination = "home"
    @State private var place = RailPlace.center

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(
                key: "home",
                label: String(localized: "Home"),
                icon: .home,
                selectedIcon: .homeFilled
            ),
            PantrixNavigationItem(
                key: "alerts",
                label: String(localized: "Alerts"),
                icon: .bell,
                selectedIcon: .bellFilled
            ),
            PantrixNavigationItem(
                key: "files",
                label: String(localized: "Files"),
                icon: .folder,
                selectedIcon: .folderFilled
            )
        ]
    }

    var body: some View {
        PantrixSegmentButton(
            options: RailPlace.allCases.map {
                PantrixSegmentOption(value: $0, label: $0.name, tagKey: $0.rawValue)
            },
            selected: $place,
            accessibilityLabel: String(localized: "Where the destinations stand"),
            tagKey: "rail_alignment"
        )
        RailFrame(height: 440) {
            PantrixNavigationRail(
                items: destinations,
                selected: $destination,
                alignment: place.alignment,
                labels: .selected,
                tagKey: "footer",
                footer: { PantrixAvatar(accessibilityLabel: "Ada Yılmaz", initials: "Ada Yılmaz") }
            )
        }
    }
}

/// Where a rail's destinations stand: the choices of the buttons.
private enum RailPlace: String, CaseIterable {
    case top, center, bottom

    var name: String {
        switch self {
        case .top: String(localized: "Top")
        case .center: String(localized: "Middle")
        case .bottom: String(localized: "Bottom")
        }
    }

    var alignment: VerticalAlignment {
        switch self {
        case .top: .top
        case .center: .center
        case .bottom: .bottom
        }
    }
}

/// Seven destinations in a rail of 220 points: the most a rail takes, in a place too short to show them all. The
/// destinations scroll by themselves; the button in the header does not scroll, it stays where it is. Scroll the rail
/// up: it goes down as far as "About".
///
/// The badge on "Starred" writes its count short with `compact: true`, by the thousand, in the theme's language:
/// "18.4K", "18,4 B" in Turkish. The badge on "Folders" is a dot, the 128 on "Profile" becomes "99+", the badge on
/// "Inbox" writes 142 in full with `maxCount: 999`, and "Calendar" cannot be pressed.
private struct NavigationRailScrollsSample: View {
    @State private var destination = "search"

    var body: some View {
        RailFrame(height: 220) {
            PantrixNavigationRail(items: .sevenDestinations, selected: $destination, tagKey: "short") {
                PantrixIconButton(.menu, accessibilityLabel: String(localized: "Open menu"), tagKey: "short_menu") {}
            }
        }
    }
}

extension [PantrixNavigationItem] {
    /// Seven destinations: a count written short, a dot, a count past the largest number that is written, a count whose
    /// limit was raised, and one that cannot be pressed.
    fileprivate static var sevenDestinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(
                key: "starred",
                label: String(localized: "Starred"),
                icon: .star,
                badge: PantrixItemBadge(
                    accessibilityLabel: String(localized: "18,400 starred messages"),
                    count: 18_400,
                    tone: .neutral,
                    compact: true
                )
            ),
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
            ),
            PantrixNavigationItem(
                key: "inbox",
                label: String(localized: "Inbox"),
                icon: .inbox,
                badge: PantrixItemBadge(
                    accessibilityLabel: String(localized: "142 unread"),
                    count: 142,
                    tone: .info,
                    maxCount: 999
                )
            ),
            PantrixNavigationItem(key: "info", label: String(localized: "About"), icon: .info)
        ]
    }
}

/// With `PantrixNavigationIndicator.none` no pill is drawn: the current destination's icon and label are in the theme's
/// `primary` colour, and the others in the secondary text colour. The press and the focus ring are still drawn in the
/// pill's room.
///
/// The frame is 440 points tall: the seven destinations fit at their preset sizes and the rail does not scroll.
private struct NavigationRailTintSample: View {
    @State private var destination = "search"

    var body: some View {
        RailFrame(height: 440) {
            PantrixNavigationRail(
                items: .sevenDestinations,
                selected: $destination,
                // With its type: a bare `.none` is the nil of an optional field.
                style: PantrixNavigationRailStyle(indicator: PantrixNavigationIndicator.none),
                tagKey: "tint"
            )
        }
    }
}

/// `style` changes the rail's sizes, `labelStyle` the type the labels are set in; only the fields that are given
/// change. The first rail is the preset: 80 points wide, its destinations 56 points tall and 4 points apart. The second
/// is 96 points wide, its destinations 64 points tall and 12 points apart, 16 points in from the top and the bottom;
/// its labels are set in `caption`.
///
/// The second rail has no line along its end edge either: `divider: false`.
private struct NavigationRailStylesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        let destinations = Array([PantrixNavigationItem].sevenDestinations.prefix(4))
        RailFrame(height: 340) {
            PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "usual")
            PantrixNavigationRail(
                items: destinations,
                selected: $destination,
                labelStyle: theme.typography.caption,
                style: PantrixNavigationRailStyle(
                    width: 96,
                    itemMinHeight: 64,
                    itemSpacing: 12,
                    verticalPadding: 16,
                    divider: false
                ),
                tagKey: "wide"
            )
        }
    }
}

/// `indicatorHoldsLabel: true` draws the pill round the icon and the label, at least as large as `indicatorWidth` and
/// `indicatorHeight` say: here 72 by 60 points, with the theme's large corners (`indicatorShape`). A label that needs
/// more room makes it wider.
///
/// The label is on the pill now, so it is in the colour of the icon there: `selectedContent`, the primary role's
/// `onContainer` unless given.
private struct NavigationRailRoundLabelSample: View {
    @State private var destination = "search"

    var body: some View {
        RailFrame(height: 340) {
            PantrixNavigationRail(
                items: Array([PantrixNavigationItem].sevenDestinations.prefix(4)),
                selected: $destination,
                style: PantrixNavigationRailStyle(
                    width: 84,
                    indicatorWidth: 72,
                    indicatorHeight: 60,
                    itemMinHeight: 60,
                    itemSpacing: 6,
                    indicatorShape: .large,
                    indicatorHoldsLabel: true
                ),
                tagKey: "round_label"
            )
        }
    }
}

/// Where `container` is one of the theme's role colours, the theme knows what reads on it: `content` was not given, and
/// the destinations were written in the colour the theme pairs with the role's. The destination that cannot be pressed
/// is written in a share of that colour, and the line along the edge comes from it too.
///
/// The icon and the text in the header name no colour either: on the theme's own fill they would be in their own
/// default colours, and here they are in the colour that is written on the rail.
private struct NavigationRailOnARoleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        RailFrame(height: 340) {
            PantrixNavigationRail(
                items: Array([PantrixNavigationItem].sevenDestinations.prefix(4)),
                selected: $destination,
                colors: PantrixNavigationColors(container: theme.colors.primary.color),
                tagKey: "role"
            ) {
                VStack(spacing: 0) {
                    PantrixIcon(.star)
                    PantrixText("Acme", style: theme.typography.footnote)
                }
            }
        }
    }
}

/// A rail in a colour the theme does not have: the app's own purple. The fill (`container`) and the colour that reads
/// on it (`content`) are given together; the other destinations, the one that cannot be pressed and the line along the
/// edge come from that colour. The pill and the icon on it were given too (`selectedContainer`, `selectedContent`).
///
/// The same `PantrixNavigationColors` can be given to a `PantrixNavigationBar` too: the bar and the rail are painted
/// with one set of colours.
private struct NavigationRailOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        let own = theme.ownColor
        RailFrame(height: 440) {
            PantrixNavigationRail(
                items: .sevenDestinations,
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

/// The rail keeps its header, its destinations and its footer in the safe area, and its fill runs on behind what the
/// system takes at its top, its bottom and its start edge. On a real screen the rail is the `navigation` or the
/// `sideBar` of a `PantrixScaffold`, and the status bar lies over its fill.
///
/// There is no scaffold here: `.safeAreaPadding(.top, 24)` takes 24 points in its place, and the strip in them stands
/// in for the status bar. The rail's fill goes on behind the strip, and the menu button starts under it.
private struct NavigationRailInsetsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "search"

    var body: some View {
        RailFrame(height: 340) {
            PantrixNavigationRail(
                items: Array([PantrixNavigationItem].sevenDestinations.prefix(4)),
                selected: $destination,
                tagKey: "insets"
            ) {
                PantrixIconButton(.menu, accessibilityLabel: String(localized: "Open menu"), tagKey: "menu") {}
            }
            .safeAreaPadding(.top, 24)
        }
        // The status bar: a strip over the rail's fill.
        .overlay(alignment: .top) { theme.colors.textSecondary.opacity(0.16).frame(height: 24) }
        .clipShape(theme.shapes.md)
    }
}
