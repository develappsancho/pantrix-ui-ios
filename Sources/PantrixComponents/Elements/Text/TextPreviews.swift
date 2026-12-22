#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Text") { PreviewFrame { TextSample() } }

    #Preview("Text, dark") { PreviewFrame(dark: true) { TextSample() } }

    private struct TextSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixText("Display", style: theme.typography.display, role: .heading(level: 1))
            PantrixText("Title", style: theme.typography.title)
            PantrixText(
                "Body text, which wraps where its width ends and goes on in the next line.",
                style: theme.typography.body
            )
            PantrixText("Supporting text", style: theme.typography.footnote, color: theme.colors.textSecondary)
            PantrixText("One line alone, which is cut where the width it is given ends", maxLines: 1)
        }
    }
#endif
