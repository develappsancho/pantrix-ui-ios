#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Gantt chart") { PreviewFrame { GanttChartSample() } }

    #Preview("Gantt chart, dark") { PreviewFrame(dark: true) { GanttChartSample() } }

    private struct GanttChartSample: View {
        private func day(_ days: Double) -> Date { Date(timeIntervalSince1970: 1_780_272_000 + days * 86_400) }

        var body: some View {
            PantrixGanttChart(
                tasks: [
                    PantrixGanttTask("design", "Design", start: day(0), end: day(6), progress: 1),
                    PantrixGanttTask("build", "Build", start: day(6), end: day(18), progress: 0.4, after: ["design"]),
                    PantrixGanttTask("launch", "Launch", start: day(20), end: day(20), after: ["build"])
                ],
                today: day(10),
                weekends: true
            )
        }
    }
#endif
