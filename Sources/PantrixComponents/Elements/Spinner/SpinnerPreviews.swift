#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Spinner") { PreviewFrame { SpinnerSample() } }

    #Preview("Spinner, dark") { PreviewFrame(dark: true) { SpinnerSample() } }

    private struct SpinnerSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixSpinner()
            PantrixSpinner(size: 40, color: theme.colors.success.color)
        }
    }
#endif
