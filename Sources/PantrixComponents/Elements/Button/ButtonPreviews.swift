#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Button") { PreviewFrame { ButtonSample() } }

    #Preview("Button, dark") { PreviewFrame(dark: true) { ButtonSample() } }

    private struct ButtonSample: View {
        var body: some View {
            ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                HStack {
                    PantrixButton("\(variant)", variant: variant) {}
                    PantrixButton("disabled", variant: variant) {}.disabled(true)
                    PantrixButton("loading", variant: variant, loading: true) {}
                }
            }
            ForEach(PantrixButtonSize.allCases, id: \.self) { PantrixButton("\($0)", size: $0) {} }
            PantrixButton("Continue", fullWidth: true) {
            } trailingIcon: {
                PantrixIcon(.arrowForward)
            }
        }
    }
#endif
