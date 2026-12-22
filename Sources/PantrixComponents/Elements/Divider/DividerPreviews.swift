#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Divider") { PreviewFrame { DividerSample() } }

    #Preview("Divider, dark") { PreviewFrame(dark: true) { DividerSample() } }

    private struct DividerSample: View {
        var body: some View {
            PantrixDivider()
            PantrixDivider(label: "or")
            PantrixDivider(label: "Earlier", align: .start, dash: PantrixDividerDash(4, gap: 4))
            HStack {
                PantrixText("Bold")
                PantrixVerticalDivider()
                PantrixText("Italic")
            }
            .frame(height: 24)
        }
    }
#endif
