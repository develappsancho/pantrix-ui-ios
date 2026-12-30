# Screens, navigation and adaptive layout

How a screen is laid out: the app's frame and its bars, a page inside it, a screen outside it, the navigation that moves
with the width, the window a layout chooses by, the scaffolds that arrange panes, and a device that folds. The pages
`scaffold`, `page-scaffold`, `showcase-scaffold`, `top-bar`, `navigation-bar`, `navigation-rail`, `sidebar`, `tabs`,
`toolbar`, `adaptive-window`, `adaptive-visibility`, `adaptive-login`, `adaptive-table`, `adaptive-two-pane`,
`adaptive-list-detail`, `adaptive-supporting-pane`, `adaptive-tabletop` and `adaptive-fold-overlays` have every example.

Contents: The app's frame · A page in the frame · Pages in a navigation stack · A screen outside the frame · Bars and tabs ·
The window · A part's own room · Showing, hiding and keeping state · Panes · A device that folds · Mistakes

## The app's frame

An app has one `PantrixScaffold` round its screens. Given `navigation` it decides where the navigation stands, by its
own width, and the app draws the component for that place from one list of destinations:

| Placement | When | Draw |
| :--- | :--- | :--- |
| `.bottom` | Narrower than 600 points, and at any width over a fold that lies across, as on a table | `PantrixNavigationBar`, three to five destinations |
| `.start` | From 600 points on | `PantrixNavigationRail`, three to seven, or `PantrixSidebar` for groups and sections |
| `.verticalBar` | The column a folding iPhone's outer screen keeps for bars | `PantrixNavigationBar` with `orientation: .vertical` |

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct MailFrame: View {
    @SceneStorage("destination") private var destination = "inbox"
    @State private var snackbars = PantrixSnackbarState()

    private var destinations: [PantrixNavigationItem] {
        [
            PantrixNavigationItem(
                key: "inbox",
                label: String(localized: "Inbox"),
                icon: .inbox,
                badge: PantrixItemBadge(accessibilityLabel: String(localized: "3 unread"), count: 3)
            ),
            PantrixNavigationItem(key: "starred", label: String(localized: "Starred"), icon: .star),
            PantrixNavigationItem(key: "people", label: String(localized: "People"), icon: .person)
        ]
    }

    var body: some View {
        PantrixScaffold(snackbars: snackbars) {
            switch destination {
            case "starred": StarredScreen()
            case "people": PeopleScreen()
            default: InboxScreen()
            }
        } navigation: { placement in
            switch placement {
            case .bottom:
                PantrixNavigationBar(items: destinations, selected: $destination, tagKey: "main")
            case .start:
                PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "main")
            case .verticalBar:
                PantrixNavigationBar(
                    items: destinations,
                    selected: $destination,
                    orientation: .vertical,
                    tagKey: "main"
                )
            }
        }
    }
}
```

- **It fills a bounded room,** the window. In a parent that scrolls it needs a height.
- **The bars are safe area.** A `ScrollView`, a `List` or a `LazyVStack` in it begins under the top bar, scrolls behind both
  bars and ends above the bottom one. No padding is handed down, and none is written.
- **The keyboard** comes over the bottom bar, and the content ends above it. A screen with fields adds nothing.
- **A key is the same in every language;** `selected` is the app's state. A press on the destination that is open writes
  its key again: a `Binding` of the app's own hears it, and may take that screen back to its top.
- **A screen goes as another destination is chosen,** and its `@State` with it. What has to be there on the way back,
  such as each destination's navigation path, is held by the frame and handed down.
- **Snackbars** given to the scaffold are shown over the content, and every screen inside reads them as
  `\.pantrixSnackbars` ([overlays.md](overlays.md)).
- **Bars at fixed places** are the other initializer: `PantrixScaffold { … } topBar: { … } bottomBar: { … } sideBar: { … }`.
  The width the navigation moves at is `PantrixScaffoldStyle(sideNavigationMinWidth:)`.

## A page in the frame

Each screen in the frame is a `PantrixPageScaffold`. It draws its own bar, so that the title goes with its page, and the
frame is given no `topBar`. A page of many rows is a `PantrixLazyPageScaffold`, whose content stands in a `LazyVStack`.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct OrdersPage: View {
    let orders: [Order]
    let onOpen: (Order) -> Void
    let onNew: () -> Void
    let onExport: () -> Void

    var body: some View {
        PantrixLazyPageScaffold(
            String(localized: "Orders"),
            subtitle: String(localized: "\(orders.count) open"),
            actions: [
                PantrixPageAction(key: "new", label: String(localized: "New order"), icon: .plus, primary: true),
                PantrixPageAction(key: "export", label: String(localized: "Export"), icon: .download)
            ],
            onAction: { key in if key == "new" { onNew() } else { onExport() } },
            titlePlacement: .adaptive,
            tagKey: "orders"
        ) {
            ForEach(orders) { order in
                PantrixListItem(order.name, supportingText: order.state, tagKey: "order_\(order.id)") { onOpen(order) }
            }
        }
    }
}
```

| Need | Say |
| :--- | :--- |
| The title over the content in a wide page, with its actions as buttons | `titlePlacement: .adaptive`, from 840 points on. `.content` at every width, for a frame that has a bar of its own |
| A large title that goes into the bar as the page scrolls | `largeTitle: true` |
| A title that is more than words: a mark, a status | `heading: { … }`, drawn where the title stands over the content; `title` still names the page. Its name takes `role: .heading(level: 1)` |
| The way back over the title | `overline: { PantrixBreadcrumb(…) }` |
| A notice or a line that scrolls with the content | `header: { … }` |
| Tabs, a search field or filters that stay under the bar | `stickyHeader: { … }` |
| Buttons of the app's own after the actions | `trailing: { … }` |
| Content that scrolls itself: a table, a `List`, a map | `scroll: .none`. It runs to the page's edges, and the margins are its safe area |
| A page that is read, not wider than the theme's content width | `width: .content`, or `.centered` with its heading in the middle |
| A column of a width of its own, as a form's | `width: .centered` with `style: PantrixPageScaffoldStyle(maxContentWidth: 480)` |

- **Actions** are data, the most important first. A page under 600 points shows them as icons, a wider one written out,
  and what has no room goes into a "…" menu. An action without an `icon` stands in the menu of a narrow page.
- **Margins** are the page's: the theme's page margin at its sides. A padding round the content doubles them.
- **Its `tagKey`** tags it `PageScaffold_orders` and its actions `PageScaffold_orders.Action_new`, puts what it holds into
  the scope `orders` (`orders.Button_save`), and reports a `show` event as the page opens.

## Pages in a navigation stack

`NavigationStack` stays SwiftUI's. Its own bar is hidden on every page of it, the pushed ones too, and the page has the
way back:

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct OrdersStack: View {
    let orders: [Order]
    @State private var path: [Order] = []

    var body: some View {
        NavigationStack(path: $path) {
            PantrixLazyPageScaffold(String(localized: "Orders"), tagKey: "orders") {
                ForEach(orders) { order in
                    PantrixListItem(order.name, tagKey: "order_\(order.id)") { path.append(order) }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Order.self) { order in
                OrderPage(order: order).toolbar(.hidden, for: .navigationBar)
            }
        }
    }
}

struct OrderPage: View {
    let order: Order
    @State private var note = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        PantrixPageScaffold(order.name, onBack: { dismiss() }, tagKey: "order") {
            PantrixTextField(text: $note, label: String(localized: "Note"), tagKey: "note")
        }
        // A swipe would leave the page without asking what is to become of the note.
        .swipeBackDisabled(!note.isEmpty)
    }
}
```

- The stack stands in the frame's content, and its pages end above the frame's bar: the scaffold hands its room on.
- A page given `onBack` is also left by a swipe from the edge. The swipe is the stack's own and does not call `onBack`.

## A screen outside the frame

A screen with no navigation round it, signing in or up, a password reset, a page not found, is a
`PantrixShowcaseScaffold`: a showcase on one side and the form on the other. In a narrow room only the form is left.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct SignInScreen: View {
    var body: some View {
        PantrixShowcaseScaffold(title: String(localized: "Sign in"), tagKey: "sign_in") { _ in
            SignInForm()
        } showcase: {
            Testimonial()
        } topBar: { showcaseShown in
            // The showcase carries the logo where there is one.
            if !showcaseShown { AppLogo() }
            Spacer(minLength: 0)
            LanguageMenu()
        } footer: { _ in
            SignUpInstead()
        }
    }
}
```

- **The showcase** is there from `showcaseFrom` on, `.expanded` unless told, by the scaffold's own width, and on one half
  of a device held like a book. Narrower, it is not made at all. `showcaseBackground` fills it to the edges, and `scrim`
  shades a picture under words.
- **The form's side** has `header`, the form and `footer`, together in the middle or apart with `formLayout: .spread`,
  between `topBar` and `bottomBar`. It scrolls, and ends above the keyboard.
- **The frame** is a card on `backdrop` from `.large` on; `frame: .edge` reaches the edges at every width.
- `title` is not drawn. VoiceOver says it as the screen comes.

## Bars and tabs

- **`PantrixTopBar`** is for a scaffold that has no page in it. `scrolled: true` draws the line under it. A title that
  collapses takes a `PantrixTopBarState`, `state: bar`, and the list under it `.topBarScroll(bar)`. A logo or a search
  field stands in the title's place with `title: { … }`. `PantrixBackButton` turns with the reading direction.
- **`PantrixSidebar`** takes `groups` of `PantrixSidebarItem`s, `selected` as a `Binding<String?>` and the open sections
  as `expanded`, a `Binding<Set<String>>`. It is a rail of icons by itself where less than 840 points would be left
  beside it.
- **`PantrixTabs`** is the row alone, with `selectedIndex` as a binding. The screen draws the chosen view under it.
- **`PantrixToolbar`** holds what is done to the content of one pane; what has no room goes into its menu, the lowest
  `priority` first. `PantrixStatusBar` is the strip at the foot of a work window, and not iOS's status bar.
- **An iPad window that does not fill the screen** has iPadOS's buttons in its upper leading corner. Pantrix's bars, rail
  and sidebar keep clear of them; a bar of the app's own has to.

## The window

`@Environment(\.pantrixWindow) private var window` is the window the view is drawn in, and not the device: half of an
iPad in Split View is as wide as that half.

| Width class | From | Such as |
| :--- | :--- | :--- |
| `.compact` | 0 | An iPhone held upright, a narrow strip of an iPad |
| `.medium` | 600 | An 11-inch iPad held upright, half of a 13-inch one on its side |
| `.expanded` | 840 | A 13-inch iPad held upright, most iPhones on their side, the inner screen of a folding iPhone |
| `.large` | 1200 | A 13-inch iPad on its side |
| `.extraLarge` | 1600 | An external display |

- **Ask the class:** `window.widthClass >= .expanded`, `window.isNarrow` (`compact`). `heightClass` is `.compact` under
  480 points (`isShort`: a phone on its side), `.medium` from there and `.expanded` from 900.
- **A value by class:** `window.byWidth(compact: 1, medium: 2, large: 4)`, `byHeight(…)`, `byPosture(flat:book:tabletop:)`.
  A class left out takes the one before it.
- **The page's measures:** `theme.layout(for: window)` has the `margin` (16, 24 from `.medium`, 32 from `.large`), the
  `gutter`, the `columns` (4, 8, 12) and `maxContentWidth` (1040 from `.large`). `.maxContentWidth(alignment: .center)`
  keeps a view to that; `spanWidth(available:span:)` is how wide some columns are.
- **Drawn again:** a view that reads `\.pantrixWindow` is drawn again at every size, one that reads
  `\.pantrixWindow.widthClass` only as the class changes.

## A part's own room

A screen asks the window. A component that may stand in a narrow pane of a wide window asks its own room:

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct Figures: View {
    @Environment(\.pantrixTheme) private var theme
    let figures: [Figure]

    var body: some View {
        PantrixWindowReader { room in
            let columns = Array(
                repeating: GridItem(spacing: theme.layout(for: room).gutter),
                count: room.byWidth(compact: 2, medium: 4)
            )
            LazyVGrid(columns: columns, spacing: theme.spacing.md) {
                ForEach(figures) { FigureCard(figure: $0) }
            }
        }
        // The reader fills what it is offered: in a page that scrolls it is given a height.
        .frame(height: 280)
    }
}
```

`room` is a `PantrixWindow` with the same questions. It has no fold, and its height is the part's, not the window's.
Inside the reader `\.pantrixWindow` is still the window: hand the room on with `.environment(\.pantrixWindow, room)`.

## Showing, hiding and keeping state

- **A part of some windows** is a plain `if`: `if !window.isNarrow { MarketingPanel() }`.
- **The same content in two layouts is written once.** Written in both branches of an `if`, it is two views to SwiftUI:
  what was typed or scrolled is gone when the class changes. Change its arrangement instead,
  `let stack = window.isNarrow ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())` and `stack { … }`, or a value,
  `.frame(maxWidth: window.isNarrow ? .infinity : 360)`.
- **What has to outlive a part that is hidden** is held above the `if` and handed down as a binding.
- **No question about the device.** `UIDevice.current.userInterfaceIdiom`, `UIScreen.main` and the orientation do not say
  how much room there is.

## Panes

The adaptive scaffolds count their own room and look at the fold, and keep the same views as the room changes.

| Need | Use |
| :--- | :--- |
| A list and the detail of what is opened in it: an inbox, settings, files | `PantrixListDetailScaffold` with a `PantrixListDetailState` |
| Main content and a pane that supports it: a document and its comments, a chart and its filters | `PantrixSupportingPaneScaffold` with a `PantrixSupportingPaneState` |
| Two panes that are both always there, parted at a fold | `PantrixTwoPane`, `firstSize: .fraction(0.4)` or `.fixed(320)` |
| Two panes whose split a person drags | `PantrixTwoPane(firstSize: $size)` |
| What is looked at and what is touched: a video and its controls | `PantrixTabletopLayout` |

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct MailScreen: View {
    let mails: [Mail]
    @State private var inbox = PantrixListDetailState()

    var body: some View {
        PantrixListDetailScaffold(
            state: inbox,
            listTitle: String(localized: "Inbox"),
            detailTitle: { mail(of: $0)?.subject ?? "" },
            tagKey: "inbox"
        ) { _ in
            PantrixLazyPageScaffold(String(localized: "Inbox"), tagKey: "mails") {
                ForEach(mails) { mail in
                    PantrixListItem(mail.subject, selected: mail.id == inbox.selectedKey, tagKey: "mail_\(mail.id)") {
                        inbox.select(mail.id)
                    }
                }
            }
        } detail: { key, scaffold in
            if let mail = mail(of: key) {
                // In one pane the mail stands in the list's place, and only then has a way back.
                PantrixPageScaffold(
                    mail.subject,
                    onBack: scaffold.isSinglePane ? { inbox.back() } : nil,
                    tagKey: "mail"
                ) {
                    PantrixText(mail.text)
                }
            }
        } emptyDetail: { _ in
            PantrixEmptyState(String(localized: "Pick a message to read"), icon: .inbox)
        }
    }

    private func mail(of key: String) -> Mail? { mails.first { $0.id == key } }
}
```

- **List and detail.** One pane in a `.compact` or `.medium` room, two from `.expanded` on, three from `.large` on where an
  `extra` pane is given and `showExtra()` was called; in less room the extra pane is a side sheet, whose title is
  `extraTitle`. A folding iPhone shows two held like a book, and opened flat where both have their least widths. In one pane a swipe from the edge, Escape and VoiceOver's escape call `back()`, and close the sheet first;
  the back button is the detail's.
- **Supporting pane.** Beside the main content from `.expanded` on, at the end. In less room `show()` opens it in a sheet,
  or in the main content's place with `presentation: .pane`. A list at the start, a chat's conversations, is
  `PantrixSupportingPaneScaffoldStyle(side: .start, besideFrom: .medium)`. `besideFrom` of
  `PantrixListDetailScaffoldStyle` does the same for a list and its detail.
- **What a pane remembers.** The list, an open detail and the main content stay the same views. An extra or a supporting
  pane is made anew as it goes from beside into a sheet: a text typed in it is kept with the screen.
- **A pane is a window.** In a pane of the list, supporting and tabletop scaffolds and of `PantrixTwoPane`
  `\.pantrixWindow` has the pane's size, and in a scaffold's sheet the sheet's. How many panes there are is
  `scaffold.isSinglePane` and `scaffold.supportingPlace`, not `window.paneCount()`: an iPhone on its side is `.expanded`
  and shows one.
- **`resizable: true`** puts a handle between two panes, for a finger, the arrow keys and VoiceOver. The width is the
  state's `listWidth` or `supportingWidth`.

## A device that folds

`window.posture` says how a folding iPhone is held, from iOS 27.1 on: like a book (`isBook`), on a table (`isTabletop`),
or flat, as every other device and every earlier iOS is. No layout needs a version check.

- **By themselves** the scaffolds, `PantrixTwoPane` and `PantrixTabletopLayout` part at the fold, and overlays keep to one
  half of it.
- **A layout of the app's own** asks `PantrixFoldsReader { folds in … }`: the folds that cross it, from its own corner.
  `clearance` is the strip to leave free. `.keepClearOfFolds()` moves a view off a fold that hides what is under it.
- **The outer screen** keeps a column for bars. `PantrixScaffold` puts the navigation there, and the buttons of a
  `PantrixTopBar` or a page inside it; `PantrixVerticalBarReader` tells a view of the app's own where it is.
- **In a preview** a window and its fold are given by hand:

```swift
#Preview("Held like a book") {
    let size = CGSize(width: 951, height: 669)
    let fold = PantrixWindowFold(
        bounds: CGRect(x: 475.5, y: 0, width: 0, height: size.height),
        orientation: .vertical,
        isHalfOpened: true,
        isSeparating: true,
        isOccluding: false,
        clearance: CGRect(x: 455.5, y: 0, width: 40, height: size.height)
    )
    PantrixTheme {
        PantrixWindowFrame(PantrixWindow(size: size, posture: PantrixWindowPosture(folds: [fold]))) {
            InboxScreen().frame(width: size.width, height: size.height)
        }
    }
}
```

## Mistakes

- **Two bars.** A `topBar` on the frame and a page in it that draws one, or a `NavigationStack` whose own bar was not
  hidden on a pushed page.
- **`.padding(.bottom, 64)`** under a list, for the bar. The bars are safe area already.
- **A bar laid over the content** with a `ZStack` or an `overlay`. It belongs in `bottomBar`, or in
  `.safeAreaInset(edge: .bottom)`: else the last row ends behind it.
- **A scaffold in a scaffold's `ScrollView`,** or a page in a page that scrolls: there is no height to fill.
- **`PantrixNavigationBar` for `.start`,** or no view for `.verticalBar`: that window is left without navigation.
- **A `PantrixListDetailScaffold` in a page that scrolls.** It takes a page's place, and its panes hold the pages.
