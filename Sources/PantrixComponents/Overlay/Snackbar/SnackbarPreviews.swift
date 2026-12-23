#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Snackbar") { PantrixPreviewTheme { SnackbarSample() } }

    #Preview("Snackbar, dark") { PantrixPreviewTheme(dark: true) { SnackbarSample() } }

    private struct SnackbarSample: View {
        @State private var snackbars = PantrixSnackbarState()

        var body: some View {
            ZStack {
                PantrixButton("Archive") {
                    Task { await snackbars.show("Conversation archived", actionLabel: "Undo", tone: .success) }
                }
                PantrixSnackbarHost(snackbars)
            }
        }
    }
#endif
