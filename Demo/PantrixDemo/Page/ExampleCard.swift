import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One example: what it shows, the running example itself, and in its place the code that draws it.
struct ExampleCard: View {
    /// What the card shows.
    private enum Showing: Hashable { case preview, code }

    @Environment(\.pantrixTheme) private var theme
    @State private var showing = Showing.preview
    @State private var window = ExampleWindow.real
    @State private var event: String?
    let example: DemoExample
    let page: DemoPage

    var body: some View {
        let text = PageTexts.shared.text(of: example, on: page)
        PantrixCard(variant: .outlined, contentPadding: EdgeInsets(), tagKey: example.key) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    heading(text.title)
                    PantrixTestScope(example.key) {
                        DocBlocks(
                            blocks: text.description,
                            style: theme.typography.footnote,
                            color: theme.colors.textSecondary
                        )
                    }
                    if example.isWindowed, showing == .preview {
                        WindowChoice(window: $window, key: example.key, folds: example.folds)
                    }
                }
                .padding(theme.spacing.lg)
                PantrixHorizontalDivider()
                switch showing {
                case .preview: ExamplePreview(example: example, code: text.code, window: window, event: $event)
                case .code: ExampleCode(text: text, key: example.key)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // An event is told in the language it happened in.
        .onChange(of: DemoSpeech.shared.language) { event = nil }
    }

    private func heading(_ title: String) -> some View {
        HStack(spacing: theme.spacing.md) {
            PantrixText(title, style: theme.typography.callout, role: .heading(level: 3))
                .frame(maxWidth: .infinity, alignment: .leading)
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: .preview, label: String(localized: "Preview"), tagKey: "preview"),
                    PantrixSegmentOption(value: .code, label: String(localized: "Code"), tagKey: "code")
                ],
                selected: Binding {
                    showing
                } set: {
                    (showing, event) = ($0, nil)
                },
                fullWidth: false,
                accessibilityLabel: title,
                tagKey: "view_\(example.key)"
            )
            .fixedSize()
        }
    }
}

/// The running example on the page's own ground, in the window that was chosen for it, and what last happened in it.
private struct ExamplePreview: View {
    @Environment(\.pantrixTheme) private var theme
    let example: DemoExample
    let code: String
    let window: ExampleWindow
    @Binding var event: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ExampleWindowFrame(window: window) {
                VStack(alignment: .leading, spacing: theme.spacing.md) { example.view }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .pantrixTextStyle(theme.typography.label)
            // An example starts again in another language: what it holds is written in the one before.
            .id(DemoSpeech.shared.language)
            .environment(\.exampleLog, ExampleLog(last: $event))
            if SwiftFile.isNamed("exampleLog", in: code) {
                let last = event ?? String(localized: "none yet")
                PantrixText(
                    String(localized: "Last event: \(last)"),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary,
                    tagKey: "log_\(example.key)"
                )
                .padding([.horizontal, .bottom], theme.spacing.lg)
                .onChange(of: event) { if let event { AccessibilityNotification.Announcement(event).post() } }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.background)
    }
}

private struct ExampleCode: View {
    @Environment(\.pantrixTheme) private var theme
    let text: ExampleText
    let key: String

    var body: some View {
        let ownNames = PageTexts.shared.ownNames(in: text.code)
        DemoCode(code: text.code, isFramed: false, tagKey: "copy_\(key)")
        if !ownNames.isEmpty {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                MarkedText(
                    ownNames.count == 1
                        ? String(
                            localized: """
                                This code calls a name that is the demo's, not the library's; in your own app, your \
                                own code takes its place:
                                """
                        )
                        : String(
                            localized: """
                                This code calls names that are the demo's, not the library's; in your own app, your \
                                own code takes their place:
                                """
                        ),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary,
                    tagKey: "own_\(key)"
                )
                ForEach(ownNames) { own in
                    DocBullet(
                        text: "`\(own.name)`: \(own.description)",
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                }
            }
            .padding([.horizontal, .bottom], theme.spacing.lg)
        }
    }
}
