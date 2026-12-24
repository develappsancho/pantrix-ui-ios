#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Area chart") { PreviewFrame { AreaChartSample() } }

    #Preview("Area chart, dark") { PreviewFrame(dark: true) { AreaChartSample() } }

    private struct AreaChartSample: View {
        var body: some View {
            PantrixAreaChart(data: SampleMonth.all, x: { $0.name }, values: SampleMonth.both).frame(height: 220)
        }
    }
#endif
