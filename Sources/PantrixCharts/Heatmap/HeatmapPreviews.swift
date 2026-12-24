#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Heatmap") { PreviewFrame { HeatmapSample() } }

    #Preview("Heatmap, dark") { PreviewFrame(dark: true) { HeatmapSample() } }

    private struct HeatmapSample: View {
        var body: some View {
            PantrixHeatmap(
                data: Array(0..<30),
                x: { $0 % 6 },
                y: { ["Mon", "Tue", "Wed", "Thu", "Fri"][$0 / 6] },
                value: { Double(($0 * 7) % 31) },
                labels: PantrixChartDataLabels()
            )
            .frame(height: 240)
        }
    }
#endif
