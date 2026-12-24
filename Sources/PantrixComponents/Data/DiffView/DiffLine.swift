import Foundation

/// What a `PantrixDiffLine` is in the comparison of two texts.
public enum PantrixDiffKind: CaseIterable, Hashable, Sendable {
    /// The line is in both texts, as it is.
    case unchanged
    /// The line is in the text before alone: the text after took it out.
    case removed
    /// The line is in the text after alone: it was put in.
    case added
    /// A line of the text before that the text after wrote otherwise: the two stand side by side.
    case changed
}

/// One line of a comparison of two texts, as a `PantrixDiffView` shows it: the line of the text before and the line of
/// the text after that stands for it, or only one of them.
///
/// Each side can carry what is said about it, as a line of a code block does. A marked line is never folded away.
///
///     var lines = PantrixDiffLine.lines(from: saved, to: edited)
///     lines[3].afterMark = PantrixCodeMark(.danger, message: "This trusts every certificate.", source: "lint")
public struct PantrixDiffLine {
    /// What the line is: in both texts, taken out, put in, or written otherwise.
    public var kind: PantrixDiffKind
    /// The line as the text before writes it, or nil for a line that was put in.
    public var before: String?
    /// The line as the text after writes it, or nil for a line that was taken out.
    public var after: String?
    /// The line's number in the text before, from one.
    public var beforeNumber: Int?
    /// The line's number in the text after, from one.
    public var afterNumber: Int?
    /// The stretches of `before` that the text after does not have, the changed words of a line that was written
    /// otherwise, placed as a `PantrixCodeToken` is.
    public var beforeMarks: [Range<Int>]
    /// The stretches of `after` that the text before does not have.
    public var afterMarks: [Range<Int>]
    /// What is said about `before`: a bar down the side's start, and the mark's message and its actions under the line.
    public var beforeMark: PantrixCodeMark?
    /// What is said about `after`. In one column an unchanged line is shown once, with this mark or with `beforeMark`
    /// where it has no other.
    public var afterMark: PantrixCodeMark?

    /// - Parameters:
    ///   - kind: What the line is.
    ///   - before: The line as the text before writes it, or nil for a line that was put in.
    ///   - after: The line as the text after writes it, or nil for a line that was taken out.
    ///   - beforeNumber: The line's number in the text before, from one.
    ///   - afterNumber: The line's number in the text after, from one.
    ///   - beforeMarks: The stretches of `before` that the text after does not have.
    ///   - afterMarks: The stretches of `after` that the text before does not have.
    ///   - beforeMark: What is said about `before`.
    ///   - afterMark: What is said about `after`.
    public init(
        _ kind: PantrixDiffKind,
        before: String?,
        after: String?,
        beforeNumber: Int? = nil,
        afterNumber: Int? = nil,
        beforeMarks: [Range<Int>] = [],
        afterMarks: [Range<Int>] = [],
        beforeMark: PantrixCodeMark? = nil,
        afterMark: PantrixCodeMark? = nil
    ) {
        self.kind = kind
        self.before = before
        self.after = after
        self.beforeNumber = beforeNumber
        self.afterNumber = afterNumber
        self.beforeMarks = beforeMarks
        self.afterMarks = afterMarks
        self.beforeMark = beforeMark
        self.afterMark = afterMark
    }

    /// Two texts compared a line at a time: the shortest edit that makes the one the other.
    ///
    /// Of the lines a change takes out and puts in, the ones most alike stand side by side as `changed` lines, the
    /// words that differ marked in each. The time it takes grows with the length of the texts times how much they
    /// differ. A view that is given two long texts compares them away from the main actor.
    ///
    /// - Parameters:
    ///   - before: The text before, a line to each line feed.
    ///   - after: The text after.
    ///   - ignoreWhitespace: Whether two lines that differ only in their spaces are the same. Each is shown as it is
    ///     written all the same.
    public static func lines(from before: String, to after: String, ignoreWhitespace: Bool = false)
        -> [PantrixDiffLine]
    { LineDiff(before, after, ignoreWhitespace: ignoreWhitespace).lines }

    /// Whether something is said about either side.
    var isMarked: Bool { beforeMark != nil || afterMark != nil }
}

/// One change of a comparison: the lines that stand together between two runs of unchanged ones.
public struct PantrixDiffChange: Hashable, Sendable {
    /// The place of the change's first line among the comparison's lines.
    public let firstLine: Int
    /// How many of those lines the change takes.
    public let lineCount: Int
    /// The numbers of the lines of the text before that the change takes out or writes otherwise, from one. Where it
    /// takes none it is empty at the line it comes before: `5..<5` for a change that puts lines in after the fourth.
    public let beforeLines: Range<Int>
    /// The numbers of the lines of the text after that the change puts in or writes otherwise.
    public let afterLines: Range<Int>

    /// How many lines of the text before the change takes out, those it writes otherwise among them.
    public var removed: Int { beforeLines.count }
    /// How many lines of the text after the change puts in, those it writes otherwise among them.
    public var added: Int { afterLines.count }

    /// - Parameters:
    ///   - firstLine: The place of the change's first line among the comparison's lines.
    ///   - lineCount: How many of those lines the change takes.
    ///   - beforeLines: The numbers of the lines of the text before that the change takes, from one.
    ///   - afterLines: The numbers of the lines of the text after that the change puts in, from one.
    public init(firstLine: Int, lineCount: Int, beforeLines: Range<Int>, afterLines: Range<Int>) {
        self.firstLine = firstLine
        self.lineCount = lineCount
        self.beforeLines = beforeLines
        self.afterLines = afterLines
    }
}

extension [PantrixDiffLine] {
    /// The changes among these lines: each run of lines that are not unchanged.
    var changes: [PantrixDiffChange] {
        var found: [PantrixDiffChange] = []
        var at = 0
        // The line each side has come to: what a change that takes none of one side comes after.
        var (before, after) = (0, 0)
        func range(_ numbers: [Int], after line: inout Int) -> Range<Int> {
            guard let first = numbers.first, let last = numbers.last else { return (line + 1)..<(line + 1) }
            line = last
            return first..<(Swift.max(first, last) + 1)
        }
        while at < count {
            if self[at].kind == .unchanged {
                before = self[at].beforeNumber ?? before
                after = self[at].afterNumber ?? after
                at += 1
                continue
            }
            let first = at
            while at < count, self[at].kind != .unchanged { at += 1 }
            let run = self[first..<at]
            found.append(
                PantrixDiffChange(
                    firstLine: first,
                    lineCount: at - first,
                    beforeLines: range(run.compactMap(\.beforeNumber), after: &before),
                    afterLines: range(run.compactMap(\.afterNumber), after: &after)
                )
            )
        }
        return found
    }
}
