#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Dialog") { PreviewFrame { DialogSample() } }

    #Preview("Dialog, dark") { PreviewFrame(dark: true) { DialogSample() } }

    private struct DialogSample: View {
        @State private var isOpen = true

        var body: some View {
            PantrixButton("Delete the file") { isOpen = true }
                .pantrixDialog(
                    visible: $isOpen,
                    title: "Delete this file?",
                    message: "It cannot be brought back.",
                    icon: .delete
                ) {
                    PantrixButton("Cancel", variant: .text) { isOpen = false }
                    PantrixButton("Delete") { isOpen = false }
                }
        }
    }
#endif
