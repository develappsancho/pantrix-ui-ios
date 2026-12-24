import Foundation
import PantrixFoundation
import SwiftUI

/// What a run of code is, which is what it is coloured by.
///
/// Two kinds that seldom meet in one language share a colour: a `property` is drawn as a `type` is and a `tag` as a
/// `keyword` is, unless a screen gives them colours of their own. A reader of a language that knows more kinds folds
/// the rest in: an operator is `punctuation`, an escape inside a string a part of the `stringLiteral`.
public enum PantrixCodeTokenKind: CaseIterable, Hashable, Sendable {
    /// What no other kind claims. A token of it takes a colour off what is under it.
    case plain
    /// A comment. It is slanted as well as coloured.
    case comment
    /// A word of the language: `func`, `let`, `return`.
    case keyword
    /// The name of a type.
    case type
    /// A string or a character, with its quotes.
    case stringLiteral
    /// A number.
    case number
    /// Brackets, commas, semicolons.
    case punctuation
    /// A name that says something about what follows it: `@State`, an attribute.
    case annotation
    /// The name of a member or a setting: a key of a JSON object, an attribute of an XML element.
    case property
    /// The name of an element of a markup: `div` in `<div>`.
    case tag
}

/// One coloured run of a text of code: the letters from `start` up to `end`, and what they are.
///
/// Places are counted as `NSRange` and `NSRegularExpression` count them, in UTF-16 units: of the whole text for
/// `PantrixCodeLine.lines(of:tokens:)`, and of the line itself in a `PantrixCodeLine`. Where two runs lie over the same
/// letters the later one colours them, and what reaches past the text's end is cut there.
public struct PantrixCodeToken: Hashable, Sendable {
    /// The place of the run's first letter, counted from nought.
    public var start: Int
    /// The place after its last letter.
    public var end: Int
    /// What the run is.
    public var kind: PantrixCodeTokenKind

    /// - Parameters:
    ///   - start: The place of the run's first letter, counted from nought.
    ///   - end: The place after its last letter.
    ///   - kind: What the run is.
    public init(start: Int, end: Int, kind: PantrixCodeTokenKind) {
        self.start = start
        self.end = end
        self.kind = kind
    }
}

/// What a mark on a line of code means: the role of the theme its band is drawn in.
///
/// A tint says nothing to someone who cannot see it. What a mark means stands in its message, as words.
public enum PantrixCodeTone: CaseIterable, Hashable, Sendable {
    /// The brand's colour: the line someone was sent to, the one a step of a guide is about.
    case primary
    /// Something worth knowing that is neither good nor bad.
    case info
    /// Something that is well: a line that was added, a check that passed.
    case success
    /// Something to look at before it becomes a problem.
    case warning
    /// Something that is wrong: a finding, a failure, a line that was taken out.
    case danger
    /// Set apart without a judgement in it.
    case neutral

    /// The role of the theme the tone is drawn in.
    func role(in theme: PantrixColors) -> PantrixColor {
        switch self {
        case .primary: theme.primary
        case .info: theme.info
        case .success: theme.success
        case .warning: theme.warning
        case .danger: theme.danger
        case .neutral: theme.neutral
        }
    }

    /// The icon before a message of the tone, or nil for the two that say nothing an icon could.
    var icon: PantrixVector? {
        switch self {
        case .info: .info
        case .success: .success
        case .warning: .warning
        case .danger: .error
        case .primary, .neutral: nil
        }
    }
}

/// What can be done about what a mark says: a button under its message, in a code editor.
public struct PantrixCodeMarkAction {
    /// What the action does, in a few words: `Add the comma`.
    public let label: String
    /// What the action does. The editor gives the focus back to its text after it.
    public let action: @MainActor () -> Void

    /// - Parameters:
    ///   - label: What the action does, in a few words.
    ///   - action: What the action does.
    public init(_ label: String, action: @escaping @MainActor () -> Void) {
        self.label = label
        self.action = action
    }
}

/// What is said about a line of code: a band behind the line, a bar down its left edge, a sign before its number, and a
/// message under it.
///
///     PantrixCodeMark(.danger, message: "This may be nil here.", source: "swiftlint")
public struct PantrixCodeMark {
    /// What the mark means.
    public var tone: PantrixCodeTone
    /// What is written under the line, in the app's own words. A screen reader comes to it after the line.
    public var message: String?
    /// What said so, at the message's end: a rule's name, a check's. It is written only with a message.
    public var source: String?
    /// The tone the bar down the line's left edge is drawn in, where it is not the band's: the one line of several
    /// marked alike that the screen is at.
    public var bar: PantrixCodeTone?
    /// A sign of a character or two before the line's number: `+`, `−` and `~` for a line a comparison added, took out
    /// and changed. A screen reader does not read it: what the line is stands in the `message` or the `description`.
    public var gutter: String?
    /// Whether the line carries a bar at all.
    public var showBar: Bool
    /// What a screen reader is told of the line where nothing on the screen says it in words: `Changed`.
    public var description: String?
    /// What can be done about what the mark says, two at the most. A code editor draws them as buttons under the
    /// message; a code block draws none.
    public var actions: [PantrixCodeMarkAction]

    /// - Parameters:
    ///   - tone: What the mark means.
    ///   - message: What is written under the line, in the app's own words.
    ///   - source: What said so, at the message's end.
    ///   - bar: The tone of the bar down the line's left edge, where it is not the band's.
    ///   - gutter: A sign of a character or two before the line's number.
    ///   - showBar: Whether the line carries a bar at all.
    ///   - description: What a screen reader is told of the line where nothing on the screen says it in words.
    ///   - actions: What can be done about what the mark says, two at the most.
    public init(
        _ tone: PantrixCodeTone,
        message: String? = nil,
        source: String? = nil,
        bar: PantrixCodeTone? = nil,
        gutter: String? = nil,
        showBar: Bool = true,
        description: String? = nil,
        actions: [PantrixCodeMarkAction] = []
    ) {
        precondition(actions.count <= 2, "A mark offers two actions at the most, under its message.")
        self.tone = tone
        self.message = message
        self.source = source
        self.bar = bar
        self.gutter = gutter
        self.showBar = showBar
        self.description = description
        self.actions = actions
    }
}

/// One line of a `PantrixCodeBlock`: what it says, how it is coloured, and what is said about it.
public struct PantrixCodeLine {
    /// The line, without what ends it. A tab in it is as wide as four spaces, wherever it stands.
    public var text: String
    /// The runs of the line that have a colour, each placed by the letters of this line.
    public var tokens: [PantrixCodeToken]
    /// What is said about the line, or nil.
    public var mark: PantrixCodeMark?

    /// - Parameters:
    ///   - text: The line, without what ends it.
    ///   - tokens: The runs of the line that have a colour, each placed by the letters of this line.
    ///   - mark: What is said about the line, or nil.
    public init(_ text: String, tokens: [PantrixCodeToken] = [], mark: PantrixCodeMark? = nil) {
        self.text = text
        self.tokens = tokens
        self.mark = mark
    }

    /// The lines of a text, each with the runs that lie on it: where a screen starts that marks some of them itself.
    ///
    /// A line ends at a line feed, at a carriage return, or at the two together. The break that ends the text ends its
    /// last line and starts no other, and a text of nothing is one empty line.
    ///
    /// - Parameters:
    ///   - code: The text.
    ///   - tokens: The runs of the text that have a colour, placed by the letters of the whole text. A run that goes
    ///     over a line's end is cut into one for each line.
    public static func lines(of code: String, tokens: [PantrixCodeToken] = []) -> [PantrixCodeLine] {
        let text = code as NSString
        let spans = text.lineSpans
        var perLine: [Int: [PantrixCodeToken]] = [:]
        for token in tokens {
            let from = min(max(0, token.start), text.length)
            let to = min(max(from, token.end), text.length)
            var line = spans.line(at: from)
            while line < spans.count, spans[line].lowerBound < to {
                let on =
                    max(
                        from,
                        spans[line].lowerBound
                    )..<max(from, spans[line].lowerBound, min(to, spans[line].upperBound))
                if !on.isEmpty {
                    let start = spans[line].lowerBound
                    perLine[line, default: []].append(
                        PantrixCodeToken(start: on.lowerBound - start, end: on.upperBound - start, kind: token.kind)
                    )
                }
                line += 1
            }
        }
        return spans.enumerated().map { index, span in
            PantrixCodeLine(text.substring(with: NSRange(span)), tokens: perLine[index] ?? [])
        }
    }
}

extension NSString {
    /// Where the lines of the text stand in it, without what ends them. The break that ends the text starts no line.
    var lineSpans: [Range<Int>] {
        var spans: [Range<Int>] = []
        var (start, at) = (0, 0)
        while at < length {
            let unit = character(at: at)
            if unit == 10 || unit == 13 {
                spans.append(start..<at)
                // A carriage return and the line feed after it are one break.
                if unit == 13, at + 1 < length, character(at: at + 1) == 10 { at += 1 }
                start = at + 1
            }
            at += 1
        }
        if start < length || spans.isEmpty { spans.append(start..<length) }
        return spans
    }
}

extension [Range<Int>] {
    /// The place of the line a letter is on: the last that starts at or before it.
    func line(at offset: Int) -> Int {
        var (low, high) = (0, Swift.max(0, count - 1))
        while low < high {
            let middle = (low + high + 1) / 2
            if self[middle].lowerBound <= offset { low = middle } else { high = middle - 1 }
        }
        return low
    }
}
