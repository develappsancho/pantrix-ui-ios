#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("RadioButton") { PreviewFrame { RadioButtonSample() } }

    #Preview("RadioButton, dark") { PreviewFrame(dark: true) { RadioButtonSample() } }

    private struct RadioButtonSample: View {
        @State private var plan = "free"

        var body: some View {
            PantrixRadioGroup(
                options: [
                    .init(value: "free", label: "Free"), .init(value: "pro", label: "Pro", supportingText: "9 a month"),
                    .init(value: "team", label: "Team", enabled: false)
                ],
                selected: $plan,
                label: "Plan"
            )
            PantrixRadioGroup(
                options: [.init(value: "free", label: "Monthly"), .init(value: "pro", label: "Yearly")],
                selected: $plan,
                orientation: .horizontal,
                supportingText: "Choose one",
                error: true
            )
        }
    }
#endif
