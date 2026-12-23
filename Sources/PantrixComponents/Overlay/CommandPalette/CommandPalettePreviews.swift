#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Command palette") { PreviewFrame { CommandPaletteSample() } }

    #Preview("Command palette, dark") { PreviewFrame(dark: true) { CommandPaletteSample() } }

    private struct CommandPaletteSample: View {
        @State private var isOpen = true

        var body: some View {
            PantrixButton("Commands") { isOpen = true }
                .pantrixCommandPalette(
                    visible: $isOpen,
                    commands: [
                        PantrixCommand(
                            key: "copy",
                            label: "Copy the link",
                            group: "File",
                            icon: .copy,
                            shortcut: PantrixShortcut("c", command: true)
                        ),
                        PantrixCommand(key: "share", label: "Share", group: "File", icon: .share),
                        PantrixCommand(key: "settings", label: "Settings", group: "Go to", enabled: false)
                    ]
                ) { _ in isOpen = false }
        }
    }
#endif
