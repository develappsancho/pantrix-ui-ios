import Foundation

/// Reads the code of a language a line at a time and says what each run of a line is, for a code editor or a comparison
/// to colour it by.
///
/// A line is read from the state the line before it ended in: inside a comment of several lines, inside a string,
/// whatever the language carries from one line to the next. The first is read from `initialState`. An editor keeps the
/// state each line ended in and reads a line again only when the line changed or the state before it did, so two states
/// that read the next line alike have to be equal.
///
///     struct IniHighlighter: PantrixCodeHighlighter {
///         let initialState = 0
///         func highlight(_ line: String, from state: Int) -> PantrixCodeHighlight<Int> {
///             let isComment = line.hasPrefix(";")
///             let all = PantrixCodeToken(start: 0, end: line.utf16.count, kind: isComment ? .comment : .property)
///             return PantrixCodeHighlight([all], state: state)
///         }
///     }
///
/// `highlight` is called away from the main actor as well, and keeps nothing from one call to the next: what one line
/// hands the next is in the state.
public protocol PantrixCodeHighlighter: Sendable {
    /// What one line hands the next.
    associatedtype State: Equatable & Sendable

    /// The state the first line is read from.
    var initialState: State { get }

    /// The runs of a line that have a colour, and the state the line ends in.
    ///
    /// - Parameters:
    ///   - line: The line, without what ends it, and whole however long it is.
    ///   - state: The state the line before ended in, or `initialState` for the first.
    func highlight(_ line: String, from state: State) -> PantrixCodeHighlight<State>
}

/// What a `PantrixCodeHighlighter` read in a line.
public struct PantrixCodeHighlight<State: Equatable & Sendable>: Sendable {
    /// The runs of the line that have a colour, placed by the line's own letters. Where two lie over the same letters
    /// the later one colours them.
    public var tokens: [PantrixCodeToken]
    /// What the line hands the next.
    public var state: State

    /// - Parameters:
    ///   - tokens: The runs of the line that have a colour, placed by the line's own letters.
    ///   - state: What the line hands the next.
    public init(_ tokens: [PantrixCodeToken], state: State) {
        self.tokens = tokens
        self.state = state
    }
}

/// A highlighter whatever its states are, which reads and hands on only the ones it made itself.
struct AnyHighlighter: Sendable, Equatable {
    /// A state, and whether another is the same.
    struct Carried: Sendable, Equatable {
        fileprivate let value: any Sendable
        private let isSame: @Sendable (any Sendable) -> Bool

        fileprivate init<State: Equatable & Sendable>(_ state: State) {
            value = state
            isSame = { ($0 as? State) == state }
        }

        static func == (one: Carried, other: Carried) -> Bool { one.isSame(other.value) }
    }

    let initialState: Carried
    private let read: @Sendable (String, Carried) -> ([PantrixCodeToken], Carried)
    /// What tells one highlighter from another: its type, and its value where that can be compared.
    private let kind: ObjectIdentifier
    private let value: UncheckedValue

    /// A value that is only compared.
    private struct UncheckedValue: @unchecked Sendable, Equatable { let value: AnyHashable? }

    init(_ highlighter: some PantrixCodeHighlighter) {
        initialState = Carried(highlighter.initialState)
        read = { line, state in
            let highlight = Self.highlight(line, state.value, with: highlighter)
            return (highlight.tokens, Carried(highlight.state))
        }
        kind = ObjectIdentifier(type(of: highlighter as Any))
        value = UncheckedValue(value: (highlighter as? any Hashable).map { AnyHashable($0) })
    }

    private static func highlight<Highlighter: PantrixCodeHighlighter>(
        _ line: String,
        _ state: any Sendable,
        with highlighter: Highlighter
    ) -> PantrixCodeHighlight<Highlighter.State> {
        highlighter.highlight(line, from: state as? Highlighter.State ?? highlighter.initialState)
    }

    func highlight(_ line: String, from state: Carried) -> (tokens: [PantrixCodeToken], state: Carried) {
        let (tokens, state) = read(line, state)
        return (tokens, state)
    }

    static func == (one: AnyHighlighter, other: AnyHighlighter) -> Bool {
        one.kind == other.kind && one.value == other.value
    }
}
