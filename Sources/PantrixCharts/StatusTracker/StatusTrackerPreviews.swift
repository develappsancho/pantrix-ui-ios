#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Status tracker") { PreviewFrame { StatusTrackerSample() } }

    #Preview("Status tracker, dark") { PreviewFrame(dark: true) { StatusTrackerSample() } }

    private struct StatusTrackerSample: View {
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixStatusTracker(
                blocks: (1...14).map { day in
                    PantrixStatusBlock(
                        day == 9 ? "Day \(day): down" : "Day \(day): up",
                        color: day == 9 ? theme.colors.danger.color : theme.colors.success.color
                    )
                }
            )
        }
    }
#endif
