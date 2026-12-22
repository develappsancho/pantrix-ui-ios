#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Chip") { PreviewFrame { ChipSample() } }

    #Preview("Chip, dark") { PreviewFrame(dark: true) { ChipSample() } }

    private struct ChipSample: View {
        @State private var isOn = true
        @State private var choice = "M"

        var body: some View {
            HStack {
                PantrixChip("Share", action: {})
                PantrixChip("In stock", selected: $isOn)
            }
            HStack {
                PantrixChip("Kotlin", onRemove: {})
                PantrixChip("Calendar", leadingIcon: .calendar, action: {}).disabled(true)
            }
            HStack {
                ForEach(["S", "M", "L"], id: \.self) { size in
                    PantrixChoiceChip(size, selected: size == choice) { choice = size }
                }
            }
        }
    }
#endif
