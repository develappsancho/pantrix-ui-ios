#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Chart") { PreviewFrame { ChartSample() } }

    #Preview("Chart, dark") { PreviewFrame(dark: true) { ChartSample() } }

    private struct ChartSample: View {
        var body: some View {
            PantrixChart(
                series: [
                    PantrixBarSeries(
                        key: "visits",
                        name: "Visits",
                        data: SampleMonth.all,
                        x: { $0.name },
                        y: { $0.desktop }
                    ),
                    PantrixLineSeries(
                        key: "mobile",
                        name: "Mobile",
                        data: SampleMonth.all,
                        x: { $0.name },
                        y: { $0.mobile },
                        curve: .smooth,
                        marker: .circle
                    )
                ],
                marks: [.line(y: 250, label: "Target")],
                zoom: PantrixChartZoom(navigator: true)
            )
            .frame(height: 320)
        }
    }
#endif
