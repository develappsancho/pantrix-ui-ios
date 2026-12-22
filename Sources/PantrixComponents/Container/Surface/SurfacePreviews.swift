#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Surface") { PreviewFrame { SurfaceSample() } }

    #Preview("Surface, dark") { PreviewFrame(dark: true) { SurfaceSample() } }

    private struct SurfaceSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixSurface(shape: theme.shapes.lg, border: theme.colors.divider) { PantrixText("Outlined").padding() }
            PantrixSurface(elevation: 6) { PantrixText("Raised").padding() }
            PantrixSurface(color: theme.colors.primary.color, shape: theme.shapes.full) {
                PantrixText("Filled").padding()
            }
        }
    }
#endif
