#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("SecureTextField") { PreviewFrame { SecureTextFieldSample() } }

    #Preview("SecureTextField, dark") { PreviewFrame(dark: true) { SecureTextFieldSample() } }

    private struct SecureTextFieldSample: View {
        @State private var text = "horse"

        var body: some View {
            PantrixSecureTextField(text: $text, label: "Password", supportingText: "At least 8 characters")
            PantrixSecureTextField(text: $text, label: "Password", supportingText: "It is too short", error: true)
            PantrixSecureTextField(text: $text, label: "PIN", showRevealButton: false, maxLength: 6)
        }
    }
#endif
