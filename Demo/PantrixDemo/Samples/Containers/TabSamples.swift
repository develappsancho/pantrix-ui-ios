import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A row of tabs that switches between views of the same content: one is selected, and an indicator slides to the one
/// selected next.
///
/// The tabs are only the row; the app draws the selected view itself, below the row. Which tab is selected is the
/// screen's state too: the row is given a binding to its index (`selectedIndex`), and writes the one the user chose
/// there. The row keeps nothing by itself.
///
/// - **Indicator.** The style's `indicator` marks the selected tab: a line under it, a line over it, a pill behind it,
///   or its colour alone. The indicator slides when the selection changes; in a theme with reduced motion it takes its
///   place at once.
/// - **A shared row, or one that scrolls.** The tabs share the row's width. With `scrollable` each is as wide as its
///   label and the row scrolls sideways: it opens on the selected tab, and brings each tab selected after that to its
///   middle.
/// - **Icon and badge.** `PantrixTabItem(icon:)` stands before the label and `badge` after it: a count or a dot. Where
///   the tab is narrow it is the label that is cut, and the badge stays whole. The badge writes a count over 99 as
///   "99+"; `PantrixItemBadge(maxCount:)` raises that cap, and `compact` writes the count short, by the thousand, in
///   the theme's language.
/// - **Disabled tab.** A press does nothing on a tab given `enabled: false`, the arrow keys skip it, and it is drawn in
///   the theme's disabled text colour whatever colour is given.
/// - **Keyboard.** With Full Keyboard Access, while a tab has the focus the arrow keys select the next or the previous
///   one and take the focus along; they go round from the last to the first, and the other way in a right-to-left
///   layout. Home and End select the first and the last tab, and Delete closes one that is given `onClose`.
/// - **VoiceOver.** The row is read as a tab bar, and each tab says whether it is selected. The badge's description is
///   read after the label, as a part of the tab.
/// - **Size.** A tab is 44 points tall, what a finger needs, and never less than that, whatever `height` the style is
///   given; it grows with its label when Dynamic Type makes the text larger.
/// - **Colour.** The row has no fill of its own: it sits on the page or on a surface. `PantrixTabsColors` gives the
///   colours of the selected tab and of the others, of the indicator, and of the hairline below.
/// - **A tab that closes.** A tab given `onClose` has a cross at its end, and offers VoiceOver a "Close" action.
///   `trailing` puts a button right after the last tab: a "+" that opens a new tab.
/// - **Automation.** With a `tagKey` the row is `Tabs_<tagKey>` and its tabs are `Tabs_<tagKey>.Tab_<key>`. A selection
///   is reported with the tab's index and whether a press or a key made it; never with its label.
enum TabSamples: DemoSamples {
    static let api = [
        "PantrixTabs", "PantrixTabItem", "PantrixItemBadge", "PantrixTabIndicator", "PantrixTabIndicatorWidth",
        "PantrixTabsStyle", "PantrixTabsColors"
    ]

    static let examples = [
        DemoExample("Views of a profile") { TabsPlainSample() },
        DemoExample("Tabs with badges") { TabsBadgesSample() },
        DemoExample("The selected tab's indicator") { TabsIndicatorsSample() },
        DemoExample("Categories with icons in a row that scrolls") { TabsScrollableSample() },
        DemoExample("With pages that are swiped") { TabsWithAPagerSample() },
        DemoExample("With no tab selected") { TabsNoSelectionSample() },
        DemoExample("In its own colours") { TabsOwnColorsSample() },
        DemoExample("Tabs that close, and a button after them") { TabsClosableSample() },
        DemoExample("An underline as wide as the label") { TabsUnderlinedLabelsSample() },
        DemoExample("A word beside the label") { TabsWithSlotsSample() }
    ]
}

/// At its plainest: three tabs that share the row's width equally, and the selected view below them. The selected tab's
/// index is the screen's state: a `@State` of its own, which the row is given a binding to.
///
/// The tabs do not draw the view: the text below them is chosen here, with `switch`. The default indicator is the line
/// under the selected tab.
private struct TabsPlainSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var tab = 0

    var body: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "General"), tagKey: "general"),
                PantrixTabItem(label: String(localized: "Security"), tagKey: "security"),
                PantrixTabItem(label: String(localized: "Alerts"), tagKey: "notifications")
            ],
            selectedIndex: $tab,
            tagKey: "profile"
        )
        PantrixText(view, color: theme.colors.textSecondary)
    }

    private var view: String {
        switch tab {
        case 0: String(localized: "Name, email and language")
        case 1: String(localized: "Password and two-step verification")
        default: String(localized: "Which notifications you get")
        }
    }
}

/// `badge` puts a `PantrixItemBadge` after the label: a number where `count` is given, a dot where it is not. The
/// "Activity" tab shows the number of unseen transactions; when the tab is opened the number goes to zero and the badge
/// goes away. The dot on "Settings" says an update is waiting.
///
/// VoiceOver reads the badge's `accessibilityLabel` after the tab's name: "Activity, 3 new transactions". A number
/// alone says nothing of what it counts; that is why the description has no default, and giving nil is a decision.
private struct TabsBadgesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var tab = 0
    @State private var unseen = 3

    var body: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Overview"), tagKey: "overview"),
                PantrixTabItem(label: String(localized: "Activity"), badge: newOnes, tagKey: "activity"),
                PantrixTabItem(
                    label: String(localized: "Settings"),
                    badge: PantrixItemBadge(
                        accessibilityLabel: String(localized: "Update available"),
                        tone: .primary
                    ),
                    tagKey: "settings"
                )
            ],
            selectedIndex: $tab,
            tagKey: "account"
        )
        .onChange(of: tab) { if tab == 1 { unseen = 0 } }
        PantrixText(view, color: theme.colors.textSecondary)
    }

    /// The number of unseen transactions, while there are any.
    private var newOnes: PantrixItemBadge? {
        guard unseen > 0 else { return nil }
        return PantrixItemBadge(accessibilityLabel: String(localized: "\(unseen) new transactions"), count: unseen)
    }

    private var view: String {
        switch tab {
        case 0: String(localized: "Account overview: balance and recent transactions")
        case 1: String(localized: "Transactions of the last thirty days")
        default: String(localized: "Notifications, language and privacy")
        }
    }
}

/// The style says what marks the selected tab: `PantrixTabsStyle(indicator:)`. The four rows show the same selection,
/// each with the name of its indicator written above it; press another tab in one of them, and all four change
/// together.
///
/// `underline` is the default: a line along the selected tab's bottom edge. `top` puts the same line along the top
/// edge, for a row that sits below what it switches. `pill` puts a pill in the primary role's pale fill behind the
/// selected tab, and does not draw the hairline under the row: it is how iOS draws its segmented control, and here it
/// picks a chart's period. `none` draws no indicator; the selected tab is marked by its colour alone.
///
/// Where the style is written, the last one is written in full, `PantrixTabIndicator.none`: a bare `.none` is Swift's
/// nil there, and leaves the indicator to the theme.
private struct TabsIndicatorsSample: View {
    @State private var period = 1

    var body: some View {
        PeriodTabs(indicator: .underline, period: $period, tagKey: "underline")
        PeriodTabs(indicator: .top, period: $period, tagKey: "top")
        PeriodTabs(indicator: .pill, period: $period, tagKey: "period")
        PeriodTabs(indicator: .none, period: $period, tagKey: "none")
    }
}

/// A chart's periods with one of the indicators, and its name over them.
private struct PeriodTabs: View {
    @Environment(\.pantrixTheme) private var theme
    let indicator: PantrixTabIndicator
    @Binding var period: Int
    let tagKey: String

    var body: some View {
        PantrixText("\(indicator)", style: theme.typography.caption, color: theme.colors.textSecondary)
        PantrixTabs(
            tabs: Period.tabs,
            selectedIndex: $period,
            style: PantrixTabsStyle(indicator: indicator),
            tagKey: tagKey
        )
    }
}

/// A chart's period.
private enum Period {
    static var tabs: [PantrixTabItem] {
        [
            PantrixTabItem(label: String(localized: "Day"), tagKey: "day"),
            PantrixTabItem(label: String(localized: "Week"), tagKey: "week"),
            PantrixTabItem(label: String(localized: "Month"), tagKey: "month")
        ]
    }
}

/// More categories than the row has room for, each with its icon. With `scrollable: true` each tab is as wide as its
/// label and the row scrolls sideways. The selected tab comes to the middle of the row, so that the tabs on both sides
/// of it can be seen and pressed.
///
/// The count on "Inbox" is over the largest number that is written: "99+". The badge on "Starred" writes hundreds of
/// messages in full with `maxCount: 999`: "142". The badge on "Log" writes its count short with `compact: true`, by the
/// thousand as a card writes its figure, in the theme's language: "884.4K" in English, "884,4 B" in Turkish. The last
/// category is disabled: it cannot be pressed, and the arrow keys skip it.
private struct TabsScrollableSample: View {
    @State private var category = 0

    private var categories: [PantrixTabItem] {
        let unread = PantrixItemBadge(
            accessibilityLabel: String(localized: "More than 99 unread messages"),
            count: 128
        )
        let starred = PantrixItemBadge(
            accessibilityLabel: String(localized: "142 starred messages"),
            count: 142,
            tone: .info,
            maxCount: 999
        )
        let entries = PantrixItemBadge(
            accessibilityLabel: String(localized: "884,400 entries"),
            count: 884_400,
            tone: .neutral,
            compact: true
        )
        return [
            PantrixTabItem(label: String(localized: "Inbox"), icon: .inbox, badge: unread, tagKey: "inbox"),
            PantrixTabItem(label: String(localized: "Starred"), icon: .star, badge: starred, tagKey: "starred"),
            PantrixTabItem(label: String(localized: "Log"), icon: .menu, badge: entries, tagKey: "log"),
            PantrixTabItem(label: String(localized: "Folders"), icon: .folder, tagKey: "folders"),
            PantrixTabItem(label: String(localized: "People"), icon: .person, tagKey: "people"),
            PantrixTabItem(label: String(localized: "Calendar"), icon: .calendar, tagKey: "calendar"),
            PantrixTabItem(label: String(localized: "Search"), icon: .search, tagKey: "search"),
            PantrixTabItem(label: String(localized: "Archive"), icon: .folder, enabled: false, tagKey: "archive")
        ]
    }

    var body: some View {
        PantrixTabs(tabs: categories, selectedIndex: $category, scrollable: true, tagKey: "categories")
    }
}

/// The app changes the selection as much as the user does. Here the selected tab is a page of a `ScrollView` that turns
/// by whole pages (`scrollTargetBehavior(.paging)`): swipe the page sideways, and the indicator slides to the new tab.
/// When a tab is pressed the tabs only write which one into the binding; it is the binding's `set` that turns the page.
private struct TabsWithAPagerSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page: Int? = 0

    private var pages: [String] {
        [String(localized: "248 photos"), String(localized: "12 videos"), String(localized: "37 documents")]
    }

    var body: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Photos"), tagKey: "photos"),
                PantrixTabItem(label: String(localized: "Videos"), tagKey: "videos"),
                PantrixTabItem(label: String(localized: "Documents"), tagKey: "documents")
            ],
            selectedIndex: turnedPage,
            tagKey: "library"
        )
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(pages.indices, id: \.self) { index in
                    PantrixText(pages[index]).frame(maxHeight: .infinity).containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $page)
        .scrollIndicators(.hidden)
        .frame(height: 96)
    }

    /// The page in view, which a pressed tab turns to.
    private var turnedPage: Binding<Int> {
        Binding {
            page ?? 0
        } set: { index in
            withAnimation(theme.motion.reduceMotion ? nil : .default) { page = index }
        }
    }
}

/// When `selectedIndex` is an index outside the tabs, no tab is selected and no indicator is drawn: the app is in a
/// place that is no tab's view. Press the button: the selection goes. Press a tab: it comes back.
private struct TabsNoSelectionSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var tab = 0

    var body: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Feed"), tagKey: "feed"),
                PantrixTabItem(label: String(localized: "Explore"), tagKey: "explore"),
                PantrixTabItem(label: String(localized: "Saved"), tagKey: "saved")
            ],
            selectedIndex: $tab,
            tagKey: "home"
        )
        PantrixButton(
            String(localized: "Open search results"),
            variant: .outline,
            size: .small,
            tagKey: "tabs_open_search"
        ) {
            tab = -1
        }
        PantrixText(
            tab < 0
                ? String(localized: "Search results are open: no tab is selected")
                : String(localized: "A tab's view is open"),
            color: theme.colors.textSecondary
        )
    }
}

/// With `colors` the row takes the colours it is given, not the theme's. The first row is given the colour of the
/// selected tab and of the line; the tabs that are not selected and the hairline below stay in the theme's colours. The
/// badge of the "Pending" tab, too, is filled with the colour it is given and not with its tone's.
///
/// The second row is a row of pills, and only the pill's fill is given. That fill is the colour of one of the theme's
/// roles, so the theme pairs the selected label's colour with it. On a fill no role has, `selectedContent` is given as
/// well.
private struct TabsOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var order = 0
    @State private var period = 0

    var body: some View {
        let own = theme.ownColor
        PantrixTabs(
            tabs: [
                PantrixTabItem(
                    label: String(localized: "Pending"),
                    badge: PantrixItemBadge(
                        accessibilityLabel: String(localized: "2 pending orders"),
                        count: 2,
                        colors: PantrixBadgeColors(container: own.color, content: own.onColor)
                    ),
                    tagKey: "pending"
                ),
                PantrixTabItem(label: String(localized: "Shipped"), tagKey: "shipped"),
                PantrixTabItem(label: String(localized: "Delivered"), tagKey: "delivered")
            ],
            selectedIndex: $order,
            colors: PantrixTabsColors(selectedContent: own.color, indicator: own.color),
            tagKey: "orders"
        )
        PantrixTabs(
            tabs: Period.tabs,
            selectedIndex: $period,
            style: PantrixTabsStyle(indicator: .pill),
            colors: PantrixTabsColors(indicator: theme.colors.success.container),
            tagKey: "success_pill"
        )
    }
}

/// Documents' tabs: each closes by its `onClose`, and the "+" after the last tab (`trailing`) opens a new document and
/// chooses it. The cross is not read apart: VoiceOver finds "Close" among the tab's own actions. The one tab left has
/// no cross. No hairline under the row: `PantrixTabsStyle(dividerWidth: 0)`.
///
/// An unsaved document (`unsaved`) has a dot in its cross's place, and a press on the dot closes the tab; VoiceOver
/// says "Unsaved" after the tab's name. "Document 2" and the ones newly opened are unsaved.
private struct TabsClosableSample: View {
    @State private var documents = [1, 2, 3]
    @State private var unsaved: Set = [2]
    @State private var chosen = 0

    var body: some View {
        PantrixTabs(
            tabs: documents.map(tab),
            selectedIndex: $chosen,
            scrollable: true,
            style: PantrixTabsStyle(dividerWidth: 0),
            tagKey: "documents"
        ) {
            PantrixIconButton(.plus, accessibilityLabel: String(localized: "New document"), tagKey: "new_document") {
                let next = (documents.max() ?? 0) + 1
                documents.append(next)
                unsaved.insert(next)
                chosen = documents.count - 1
            }
        }
    }

    private func tab(_ number: Int) -> PantrixTabItem {
        PantrixTabItem(
            label: String(localized: "Document \(number)"),
            unsaved: unsaved.contains(number),
            tagKey: "document_\(number)",
            onClose: closing(number)
        )
    }

    /// What closes a document's tab: nothing while it is the only one.
    private func closing(_ number: Int) -> (@MainActor () -> Void)? {
        guard documents.count > 1 else { return nil }
        return { close(number) }
    }

    private func close(_ number: Int) {
        guard let place = documents.firstIndex(of: number) else { return }
        documents.remove(at: place)
        // A document before the chosen one moves it a place; past the last one, the one before it is chosen.
        if place < chosen || chosen == documents.count { chosen -= 1 }
    }
}

/// The underline only as wide as the label (`PantrixTabsStyle(indicatorWidth: .content)`): the tab's padding stays
/// outside the line. The labels are set in the style's type (`labelRole`), the selected one in bold
/// (`selectedLabelWeight`), the others in semibold (`labelWeight`). The tabs have no padding and stand `gap` apart: the
/// first label starts at the row's edge, and the labels stand 18 points apart.
private struct TabsUnderlinedLabelsSample: View {
    @State private var tab = 0

    var body: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Overview"), tagKey: "overview"),
                PantrixTabItem(label: String(localized: "History"), tagKey: "history")
            ],
            selectedIndex: $tab,
            scrollable: true,
            style: PantrixTabsStyle(
                horizontalPadding: 0,
                minTabWidth: 0,
                edgePadding: 0,
                indicatorWidth: .content,
                labelRole: .body,
                labelWeight: .semibold,
                selectedLabelWeight: .bold,
                gap: 18
            ),
            tagKey: "underlined"
        )
    }
}

/// A tab can carry something of its own beside its label: `trailing` stands after the label, `leading` in the icon's
/// place. A text and an icon in it take the colour of the tab's state where they have none of their own. Here a small
/// `PantrixTag` says that one tab is new, and another has a dot before it that shows its state. VoiceOver reads the
/// slot's words after the label.
private struct TabsWithSlotsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var tab = 0

    var body: some View {
        let live = theme.colors.success.color
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Documents"), tagKey: "docs"),
                PantrixTabItem(
                    label: String(localized: "Chat"),
                    tagKey: "chat",
                    trailing: { PantrixTag(String(localized: "New"), tone: .info) }
                ),
                PantrixTabItem(
                    label: String(localized: "Live"),
                    tagKey: "live",
                    leading: { Circle().fill(live).frame(width: 8, height: 8) }
                )
            ],
            selectedIndex: $tab,
            scrollable: true,
            tagKey: "slots"
        )
    }
}
