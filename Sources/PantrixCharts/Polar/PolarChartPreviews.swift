#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Polar chart") { PreviewFrame { PolarChartSample() } }

    #Preview("Polar chart, dark") { PreviewFrame(dark: true) { PolarChartSample() } }

    private struct PolarChartSample: View {
        var body: some View {
            PantrixPolarChart(
                series: [
                    PantrixPolarSeries(
                        key: "desktop",
                        name: "Desktop",
                        data: SampleMonth.all,
                        x: { $0.name },
                        y: { $0.desktop }
                    )
                ],
                hole: 0.3
            )
            .frame(height: 280)
        }
    }
#endif
