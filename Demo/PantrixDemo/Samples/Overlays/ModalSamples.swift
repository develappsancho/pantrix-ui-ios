import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A modal layer of the app's own: a scrim over the whole window, and over it content the app draws. It is the layer
/// the dialog and the command palette stand on, for a layer neither of them draws: a search with filters of its own, a
/// picture shown large, an editor that fills a phone's screen.
///
/// - **What closes it.** The modal is shown while its `visible` binding is true. A press on the scrim, Escape and
///   VoiceOver's escape gesture set it to false; a control in the content that ends the modal does so itself. The
///   content enters and leaves with the theme's motion; once it has closed, nothing of the modal is drawn.
/// - **The keyboard is its own.** A field of the page that is being typed in puts its keyboard away as the modal opens,
///   and no field in the modal takes the focus by itself: no keyboard comes up unasked.
/// - **Its place.** `position` puts the content in the middle of the window or at its top: `.top`, for a search whose
///   field stays where it is. `margin` is the room left between the content and the window's safe area; it is part of
///   the scrim.
/// - **A page of its own.** A `margin` of none, content that fills itself and a `scrimColor` that is the theme's
///   background make the modal a page on a phone.
/// - **VoiceOver.** VoiceOver moves into the modal as it opens, and stays inside it; `paneTitle` is the modal's name.
///   The scrim is one "Close" button, after the content.
/// - **A fold.** Where a fold divides the window in two, the content keeps to one half: the one it was opened from, or
///   the upper one for a modal at the top of a phone that stands folded on a table. A modal opened inside a picture of
///   a window takes that picture for its window.
enum ModalSamples: DemoSamples {
    static let api = ["View.pantrixModal", "PantrixModalPosition"]

    static let examples = [
        DemoExample("A search at the top") { ModalSearchSample() },
        DemoExample("A page of its own") { ModalPageSample() },
        DemoExample("One that asks for a decision") { ModalDecisionSample() }
    ]
}

/// A search of your own, at the top of the window: the field stays where it is, and the results grow and shrink under
/// it. Escape or a press on the scrim closes it; so does a press on a result.
private struct ModalSearchSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isSearching = false
    @State private var query = ""

    /// The pages that are searched.
    private var pages: [String] {
        [
            String(localized: "Installation"), String(localized: "Themes"), String(localized: "Components"),
            String(localized: "Guides"), String(localized: "Changelog")
        ]
    }

    var body: some View {
        PantrixButton(String(localized: "Open the search"), variant: .outline, tagKey: "search") { isSearching = true }
            .pantrixModal(
                visible: $isSearching,
                position: .top,
                paneTitle: String(localized: "Search"),
                tagKey: "search"
            ) {
                PantrixSurface(shape: theme.shapes.lg, elevation: 8) {
                    VStack(alignment: .leading, spacing: 0) {
                        PantrixTextField(
                            text: $query,
                            placeholder: String(localized: "Search for a page"),
                            // The name VoiceOver gives a field that has no label.
                            accessibilityLabel: String(localized: "Search pages"),
                            tagKey: "search_query"
                        )
                        results
                    }
                    .padding(theme.spacing.md)
                }
                .frame(maxWidth: 560)
            }
    }

    /// The pages whose name holds what is typed. Each result's key is its place in the list, never its words.
    private var results: some View {
        ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
            if theme.locale.contains(page, query) {
                PantrixListItem(page, tagKey: "result_\(index)") {
                    isSearching = false
                } leading: {
                    PantrixIcon(.file)
                }
            }
        }
    }
}

/// A page on a phone: a `margin` of none, a scrim in the theme's background and content that fills itself. Behind the
/// window's bars stays the background's colour too.
private struct ModalPageSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isEditing = false
    @State private var note = String(localized: "Monday: go over the design")

    var body: some View {
        PantrixButton(String(localized: "Edit the note"), variant: .outline, tagKey: "edit") { isEditing = true }
            .pantrixModal(
                visible: $isEditing,
                margin: EdgeInsets(),
                paneTitle: String(localized: "Note"),
                scrimColor: theme.colors.background,
                tagKey: "editor"
            ) {
                VStack(alignment: .leading, spacing: theme.spacing.md) {
                    HStack(spacing: theme.spacing.sm) {
                        PantrixText(
                            String(localized: "Note"),
                            style: theme.typography.title,
                            role: .heading(level: 1)
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        PantrixButton(String(localized: "Done"), tagKey: "done") { isEditing = false }
                    }
                    PantrixTextArea(text: $note, label: String(localized: "Note"), tagKey: "note")
                }
                .padding(theme.spacing.lg)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
    }
}

/// A modal that does not close before a decision is made: a press on the scrim, Escape and VoiceOver's escape gesture
/// do nothing (`dismissOnScrimClick` and `dismissOnBack` are false); one of the two buttons in it is chosen.
private struct ModalDecisionSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isAsking = false
    @State private var isAccepted: Bool?

    var body: some View {
        PantrixButton(String(localized: "Show the terms"), variant: .outline, tagKey: "terms") { isAsking = true }
            .pantrixModal(
                visible: $isAsking,
                paneTitle: String(localized: "Terms of use"),
                dismissOnScrimClick: false,
                dismissOnBack: false,
                tagKey: "decision"
            ) {
                PantrixSurface(shape: theme.shapes.lg) {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        PantrixText(String(localized: "Accept the terms of use to go on."))
                        HStack(spacing: theme.spacing.sm) {
                            PantrixButton(String(localized: "Accept"), tagKey: "accept") { decide(true) }
                            PantrixButton(String(localized: "Decline"), variant: .outline, tagKey: "decline") {
                                decide(false)
                            }
                        }
                    }
                    .padding(theme.spacing.lg)
                }
                .frame(maxWidth: 420)
            }
        PantrixText(answer, style: theme.typography.footnote, tagKey: "answer")
    }

    private var answer: String {
        switch isAccepted {
        case nil: String(localized: "Not chosen yet")
        case true?: String(localized: "Accepted")
        case false?: String(localized: "Declined")
        }
    }

    private func decide(_ accepts: Bool) {
        isAccepted = accepts
        isAsking = false
    }
}
