#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Funnel chart") { PreviewFrame { FunnelChartSample() } }

    #Preview("Funnel chart, dark") { PreviewFrame(dark: true) { FunnelChartSample() } }

    private struct FunnelChartSample: View {
        private let stages = [
            PantrixFunnelStage("visits", "Visits", 3000), PantrixFunnelStage("signups", "Sign-ups", 1240),
            PantrixFunnelStage("paid", "Paid", 310)
        ]

        var body: some View {
            PantrixFunnelChart(stages: stages).frame(height: 200)
            PantrixFunnelChart(stages: stages, shape: .steps, orientation: .horizontal, loss: PantrixFunnelLoss())
                .frame(height: 200)
        }
    }
#endif
