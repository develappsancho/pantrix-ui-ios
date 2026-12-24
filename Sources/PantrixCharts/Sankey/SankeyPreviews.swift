#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Sankey chart") { PreviewFrame { SankeyChartSample() } }

    #Preview("Sankey chart, dark") { PreviewFrame(dark: true) { SankeyChartSample() } }

    private struct SankeyChartSample: View {
        var body: some View {
            PantrixSankeyChart(
                nodes: [
                    PantrixSankeyNode("search", "Search"), PantrixSankeyNode("social", "Social"),
                    PantrixSankeyNode("signup", "Sign-up"), PantrixSankeyNode("left", "Left")
                ],
                links: [
                    PantrixSankeyLink(from: "search", to: "signup", value: 420),
                    PantrixSankeyLink(from: "search", to: "left", value: 580),
                    PantrixSankeyLink(from: "social", to: "signup", value: 180)
                ]
            )
            .frame(height: 240)
        }
    }
#endif
