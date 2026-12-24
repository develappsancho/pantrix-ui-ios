import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The layout of a screen: a top bar, a bottom bar and a side bar around the content, and the app's snackbars over the
/// content. The bars are part of the content's safe area, as the status bar and the home indicator are: what scrolls
/// passes under them, and what does not stands between them.
///
/// It fills the room it is given, usually the window: a scrolling parent has no height to give it. That is why each
/// example on this page is in a frame of a given height. The app's own shell is a real use too: its navigation is a
/// bottom bar in a narrow window and a side menu in a wide one.
///
/// - **Three bars.** `topBar`, `bottomBar` and `sideBar`. The side bar runs the scaffold's full height along the
///   leading edge, on the right in a right-to-left layout; the top and the bottom bar span the remaining width.
/// - **The content's room.** The content reaches under the bars, and what they take of it is safe area: a `ScrollView`
///   or a `List` begins below the top bar, scrolls beneath both and ends above the bottom bar. No padding is passed on
///   by hand. The pages of a `NavigationStack` in the scaffold are given that room too.
/// - **The window's safe area.** The scaffold reads it itself. The fill of a bar reaches behind the status bar, the
///   home indicator or whatever else is at its edge, and what the bar holds stays in the safe area.
/// - **Keyboard.** The keyboard comes over the bottom bar, and the content ends at whichever of the two is higher. A
///   screen with text fields adds nothing for it.
/// - **Focus.** In a list that scrolls beneath a bar, what takes the focus is brought into the safe area, and the bars
///   are part of that: the focus stays between them.
/// - **Adaptive navigation.** The second initializer, the one that takes `navigation`, moves the navigation according
///   to the scaffold's own width: along the bottom edge while it is narrower than 600 points, and along the leading
///   edge from that width on. The threshold is changed with `PantrixScaffoldStyle`.
/// - **A foldable on a table.** On a device held half open with its fold lying across, the navigation stays at the
///   bottom whatever the width.
/// - **The system's vertical bar.** On the iPhone Duo's outer screen the system keeps a column along one side for bars
///   that stand upright, with the status bar at its top. A scaffold that reaches that column puts the navigation at the
///   column's bottom (`PantrixScaffoldNavigationPlacement.verticalBar`): an upright `PantrixNavigationBar` is drawn
///   there. A `PantrixTopBar` inside it hands its back button and its actions to the column's top too, under the status
///   bar, and its title stays where it is. It does so only in a window that stands upright and has no fold: on the
///   inner screen and on its side the status bar stays alone in the column, and the navigation and the buttons are
///   where they always are. Of two scaffolds one inside the other, the outer one holds the column.
/// - **Snackbars.** A scaffold given `snackbars` shows them over the content, between the bars, and provides them to
///   everything inside it as `pantrixSnackbars` in the environment.
/// - **Colour.** `containerColor` is drawn behind everything, the status bar and the home indicator included. On the
///   theme's own grounds the scaffold provides no content colour; on a role's fill it provides the colour paired with
///   that fill.
/// - **Order.** VoiceOver goes from the side bar to the top bar, the buttons in the vertical bar, the content, the
///   bottom bar and the snackbars. The bars and the snackbars are drawn over the content.
enum ScaffoldSamples: DemoSamples {
    static let api = [
        "PantrixScaffold", "PantrixScaffoldNavigationPlacement", "PantrixScaffoldStyle",
        "EnvironmentValues.pantrixSnackbars"
    ]

    static let examples = [
        DemoExample("Top bar and the content's room") { ScaffoldTopBarSample() },
        DemoExample("Bottom bar") { ScaffoldBottomBarSample() },
        DemoExample("Focus in a list that scrolls beneath the bars") { ScaffoldFocusBetweenTheBarsSample() },
        DemoExample("Side bar") { ScaffoldSideBarSample() },
        DemoExample("Navigation that moves with the width") { ScaffoldAdaptiveNavigationSample() },
        DemoExample("The width at which the navigation moves") { ScaffoldOwnThresholdSample() },
        DemoExample("In the system's vertical bar", windowed: true, folds: true) { ScaffoldVerticalBarSample() },
        DemoExample("Snackbars") { ScaffoldSnackbarsSample() },
        DemoExample("The window's safe area") { ScaffoldInsetsSample() },
        DemoExample("Ground and content colour") { ScaffoldColorsSample() }
    ]
}

/// A top bar and a list that scrolls under it. The content fills the whole scaffold, the space under the bar too, and
/// the bar is part of its safe area: the first row starts below the bar, and the list passes under the bar as it
/// scrolls. Nothing is written for that. Once the list has left its start, the bar draws a line along its bottom edge
/// (`scrolled`).
///
/// The scaffold is inside the page, so it was given a height; on a screen none is written.
private struct ScaffoldTopBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isScrolled = false

    var body: some View {
        PantrixScaffold {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(1..<21) { number in
                        PantrixText(String(localized: "Conversation \(number)")).padding(theme.spacing.lg)
                    }
                }
            }
            .onScrollGeometryChange(for: Bool.self) { list in
                list.contentOffset.y + list.contentInsets.top > 0.5
            } action: { _, now in
                isScrolled = now
            }
        } topBar: {
            PantrixTopBar(String(localized: "Inbox"), scrolled: isScrolled, tagKey: "scaffold_inbox")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// `bottomBar` spans the remaining width below the content: here it is a `PantrixNavigationBar` with three
/// destinations. Which destination is open is the screen's state; the bar is given a binding to it and writes the one
/// that was pressed there.
///
/// The content keeps clear of both bars by its safe area: at the top it is as tall as the top bar, and at the bottom as
/// the bottom bar. The line in the middle shows the values a `GeometryReader` in the content reads.
private struct ScaffoldBottomBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold {
            GeometryReader { room in
                VStack(spacing: 0) {
                    PantrixText(String(localized: "Current destination: \(MailDestination.label(of: destination))"))
                    SafeAreaText(insets: room.safeAreaInsets)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } topBar: {
            PantrixTopBar(String(localized: "Mail"))
        } bottomBar: {
            PantrixNavigationBar(items: MailDestination.items, selected: $destination, tagKey: "scaffold_bottom")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// A destination of a mail app by its key: a navigation bar and a rail share the three of them.
private enum MailDestination: String, CaseIterable {
    case inbox, starred, people

    var label: String {
        switch self {
        case .inbox: String(localized: "Messages")
        case .starred: String(localized: "Starred")
        case .people: String(localized: "People")
        }
    }

    var icon: PantrixVector {
        switch self {
        case .inbox: .inbox
        case .starred: .star
        case .people: .person
        }
    }

    static var items: [PantrixNavigationItem] {
        allCases.map { PantrixNavigationItem(key: $0.rawValue, label: $0.label, icon: $0.icon) }
    }

    static func label(of key: String) -> String { MailDestination(rawValue: key)?.label ?? "" }
}

/// Writes how much of the content the bars take. The height of a bar may be no whole number of points: the nearest one
/// is written.
private struct SafeAreaText: View {
    @Environment(\.pantrixTheme) private var theme
    let insets: EdgeInsets

    var body: some View {
        let (top, bottom) = (Int(insets.top.rounded()), Int(insets.bottom.rounded()))
        PantrixText(
            String(localized: "Top inset \(top) points, bottom inset \(bottom) points"),
            color: theme.colors.textSecondary,
            textAlign: .center
        )
    }
}

/// While the content scrolls beneath the bars, what takes the focus by the keyboard does not stay behind a bar. A
/// `ScrollView` brings what takes the focus into its safe area, and the bars are part of that: neither the list nor its
/// rows say anything of the bars.
///
/// The room above the first row and below the last is a focus ring's (`theme.platform.focusRingReach`), which would
/// otherwise reach under a bar.
///
/// With a keyboard attached and Full Keyboard Access turned on, move down by pressing Tab and up by pressing Shift with
/// Tab: every button is shown with its ring between the two bars.
private struct ScaffoldFocusBetweenTheBarsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold {
            ScrollView {
                LazyVStack(spacing: theme.spacing.sm) {
                    ForEach(1..<13) { number in
                        PantrixButton(
                            String(localized: "Label \(number)"),
                            variant: .outline,
                            tagKey: "scaffold_label_\(number)"
                        ) {}
                    }
                }
                .padding(.vertical, theme.platform.focusRingReach)
            }
        } topBar: {
            PantrixTopBar(String(localized: "Labels"))
        } bottomBar: {
            PantrixNavigationBar(items: MailDestination.items, selected: $destination, tagKey: "scaffold_focus")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// `sideBar` runs the scaffold's full height along the leading edge: here it is a `PantrixNavigationRail`. The top bar
/// spans the width that is left beside it and does not reach over it. In a right-to-left layout the side bar is on the
/// right.
///
/// VoiceOver comes to the side bar first, then to the top bar, then to the content.
private struct ScaffoldSideBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold {
            PantrixText(
                String(localized: "Current destination: \(MailDestination.label(of: destination))"),
                textAlign: .center
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } topBar: {
            PantrixTopBar(String(localized: "Mail"))
        } sideBar: {
            PantrixNavigationRail(items: MailDestination.items, selected: $destination, tagKey: "scaffold_side")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// The `PantrixScaffold` that takes `navigation` chooses the place of the navigation itself, and tells the navigation
/// where it is (`placement`): along the bottom edge while the scaffold is narrower than 600 points, and along the
/// leading edge from that width on. The navigation draws the same destinations as a navigation bar at the bottom and as
/// a rail along the leading edge.
///
/// The width is the scaffold's own, not the window's: a scaffold in a box goes by the width of the box. If the box is
/// narrower than 600 points the navigation is at the bottom; otherwise it is along the leading edge. Pick "Narrow": the
/// box becomes 360 points wide and the navigation moves down to the bottom. In a narrow window the box does not reach
/// 600 points whichever is picked, and the navigation stays at the bottom.
///
/// The content stays the same view while the navigation moves, and keeps its state: press the counter, then change the
/// width; the number is still there.
private struct ScaffoldAdaptiveNavigationSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isWide = true
    @State private var destination = "inbox"

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: false, label: String(localized: "Narrow"), tagKey: "narrow"),
                PantrixSegmentOption(value: true, label: String(localized: "Wide"), tagKey: "wide")
            ],
            selected: $isWide,
            fullWidth: false,
            tagKey: "scaffold_width"
        )
        PantrixScaffold {
            ScaffoldCounter().frame(maxWidth: .infinity, maxHeight: .infinity)
        } navigation: { placement in
            ScaffoldDestinations(placement: placement, selected: $destination, tagKey: "scaffold_adaptive")
        } topBar: {
            PantrixTopBar(String(localized: "Mail"))
        }
        .frame(maxWidth: isWide ? .infinity : 360)
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// The same destinations, with the component that fits the place the scaffold tells: a navigation bar at the bottom, a
/// rail along the leading edge, and an upright navigation bar in the system's vertical bar.
private struct ScaffoldDestinations: View {
    let placement: PantrixScaffoldNavigationPlacement
    @Binding var selected: String
    let tagKey: String

    var body: some View {
        switch placement {
        case .bottom: PantrixNavigationBar(items: MailDestination.items, selected: $selected, tagKey: tagKey)
        case .start: PantrixNavigationRail(items: MailDestination.items, selected: $selected, tagKey: tagKey)
        case .verticalBar:
            PantrixNavigationBar(
                items: MailDestination.items,
                selected: $selected,
                orientation: .vertical,
                tagKey: tagKey
            )
        }
    }
}

/// A screen with a state of its own: how often its button was pressed.
private struct ScaffoldCounter: View {
    @State private var count = 0

    var body: some View {
        PantrixButton(String(localized: "Counter: \(count)"), variant: .soft, tagKey: "scaffold_count") { count += 1 }
    }
}

/// The width at which the navigation moves to the leading edge is in the scaffold's style:
/// `PantrixScaffoldStyle.sideNavigationMinWidth`, 600 points unless the theme has another. This scaffold was given 280
/// through `style`: if the box is 280 points or wider the navigation is along the leading edge, even in a window
/// narrower than 600.
private struct ScaffoldOwnThresholdSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold(style: PantrixScaffoldStyle(sideNavigationMinWidth: 280)) {
            PantrixText(
                String(localized: "Current destination: \(MailDestination.label(of: destination))"),
                textAlign: .center
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } navigation: { placement in
            ScaffoldDestinations(placement: placement, selected: $destination, tagKey: "scaffold_threshold")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// On the iPhone Duo's outer screen, from iOS 27.1 on, the system keeps a column along one side for bars that stand
/// upright: the status bar at its top and the app's bars below it. Pick "Cover": the faint strip is where the status
/// bar is. The scaffold reaches that column, so it puts the navigation at the column's bottom and tells it
/// `.verticalBar`; an upright `PantrixNavigationBar` is drawn there. The `PantrixTopBar` in the content hands its back
/// button and its two actions to the column's top, under the status bar, and its title stays where it is. The app's own
/// shell stands the same way on the Duo's outer screen.
///
/// In the upright bar the destinations have their icons alone, as UIKit's tabs in that column do: press an icon long or
/// rest a pointer on it, and its name shows in a tooltip. Turn "Labels" on: the names are written under the icons too
/// (`labels`). The other windows have no column: the navigation is at the bottom or at the leading edge by the width,
/// and the buttons are in the top bar. On the Duo's inner screen and on its side the system keeps the column too, but
/// the scaffold leaves it to the status bar, and the navigation and the buttons stay out of it.
///
/// The scaffold is as tall as the outer screen, 678 points; the place in the column is measured by the window, and the
/// scaffold starts at the window's top.
private struct ScaffoldVerticalBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasLabels = false
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold {
            VStack(alignment: .leading, spacing: 0) {
                PantrixTopBar(MailDestination.label(of: destination), tagKey: "scaffold_upright") {
                    PantrixBackButton(tagKey: "scaffold_upright_back") {}
                } actions: {
                    PantrixIconButton(
                        .search,
                        accessibilityLabel: String(localized: "Search"),
                        tagKey: "scaffold_upright_search"
                    ) {}
                    PantrixIconButton(
                        .moreHorizontal,
                        accessibilityLabel: String(localized: "More"),
                        tagKey: "scaffold_upright_more"
                    ) {}
                }
                PantrixSwitchButton(
                    checked: $hasLabels,
                    label: String(localized: "Labels"),
                    tagKey: "scaffold_upright_labels"
                )
                .padding(theme.spacing.lg)
            }
        } navigation: { placement in
            switch placement {
            case .bottom:
                PantrixNavigationBar(items: MailDestination.items, selected: $destination, tagKey: "scaffold_upright")
            case .start:
                PantrixNavigationRail(items: MailDestination.items, selected: $destination, tagKey: "scaffold_upright")
            case .verticalBar:
                PantrixNavigationBar(
                    items: MailDestination.items,
                    selected: $destination,
                    orientation: .vertical,
                    labels: hasLabels ? .always : .never,
                    tagKey: "scaffold_upright"
                )
            }
        }
        .frame(height: 678)
    }
}

/// A scaffold given `snackbars` shows them over the content and inside its safe area: between the bars. It provides the
/// same state to everything inside it as `pantrixSnackbars` in the environment; a screen does not take the state as a
/// parameter to show a snackbar. The button here is a separate view inside the scaffold, and reads the state from
/// there.
///
/// Press "Archive": the snackbar appears inside the scaffold in this box, not in the app's window. It is at the top, in
/// the middle, unless `PantrixSnackbarStyle`'s `placement` puts it elsewhere. A scaffold given no `snackbars` keeps the
/// `pantrixSnackbars` of the layout around it: the boxes in the other examples see the app's.
private struct ScaffoldSnackbarsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var snackbars = PantrixSnackbarState()
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold(snackbars: snackbars) {
            ScaffoldArchiveButton().frame(maxWidth: .infinity, maxHeight: .infinity)
        } topBar: {
            PantrixTopBar(String(localized: "Inbox"))
        } bottomBar: {
            PantrixNavigationBar(items: MailDestination.items, selected: $destination, tagKey: "scaffold_snackbars")
        }
        .frame(height: 320)
        .border(theme.colors.divider)
    }
}

/// A screen in the scaffold: it is not given the snackbars' state, and reads that of the scaffold around it.
private struct ScaffoldArchiveButton: View {
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixButton(String(localized: "Archive"), tagKey: "scaffold_archive") {
            Task { await snackbars?.show(String(localized: "Conversation archived"), tagKey: "scaffold_archived") }
        }
    }
}

/// In a window nothing is written for the safe area: the scaffold reads the room of the status bar and of the home
/// indicator itself. This box has neither, so `.safeAreaPadding` gave it two insets by hand: 28 points at the top and
/// 20 at the bottom; a caption stands where each bar would be.
///
/// The fill of the top bar and of the bottom bar reaches behind the inset at its edge, and the title and the
/// destinations stay clear of it. The content's safe area grows to match: the values in the line in the middle are the
/// bar's height plus the inset.
private struct ScaffoldInsetsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var destination = "inbox"

    var body: some View {
        PantrixScaffold {
            GeometryReader { room in
                SafeAreaText(insets: room.safeAreaInsets).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } topBar: {
            PantrixTopBar(String(localized: "Settings"))
        } bottomBar: {
            PantrixNavigationBar(items: MailDestination.items, selected: $destination, tagKey: "scaffold_insets")
        }
        .safeAreaPadding(.top, 28)
        .safeAreaPadding(.bottom, 20)
        .frame(height: 320)
        .overlay(alignment: .top) {
            caption(String(localized: "where the status bar would be")).padding(.top, 6)
        }
        .overlay(alignment: .bottom) {
            caption(String(localized: "where the home indicator would be")).padding(.bottom, 2)
        }
        .border(theme.colors.divider)
    }

    private func caption(_ text: String) -> some View {
        PantrixText(text, style: theme.typography.caption, color: theme.colors.textSecondary)
    }
}

/// `containerColor` is the scaffold's ground; its default is the theme's `background`. On the theme's own grounds the
/// scaffold provides no content colour: each component draws in its own default. The upper scaffold was painted with a
/// role's fill, and itself gave the text inside it the colour paired with that fill.
///
/// The colour of the lower one is not in the theme but is the app's own purple: the theme cannot know what reads on it,
/// so that is given with `contentColor`.
private struct ScaffoldColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixScaffold(containerColor: theme.colors.primary.container) {
            PantrixText(
                String(localized: "A role's fill: the scaffold gave the content colour"),
                textAlign: .center
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 96)
        PantrixScaffold(containerColor: theme.ownColor.color, contentColor: theme.ownColor.onColor) {
            PantrixText(
                String(localized: "A colour the theme does not have: contentColor was given"),
                textAlign: .center
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 96)
    }
}
