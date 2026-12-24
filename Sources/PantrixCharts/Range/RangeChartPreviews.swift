#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Range chart") { PreviewFrame { RangeChartSample() } }

    #Preview("Range chart, dark") { PreviewFrame(dark: true) { RangeChartSample() } }

    private struct RangeChartSample: View {
        var body: some View {
            PantrixRangeChart(
                data: SampleMonth.all,
                x: { $0.name },
                low: { min($0.desktop, $0.mobile) },
                high: { max($0.desktop, $0.mobile) },
                name: "Visits",
                curve: .smooth
            )
            .frame(height: 220)
        }
    }
#endif
