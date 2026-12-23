#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Two panes") { PreviewFrame { TwoPaneSample() } }

    #Preview("Two panes, dark") { PreviewFrame(dark: true) { TwoPaneSample() } }

    private struct TwoPaneSample: View {
        @State private var size = PantrixPaneSize.fraction(0.4)

        var body: some View {
            PantrixTwoPane(firstSize: $size) {
                PantrixCard(variant: .filled) { PantrixText("The list") }
            } second: {
                PantrixCard(variant: .outlined) { PantrixText("What is chosen in it, beside the list") }
            }
            .frame(height: 160)
        }
    }
#endif
