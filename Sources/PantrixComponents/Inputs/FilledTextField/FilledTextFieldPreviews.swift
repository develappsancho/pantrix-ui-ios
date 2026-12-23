#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("FilledTextField") { PreviewFrame { FilledTextFieldSample() } }

    #Preview("FilledTextField, dark") { PreviewFrame(dark: true) { FilledTextFieldSample() } }

    private struct FilledTextFieldSample: View {
        @State private var text = ""
        @State private var name = "Ada Lovelace"

        var body: some View {
            PantrixFilledTextField(text: $text, label: "Email", placeholder: "name@example.com", showClearButton: true)
            PantrixFilledTextField(text: $name, label: "Name", supportingText: "As it is on your card") {
                PantrixIcon(.person)
            }
            PantrixFilledTextField(text: $name, label: "Name", supportingText: "It is taken", error: true)
            PantrixFilledTextField(text: $text, label: "About you", maxLength: 120, singleLine: false, minLines: 3)
            PantrixFilledTextField(text: $name, label: "Disabled").disabled(true)
        }
    }
#endif
