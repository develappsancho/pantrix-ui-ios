#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("FilledSecureTextField") { PreviewFrame { FilledSecureTextFieldSample() } }

    #Preview("FilledSecureTextField, dark") { PreviewFrame(dark: true) { FilledSecureTextFieldSample() } }

    private struct FilledSecureTextFieldSample: View {
        @State private var text = "horse"

        var body: some View {
            PantrixFilledSecureTextField(text: $text, label: "Password", supportingText: "At least 8 characters")
            PantrixFilledSecureTextField(text: $text, label: "Password", supportingText: "It is too short", error: true)
            PantrixFilledSecureTextField(text: $text, label: "PIN", showRevealButton: false, maxLength: 6)
        }
    }
#endif
