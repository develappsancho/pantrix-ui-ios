#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Code block") { PreviewFrame { CodeBlockSample() } }

    #Preview("Code block, dark") { PreviewFrame(dark: true) { CodeBlockSample() } }

    private struct CodeBlockSample: View {
        private var lines: [PantrixCodeLine] {
            var lines = PantrixCodeLine.lines(of: "let name = user.name!\nprint(name)")
            lines[0].mark = PantrixCodeMark(.danger, message: "It may be nil here.", source: "lint")
            return lines
        }

        var body: some View {
            PantrixCodeBlock(lines: lines, title: "User.swift", language: "Swift", lineNumbers: true)
            PantrixCodeBlock("swift test --package-path Tools")
        }
    }
#endif
