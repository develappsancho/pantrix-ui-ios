import Foundation

extension PantrixCodeEditorState {
    /// The lines the selection is on, but for a last one that it only reaches the start of.
    var selectedLines: ClosedRange<Int> {
        let first = document.line(at: selection.lowerBound)
        let last = document.line(at: selection.upperBound)
        return first...(last > first && selection.upperBound == document.starts[last] ? last - 1 : last)
    }

    /// Indents by one step: each line the selection is on where it spans lines, its empty ones left as they are; else
    /// in place of the selection, as far as the next step of spaces.
    func indent(by unit: String) {
        let lines = selectedLines
        guard document.line(at: selection.lowerBound) != document.line(at: selection.upperBound) else {
            let column = selection.lowerBound - document.starts[lines.lowerBound]
            let size = unit.utf16.count
            let step = unit == "\t" ? unit : String(repeating: " ", count: size - column % size)
            return replace(selection, with: step)
        }
        edit { text in
            for line in lines.reversed() where !text.line(line).isEmpty {
                let start = text.lineStart(line)
                text.replace(start..<start, with: unit)
            }
        }
    }

    /// Takes one step of indent out of each line the selection is on: a tab where a line starts with one, else its
    /// spaces back to the step before.
    func outdent(by unit: String) {
        let step = unit == "\t" ? 4 : unit.utf16.count
        let lines = selectedLines
        edit { text in
            for line in lines.reversed() {
                let words = text.line(line)
                let spaces = words.prefix { $0 == " " }.count
                let leading = words.hasPrefix("\t") ? 1 : spaces % step == 0 ? min(step, spaces) : spaces % step
                let start = text.lineStart(line)
                if leading > 0 { text.replace(start..<(start + leading), with: "") }
            }
        }
    }

    /// Moves the lines the selection is on a line up or down, and the selection with them.
    func moveLines(down: Bool) {
        let lines = selectedLines
        guard down ? lines.upperBound < lineCount - 1 : lines.lowerBound > 0 else { return }
        let held = selection
        let block = document.starts[lines.lowerBound]..<document.range(ofLine: lines.upperBound).upperBound
        let text = document.substring(block)
        let other = document.range(ofLine: down ? lines.upperBound + 1 : lines.lowerBound - 1)
        let words = document.substring(other)
        let by = (other.count + 1) * (down ? 1 : -1)
        edit {
            if down {
                $0.replace(block.lowerBound..<other.upperBound, with: "\(words)\n\(text)")
            } else {
                $0.replace(other.lowerBound..<block.upperBound, with: "\(text)\n\(words)")
            }
            $0.selection = (held.lowerBound + by)..<(held.upperBound + by)
        }
    }

    /// Puts a copy of the lines the selection is on under them, and the selection on the copy; or over them, and the
    /// selection stays where it is, on the copy.
    func duplicateLines(down: Bool) {
        let lines = selectedLines
        let held = selection
        let block = document.starts[lines.lowerBound]..<document.range(ofLine: lines.upperBound).upperBound
        let text = document.substring(block)
        edit {
            if down {
                $0.replace(block.upperBound..<block.upperBound, with: "\n\(text)")
                let by = block.count + 1
                $0.selection = (held.lowerBound + by)..<(held.upperBound + by)
            } else {
                $0.replace(block.lowerBound..<block.lowerBound, with: "\(text)\n")
                $0.selection = held
            }
        }
    }

    /// Takes out the lines the selection is on, and puts the caret on the line that comes up in their place, at the
    /// column it was at where that line is long enough.
    func deleteLines() {
        let lines = selectedLines
        let column = selection.upperBound - document.starts[document.line(at: selection.upperBound)]
        let start = document.starts[lines.lowerBound]
        let range: Range<Int>
        if lines.upperBound < lineCount - 1 {
            range = start..<document.starts[lines.upperBound + 1]
        } else if lines.lowerBound > 0 {
            range = (start - 1)..<length
        } else {
            range = 0..<length
        }
        edit {
            $0.replace(range, with: "")
            let under = min(lines.lowerBound, $0.lineCount - 1)
            let caret = $0.lineStart(under) + min(column, $0.line(under).utf16.count)
            $0.selection = caret..<caret
        }
    }

    /// Comments the lines the selection is on out, or, where they all are, in again.
    func toggleComment(_ syntax: PantrixCodeSyntax) {
        if let line = syntax.lineComment {
            toggleLineComment(line)
        } else if let open = syntax.blockCommentStart, let close = syntax.blockCommentEnd {
            toggleBlockComment(open, close)
        }
    }

    /// Puts a line comment and a space before the lines that hold more than spaces, at the column of the least
    /// indented, or takes them out.
    private func toggleLineComment(_ prefix: String) {
        var lines = selectedLines.filter { !document.line($0).allSatisfy(\.isWhitespace) }
        if lines.isEmpty { lines = Array(selectedLines) }
        let isCommented = lines.allSatisfy { document.line($0).drop(while: \.isIndent).hasPrefix(prefix) }
        let column = lines.map { document.line($0).prefix(while: \.isIndent).count }.min() ?? 0
        edit { text in
            for line in lines.reversed() {
                let start = text.lineStart(line)
                guard isCommented else {
                    text.replace((start + column)..<(start + column), with: "\(prefix) ")
                    continue
                }
                let words = text.line(line)
                let at = words.prefix(while: \.isIndent).count
                let hasSpace = words.dropFirst(at).dropFirst(prefix.count).first == " "
                let end = start + at + prefix.utf16.count + (hasSpace ? 1 : 0)
                text.replace((start + at)..<end, with: "")
            }
        }
    }

    /// Puts a comment that is closed round what the lines hold, each end a space away, or takes it out.
    private func toggleBlockComment(_ open: String, _ close: String) {
        let lines = selectedLines
        let last = document.range(ofLine: lines.upperBound)
        let from =
            document.starts[lines.lowerBound] + document.line(lines.lowerBound).prefix(while: \.isIndent).utf16.count
        let trailing = document.line(lines.upperBound).reversed().prefix(while: \.isWhitespace).count
        let to = max(from, last.upperBound - trailing)
        let inner = document.substring(from..<to)
        let isCommented =
            inner.hasPrefix(open) && inner.hasSuffix(close) && inner.utf16.count >= open.utf16.count + close.utf16.count
        edit { text in
            guard isCommented else {
                text.replace(to..<to, with: " \(close)")
                text.replace(from..<from, with: "\(open) ")
                return
            }
            let body = inner.dropFirst(open.count).dropLast(close.count)
            let after = body.last == " " ? 1 : 0
            let before = body.count > after && body.first == " " ? 1 : 0
            text.replace((to - close.utf16.count - after)..<to, with: "")
            text.replace(from..<(from + open.utf16.count + before), with: "")
        }
    }
}

extension Character {
    /// Whether it is a space or a tab: what a line is indented by.
    fileprivate var isIndent: Bool { self == " " || self == "\t" }
}
