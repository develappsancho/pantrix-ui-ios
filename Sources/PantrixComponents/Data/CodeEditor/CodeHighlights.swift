import Foundation

/// What a highlighter found in the lines of an editor's text: read from the first, some at a time, and after an edit
/// only as far as the edit changed what the next line is read from.
@MainActor
final class CodeHighlights {
    let highlighter: AnyHighlighter
    private let document: CodeDocument
    /// The tokens of each line, and the state it ended in, nil for one that was not read.
    private var read: [(tokens: [PantrixCodeToken], state: AnyHighlighter.Carried)?]
    /// The first line whose reading may be of another text, and how many lines before an edit were read right.
    private var cursor = 0
    private var known = 0
    /// How far into a line its brackets are paired: a line longer than this is no code somebody reads.
    static let longLine = 10_000

    init(_ highlighter: AnyHighlighter, of document: CodeDocument) {
        self.highlighter = highlighter
        self.document = document
        read = Array(repeating: nil, count: document.lineCount)
    }

    /// Whether every line has been read.
    var isDone: Bool { cursor >= read.count }

    /// Some lines changed: the first, how many after it were taken out, and how many put in.
    func change(_ change: CodeLineChange) {
        let (line, removed, added) = change
        read.replaceSubrange(line..<(line + removed + 1), with: Array(repeating: nil, count: added + 1))
        // What was read right after the change is so still, where a line ends in the state it ended in before.
        known = max(known, cursor)
        known = known > line + removed ? known + added - removed : 0
        cursor = min(cursor, line)
        lastEdited = max(line + added, lastEdited > line ? lastEdited + added - removed : 0)
    }

    /// The last line of the edits that have not been read since.
    private var lastEdited = 0

    /// Reads on from where the reading is for a few thousandths of a second, and gives the lines that were read.
    func readOn(for time: Duration = .milliseconds(6), upTo last: Int = .max) -> Range<Int> {
        let first = cursor
        var reached = cursor
        let end = ContinuousClock.now + time
        while cursor < read.count, cursor <= last {
            let before = read[cursor]?.state
            let found = highlight(cursor)
            read[cursor] = found
            cursor += 1
            reached = cursor
            if cursor > lastEdited, let before, before == found.state, known > cursor {
                // The line ends as it ended before the edit: what follows is read as it was.
                cursor = min(known, read.count)
                known = 0
                break
            }
            if cursor.isMultiple(of: 32), ContinuousClock.now >= end { break }
        }
        if isDone { lastEdited = 0 }
        return first..<reached
    }

    private func highlight(_ line: Int) -> (tokens: [PantrixCodeToken], state: AnyHighlighter.Carried) {
        let before = line == 0 ? highlighter.initialState : read[line - 1]?.state ?? highlighter.initialState
        let found = highlighter.highlight(document.line(line), from: before)
        return (found.tokens, found.state)
    }

    /// The tokens of a line: what was read there, or, before its turn has come, read by itself from the initial state.
    func tokens(of line: Int) -> [PantrixCodeToken] {
        if let known = read[line] { return known.tokens }
        return highlighter.highlight(document.line(line), from: highlighter.initialState).tokens
    }
}

/// What tells the places in a text that are in a string or a comment, where a bracket or a quote is not closed and not
/// paired.
@MainActor
struct CodeQuiet {
    let syntax: PantrixCodeSyntax
    let highlights: CodeHighlights?
    let document: CodeDocument

    /// The strings and the comments of a line.
    func runs(on line: Int) -> [PantrixCodeToken] {
        highlights?.tokens(of: line).filter { $0.kind == .stringLiteral || $0.kind == .comment } ?? []
    }

    /// Whether the character at a place is in a string or a comment.
    func isIn(_ place: Int) -> Bool {
        let line = document.line(at: place)
        let column = place - document.starts[line]
        return runs(on: line).contains { column >= $0.start && column < $0.end }
    }

    /// Whether a caret at a place is in a string or a comment: between two of its characters, or after the last of one
    /// that runs to the line's end without being closed.
    func isCaretIn(_ place: Int) -> Bool {
        guard highlights != nil else { return false }
        let line = document.line(at: place)
        let column = place - document.starts[line]
        let text = document.line(line) as NSString
        return runs(on: line).contains { token in
            column > token.start && (column < token.end || column == token.end && !isClosed(token, in: text))
        }
    }

    private func isClosed(_ token: PantrixCodeToken, in line: NSString) -> Bool {
        guard token.end >= line.length, token.start < line.length else { return true }
        let run = line.substring(from: token.start)
        if token.kind == .stringLiteral {
            return run.count > 1 && run.first == run.last && run.first.map(syntax.quotes.contains) == true
        }
        if let comment = syntax.lineComment, run.hasPrefix(comment) { return false }
        return syntax.blockCommentEnd.map(run.hasSuffix) == true
    }
}
