#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("AutoText") { PreviewFrame { AutoTextSample() } }

    #Preview("AutoText, dark") { PreviewFrame(dark: true) { AutoTextSample() } }

    private struct AutoTextSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            ForEach([320, 200, 120], id: \.self) { width in
                PantrixAutoText("1.250.000,00 TL", style: theme.typography.headline).frame(
                    width: width,
                    alignment: .leading
                )
            }
        }
    }
#endif
