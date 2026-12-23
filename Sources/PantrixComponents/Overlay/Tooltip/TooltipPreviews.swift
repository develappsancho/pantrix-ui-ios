#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Tooltip") { PreviewFrame { TooltipSample() } }

    #Preview("Tooltip, dark") { PreviewFrame(dark: true) { TooltipSample() } }

    private struct TooltipSample: View {
        @State private var isUp = PantrixTooltipState(initiallyVisible: true)

        var body: some View {
            PantrixTooltip("Refresh", side: .bottom, state: isUp) {
                PantrixIconButton(.refresh, accessibilityLabel: "Refresh") {}
            }
        }
    }
#endif
