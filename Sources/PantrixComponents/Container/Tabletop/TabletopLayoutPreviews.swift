#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Tabletop layout") { PreviewFrame { TabletopSample() } }

    #Preview("Tabletop layout, dark") { PreviewFrame(dark: true) { TabletopSample() } }

    private struct TabletopSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixTabletopLayout { _ in
                theme.colors.neutral.container
            } controls: { _ in
                PantrixButton("Play", fullWidth: true) {}.padding(theme.spacing.md)
            }
            .frame(height: 280)
        }
    }
#endif
