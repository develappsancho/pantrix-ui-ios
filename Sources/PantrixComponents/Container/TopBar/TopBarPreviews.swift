#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Top bar") { PreviewFrame { TopBarSample() } }

    #Preview("Top bar, dark") { PreviewFrame(dark: true) { TopBarSample() } }

    #Preview("Top bar, collapsing") { PantrixPreviewTheme { CollapsingSample() } }

    private struct TopBarSample: View {
        var body: some View {
            PantrixTopBar("Orders")
            PantrixTopBar("Order 1042", subtitle: "Paid", scrolled: true) {
                PantrixBackButton {}
            } actions: {
                PantrixIconButton(.share, accessibilityLabel: "Share") {}
            }
        }
    }

    private struct CollapsingSample: View {
        @State private var bar = PantrixTopBarState()

        var body: some View {
            VStack(spacing: 0) {
                PantrixTopBar("Orders", state: bar)
                ScrollView {
                    VStack { ForEach(1..<41) { PantrixText("Order \($0)").padding() } }.frame(maxWidth: .infinity)
                }
                .topBarScroll(bar)
            }
        }
    }
#endif
