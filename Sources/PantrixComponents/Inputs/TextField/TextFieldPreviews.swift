#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("TextField") { PreviewFrame { TextFieldSample() } }

    #Preview("TextField, dark") { PreviewFrame(dark: true) { TextFieldSample() } }

    private struct TextFieldSample: View {
        @State private var text = ""
        @State private var name = "Ada Lovelace"

        var body: some View {
            PantrixTextField(text: $text, label: "Email", placeholder: "name@example.com", showClearButton: true)
            PantrixTextField(text: $name, label: "Name", supportingText: "As it is on your card") {
                PantrixIcon(.person)
            }
            PantrixTextField(text: $name, label: "Name", supportingText: "It is taken", error: true)
            PantrixTextField(text: $text, label: "About you", maxLength: 120, singleLine: false, minLines: 3)
            PantrixTextField(text: $name, label: "Disabled").disabled(true)
            PantrixTextField(text: $text, label: "Site", optional: true, prefix: "https://", suffix: ".com")
            PantrixTextField(
                text: $name,
                label: "Name",
                style: PantrixTextFieldStyle(labelPlacement: .start, labelWidth: 80)
            )
        }
    }
#endif
