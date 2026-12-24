#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Diff view") { PreviewFrame { DiffViewSample() } }

    #Preview("Diff view, dark") { PreviewFrame(dark: true) { DiffViewSample() } }

    private struct DiffViewSample: View {
        private let before = "{\n  \"age\": 36,\n  \"city\": \"London\"\n}"
        private let after = "{\n  \"age\": 37,\n  \"team\": \"engines\"\n}"

        var body: some View {
            PantrixDiffView(before: before, after: after, beforeTitle: "saved.json", afterTitle: "edited.json")
            PantrixDiffView(before: before, after: after, layout: .sideBySide)
        }
    }
#endif
