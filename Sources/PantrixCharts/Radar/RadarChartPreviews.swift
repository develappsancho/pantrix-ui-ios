#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Radar chart") { PreviewFrame { RadarChartSample() } }

    #Preview("Radar chart, dark") { PreviewFrame(dark: true) { RadarChartSample() } }

    private struct RadarChartSample: View {
        var body: some View {
            PantrixRadarChart(
                series: [
                    PantrixRadarSeries(
                        key: "desktop",
                        name: "Desktop",
                        data: SampleMonth.all,
                        x: { $0.name },
                        y: { $0.desktop }
                    ),
                    PantrixRadarSeries(
                        key: "mobile",
                        name: "Mobile",
                        data: SampleMonth.all,
                        x: { $0.name },
                        y: { $0.mobile }
                    )
                ]
            )
            .frame(height: 280)
        }
    }
#endif
