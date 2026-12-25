import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a screen or a part of it can do, in a row: buttons with words, icon buttons, buttons that open a menu, and
/// lines between their groups. What does not fit falls into the menu of the "…" button at its end.
///
/// - **Items.** A bar is given a list of `PantrixToolbarItem`: `.button` is a button with words, which may have an icon
///   before them and a `PantrixButtonVariant`; `.iconButton` is an icon alone; `.menu` opens a choice's menu;
///   `.divider` is the line between two groups.
/// - **What does not fit.** The items make room one at a time, the lowest `priority` first and of two alike the later
///   one: a button with words and an icon is drawn as its icon, its words becoming the tooltip and the name VoiceOver
///   reads; where it still does not fit it falls into the menu, and only then does the next one give up anything. A
///   button of a higher priority keeps its words while one of a lower priority has room to give.
/// - **Menu.** In the "…" menu what fell stands in the order given, and under it `menuItems`, the rows the menu always
///   holds. A `.menu` is one row there; it opens its rows in the menu's place, under a row that goes back. Where
///   nothing fell and the menu has no rows of its own, there is no "…" button either.
/// - **Start and end.** `start` stands at the bar's start, `end` at its end, the "…" button last. A line is drawn only
///   where something stands on either side of it.
/// - **VoiceOver.** The bar is one group, by the name `accessibilityLabel` gives it.
/// - **Keyboard.** With Full Keyboard Access the left and right arrows go from button to button, the "…" one last, and
///   Home and End to the first and the last. They press nothing.
/// - **Automation.** With a `tagKey` the bar is `Toolbar_<tagKey>`, its items `Action_<key>` in the bar and in the menu
///   alike, and the "…" button `More_actions`.
/// - **Style and colour.** `PantrixToolbarStyle` gives the room between items and the line's height,
///   `PantrixToolbarColors` the line's colour; `buttonSize` is the buttons' size.
enum ToolbarSamples: DemoSamples {
    static let api = [
        "PantrixToolbar", "PantrixToolbarItem", "PantrixToolbarMenuItem", "PantrixToolbarStyle", "PantrixToolbarColors"
    ]

    static let examples = [
        DemoExample("A document's actions") { ToolbarDocumentSample() },
        DemoExample("A choice's menu, and the menu's own rows") { ToolbarMenusSample() },
        DemoExample("The button of the view shown") { ToolbarViewsSample() },
        DemoExample("Its own style and colour") { ToolbarOwnLookSample() }
    ]
}

/// A document's actions, at the width chosen: in a wide bar all of them with their words; as it narrows, the button of
/// the lowest priority is drawn as its icon first, then falls into the "…" menu, and then the next one. The copy button
/// is of the highest priority and falls last.
///
/// The width is the most the bar may take: on an iPhone held upright the card is narrower than the first of them, and
/// something has fallen there already.
private struct ToolbarDocumentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var width = 640
    @State private var pressed: String?

    var body: some View {
        PantrixSegmentButton(
            options: [640, 360, 200].map { width in
                PantrixSegmentOption(value: width, label: String(localized: "\(width) pt"), tagKey: "\(width)")
            },
            selected: $width,
            accessibilityLabel: String(localized: "The bar's width"),
            tagKey: "width"
        )
        PantrixToolbar(
            start: [
                .button(key: "format", label: String(localized: "Format"), variant: .solid, priority: 3) {
                    pressed = String(localized: "Format")
                },
                .button(key: "minify", label: String(localized: "Minify"), icon: .minus) {
                    pressed = String(localized: "Minify")
                },
                .divider(key: "made"),
                .button(key: "convert", label: String(localized: "Convert"), icon: .code) {
                    pressed = String(localized: "Convert")
                },
                .button(key: "history", label: String(localized: "History"), icon: .history, priority: 1) {
                    pressed = String(localized: "History")
                }
            ],
            end: [
                .iconButton(key: "copy", icon: .copy, label: String(localized: "Copy"), priority: 5) {
                    pressed = String(localized: "Copy")
                }
            ],
            accessibilityLabel: String(localized: "Document"),
            tagKey: "document"
        )
        .frame(maxWidth: CGFloat(width), alignment: .leading)
        PantrixText(
            pressed.map { String(localized: "Last pressed: \($0)") } ?? String(localized: "No action pressed yet."),
            color: theme.colors.textSecondary,
            tagKey: "pressed"
        )
    }
}

/// A choice's menu: the document's format, the one chosen marked. The menu's own rows, sharing and closing the
/// document, are behind the "…" button at every width; in a narrow bar the format's button falls there too, and opens
/// its rows in the menu's place.
///
/// The format's button writes the chosen format alone, "JSON"; VoiceOver reads it as "The document's format", by its
/// `accessibilityLabel`. "Validate" has one too: "Validate the document", in the bar and in the "…" menu alike.
private struct ToolbarMenusSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var format = DocumentFormat.json
    @State private var isNarrow = false
    @State private var said: String?

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: false, label: String(localized: "Wide"), tagKey: "wide"),
                PantrixSegmentOption(value: true, label: String(localized: "Narrow"), tagKey: "narrow")
            ],
            selected: $isNarrow,
            accessibilityLabel: String(localized: "The bar's width"),
            tagKey: "room"
        )
        PantrixToolbar(
            start: [
                .menu(
                    key: "format",
                    label: format.name,
                    items: DocumentFormat.allCases.map { choice in
                        PantrixToolbarMenuItem(key: choice.rawValue, label: choice.name, selected: choice == format) {
                            format = choice
                        }
                    },
                    priority: 2,
                    accessibilityLabel: String(localized: "The document's format")
                ),
                .divider(key: "line"),
                .button(
                    key: "validate",
                    label: String(localized: "Validate"),
                    accessibilityLabel: String(localized: "Validate the document")
                ) {
                    said = String(localized: "Validated")
                }
            ],
            menuItems: [
                PantrixToolbarMenuItem(key: "share", label: String(localized: "Share"), icon: .share) {
                    said = String(localized: "Shared")
                },
                PantrixToolbarMenuItem(
                    key: "close",
                    label: String(localized: "Close the document"),
                    icon: .delete,
                    destructive: true
                ) {
                    said = String(localized: "Closed")
                }
            ],
            tagKey: "editor"
        )
        .frame(maxWidth: isNarrow ? 120 : 480, alignment: .leading)
        PantrixText(
            [String(localized: "Format: \(format.name)"), said].compactMap(\.self).joined(separator: " · "),
            color: theme.colors.textSecondary,
            tagKey: "format"
        )
    }
}

/// The formats a document can be read in.
private enum DocumentFormat: String, CaseIterable {
    case json, yaml, toml

    var name: String { rawValue.uppercased() }
}

/// A document's views: each a button, the one shown `selected`. The selected button is drawn in the pale fill of
/// `.soft` whatever its variant, and VoiceOver is told it is selected, as a tab is; in a narrow bar it is a checked row
/// of the "…" menu. A button that is not selected is read as the others are.
private struct ToolbarViewsSample: View {
    @State private var shown = DocumentView.tree

    var body: some View {
        PantrixToolbar(
            start: DocumentView.allCases.map { view in
                .button(key: view.rawValue, label: view.name, selected: view == shown) { shown = view }
            },
            tagKey: "views"
        )
    }
}

/// The ways a document is shown.
private enum DocumentView: String, CaseIterable {
    case tree, table, raw

    var name: String {
        switch self {
        case .tree: String(localized: "Tree")
        case .table: String(localized: "Table")
        case .raw: String(localized: "Raw text")
        }
    }
}

/// In its own style: small buttons, less room between them, and a shorter line in the app's colour.
private struct ToolbarOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixToolbar(
            start: [
                .iconButton(key: "undo", icon: .arrowBack, label: String(localized: "Undo")) {},
                .iconButton(key: "redo", icon: .arrowForward, label: String(localized: "Redo")) {},
                .divider(key: "line"),
                .button(key: "settings", label: String(localized: "Settings"), icon: .settings) {}
            ],
            buttonSize: .small,
            style: PantrixToolbarStyle(gap: 2, dividerHeight: 16),
            colors: PantrixToolbarColors(divider: theme.colors.primary.color),
            tagKey: "own"
        )
    }
}
