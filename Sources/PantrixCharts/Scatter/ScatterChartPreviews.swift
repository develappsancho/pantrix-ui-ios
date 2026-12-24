#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Scatter chart") { PreviewFrame { ScatterChartSample() } }

    #Preview("Scatter chart, dark") { PreviewFrame(dark: true) { ScatterChartSample() } }

    private struct ScatterChartSample: View {
        var body: some View {
            PantrixScatterChart(
                series: [
                    PantrixScatterSeries(
                        key: "months",
                        name: "Months",
                        data: SampleMonth.all,
                        x: { $0.desktop },
                        y: { $0.mobile },
                        size: { $0.desktop + $0.mobile },
                        label: { $0.name }
                    )
                ],
                xAxis: PantrixChartAxis(title: "Desktop"),
                yAxis: PantrixChartAxis(title: "Mobile")
            )
            .frame(height: 260)
        }
    }
#endif
