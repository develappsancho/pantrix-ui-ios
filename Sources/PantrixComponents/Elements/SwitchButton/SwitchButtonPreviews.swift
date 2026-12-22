#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("SwitchButton") { PreviewFrame { SwitchButtonSample() } }

    #Preview("SwitchButton, dark") { PreviewFrame(dark: true) { SwitchButtonSample() } }

    private struct SwitchButtonSample: View {
        @State private var isOn = true

        var body: some View {
            PantrixSwitchButton(checked: $isOn, label: "Wi-Fi")
            PantrixSwitchButton(
                checked: $isOn,
                label: "Roaming",
                supportingText: "It may cost extra",
                controlPosition: .end
            )
            PantrixSwitchButton(
                checked: .constant(false),
                label: "Two-step sign-in",
                supportingText: "It is needed",
                error: true
            )
            PantrixSwitchButton(checked: .constant(true), label: "Disabled").disabled(true)
        }
    }
#endif
