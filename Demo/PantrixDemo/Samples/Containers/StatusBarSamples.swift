import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The short bar at the bottom of a window or a pane that says how things stand: at its start a document's validity and
/// size, at its end the caret's line and column and the text's encoding. Its buttons keep the bar's height and are
/// pressed past it too.
///
/// - **Items.** `start` and `end` are lists of `PantrixStatusBarItem`: `.text` words, `.button` a button, `.item` the
///   app's own item, with its words for the menu.
/// - **Pressing.** The bar is 32 points tall and its buttons 24. A button smaller than the touch target is pressed past
///   what it draws too, above and under the bar and in half of the room beside it. So a few points of what stands over
///   the bar are the button's.
/// - **What does not fit.** It falls into the menu of the "…" button at the end, the lowest `priority` first, and of
///   two alike the later one; in the menu a button is a row that is pressed, words a row that is read.
/// - **VoiceOver.** The bar is one group, named by `accessibilityLabel` or the theme's word "Status". Words given
///   `live: true` are said each time they change; it is not given to what changes with every key, as a caret's place. A
///   selected button is read as selected.
/// - **Diagnostics.** The diagnostics measure the room a button is pressed in, and report a button its neighbours leave
///   less than the target as `smallTouchTarget`.
/// - **Automation.** With a `tagKey` the bar is `StatusBar_<tagKey>`, its items `Item_<key>` in the bar and in the menu
///   alike, and the "…" button `More_items`.
/// - **Style and colour.** `PantrixStatusBarStyle` gives the height and the room at the ends and between items,
///   `PantrixStatusBarColors` the fill, the line over the bar, the words and the selected button's colour.
enum StatusBarSamples: DemoSamples {
    static let api = [
        "PantrixStatusBar", "PantrixStatusBarItem", "PantrixStatusBarStyle", "PantrixStatusBarColors"
    ]

    static let examples = [
        DemoExample("A document's status") { StatusBarDocumentSample() },
        DemoExample("A status said when it changes") { StatusBarLiveSample() },
        DemoExample("Its own style and colours") { StatusBarOwnLookSample() }
    ]
}

/// A document's status, at the width chosen: that it is valid, in a tag, and its size, in a button that opens its
/// summary; at the end the caret's place and the text's layout. As the bar narrows, the text's layout falls into the
/// "…" menu first, and then the caret's place.
private struct StatusBarDocumentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var width = 640
    @State private var isSummaryOpen = false

    var body: some View {
        PantrixSegmentButton(
            options: [640, 320].map { width in
                PantrixSegmentOption(value: width, label: String(localized: "\(width) pt"), tagKey: "\(width)")
            },
            selected: $width,
            accessibilityLabel: String(localized: "The bar's width"),
            tagKey: "width"
        )
        PantrixText(
            isSummaryOpen
                ? String(localized: "The summary is open.")
                : String(localized: "The summary is closed: press the size."),
            color: theme.colors.textSecondary,
            tagKey: "summary"
        )
        PantrixStatusBar(
            start: [
                .item(key: "valid", label: String(localized: "Valid"), priority: 3) {
                    PantrixTag(String(localized: "Valid"), tone: .success, tagKey: "valid")
                },
                .button(
                    key: "size",
                    String(localized: "41 lines · 742 B"),
                    selected: isSummaryOpen,
                    accessibilityLabel: isSummaryOpen
                        ? String(localized: "Close the summary, 742 B") : String(localized: "Show the summary, 742 B"),
                    priority: 2
                ) {
                    isSummaryOpen.toggle()
                }
            ],
            end: [
                .text(key: "caret", String(localized: "Ln 12, Col 4"), priority: 1),
                .text(key: "layout", String(localized: "UTF-8 · LF · 2 spaces"))
            ],
            tagKey: "document"
        )
        .frame(maxWidth: CGFloat(width))
    }
}

/// A status the reader waits on: "Saving…" while it saves, "Saved" when it is done. Since it is given `live: true`,
/// VoiceOver says each change. The bar's name here is "Editor status".
private struct StatusBarLiveSample: View {
    @State private var isSaving = false

    var body: some View {
        PantrixButton(isSaving ? String(localized: "Finish") : String(localized: "Save"), tagKey: "save") {
            isSaving.toggle()
        }
        PantrixStatusBar(
            start: [
                .text(
                    key: "saved",
                    isSaving ? String(localized: "Saving…") : String(localized: "Saved"),
                    live: true
                )
            ],
            accessibilityLabel: String(localized: "Editor status"),
            tagKey: "editor"
        )
    }
}

/// In its own style and colours: a lower bar, the app's fill and line, and the selected button's colour.
private struct StatusBarOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let primary = theme.colors.primary
        PantrixStatusBar(
            start: [
                .button(key: "branch", "main", selected: true) {},
                .text(key: "changes", String(localized: "3 changes"))
            ],
            end: [.text(key: "time", "14:32")],
            style: PantrixStatusBarStyle(height: 24, gap: 12),
            colors: PantrixStatusBarColors(
                container: primary.container,
                line: primary.color,
                content: primary.onContainer,
                selected: primary.onContainer
            ),
            tagKey: "own"
        )
    }
}
