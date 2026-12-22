#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("FileDrop") { PreviewFrame { FileDropSample() } }

    #Preview("FileDrop, dark") { PreviewFrame(dark: true) { FileDropSample() } }

    private struct FileDropSample: View {
        var body: some View {
            PantrixFileDrop(supportingText: "PDF or a picture, up to 10 MB") { _ in }
            PantrixFileDrop(isOver: true)
            PantrixFileDrop(supportingText: "This kind is not taken", error: true) { _ in }
            PantrixFileItem(name: "Quarterly report for the board 2026.pdf", size: 1_250_000, progress: 0.4) {}
            PantrixFileItem(name: "Scan.png", error: "Larger than 10 MB") {}
        }
    }
#endif
