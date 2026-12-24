#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Code editor") { PreviewFrame { CodeEditorSample() } }

    #Preview("Code editor, dark") { PreviewFrame(dark: true) { CodeEditorSample() } }

    private struct CodeEditorSample: View {
        @State private var code = PantrixCodeEditorState("{\n  \"name\": \"Formatico\",\n  \"version\": 3\n}")

        var body: some View {
            PantrixCodeEditor(
                code,
                lineMarks: [2: PantrixCodeMark(.warning, message: "Version 3 is no longer read.")],
                rangeMarks: [PantrixCodeRangeMark(12..<23, PantrixCodeMark(.danger, message: "Too long."))]
            )
            .frame(height: 200)
            PantrixButton("Find") { code.find.open() }
        }
    }
#endif
