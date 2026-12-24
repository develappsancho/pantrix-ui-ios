#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Pie chart") { PreviewFrame { PieChartSample() } }

    #Preview("Pie chart, dark") { PreviewFrame(dark: true) { PieChartSample() } }

    private struct PieChartSample: View {
        private let slices = SampleMonth.all.map { PantrixPieSlice($0.name.lowercased(), $0.name, $0.desktop) }

        var body: some View {
            PantrixPieChart(slices: slices, labels: PantrixChartDataLabels()).frame(height: 240)
            PantrixPieChart(slices: slices, hole: 0.6, legend: nil, center: { PantrixText("1,274") }).frame(height: 180)
        }
    }
#endif
