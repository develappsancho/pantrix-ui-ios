#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Empty state") { PreviewFrame { EmptyStateSample() } }

    #Preview("Empty state, dark") { PreviewFrame(dark: true) { EmptyStateSample() } }

    private struct EmptyStateSample: View {
        var body: some View {
            PantrixEmptyState("No orders yet", description: "They are listed here once they come in.", icon: .inbox) {
                PantrixButton("New order") {}
            }
        }
    }
#endif
