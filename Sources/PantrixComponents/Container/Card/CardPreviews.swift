#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Card") { PreviewFrame { CardSample() } }

    #Preview("Card, dark") { PreviewFrame(dark: true) { CardSample() } }

    #Preview("Card skeleton") {
        PreviewFrame { PantrixCardSkeleton(footerButtons: 2, mediaHeight: 80) }
    }

    private struct CardSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            ForEach(PantrixCardVariant.allCases, id: \.self) { variant in
                PantrixCard(variant: variant) {
                    PantrixText("Your order is on its way.")
                } header: {
                    PantrixText("Order 1042", style: theme.typography.title)
                } footer: {
                    PantrixButton("Track", variant: .text) {}
                }
            }
            PantrixCard(variant: .outlined, action: {}) { PantrixText("Open the order") }
        }
    }
#endif
