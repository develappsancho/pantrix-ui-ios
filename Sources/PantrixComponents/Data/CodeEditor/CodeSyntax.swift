import Foundation

/// What a `PantrixCodeEditor` knows of the language it shows, for the help it gives while the code is written: the
/// brackets that open and close, the quotes a string stands between, and how a comment is written.
///
///     let jsonc = PantrixCodeSyntax(lineComment: "//")
///     let xml = PantrixCodeSyntax(brackets: "", blockCommentStart: "<!--", blockCommentEnd: "-->")
///
/// A bracket or a quote that is typed is closed at once where what follows the caret is a space, the line's end or a
/// closing bracket, and a closing one the editor put in is typed over. A line feed after an opening bracket indents the
/// new line one step more. Command and / comments the selection's lines out, or in again. A bracket or a quote in a
/// string or a comment, as the editor's highlighter reads them, is not closed and not paired.
public struct PantrixCodeSyntax: Hashable, Sendable {
    /// The language's brackets, each opening one followed by the one that closes it.
    public var brackets: String
    /// The characters a string stands between, each closing what it opens.
    public var quotes: String
    /// What a comment that runs to its line's end starts with, or nil where the language has none.
    public var lineComment: String?
    /// What a comment that is closed starts with, or nil where the language has none.
    public var blockCommentStart: String?
    /// What closes it.
    public var blockCommentEnd: String?

    /// - Parameters:
    ///   - brackets: The language's brackets, each opening one followed by the one that closes it.
    ///   - quotes: The characters a string stands between, each closing what it opens.
    ///   - lineComment: What a comment that runs to its line's end starts with.
    ///   - blockCommentStart: What a comment that is closed starts with, given together with what closes it.
    ///   - blockCommentEnd: What closes it.
    public init(
        brackets: String = "()[]{}",
        quotes: String = "\"'",
        lineComment: String? = nil,
        blockCommentStart: String? = nil,
        blockCommentEnd: String? = nil
    ) {
        precondition(brackets.count.isMultiple(of: 2), "Brackets come in twos: \(brackets)")
        precondition(
            (blockCommentStart == nil) == (blockCommentEnd == nil),
            "A comment that is opened is closed: give blockCommentStart and blockCommentEnd together."
        )
        self.brackets = brackets
        self.quotes = quotes
        self.lineComment = lineComment
        self.blockCommentStart = blockCommentStart
        self.blockCommentEnd = blockCommentEnd
    }

    /// The bracket that closes one, or nil where it opens none.
    func closer(of open: Character) -> Character? {
        let all = Array(brackets)
        return all.firstIndex(of: open).flatMap { $0.isMultiple(of: 2) ? all[$0 + 1] : nil }
    }

    /// The bracket that one closes, or nil where it closes none.
    func opener(of close: Character) -> Character? {
        let all = Array(brackets)
        return all.lastIndex(of: close).flatMap { $0.isMultiple(of: 2) ? nil : all[$0 - 1] }
    }

    /// What closes a character: its closing bracket, the quote itself, or nil where it opens nothing.
    func closing(of open: Character) -> Character? { closer(of: open) ?? (quotes.contains(open) ? open : nil) }

    /// Whether the language has a way of writing a comment.
    var hasComments: Bool { lineComment != nil || blockCommentStart != nil }
}
