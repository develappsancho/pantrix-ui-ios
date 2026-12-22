#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Checkbox") { PreviewFrame { CheckboxSample() } }

    #Preview("Checkbox, dark") { PreviewFrame(dark: true) { CheckboxSample() } }

    private struct CheckboxSample: View {
        @State private var isOn = true

        var body: some View {
            PantrixCheckbox(checked: $isOn, label: "Remember me")
            PantrixCheckbox(
                checked: $isOn,
                label: "Weekly summary",
                supportingText: "Every Monday",
                controlPosition: .end
            )
            PantrixCheckbox(
                checked: .constant(false),
                label: "I accept the terms",
                supportingText: "Accept them first",
                error: true
            )
            PantrixTriStateCheckbox(state: .indeterminate, label: "All the rows") {}
            PantrixCheckbox(checked: .constant(true), label: "Disabled").disabled(true)
        }
    }
#endif
