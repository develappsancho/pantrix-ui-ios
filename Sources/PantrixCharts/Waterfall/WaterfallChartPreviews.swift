#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Waterfall chart") { PreviewFrame { WaterfallChartSample() } }

    #Preview("Waterfall chart, dark") { PreviewFrame(dark: true) { WaterfallChartSample() } }

    private struct WaterfallChartSample: View {
        var body: some View {
            PantrixWaterfallChart(
                data: SampleMonth.all,
                x: { $0.name },
                y: { $0.desktop - $0.mobile },
                name: "Balance",
                labels: PantrixChartDataLabels()
            )
            .frame(height: 220)
        }
    }
#endif
