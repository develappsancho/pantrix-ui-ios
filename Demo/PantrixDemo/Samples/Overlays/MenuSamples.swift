import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A list of actions for one element, in a panel that opens beside it: what a "more" button opens, or the actions of a
/// row. There is no scrim, and the page stays in view around it; the panel stands beside its anchor and follows it as
/// the content moves. In a window as narrow as a phone's the same rows come in a sheet from the bottom.
///
/// Whether the menu is open is the app's state, bound with `visible`. The menu sets it to false as a row is chosen, by
/// a press outside it, by Escape and as the anchor is scrolled out of view. The `action` of the row that was chosen
/// runs after the menu has been closed: a row says only what it does, and gives no thought to closing the menu. The
/// first press outside only closes it: what is under it is not pressed.
///
/// - **Rows.** `PantrixMenuItem` takes a label, an icon before it (`icon`), a shortcut at its end (`shortcut`) and a
///   second, smaller line under it (`supportingText`, its type `supportingTextStyle`). A `PantrixDivider` goes between
///   groups.
/// - **A row that deletes, and one that cannot be chosen.** `destructive: true` draws the label and the icon in the
///   menu's destructive colour: the theme's `danger` colour unless another is given. `.disabled(true)` draws the row
///   faded: it takes no press, and the arrow keys skip it.
/// - **Side and alignment.** `side` says which side of the anchor the panel opens on, and `alignment` how it lines up
///   along that side: unless told otherwise it is below the anchor, hanging from its start edge. Where the side asked
///   for has no room it takes the opposite side.
/// - **Inside the window.** The panel never comes closer than the style's `margin` to the edges of the window, its bars
///   or the keyboard: at an anchor near an edge it shifts inwards.
/// - **Width and height.** The panel is as wide as its longest row, between the style's narrowest and widest widths; a
///   longer label is cut at one line. More rows than fit the tallest height scroll inside the panel. A row is never
///   shorter than the 44 points a finger needs.
/// - **Keyboard.** With a keyboard attached the arrows move among the rows and go round from the last to the first,
///   Home and End go to the first row and the last, Return and the space bar choose the row, and Escape closes the
///   menu. As the menu opens no row shows the focus: the first down arrow goes to the first row. While the menu is open
///   the page under it shows no focus.
/// - **Pointer.** On an iPad the row the pointer is over is filled faintly.
/// - **Colours and style.** `colors` (`PantrixMenuColors`) gives the colour of the panel and of its rows, and `style`
///   (`PantrixMenuStyle`) the corners, the widths, the tallest height and a row's dimensions. Only the fields that are
///   set change, and the rest stay the theme's.
/// - **VoiceOver.** The icon is not read: VoiceOver is told the row's label. A shortcut is shown and read out, but
///   never bound: binding the keys is the app's job. VoiceOver stays in the menu while it is open, and its escape
///   gesture closes it.
/// - **Chosen row.** Among rows that each choose one thing, a language or an order, the one in effect is `selected`: a
///   check stands at its end, in the label's colour, and VoiceOver is told it is selected.
/// - **Title.** `title` is a quiet line over the rows, and the sheet's title in a narrow window. `titleTrailing` puts a
///   piece at that line's end, in the title's type and colour: a count.
/// - **A sheet in a narrow window.** `presentation` is `.adaptive` by default: in a narrow window, an iPhone held
///   upright, the menu is a sheet from the bottom, in a wider one a panel beside the anchor. In the sheet the rows are
///   as wide as the sheet, a drag down closes it, and the shortcuts are not written. `.popover` and `.sheet` choose one
///   of the two in every window. It is chosen as the menu opens, and does not change until it closes.
enum MenuSamples: DemoSamples {
    static let api = [
        "PantrixMenu", "PantrixMenuItem", "PantrixPopoverSide", "PantrixPopoverAlignment", "PantrixMenuStyle",
        "PantrixMenuColors", "PantrixOverlayPresentation"
    ]

    static let examples = [
        DemoExample("Row actions") { MenuRowActionsSample() },
        DemoExample("Icon and shortcut") { MenuIconsAndShortcutsSample() },
        DemoExample("Chosen row") { MenuSelectedRowSample() },
        DemoExample("Second line") { MenuSupportingTextSample() },
        DemoExample("A title, and a number at the row's end") { MenuTitleAndTrailingTextSample() },
        DemoExample("Side and alignment") { MenuSideAndAlignmentSample() },
        DemoExample("At the edge") { MenuAtTheEdgeSample() },
        DemoExample("A long list") { MenuManyRowsSample() },
        DemoExample("Width") { MenuWidthsSample() },
        DemoExample("Its own style") { MenuOwnStyleSample() },
        DemoExample("Its own colours") { MenuOwnColorsSample() },
        DemoExample("In a part in another theme") { MenuInTheOtherThemeSample() },
        DemoExample("In a dialog") { MenuInADialogSample() },
        DemoExample("A sheet in a narrow window", windowed: true) { MenuAdaptiveSample() },
        DemoExample("A row that keeps the menu open") { MenuStaysOpenSample() }
    ]
}

/// At its plainest: a file's "more" button opens the menu. Whether the menu is open is the screen's state, which
/// `visible` is bound to: the button sets it to true, and the menu sets it to false. The row that deletes is under a
/// `PantrixDivider` and, with `destructive`, in the theme's `danger` colour.
///
/// Pick a row: the menu closes first, and then the row's `action` runs; the card's "Last event" line says what happened
/// last. A press outside and Escape only close it. `onDismiss` is not the library's but this page's own: a few lines on
/// the binding, at the end of the code, that tell when the menu has closed.
///
/// The rows of a menu given a `tagKey` are named inside it for automation: the tag of the "Delete" row here is
/// `Menu_row_actions.MenuItem_delete`, and it cannot be mixed up with another menu's "Delete" row.
private struct MenuRowActionsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        HStack(spacing: 0) {
            PantrixText(String(localized: "Report.pdf"))
            PantrixMenu(
                visible: $isOpen.onDismiss { log(String(localized: "File actions closed")) },
                tagKey: "row_actions"
            ) {
                PantrixIconButton(
                    .moreHorizontal,
                    accessibilityLabel: String(localized: "Actions for Report.pdf"),
                    tagKey: "open_row_actions"
                ) {
                    isOpen = true
                }
            } content: {
                PantrixMenuItem(String(localized: "Rename"), tagKey: "rename") {
                    log(String(localized: "Rename chosen"))
                }
                PantrixMenuItem(String(localized: "Duplicate"), tagKey: "duplicate") {
                    log(String(localized: "Duplicate chosen"))
                }
                PantrixDivider()
                PantrixMenuItem(String(localized: "Delete"), destructive: true, tagKey: "delete") {
                    log(String(localized: "Delete chosen"))
                }
            }
        }
    }
}

extension Binding where Value == Bool {
    /// The same binding, which also runs `action` as what it opens closes itself.
    fileprivate func onDismiss(_ action: @escaping () -> Void) -> Binding<Bool> {
        Binding {
            wrappedValue
        } set: {
            wrappedValue = $0
            if !$0 { action() }
        }
    }
}

/// `icon` draws an icon before the label: in the label's colour and at the style's icon size. The icon is a picture of
/// what the label says; VoiceOver reads the label alone. `shortcut` shows the keys that do the same thing at the end of
/// the row. A shortcut is only shown and read out: binding the keys is the app's job. `presentation: .popover` keeps
/// the menu a panel on a phone too: a sheet does not write the shortcuts.
///
/// `.disabled(true)` draws the row faded: "Move to folder" takes no press, and the arrow keys skip it. `destructive`
/// draws both the label and the icon in the destructive colour.
private struct MenuIconsAndShortcutsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixMenu(
            visible: $isOpen.onDismiss { log(String(localized: "File menu closed")) },
            presentation: .popover,
            tagKey: "file"
        ) {
            PantrixButton(String(localized: "File"), variant: .outline, tagKey: "open_file") { isOpen = true }
        } content: {
            PantrixMenuItem(String(localized: "Search"), icon: .search, shortcut: "⌘F", tagKey: "search") {
                log(String(localized: "Search chosen"))
            }
            PantrixMenuItem(String(localized: "Refresh"), icon: .refresh, shortcut: "⌘R", tagKey: "refresh") {
                log(String(localized: "Refresh chosen"))
            }
            PantrixMenuItem(String(localized: "Move to folder"), icon: .folder, tagKey: "move") {
                log(String(localized: "Move to folder chosen"))
            }
            .disabled(true)
            PantrixDivider()
            PantrixMenuItem(
                String(localized: "Delete"),
                icon: .delete,
                shortcut: "⌘⌫",
                destructive: true,
                tagKey: "delete"
            ) {
                log(String(localized: "Delete chosen"))
            }
        }
    }
}

/// A menu whose rows each choose one thing: the list's order. The one in effect is `selected`: a check stands at its
/// end, in the label's colour, and VoiceOver is told it is selected. Choose another order: the check moves to its row,
/// and the button writes the new order.
private struct MenuSelectedRowSample: View {
    @State private var isOpen = false
    @State private var order = ListOrder.newest

    var body: some View {
        PantrixMenu(visible: $isOpen, tagKey: "order") {
            PantrixButton(String(localized: "Sort: \(order.label)"), variant: .outline, tagKey: "open_order") {
                isOpen = true
            }
        } content: {
            ForEach(ListOrder.allCases, id: \.self) { choice in
                PantrixMenuItem(choice.label, selected: choice == order, tagKey: choice.rawValue) { order = choice }
            }
        }
    }
}

/// How a list is sorted. Its key for tests is the same in every language, and its label is not.
private enum ListOrder: String, CaseIterable {
    case newest, oldest, name

    var label: String {
        switch self {
        case .newest: String(localized: "Newest first")
        case .oldest: String(localized: "Oldest first")
        case .name: String(localized: "By name")
        }
    }
}

/// `supportingText` puts a second, smaller line under the label: what the choice leads to. Here, under each language,
/// the site's address in it, set in the code type (`supportingTextStyle`), in a quieter colour than the label. The row
/// grows to hold it; VoiceOver reads the second line after the label. The second line runs to two lines at the most,
/// and the rest is cut.
private struct MenuSupportingTextSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var language = SiteLanguage.turkish

    var body: some View {
        PantrixMenu(visible: $isOpen, tagKey: "language") {
            PantrixButton(
                String(localized: "Language: \(language.name)"),
                variant: .outline,
                tagKey: "open_language"
            ) {
                isOpen = true
            }
        } content: {
            ForEach(SiteLanguage.allCases, id: \.self) { choice in
                PantrixMenuItem(
                    choice.name,
                    selected: choice == language,
                    supportingText: choice.address,
                    supportingTextStyle: theme.typography.code,
                    tagKey: "language_\(choice.rawValue)"
                ) {
                    language = choice
                }
            }
        }
    }
}

/// The site's languages: each by its own name, and with the site's address in it.
private enum SiteLanguage: Int, CaseIterable {
    case turkish, english, arabic

    var name: String {
        switch self {
        case .turkish: "Türkçe"
        case .english: "English"
        case .arabic: "العربية"
        }
    }

    var address: String {
        switch self {
        case .turkish: "pantrixui.com/tr"
        case .english: "pantrixui.com/en"
        case .arabic: "pantrixui.com/ar"
        }
    }
}

/// `title` is a quiet line at the top of the menu, before its rows, that says what is chosen; in a narrow window, where
/// the menu is a sheet, it is the sheet's title, and VoiceOver says it as the menu opens. `trailingText` is a short
/// text at the row's end: here how many documents there are of each format, in the code's type (`trailingTextStyle`).
///
/// `titleTrailing` puts a piece of the app's own at the end of the title's line, in the title's type and colour: here,
/// how many formats there are. In the sheet it stands at the end of the title too, and VoiceOver reads it after the
/// title.
private struct MenuTitleAndTrailingTextSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var format = DocumentFormat.json

    var body: some View {
        PantrixMenu(visible: $isOpen, title: String(localized: "The document's format"), tagKey: "format") {
            PantrixButton(String(localized: "Format: \(format.name)"), variant: .outline, tagKey: "open_format") {
                isOpen = true
            }
        } content: {
            ForEach(DocumentFormat.allCases, id: \.self) { choice in
                PantrixMenuItem(
                    choice.name,
                    selected: choice == format,
                    trailingText: "\(choice.documents)",
                    trailingTextStyle: theme.typography.code,
                    tagKey: choice.rawValue
                ) {
                    format = choice
                }
            }
        } titleTrailing: {
            PantrixText(String(localized: "3 formats"))
        }
    }
}

/// A document's format, and how many documents there are of it.
private enum DocumentFormat: String, CaseIterable {
    case json, csv, yaml

    var name: String { rawValue.uppercased() }

    var documents: Int {
        switch self {
        case .json: 12
        case .csv: 3
        case .yaml: 0
        }
    }
}

/// `side` says which side of the anchor the panel opens on, and `alignment` how it lines up along that side. Unless
/// told otherwise the menu is below its anchor and hangs from the anchor's start edge: `side: .bottom` and `alignment:
/// .start`. The two types, `PantrixPopoverSide` and `PantrixPopoverAlignment`, are the popover's; the menu shares them.
///
/// Start and End follow the reading direction: in a left-to-right layout Start is the left. While the panel is beside
/// the anchor (Start or End) the alignment is vertical: Start makes the top edges meet, and End the bottom edges.
///
/// Where the side asked for has no room the menu takes the opposite side: pick Top and open the menu while the button
/// is near the top edge of the window. With room on neither side the menu keeps the side asked for and slides inside
/// the window, over its anchor.
///
/// `presentation: .popover`: the menu is a panel in a narrow window too, not a sheet; its side and alignment show on a
/// phone as well.
private struct MenuSideAndAlignmentSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var side = PantrixPopoverSide.bottom
    @State private var alignment = PantrixPopoverAlignment.start

    var body: some View {
        PantrixSegmentButton(options: sides, selected: $side, tagKey: "menu_side")
        PantrixSegmentButton(options: alignments, selected: $alignment, tagKey: "menu_alignment")
        PantrixMenu(
            visible: $isOpen.onDismiss { log(String(localized: "Menu closed")) },
            side: side,
            alignment: alignment,
            presentation: .popover,
            tagKey: "placed_menu"
        ) {
            PantrixButton(String(localized: "Open"), variant: .outline, tagKey: "open_placed_menu") { isOpen = true }
        } content: {
            PantrixMenuItem("side: .\(side)", tagKey: "side") { log(String(localized: "Side row chosen")) }
            PantrixMenuItem("alignment: .\(alignment)", tagKey: "alignment") {
                log(String(localized: "Alignment row chosen"))
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Start and End are the left or the right by the reading direction.
    private var sides: [PantrixSegmentOption<PantrixPopoverSide>] {
        [
            PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
            PantrixSegmentOption(value: .bottom, label: String(localized: "Bottom"), tagKey: "bottom"),
            PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
            PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
        ]
    }

    private var alignments: [PantrixSegmentOption<PantrixPopoverAlignment>] {
        [
            PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
            PantrixSegmentOption(value: .center, label: String(localized: "Centre"), tagKey: "center"),
            PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
        ]
    }
}

/// A "more" button near the end edge of the window. A menu hangs from the start edge of its anchor; with the button
/// near the edge, the panel would run out of the window. It does not: it shifts to stay the style's `margin` in from
/// the edge. In a narrow window the menu would be a sheet; `presentation: .popover` keeps it a panel in every window.
///
/// It is the window that counts, and not the card. In a window wide enough to have room for the panel beside the card,
/// as an iPad's can be, the panel does not shift, and hangs from the start edge of the button.
private struct MenuAtTheEdgeSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixMenu(
            visible: $isOpen.onDismiss { log(String(localized: "Menu at the edge closed")) },
            presentation: .popover,
            tagKey: "edge"
        ) {
            PantrixIconButton(
                .moreHorizontal,
                accessibilityLabel: String(localized: "Folder actions"),
                tagKey: "open_edge"
            ) {
                isOpen = true
            }
        } content: {
            PantrixMenuItem(String(localized: "Share folder"), icon: .person, tagKey: "share") {
                log(String(localized: "Share folder chosen"))
            }
            PantrixMenuItem(String(localized: "Add to favourites"), icon: .star, tagKey: "favourite") {
                log(String(localized: "Add to favourites chosen"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

/// Thirty rows do not fit the style's tallest height (`maxHeight` of `PantrixMenuStyle`): the panel stays at that
/// height and the rows scroll inside it. On a keyboard End goes to the last row and Home to the first; the row the keys
/// go to comes into view.
///
/// `presentation: .popover`: a panel in a narrow window too. In a sheet the rows scroll inside the sheet, which is as
/// tall as the window at the most.
private struct MenuManyRowsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixMenu(
            visible: $isOpen.onDismiss { log(String(localized: "Version menu closed")) },
            presentation: .popover,
            tagKey: "versions"
        ) {
            PantrixButton(String(localized: "Choose a version"), variant: .outline, tagKey: "open_versions") {
                isOpen = true
            }
        } content: {
            ForEach((1...30).reversed(), id: \.self) { number in
                PantrixMenuItem(String(localized: "Version \(number).0"), tagKey: "version_\(number)") {
                    log(String(localized: "Version \(number).0 chosen"))
                }
            }
        }
    }
}

/// The panel is as wide as its longest row, between the style's narrowest and widest widths (`minWidth` and `maxWidth`
/// of `PantrixMenuStyle`). The labels of the "Short" menu are shorter than the narrowest width: the panel stays at that
/// width. The first label of the "Long" menu does not fit the widest panel: it is cut at one line.
///
/// `presentation: .popover`: a sheet is as wide as the window; both menus are panels so that the panel's width shows in
/// a narrow window too.
private struct MenuWidthsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isShortOpen = false
    @State private var isLongOpen = false

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixMenu(
                visible: $isShortOpen.onDismiss { log(String(localized: "Short menu closed")) },
                presentation: .popover,
                tagKey: "narrow"
            ) {
                PantrixButton(String(localized: "Short"), variant: .outline, tagKey: "open_narrow") {
                    isShortOpen = true
                }
            } content: {
                PantrixMenuItem(String(localized: "Open"), tagKey: "open") { log(String(localized: "Open chosen")) }
                PantrixMenuItem(String(localized: "Delete"), tagKey: "delete") {
                    log(String(localized: "Delete chosen"))
                }
            }
            PantrixMenu(
                visible: $isLongOpen.onDismiss { log(String(localized: "Long menu closed")) },
                presentation: .popover,
                tagKey: "wide"
            ) {
                PantrixButton(String(localized: "Long"), variant: .outline, tagKey: "open_wide") {
                    isLongOpen = true
                }
            } content: {
                PantrixMenuItem(
                    String(localized: "Open Report.pdf for editing together with everyone in the shared folder"),
                    tagKey: "long"
                ) {
                    log(String(localized: "Long row chosen"))
                }
                PantrixMenuItem(String(localized: "Copy"), tagKey: "copy") { log(String(localized: "Copy chosen")) }
            }
        }
    }
}

/// `style` changes this menu's geometry alone: the fields of `PantrixMenuStyle` that are set change, and the rest comes
/// from the theme's style. Here the panel's corners are the theme's large corner (`shape: .large`), the panel is at
/// least 240 points wide, its rows are 56 points tall and their icons 28 points.
///
/// The style given to a menu draws its rows too; `PantrixMenuItem` takes no style of its own. The width and the height
/// that are given scale with the theme's density; the corners and the icon's size do not.
///
/// `presentation: .popover`: a sheet's corners and width are the sheet's, and there the panel's style draws only the
/// rows; the menu is a panel so that the style shows in a narrow window too.
private struct MenuOwnStyleSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixMenu(
            visible: $isOpen,
            style: PantrixMenuStyle(shape: .large, minWidth: 240, itemHeight: 56, iconSize: .fixed(28)),
            presentation: .popover,
            tagKey: "account"
        ) {
            PantrixButton(String(localized: "Account"), variant: .outline, tagKey: "open_account") { isOpen = true }
        } content: {
            PantrixMenuItem(String(localized: "Profile"), icon: .person, tagKey: "profile") {}
            PantrixMenuItem(String(localized: "Inbox"), icon: .inbox, tagKey: "inbox") {}
            PantrixMenuItem(String(localized: "Favourites"), icon: .star, tagKey: "favourites") {}
        }
    }
}

/// `colors` gives the menu the colours that are set in place of the theme's: here the app's own purple, which is in
/// none of the theme's roles. Only the fields of `PantrixMenuColors` that are set change, and the rest stay the
/// theme's. The row that deletes (`destructive`) is given a colour that reads on this fill as well: the theme's
/// `danger` reads on the theme's own grounds alone.
///
/// The theme's secondary and disabled text colours are for the theme's own grounds alone. On this fill the shortcut is
/// drawn in the row's colour, and a row that cannot be chosen in a share of that colour. The line between the groups is
/// given no colour: on the fill it too is a share of the row's colour. `presentation: .popover` keeps the shortcut and
/// the panel's border in view on a phone: a sheet has neither.
///
/// On a fill that no role has, `content` is given too: the theme does not know what reads on that fill. Where the fill
/// is the colour of one of the theme's roles, such as `theme.colors.primary.container`, the rows take the colour the
/// theme pairs with it by themselves.
private struct MenuOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let own = theme.ownColor
        PantrixMenu(
            visible: $isOpen.onDismiss { log(String(localized: "Pro menu closed")) },
            colors: PantrixMenuColors(
                container: own.container,
                content: own.onContainer,
                destructive: theme.colors.danger.onContainer,
                border: own.color
            ),
            presentation: .popover,
            tagKey: "pro_menu"
        ) {
            PantrixButton("Pro", variant: .outline, tagKey: "open_pro_menu") { isOpen = true }
        } content: {
            PantrixMenuItem(String(localized: "Upgrade plan"), icon: .star, shortcut: "⌘U", tagKey: "upgrade") {
                log(String(localized: "Upgrade plan chosen"))
            }
            PantrixMenuItem(String(localized: "Invoices"), icon: .folder, tagKey: "invoices") {
                log(String(localized: "Invoices chosen"))
            }
            .disabled(true)
            PantrixDivider()
            PantrixMenuItem(
                String(localized: "End subscription"),
                icon: .close,
                destructive: true,
                tagKey: "cancel_plan"
            ) {
                log(String(localized: "End subscription chosen"))
            }
        }
    }
}

/// A part in the opposite colours of the page, and a menu opened from inside it. The part is a second theme
/// (`PantrixTheme(darkTheme:)`): dark on a light page, light on a dark one. The menu is called inside that theme, so it
/// is in that theme's colours: though it is drawn in a layer of its own over the whole window, it carries the theme of
/// the place it was called from.
private struct MenuInTheOtherThemeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixTheme(darkTheme: !theme.isDark) {
            PantrixSurface {
                PantrixMenu(
                    visible: $isOpen.onDismiss { log(String(localized: "The part's menu closed")) },
                    tagKey: "menu_in_part"
                ) {
                    PantrixButton(String(localized: "Open from this part"), tagKey: "open_menu_in_part") {
                        isOpen = true
                    }
                } content: {
                    PantrixMenuItem(String(localized: "Refresh this part"), icon: .refresh, tagKey: "refresh_part") {
                        log(String(localized: "Refresh this part chosen"))
                    }
                    PantrixMenuItem(
                        String(localized: "Remove this part"),
                        icon: .close,
                        destructive: true,
                        tagKey: "remove_part"
                    ) {
                        log(String(localized: "Remove this part chosen"))
                    }
                }
                .padding(theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// A menu opened from inside a dialog. The menu is above the dialog, in a layer of its own: Escape closes the menu
/// first, and the dialog the next time. A press outside the menu but inside the dialog also closes the menu alone.
private struct MenuInADialogSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isDialogOpen = false
    @State private var isMenuOpen = false

    var body: some View {
        PantrixButton(String(localized: "File details…"), variant: .outline, tagKey: "open_file_dialog") {
            isDialogOpen = true
        }
        .pantrixDialog(
            visible: $isDialogOpen.onDismiss { log(String(localized: "File details closed")) },
            title: String(localized: "Report.pdf"),
            message: String(localized: "2.4 MB. Modified yesterday."),
            tagKey: "file_dialog"
        ) {
            PantrixButton(String(localized: "Close"), variant: .text, tagKey: "close_file_dialog") {
                isDialogOpen = false
                log(String(localized: "File details closed"))
            }
        } content: {
            PantrixMenu(
                visible: $isMenuOpen.onDismiss { log(String(localized: "Share menu closed")) },
                tagKey: "share"
            ) {
                PantrixButton(String(localized: "Share"), variant: .outline, tagKey: "open_share") {
                    isMenuOpen = true
                }
            } content: {
                PantrixMenuItem(String(localized: "Copy link"), tagKey: "copy_link") {
                    log(String(localized: "Copy link chosen"))
                }
                PantrixMenuItem(String(localized: "Send by email"), tagKey: "send_mail") {
                    log(String(localized: "Send by email chosen"))
                }
            }
        }
    }
}

/// The same menu by the window's width: pick "Narrow" in the card's window selector and the menu opens as a sheet from
/// the bottom; in "Wide" it is a panel beside the button. In the sheet the rows are as wide as the sheet, a drag down
/// or a press on the scrim closes it, and "Delete" stays red. The shortcuts are not written in the sheet, which is
/// there for a finger.
///
/// The menu is chosen as it opens: while it is open the sheet stays a sheet and the panel a panel, even if the window
/// changes; the next opening goes by the new window. This is the default; `presentation: .adaptive` is written only so
/// that it shows.
private struct MenuAdaptiveSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        HStack(spacing: 0) {
            PantrixText(String(localized: "Slides.key"))
            PantrixMenu(visible: $isOpen, presentation: .adaptive, tagKey: "adaptive_menu") {
                PantrixIconButton(
                    .moreHorizontal,
                    accessibilityLabel: String(localized: "Actions for Slides.key"),
                    tagKey: "open_adaptive_menu"
                ) {
                    isOpen = true
                }
            } content: {
                PantrixMenuItem(String(localized: "Share"), icon: .upload, shortcut: "⇧⌘S", tagKey: "share") {
                    log(String(localized: "Share chosen"))
                }
                PantrixMenuItem(String(localized: "Copy"), icon: .copy, shortcut: "⌘C", tagKey: "copy") {
                    log(String(localized: "Copy chosen"))
                }
                PantrixDivider()
                PantrixMenuItem(String(localized: "Delete"), destructive: true, tagKey: "delete") {
                    log(String(localized: "Delete chosen"))
                }
            }
        }
        // The card's window is as tall as the example: it is kept tall so that a sheet opened in it has room.
        .frame(height: 280, alignment: .top)
    }
}

/// A row that does not close the menu (`PantrixMenuItem(closes: false)`): "Change role" opens the roles in the menu's
/// place, with a way back. Choosing a role closes the menu.
private struct MenuStaysOpenSample: View {
    @State private var isOpen = false
    @State private var isChoosingARole = false
    @State private var role = MemberRole.member

    var body: some View {
        PantrixMenu(visible: $isOpen, tagKey: "member") {
            PantrixButton(String(localized: "Member: \(role.name)"), tagKey: "open_member") {
                // Set as the menu opens and not as it closes: the rows do not change while the menu fades.
                isChoosingARole = false
                isOpen = true
            }
        } content: {
            if isChoosingARole {
                PantrixMenuItem(String(localized: "‹ Back"), closes: false, tagKey: "back") { isChoosingARole = false }
                ForEach(MemberRole.allCases, id: \.self) { choice in
                    PantrixMenuItem(choice.name, selected: choice == role, tagKey: choice.rawValue) { role = choice }
                }
            } else {
                PantrixMenuItem(String(localized: "Change role ›"), closes: false, tagKey: "change_role") {
                    isChoosingARole = true
                }
                PantrixMenuItem(String(localized: "Remove from the workspace"), destructive: true, tagKey: "remove") {}
            }
        }
    }
}

/// What a member of a workspace may do. Its key for tests is the same in every language, and its name is not.
private enum MemberRole: String, CaseIterable {
    case admin, member, viewer

    var name: String {
        switch self {
        case .admin: String(localized: "Admin")
        case .member: String(localized: "Member")
        case .viewer: String(localized: "Viewer")
        }
    }
}
