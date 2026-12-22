/// Breaks the comments that run past the end of a line again, which Xcode's own formatter leaves as they are.
///
/// Only a paragraph with a line that is too long is touched. A list's item keeps its indent, and a block of code is
/// left alone.
enum CommentWrapper {
    static func wrapped(_ source: String, width: Int) -> String {
        var lines: [String] = []
        var paragraph: [Substring] = []
        var isInCode = false
        func flush() {
            lines += rewrapped(paragraph, width: width)
            paragraph = []
        }
        for line in source.split(separator: "\n", omittingEmptySubsequences: false) {
            guard let comment = Comment(line) else {
                flush()
                isInCode = false
                lines.append(String(line))
                continue
            }
            if comment.text.hasPrefix("```") {
                flush()
                isInCode.toggle()
                lines.append(String(line))
            } else if isInCode || comment.text.isEmpty || comment.text.hasPrefix("|") {
                flush()
                lines.append(String(line))
            } else {
                // A new item, or a comment of another kind or place, starts a paragraph of its own.
                if comment.isItem || paragraph.last.flatMap(Comment.init)?.start != comment.start { flush() }
                paragraph.append(line)
            }
        }
        flush()
        return lines.joined(separator: "\n")
    }

    private struct Comment {
        /// The indent and the mark: `    /// `.
        let start: Substring
        /// What the comment says, without the indent of a list's item.
        let text: Substring
        /// How far the text stands from the mark.
        let indent: Int

        var isItem: Bool { text.hasPrefix("- ") }

        init?(_ line: Substring) {
            let rest = line.drop { $0 == " " }
            guard rest.hasPrefix("//"), !rest.hasPrefix("// swift-tools"), !rest.contains("lint:allow") else {
                return nil
            }
            let mark = rest.prefix { $0 == "/" }
            let said = rest.dropFirst(mark.count)
            text = said.drop { $0 == " " }
            indent = said.prefix { $0 == " " }.count
            start = line[..<said.startIndex]
        }
    }

    private static func rewrapped(_ lines: [Substring], width: Int) -> [String] {
        guard let first = lines.first.flatMap(Comment.init), lines.contains(where: { $0.count > width }) else {
            return lines.map(String.init)
        }
        let words = lines.compactMap(Comment.init).flatMap { $0.text.split(separator: " ") }
        let firstStart = first.start + String(repeating: " ", count: first.indent)
        let nextStart = firstStart + (first.isItem ? "  " : "")
        var wrapped: [String] = []
        var line = String(firstStart)
        var isEmpty = true
        for word in words {
            if !isEmpty, line.count + 1 + word.count > width {
                wrapped.append(line)
                line = String(nextStart)
                isEmpty = true
            }
            line += (isEmpty ? "" : " ") + word
            isEmpty = false
        }
        return wrapped + [line]
    }
}
