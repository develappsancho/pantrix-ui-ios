#if DEBUG
    import PantrixFoundation
    import SwiftUI

    /// Where a component's previews are drawn: the theme's page, light or dark, with the looks one under the other.
    struct PreviewFrame<Content: View>: View {
        var dark = false
        @ViewBuilder let content: Content

        var body: some View {
            PantrixPreviewTheme(dark: dark) { PreviewPage { content } }
        }
    }

    private struct PreviewPage<Content: View>: View {
        @Environment(\.pantrixTheme) private var theme
        @ViewBuilder let content: Content

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: theme.spacing.md) { content }
                    .padding(theme.spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(theme.colors.background)
        }
    }
#endif
