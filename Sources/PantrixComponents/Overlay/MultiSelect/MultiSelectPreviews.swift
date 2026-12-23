#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Multi select") { PreviewFrame { MultiSelectSample() } }

    #Preview("Multi select, dark") { PreviewFrame(dark: true) { MultiSelectSample() } }

    private struct MultiSelectSample: View {
        @State private var days: Set<Int> = [1, 3]

        var body: some View {
            PantrixMultiSelect(
                options: (1..<8).map { .init(value: $0, label: "Day \($0)") },
                selected: $days,
                label: "Open days"
            )
        }
    }
#endif
