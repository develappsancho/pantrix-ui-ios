#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("FilledTextArea") { PreviewFrame { FilledTextAreaSample() } }

    #Preview("FilledTextArea, dark") { PreviewFrame(dark: true) { FilledTextAreaSample() } }

    private struct FilledTextAreaSample: View {
        @State private var text = "Ships in two days, and the box is recyclable."

        var body: some View {
            PantrixFilledTextArea(
                text: $text,
                label: "Comment",
                placeholder: "What did you think of it?",
                maxLength: 40
            )
            PantrixFilledTextArea(text: $text, readOnly: true, label: "Read-only", minLines: 2)
        }
    }
#endif
