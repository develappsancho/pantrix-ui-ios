import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The bar at the top of a screen: the screen's name, with a navigation icon at its start and actions at its end.
///
/// The bar is as wide as what holds it and as tall as its style says; it is taller only where what it holds needs it,
/// as a title set larger does. On a screen it usually stands in the `topBar` slot of `PantrixScaffold`. The bars on
/// this page do not stand at the top edge of a screen, so each is inside a surface with a border: that is how their
/// bounds show.
///
/// - **Title and subtitle.** The title is the screen's name, on one line; `subtitle` is written under it, smaller: a
///   count, a state. Either is cut short when it does not fit the room between the navigation icon and the actions, and
///   does not run under them. Their text styles are given with `titleStyle` and `subtitleStyle`; unless given, they are
///   the theme's `title` and `footnote` styles.
/// - **Where the title stands.** In the exact middle of the bar while it fits there; when it does not, it moves away
///   from the wider side. `PantrixTopBarStyle(titleAlignment: .start)` puts it at the start. The bar is 54 points tall.
/// - **Navigation icon and actions.** `navigationIcon` stands before the title: a back button, or a button that opens a
///   menu. `actions` is a row after the title: icon buttons for what the screen can do, the most used first.
/// - **Back button.** `PantrixBackButton` draws iOS's chevron, or an arrow where the bar's style says so; both turn
///   round in a right-to-left layout. VoiceOver calls it "Back" in the theme's language.
/// - **Line over scrolled content.** While `scrolled` is true a line is drawn along the bar's bottom edge. The line is
///   inside the bar's height; nothing moves as it comes and goes.
/// - **Collapsing title.** A bar given a `state` writes its title large while it is open, in a band under the row; as
///   the content scrolls up the band closes and the title comes into the row. The content hands the bar its scroll with
///   `topBarScroll(_:)`.
/// - **In the title's place.** The bar takes a `title` slot in place of words too: a logo, a search, a picker stands
///   where the title does; the bar keeps its height and its line.
/// - **Safe area.** The bar keeps clear of the safe area at its edges: of the status bar and a cutout. Its fill runs
///   behind them.
/// - **Colour.** The bar is the theme's `surface`, with the title in `textPrimary` and the subtitle in `textSecondary`.
///   `PantrixTopBarColors` gives the fill, the colour of the content and the line; on a bar with a fill, all of it is
///   written in one colour.
/// - **Reading order.** VoiceOver goes through the bar in the order it reads: the navigation icon, the title and the
///   subtitle under it, the actions. The title is a heading for VoiceOver.
/// - **Automation.** With a `tagKey` the bar is tagged `TopBar_<tagKey>`. The back button is an icon button: it carries
///   the tag `IconButton_<tagKey>`, and its press is reported as an icon button's.
enum TopBarSamples: DemoSamples {
    static let api = [
        "PantrixTopBar", "PantrixBackButton", "PantrixTopBarState", "View.topBarScroll", "PantrixTopBarTitleAlignment",
        "PantrixBackButtonIcon", "PantrixTopBarStyle", "PantrixTopBarColors", "EnvironmentValues.pantrixBarUpright"
    ]

    static let examples = [
        DemoExample("Title only") { TopBarPlainSample() },
        DemoExample("Back button, actions and content scrolling under the bar") { TopBarConversationSample() },
        DemoExample("Subtitle") { TopBarSubtitleSample() },
        DemoExample("Title and subtitle in text styles of their own") { TopBarOwnTypeSample() },
        DemoExample("A title that does not fit is cut short") { TopBarLongTitleSample() },
        DemoExample("Where the title stands: at the start and in the middle") { TopBarTitlePlacesSample() },
        DemoExample("The back button's icon") { TopBarBackIconsSample() },
        DemoExample("With nowhere to go back to") { TopBarBackDisabledSample() },
        DemoExample("A large title that collapses as the list scrolls") { TopBarCollapsingSample() },
        DemoExample("The room the bar keeps clear") { TopBarInsetsSample() },
        DemoExample("In its own colours") { TopBarOwnColorsSample() },
        DemoExample("Its own content in the title's place") { TopBarOwnTitleSample() }
    ]
}

/// The least there is to write: the title alone. It stands in the middle of the bar, as in a navigation bar of iOS; a
/// title that is put at the start begins at the bar's own inset where there is no navigation icon before it.
private struct TopBarPlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(String(localized: "Inbox"), tagKey: "plain")
        }
    }
}

/// A conversation screen: a back button, two actions and a list that scrolls under the bar. `navigationIcon`, the
/// closure after the title, puts a `PantrixBackButton` before it; the subtitle says how many times the back button has
/// been pressed. `actions` puts two icon buttons after the title: drawn as they are, in the brand's colour.
///
/// Scroll the list: as soon as it leaves its top, a line appears along the bar's bottom edge (`scrolled`), and it stays
/// for as long as the list can scroll back. The line is inside the bar's height; nothing moves as it comes and goes.
private struct TopBarConversationSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var presses = 0
    @State private var isScrolled = false

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(spacing: 0) {
                PantrixTopBar(
                    String(localized: "Conversation"),
                    subtitle: presses == 0 ? nil : String(localized: "Back presses: \(presses)"),
                    scrolled: isScrolled,
                    tagKey: "conversation"
                ) {
                    PantrixBackButton(tagKey: "back") { presses += 1 }
                } actions: {
                    PantrixIconButton(.search, accessibilityLabel: String(localized: "Search"), tagKey: "search") {}
                    PantrixIconButton(.moreHorizontal, accessibilityLabel: String(localized: "More"), tagKey: "more") {}
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        ForEach(1..<13) { PantrixText(String(localized: "Message \($0)")) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.lg)
                }
                .onScrollGeometryChange(for: Bool.self) {
                    $0.contentOffset.y + $0.contentInsets.top > 0
                } action: { _, now in
                    isScrolled = now
                }
            }
            .frame(height: 220)
        }
    }
}

/// `subtitle` puts a line of smaller text under the title: a count, a state. The navigation icon here is not a back
/// button but an icon button that opens a menu.
private struct TopBarSubtitleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(String(localized: "Projects"), subtitle: String(localized: "12 open"), tagKey: "subtitle") {
                PantrixIconButton(.menu, accessibilityLabel: String(localized: "Open menu"), tagKey: "menu") {}
            }
        }
    }
}

/// The title and the subtitle can each be given a text style: `titleStyle` and `subtitleStyle`. Unless given, they are
/// the theme's `title` and `footnote` styles; here `callout` and `caption` are given. Where the style has no colour of
/// its own, the text stays in the bar's colour. A larger style makes the bar as tall as its line needs.
private struct TopBarOwnTypeSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Projects"),
                subtitle: String(localized: "12 open"),
                titleStyle: theme.typography.callout,
                subtitleStyle: theme.typography.caption,
                tagKey: "own_type"
            ) {
                PantrixIconButton(.menu, accessibilityLabel: String(localized: "Open menu"), tagKey: "type_menu") {}
            }
        }
    }
}

/// The title does not run under the navigation icon or the actions: a title too long for the room left between them is
/// cut short. The bar here is at most 360 points wide; the title does not fit between the back button and the star, and
/// its end is cut off.
private struct TopBarLongTitleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Third-quarter reports, as they were sent to the board of directors"),
                tagKey: "long"
            ) {
                PantrixBackButton(tagKey: "long_back") {}
            } actions: {
                PantrixIconButton(
                    .star,
                    accessibilityLabel: String(localized: "Add to favourites"),
                    tagKey: "favourite"
                ) {}
            }
        }
        .frame(maxWidth: 360)
    }
}

/// Where the title stands is the style's: `PantrixTopBarStyle(titleAlignment:)`. It is in the middle of the bar unless
/// told, as in iOS; an app can put it at the start in every bar with its theme's style. Here the same bar is drawn
/// twice, with its title at the start and in the middle.
///
/// A title in the middle is in the middle of the bar whatever stands beside it: the back button does not push it aside.
private struct TopBarTitlePlacesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Settings"),
                style: PantrixTopBarStyle(titleAlignment: .start),
                tagKey: "start"
            ) {
                PantrixBackButton(tagKey: "start_back") {}
            }
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Settings"),
                style: PantrixTopBarStyle(titleAlignment: .center),
                tagKey: "center"
            ) {
                PantrixBackButton(tagKey: "center_back") {}
            }
        }
    }
}

/// `PantrixBackButton` takes the icon it draws from the bar's style: `PantrixTopBarStyle(backIcon:)`. Unless told it is
/// iOS's own, a chevron. Here each of the two bars is given an icon with `style`; a back button in a bar's
/// `navigationIcon` uses the style that bar was given.
///
/// Both turn round in a right-to-left layout: flip the reading direction from the "Typeface and direction" menu in the
/// app's top bar and look.
private struct TopBarBackIconsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Arrow"),
                style: PantrixTopBarStyle(backIcon: .arrow),
                tagKey: "arrow"
            ) {
                PantrixBackButton(tagKey: "arrow_back") {}
            }
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Chevron"),
                style: PantrixTopBarStyle(backIcon: .chevron),
                tagKey: "chevron"
            ) {
                PantrixBackButton(tagKey: "chevron_back") {}
            }
        }
    }
}

/// On the first screen of a flow there is nowhere to go back to: the `PantrixBackButton` is given `.disabled(true)` and
/// cannot be pressed. Move on with the button at the end: the back button is enabled from the second step on.
private struct TopBarBackDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var step = 0

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(String(localized: "Step \(step + 1) / 3"), tagKey: "steps") {
                PantrixBackButton(tagKey: "step_back") { step -= 1 }
                    .disabled(step == 0)
            } actions: {
                PantrixIconButton(
                    .arrowForward,
                    accessibilityLabel: String(localized: "Next step"),
                    tagKey: "step_next"
                ) {
                    step += 1
                }
                .disabled(step == 2)
            }
        }
    }
}

/// A collapsing title: the state is the app's, a `PantrixTopBarState` kept in `@State`; the list hands its scroll to
/// the bar with `topBarScroll(_:)`. While the bar is open the title is written large in a band under the row: in the
/// theme's `headline`, or in what `expandedTitleStyle` gives, bold here. The large title stands at the bar's start; the
/// title in the row stands where the style has it, in the middle. VoiceOver hears the one that is seen, as a heading.
///
/// Scroll the list up: the band closes along with it and the title comes into the row; from then on the list alone
/// scrolls, and the line appears under the bar. The bar opens again only once the list is back at its top. Left between
/// its two heights by a finger, it goes on to the nearer.
///
/// The bar and the list are inside a `PantrixScaffold`, as they would be in an app: the list fills the whole scaffold,
/// and the room of the bar and of its band is kept above its first line. The button below takes the list back to its
/// top and opens the bar by setting `collapsedFraction` to zero.
private struct TopBarCollapsingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var bar = PantrixTopBarState()
    @State private var position = ScrollPosition(edge: .top)

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixScaffold(containerColor: theme.colors.surface) {
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        ForEach(1..<25) { PantrixText(String(localized: "Conversation \($0)")) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.lg)
                }
                .scrollPosition($position)
                .topBarScroll(bar)
            } topBar: {
                PantrixTopBar(
                    String(localized: "Inbox"),
                    subtitle: String(localized: "3 unread"),
                    scrolled: bar.collapsedFraction == 1,
                    state: bar,
                    expandedTitleStyle: theme.typography.headline.merged(with: PantrixTextStyle(weight: .bold)),
                    tagKey: "collapsing"
                ) {
                    PantrixBackButton(tagKey: "collapsing_back") {}
                } actions: {
                    PantrixIconButton(
                        .search,
                        accessibilityLabel: String(localized: "Search"),
                        tagKey: "collapsing_search"
                    ) {}
                }
            }
            .frame(height: 320)
        }
        PantrixButton(
            String(localized: "Back to top and open the bar"),
            variant: .outline,
            size: .small,
            tagKey: "collapsing_to_top"
        ) {
            position.scrollTo(edge: .top)
            bar.collapsedFraction = 0
        }
    }
}

/// The bar has no parameter for the room it keeps clear at its edges: it stays inside the safe area, and its fill runs
/// behind the status bar and a cutout. In a `PantrixScaffold` that is the screen's own; here a room of 28 points is
/// given by hand with SwiftUI's `safeAreaPadding(.top, 28)`. The title and the back button stay below it: the bar is as
/// tall as its style's height plus that room.
private struct TopBarInsetsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Settings"),
                colors: PantrixTopBarColors(container: theme.colors.primary.container),
                tagKey: "insets"
            ) {
                PantrixBackButton(tagKey: "insets_back") {}
            }
            .safeAreaPadding(.top, 28)
        }
    }
}

/// `colors` gives the bar colours of its own in place of the theme's. The first bar's fill is the colour of one of the
/// theme's roles, and that alone is given: the theme pairs the colour of the title, the subtitle and the back button
/// with it.
///
/// The second bar is in a colour the theme does not have, the app's own purple: the colour that reads on it is given
/// with `content`. The title, the subtitle, the back button and the icon button all take it; an icon button given
/// `colors` of its own keeps those.
private struct TopBarOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Inbox"),
                subtitle: String(localized: "Only the fill is given"),
                colors: PantrixTopBarColors(container: theme.colors.primary.color),
                tagKey: "role"
            ) {
                PantrixBackButton(tagKey: "role_back") {}
            }
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(
                String(localized: "Inbox"),
                subtitle: String(localized: "3 unread"),
                colors: PantrixTopBarColors(container: own.color, content: own.onColor),
                tagKey: "own"
            ) {
                PantrixBackButton(tagKey: "own_back") {}
            } actions: {
                PantrixIconButton(.search, accessibilityLabel: String(localized: "Search"), tagKey: "own_search") {}
            }
        }
    }
}

/// The app's own content in the title's place: a logo, a search that opens a command palette, or a workspace picker.
/// `title` takes a slot in place of words; the content stands where the title stands, between the navigation icon and
/// the actions, and the bar keeps its height and its line. Content that gives no colour of its own takes the title's.
/// The content says itself to VoiceOver: here the icon is decoration, and the name is the words beside it.
private struct TopBarOwnTitleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixTopBar(scrolled: true, tagKey: "brand") {
                HStack(spacing: theme.spacing.sm) {
                    PantrixIcon(.star)
                    PantrixText(
                        "Pantrix",
                        style: theme.typography.title.merged(with: PantrixTextStyle(weight: .bold)),
                        role: .heading(level: 1)
                    )
                }
            } actions: {
                PantrixIconButton(.search, accessibilityLabel: String(localized: "Search"), tagKey: "brand_search") {}
            }
        }
    }
}
