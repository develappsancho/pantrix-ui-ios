import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A panel over the app for a short task that belongs to the screen it is opened on: choosing how to sort, filling in a
/// field or two, picking from a list, looking at the details of what was pressed. It opens from the bottom edge, where
/// a drag moves it, or from a side of the window as a side sheet. It is modal either way: nothing behind it takes a
/// press, and VoiceOver stays inside it.
///
/// `pantrixSheet` is a modifier of the view the sheet is opened from. The sheet is shown while its `visible` binding is
/// true. A press on the scrim, Escape, VoiceOver's escape gesture, a drag towards its edge and the side sheet's close
/// button set the binding to false; a control in the content that ends the sheet does so itself.
///
/// - **Along the bottom edge.** The default edge is `.bottom`: the sheet is as wide as the window, up to the style's
///   `maxWidth`, and as tall as what it holds. A drag moves it: a drag down closes it.
/// - **Side sheet.** With `edge: .end` the sheet stands at the end edge, on the left in a language written right to
///   left: it runs the height of the window, is as wide as the style's `sideWidth` and has a close button. A drag
///   towards the edge closes it. `.start` opens the same sheet from the start edge: an app's menu in a narrow window.
/// - **Edge-to-edge content.** The content spans the sheet's width: the rows of a list reach its edges, and a form
///   brings its own horizontal padding. Content that does not fit in the sheet scrolls under the title.
/// - **Half open.** With `halfOpen` a sheet whose content is taller than half the window first opens half open, its top
///   at the middle of the window. A drag up, or the keyboard coming up for a field in it, opens it fully; a drag down
///   from half open closes it.
/// - **Full screen.** With `fullScreen` the fully open sheet is as tall as the window under the status bar, however
///   short its content. `coverStatusBar` takes it under the status bar too.
/// - **A list that scrolls itself.** A long list belongs in a `List`, or in a `LazyVStack` in a `ScrollView`, with
///   `scrollContent: false`. `overscrollMovesSheet: false` makes the list do nothing but scroll: once it is at its top
///   it does not pull the sheet down, and the handle and the title still drag the sheet.
/// - **A sheet that cannot be dismissed.** With `dismissible: false` a drag, the scrim and Escape do not close it; a
///   side sheet has no close button, and a sheet that does not open half open has no handle either. The way out is a
///   control in the content.
/// - **It stays in the tree as it closes.** A closed sheet draws nothing: the view that carries it stays in the tree
///   with `visible` at false, and the sheet leaves with the theme's motion. If that view is taken out of the tree while
///   the sheet is open, the sheet is gone at once, without the motion.
/// - **Keyboard and VoiceOver.** No field in the sheet takes the focus by itself as it opens, and one being typed in
///   under it puts its keyboard away. VoiceOver moves into the sheet; `title` is its name and the heading of what it
///   holds. The handle of a sheet that opens half open is a button for VoiceOver: it opens the sheet fully and brings
///   it back.
/// - **Colour and style.** `colors` (`PantrixSheetColors`) changes the fill, the title, the handle, the close icon and
///   the scrim; `style` (`PantrixSheetStyle`) the corners that face the app, the widths, the margin kept for the scrim,
///   the shadow, the handle, how far in the title stands (`horizontalPadding`) and the button the cross stands in
///   (`closeButtonShape`). The library's own sheet has large corners, no shadow and a cross that stands alone.
enum SheetSamples: DemoSamples {
    static let api = ["View.pantrixSheet", "PantrixSheetEdge", "PantrixSheetStyle", "PantrixSheetColors"]

    static let examples = [
        DemoExample("Sorting") { SheetSortingSample() },
        DemoExample("Form") { SheetWithFormSample() },
        DemoExample("With the keyboard open") { SheetOverTheKeyboardSample() },
        DemoExample("Half-open list") { SheetHalfOpenListSample() },
        DemoExample("Full screen") { SheetFullScreenSample() },
        DemoExample("A required choice") { SheetRequiredChoiceSample() },
        DemoExample("Side sheet") { SheetSideDetailsSample() },
        DemoExample("A form in a side sheet") { SheetSideFormSample() },
        DemoExample("Menu from the start edge") { SheetStartMenuSample() },
        DemoExample("Its own colours") { SheetOwnColorsSample() },
        DemoExample("Its own style") { SheetOwnStyleSample() },
        DemoExample("In a part in another theme") { SheetInTheOtherThemeSample() },
        DemoExample("An edge by the window", windowed: true) { SheetAdaptiveEdgeSample() }
    ]
}

/// At its plainest: a title and content. A choice is the whole task: the sheet closes as soon as it is made, and there
/// is no need for a separate "OK" button.
///
/// A drag down, a press on the scrim, Escape and VoiceOver's escape gesture close the sheet by writing false into its
/// binding, which `onDismiss` hears here; a choice closes it with the example's own `isOpen = false`. The card's "Last
/// event" line says what happened last.
private struct SheetSortingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var sort = SheetSort.name

    /// The choice, which closes the sheet as it is made.
    private var choice: Binding<SheetSort> {
        Binding {
            sort
        } set: { chosen in
            sort = chosen
            isOpen = false
            log(String(localized: "Sort order: \(chosen.label)"))
        }
    }

    var body: some View {
        PantrixButton(String(localized: "Sort by: \(sort.label)"), variant: .outline, tagKey: "open_sort") {
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Sort sheet closed")) },
            title: String(localized: "Sort by"),
            tagKey: "sort_by"
        ) {
            PantrixRadioGroup(
                options: SheetSort.allCases.map {
                    PantrixRadioOption(value: $0, label: $0.label, tagKey: $0.rawValue)
                },
                selected: choice,
                tagKey: "sort"
            )
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}

/// What files are sorted by.
private enum SheetSort: String, CaseIterable {
    case name, date, size

    var label: String {
        switch self {
        case .name: String(localized: "Name")
        case .date: String(localized: "Date modified")
        case .size: String(localized: "Size")
        }
    }
}

extension Binding<Bool> {
    /// The same binding, which also runs something as the library closes what it shows: by a press on the scrim,
    /// Escape, VoiceOver's escape gesture, a drag or the close button.
    fileprivate func onDismiss(_ action: @escaping () -> Void) -> Binding<Bool> {
        Binding {
            wrappedValue
        } set: { isShown in
            wrappedValue = isShown
            if !isShown { action() }
        }
    }
}

/// A field and a button. The content reaches the sheet's edges, so the form brings its own horizontal padding:
/// `.padding(.horizontal, …)`. "Save" is disabled while the note is empty.
///
/// The focus does not move to the field as the sheet opens. Once the field is pressed, what the sheet holds stays above
/// the keyboard.
private struct SheetWithFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var note = ""

    var body: some View {
        PantrixButton(String(localized: "Add note…"), variant: .outline, tagKey: "open_note") {
            note = ""
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Note sheet closed")) },
            title: String(localized: "Add note"),
            tagKey: "note"
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                PantrixTextField(text: $note, label: String(localized: "Note"), tagKey: "note")
                PantrixButton(String(localized: "Save"), fullWidth: true, tagKey: "save_note") {
                    isOpen = false
                    log(String(localized: "Note: \(note)"))
                }
                .disabled(note.allSatisfy(\.isWhitespace))
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}

/// A sheet opened while a field of the page is being typed in. The sheet takes the keyboard: the on-screen one closes
/// as the sheet opens, and the field is drawn at rest, without its caret. What was typed in it stays as it is.
///
/// When the sheet closes the caret and the keyboard come back to the field, and the typing goes on.
///
/// Type in the field first, then press the button.
private struct SheetOverTheKeyboardSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var search = ""

    private var filters: [String] {
        [String(localized: "Shared only"), String(localized: "Last 7 days"), String(localized: "PDF files")]
    }

    var body: some View {
        PantrixTextField(text: $search, label: String(localized: "Search"), tagKey: "page_search")
            .frame(maxWidth: 360)
        PantrixButton(String(localized: "Filters…"), variant: .outline, tagKey: "open_filters") { isOpen = true }
            .pantrixSheet(
                visible: $isOpen.onDismiss { log(String(localized: "Filter sheet closed")) },
                title: String(localized: "Filters"),
                tagKey: "filters"
            ) {
                ForEach(Array(filters.enumerated()), id: \.offset) { index, filter in
                    SheetRow(text: filter, tag: "Row_filter_\(index)") {
                        isOpen = false
                        log(String(localized: "Filter: \(filter)"))
                    }
                }
            }
    }
}

/// A row that reaches the sheet's edges and can be pressed.
private struct SheetRow: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    let tag: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PantrixText(text)
                .frame(maxWidth: .infinity, minHeight: theme.platform.minTouchTarget, alignment: .leading)
                .padding(.horizontal, theme.spacing.lg)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .pantrixTestTag(tag)
    }
}

/// A long list that starts half open: the top of it is usually enough. With `halfOpen` the sheet opens up to the middle
/// of the window; a drag up opens it fully. `fullScreen` makes the fully open sheet as tall as the window under the
/// status bar.
///
/// The list scrolls itself: it is a `LazyVStack` in a `ScrollView`, and `scrollContent: false` turns off the sheet's
/// own scroll area. With `overscrollMovesSheet: false` a list that has reached its top does not pull the sheet down;
/// the handle and the title still drag the sheet.
private struct SheetHalfOpenListSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Choose a country…"), variant: .outline, tagKey: "open_countries") {
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Country sheet closed")) },
            title: String(localized: "Country"),
            halfOpen: true,
            fullScreen: true,
            overscrollMovesSheet: false,
            scrollContent: false,
            tagKey: "country"
        ) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(SheetCountries.all.enumerated()), id: \.offset) { index, country in
                        SheetRow(text: country, tag: "Row_country_\(index)") {
                            isOpen = false
                            log(String(localized: "Country: \(country)"))
                        }
                    }
                }
                .padding(.bottom, theme.spacing.lg)
            }
            .pantrixTestTag("List_countries")
        }
    }
}

/// More countries than fit the window, in the order of the language's own alphabet.
private enum SheetCountries {
    static var all: [String] {
        String(
            localized: """
                Argentina, Australia, Austria, Belgium, Brazil, Bulgaria, Canada, Chile, China, Colombia, Czechia, \
                Denmark, Egypt, Estonia, Finland, France, Germany, Greece, Hungary, Iceland, India, Indonesia, \
                Ireland, Italy, Japan, Kenya, Latvia, Lithuania, Malaysia, Mexico, Morocco, Netherlands, New Zealand, \
                Norway, Peru, Poland, Portugal, Romania, Singapore, Slovakia, South Africa, South Korea, Spain, \
                Sweden, Switzerland, Thailand, Tunisia, Türkiye, Ukraine, United Kingdom, Vietnam
                """
        )
        .components(separatedBy: ", ")
    }
}

/// Like a screen of its own: with `fullScreen` the fully open sheet is as tall as the window under the status bar,
/// however short its content. With `coverStatusBar` it reaches under the status bar too and is as tall as the whole
/// window: its top corners square off there, and its handle and title stay below the bar.
///
/// The files are filtered as you type in the field; the sheet's height does not change even when the list gets shorter.
/// The search starts empty each time the sheet opens.
private struct SheetFullScreenSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var query = ""

    private var files: [String] {
        [
            String(localized: "Report.pdf"), String(localized: "Budget.xlsx"), String(localized: "Presentation.key"),
            String(localized: "Notes.txt"), String(localized: "Contract.pdf"), "Logo.svg"
        ]
    }

    var body: some View {
        PantrixButton(String(localized: "Search files…"), variant: .outline, tagKey: "open_search") {
            query = ""
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Search sheet closed")) },
            title: String(localized: "Search files"),
            fullScreen: true,
            coverStatusBar: true,
            tagKey: "search"
        ) {
            PantrixTextField(text: $query, label: String(localized: "Search"), tagKey: "query")
                .padding(.horizontal, theme.spacing.lg)
            ForEach(Array(files.enumerated()), id: \.offset) { index, file in
                if theme.locale.contains(file, query) {
                    SheetRow(text: file, tag: "Row_file_\(index)") {
                        isOpen = false
                        log(String(localized: "Opened file: \(file)"))
                    }
                }
            }
        }
    }
}

/// `dismissible: false`: no handle is drawn; a drag, the scrim and Escape do nothing, and nothing but the content sets
/// `visible` to false. The buttons inside are the way out, so there is a button for every way out. It is used only
/// where a control in the sheet's content must close it.
private struct SheetRequiredChoiceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Notification permission"), variant: .outline, tagKey: "open_permission") {
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen,
            title: String(localized: "Allow notifications"),
            dismissible: false,
            tagKey: "permission"
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText(String(localized: "Shall we let you know when shared files change?"))
                PantrixButton(String(localized: "Allow"), fullWidth: true, tagKey: "allow") {
                    isOpen = false
                    log(String(localized: "Notifications allowed"))
                }
                PantrixButton(String(localized: "Not now"), variant: .text, fullWidth: true, tagKey: "not_now") {
                    isOpen = false
                    log(String(localized: "Notification permission postponed"))
                }
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}

/// `edge: .end`: the sheet comes in from the window's end edge, the right one in a left-to-right language, and is as
/// tall as the window. It is for the details of what was pressed: the list stays where it is, and the details come in
/// from the side.
///
/// The close button, the scrim, Escape, VoiceOver's escape gesture and a drag towards the edge close it. A side sheet
/// does not open half open and is never full screen: those parameters are for a sheet along the bottom edge only.
private struct SheetSideDetailsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    private var details: [(name: String, value: String)] {
        [
            (String(localized: "Type"), String(localized: "PDF document")),
            (String(localized: "Size"), String(localized: "2.4 MB")),
            (String(localized: "Modified"), String(localized: "3 October 2026")),
            (String(localized: "Owner"), "Ada Yılmaz"),
            (String(localized: "Location"), String(localized: "Documents / Reports"))
        ]
    }

    var body: some View {
        PantrixButton(String(localized: "Report.pdf details"), variant: .outline, tagKey: "open_details") {
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Details sheet closed")) },
            title: String(localized: "Report.pdf"),
            edge: .end,
            tagKey: "details"
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                ForEach(details, id: \.name) { detail in
                    VStack(alignment: .leading, spacing: 0) {
                        PantrixText(
                            detail.name,
                            style: theme.typography.footnote,
                            color: theme.colors.textSecondary
                        )
                        PantrixText(detail.value)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}

/// The place for a form in a wide window: the page stays in view behind it. On a phone the sheet leaves only a strip of
/// the page beside it. "Save" is disabled while the name is empty.
private struct SheetSideFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var name = "Ada Yılmaz"
    @State private var title = String(localized: "Designer")

    var body: some View {
        PantrixButton(String(localized: "Edit profile…"), variant: .outline, tagKey: "open_profile") { isOpen = true }
            .pantrixSheet(
                visible: $isOpen.onDismiss { log(String(localized: "Profile sheet closed")) },
                title: String(localized: "Edit profile"),
                edge: .end,
                tagKey: "profile"
            ) {
                VStack(alignment: .leading, spacing: theme.spacing.lg) {
                    PantrixTextField(text: $name, label: String(localized: "Name"), tagKey: "name")
                    PantrixTextField(text: $title, label: String(localized: "Title"), tagKey: "title")
                    PantrixButton(String(localized: "Save"), tagKey: "save_profile") {
                        isOpen = false
                        log(String(localized: "Profile: \(name), \(title)"))
                    }
                    .disabled(name.allSatisfy(\.isWhitespace))
                }
                .padding(.horizontal, theme.spacing.lg)
            }
    }
}

/// `edge: .start`: the sheet comes from the window's start edge, from the left in a language written left to right. It
/// is an app's menu in a narrow window: the navigation that stands at the side in a wide window opens on a phone from a
/// button, and closes when a destination is chosen.
///
/// It is the side sheet the other way round: it runs the height of the window, has a close button, and a drag towards
/// the start edge closes it.
private struct SheetStartMenuSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var current = 0

    private var sections: [String] {
        [
            String(localized: "Installation"), String(localized: "Theme"), String(localized: "Forms"),
            String(localized: "Testing")
        ]
    }

    var body: some View {
        PantrixButton(String(localized: "Menu"), variant: .outline, tagKey: "open_menu") { isOpen = true }
            .pantrixSheet(visible: $isOpen, title: String(localized: "Docs"), edge: .start, tagKey: "menu") {
                ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
                    SheetRow(text: section, tag: "menu_\(index)") {
                        current = index
                        isOpen = false
                    }
                }
            }
        PantrixText(
            String(localized: "Open section: \(sections[current])"),
            color: theme.colors.textSecondary
        )
    }
}

/// The colours given with `colors` change, and the ones left out stay the theme's: here the fill, the title and the
/// handle are in the app's own purple, and the scrim is the theme's.
///
/// No role of the theme has this purple, so the colour that reads on it is the caller's to give too: the title's is
/// given here, and the text in the content takes it, as `colors` was given no `content`. Had the fill been one of the
/// theme's role colours, the title, the handle and the close icon would have taken the colour paired with that role by
/// themselves.
private struct SheetOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let own = theme.ownColor
        PantrixButton(String(localized: "What you get with Pro"), variant: .outline, tagKey: "open_pro") {
            isOpen = true
        }
        .pantrixSheet(
            visible: $isOpen.onDismiss { log(String(localized: "Pro sheet closed")) },
            title: String(localized: "Upgrade to Pro"),
            colors: PantrixSheetColors(container: own.container, title: own.onContainer, handle: own.color),
            tagKey: "pro"
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText(String(localized: "Unlimited projects, shared folders and priority support."))
                PantrixButton(String(localized: "Upgrade"), tagKey: "upgrade_plan") {
                    isOpen = false
                    log(String(localized: "Plan upgraded"))
                }
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}

/// `style` changes the geometry of this sheet alone: the corners that face the app have the theme's smallest rounding
/// (`.extraSmall`), the sheet is 420 points wide at most, and the handle is 56 points by 6. In a window wider than 420
/// points the sheet stays in the middle of the bottom edge. The fields that are not given come from the theme's style.
///
/// The second sheet comes from the side. Its title and its cross stand 24 points in (`horizontalPadding`), and the
/// cross in a button of its own with medium corners (`closeButtonShape`): as large as the theme's icon button, with the
/// theme's `border` round it. `closeContainer` and `closeBorder` of `PantrixSheetColors` give it other colours. What
/// the sheet holds brings its own padding, 24 points here too.
private struct SheetOwnStyleSample: View {
    @State private var isOpen = false
    @State private var isFilterOpen = false

    private var formats: [String] {
        [String(localized: "PDF document"), String(localized: "Word document"), String(localized: "Plain text")]
    }

    var body: some View {
        PantrixButton(String(localized: "Export…"), variant: .outline, tagKey: "open_export") { isOpen = true }
            .pantrixSheet(
                visible: $isOpen,
                title: String(localized: "Export"),
                style: PantrixSheetStyle(shape: .extraSmall, maxWidth: 420, handleWidth: 56, handleHeight: 6),
                tagKey: "export"
            ) {
                ForEach(Array(formats.enumerated()), id: \.offset) { index, format in
                    SheetRow(text: format, tag: "Row_export_\(index)") { isOpen = false }
                }
            }
        PantrixButton(String(localized: "Filters…"), variant: .outline, tagKey: "open_side_filters") {
            isFilterOpen = true
        }
        .pantrixSheet(
            visible: $isFilterOpen,
            title: String(localized: "Filters"),
            edge: .end,
            style: PantrixSheetStyle(horizontalPadding: 24, closeButtonShape: .medium),
            tagKey: "side_filters"
        ) {
            PantrixText(String(localized: "Shared only")).padding(.horizontal, 24)
        }
    }
}

/// A part in the opposite colours to the page, and a sheet opened from inside it. The part is a second theme
/// (`PantrixTheme(darkTheme:)`); the view that carries the sheet is inside that theme, so the sheet is in its colours:
/// if the part is dark, so is the sheet.
private struct SheetInTheOtherThemeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    private var targets: [String] {
        [String(localized: "Copy link"), String(localized: "Send by email"), String(localized: "Open to the team")]
    }

    var body: some View {
        PantrixTheme(darkTheme: !theme.isDark) {
            PantrixSurface {
                PantrixButton(String(localized: "Open from this part"), tagKey: "open_sheet_in_part") { isOpen = true }
                    .padding(theme.spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .pantrixSheet(
                visible: $isOpen.onDismiss { log(String(localized: "The part's sheet closed")) },
                title: String(localized: "Share"),
                tagKey: "share"
            ) {
                ForEach(Array(targets.enumerated()), id: \.offset) { index, target in
                    SheetRow(text: target, tag: "Row_share_\(index)") {
                        isOpen = false
                        log(String(localized: "Shared: \(target)"))
                    }
                }
            }
        }
    }
}

/// `edge: .adaptive`: a full-screen sheet from the bottom in a narrow window, a side sheet in a wider one. The place
/// for a form or the details of what was pressed: it fills a phone, and stands beside the content on an iPad. Switch
/// between "Narrow" and "Wide"; a sheet that is open keeps its edge when the window changes.
private struct SheetAdaptiveEdgeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Order 1042"), tagKey: "open_adaptive_sheet") { isOpen = true }
            // The card's window is as tall as the example: it is kept tall so that a sheet opened in it has room.
            .frame(height: 280, alignment: .top)
            .pantrixSheet(
                visible: $isOpen,
                title: String(localized: "Order 1042"),
                edge: .adaptive,
                tagKey: "adaptive_sheet"
            ) {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    PantrixText(String(localized: "Three items, delivered on Tuesday."))
                    PantrixText(String(localized: "No delivery charge; the invoice came by email."))
                    PantrixButton(String(localized: "Close"), tagKey: "adaptive_sheet_close") { isOpen = false }
                }
                .padding(.horizontal, theme.spacing.lg)
            }
    }
}
