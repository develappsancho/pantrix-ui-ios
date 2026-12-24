#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Line chart") { PreviewFrame { LineChartSample() } }

    #Preview("Line chart, dark") { PreviewFrame(dark: true) { LineChartSample() } }

    private struct LineChartSample: View {
        var body: some View {
            PantrixLineChart(data: SampleMonth.all, x: { $0.name }, values: SampleMonth.both).frame(height: 220)
        }
    }
#endif
