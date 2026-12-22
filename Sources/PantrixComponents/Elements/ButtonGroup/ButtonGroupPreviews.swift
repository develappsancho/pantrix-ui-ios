#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("ButtonGroup") { PreviewFrame { ButtonGroupSample() } }

    #Preview("ButtonGroup, dark") { PreviewFrame(dark: true) { ButtonGroupSample() } }

    private struct ButtonGroupSample: View {
        private let buttons: [PantrixGroupButton] = [
            .init("Copy", icon: .copy) {}, .init("Paste", enabled: false) {},
            .init(icon: .moreHorizontal, accessibilityLabel: "More") {}
        ]

        var body: some View {
            PantrixButtonGroup(buttons: buttons)
            PantrixButtonGroup(buttons: buttons, variant: .solid)
            PantrixButtonGroup(buttons: buttons, orientation: .vertical)
            PantrixButtonGroup(buttons: buttons, attached: false, equalWidth: true)
        }
    }
#endif
