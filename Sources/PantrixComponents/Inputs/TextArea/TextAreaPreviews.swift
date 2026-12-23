#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("TextArea") { PreviewFrame { TextAreaSample() } }

    #Preview("TextArea, dark") { PreviewFrame(dark: true) { TextAreaSample() } }

    private struct TextAreaSample: View {
        @State private var text = "Ships in two days, and the box is recyclable."

        var body: some View {
            PantrixTextArea(text: $text, label: "Comment", placeholder: "What did you think of it?", maxLength: 40)
            PantrixTextArea(text: $text, readOnly: true, label: "Read-only", minLines: 2)
        }
    }
#endif
