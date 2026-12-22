#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Image") { PreviewFrame { ImageSample() } }

    #Preview("Image, dark") { PreviewFrame(dark: true) { ImageSample() } }

    private struct ImageSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixImage(.star).frame(width: 48, height: 48)
            PantrixImage(.star, tint: theme.colors.primary.color, alpha: 0.5).frame(width: 48, height: 48)
            PantrixImage(Image(systemName: "photo"), contentMode: .fill).frame(width: 120, height: 72)
        }
    }
#endif
