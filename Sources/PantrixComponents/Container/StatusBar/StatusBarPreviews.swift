#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Status bar") { PreviewFrame { StatusBarSample() } }

    #Preview("Status bar, dark") { PreviewFrame(dark: true) { StatusBarSample() } }

    private struct StatusBarSample: View {
        private let end: [PantrixStatusBarItem] = [
            .text(key: "caret", "Ln 12, Col 4"), .button(key: "encoding", "UTF-8") {}
        ]

        var body: some View {
            PantrixStatusBar(start: [.button(key: "size", "12 KB", selected: true) {}], end: end)
            PantrixStatusBar(start: [.text(key: "state", "Valid", priority: 1)], end: end).frame(width: 120)
        }
    }
#endif
