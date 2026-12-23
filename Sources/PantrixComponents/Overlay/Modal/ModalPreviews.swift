#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Modal") { PreviewFrame { ModalSample() } }

    #Preview("Modal, dark") { PreviewFrame(dark: true) { ModalSample() } }

    private struct ModalSample: View {
        @State private var isOpen = true
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixButton("Terms of use") { isOpen = true }
                .pantrixModal(visible: $isOpen, paneTitle: "Terms of use") {
                    PantrixSurface(shape: theme.shapes.lg) {
                        PantrixText("Accept the terms of use to go on.").padding(theme.spacing.lg)
                    }
                }
        }
    }
#endif
