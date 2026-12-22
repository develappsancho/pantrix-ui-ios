#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Keycaps") { PreviewFrame { KeycapsSample() } }

    #Preview("Keycaps, dark") { PreviewFrame(dark: true) { KeycapsSample() } }

    private struct KeycapsSample: View {
        var body: some View {
            PantrixKeycaps(shortcut: PantrixShortcut("k", command: true))
            PantrixKeycaps(shortcut: PantrixShortcut("f", command: true, shift: true), size: .small)
        }
    }
#endif
