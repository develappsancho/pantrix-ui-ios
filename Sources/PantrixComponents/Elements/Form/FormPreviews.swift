#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Form") { PreviewFrame { FormSample() } }

    #Preview("Form, dark") { PreviewFrame(dark: true) { FormSample() } }

    private struct FormSample: View {
        @State private var form = PantrixFormState()

        var body: some View {
            PantrixCheckbox(
                field: form.field("terms", false, .mustBeTrue("Accept the terms first")),
                label: "I accept them"
            )
            PantrixButton("Send", form: form) { Task { await form.submit {} } }
        }
    }
#endif
