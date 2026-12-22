#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("SegmentButton") { PreviewFrame { SegmentButtonSample() } }

    #Preview("SegmentButton, dark") { PreviewFrame(dark: true) { SegmentButtonSample() } }

    private struct SegmentButtonSample: View {
        @State private var span = "Week"

        var body: some View {
            PantrixSegmentButton(
                options: ["Day", "Week", "Month"].map { .init(value: $0, label: $0) },
                selected: $span
            )
            PantrixSegmentButton(
                options: [
                    .init(value: "Day", label: "List", icon: .menu), .init(value: "Week", label: "Map", icon: .search),
                    .init(value: "Month", label: "Off", enabled: false)
                ],
                selected: $span,
                fullWidth: false
            )
        }
    }
#endif
