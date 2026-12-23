#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Menu") { PreviewFrame { MenuSample() } }

    #Preview("Menu, dark") { PreviewFrame(dark: true) { MenuSample() } }

    private struct MenuSample: View {
        @State private var isOpen = true

        var body: some View {
            PantrixMenu(visible: $isOpen, presentation: .popover) {
                PantrixButton("File", variant: .outline) { isOpen = true }
            } content: {
                PantrixMenuItem("Copy", icon: .copy, shortcut: "⌘R") {}
                PantrixMenuItem("Newest first", selected: true) {}
                PantrixDivider()
                PantrixMenuItem("Delete", icon: .delete, destructive: true) {}
            }
        }
    }
#endif
