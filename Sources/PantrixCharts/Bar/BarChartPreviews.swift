#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Bar chart") { PreviewFrame { BarChartSample() } }

    #Preview("Bar chart, dark") { PreviewFrame(dark: true) { BarChartSample() } }

    private struct BarChartSample: View {
        var body: some View {
            PantrixBarChart(data: SampleMonth.all, x: { $0.name }, values: SampleMonth.both).frame(height: 220)
            PantrixBarChart(
                data: SampleMonth.all,
                x: { $0.name },
                values: SampleMonth.both,
                stacking: .normal,
                orientation: .horizontal,
                labels: PantrixChartDataLabels(total: true)
            )
            .frame(height: 220)
        }
    }
#endif
