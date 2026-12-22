#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Icon") { PreviewFrame { IconSample() } }

    #Preview("Icon, dark") { PreviewFrame(dark: true) { IconSample() } }

    private struct IconSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 32))], spacing: theme.spacing.md) {
                ForEach(PantrixVector.all, id: \.name) { PantrixIcon($0) }
            }
            PantrixIcon(Image(systemName: "bolt"), accessibilityLabel: "Fast", tint: theme.colors.warning.color)
        }
    }
#endif
