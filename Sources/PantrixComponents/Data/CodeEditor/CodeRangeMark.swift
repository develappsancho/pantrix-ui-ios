import Foundation

/// How a `PantrixCodeRangeMark` marks its stretch of the text.
public enum PantrixCodeRangeStyle: CaseIterable, Hashable, Sendable {
    /// A wavy line under the stretch in the colour of its mark's tone, and a dot before its line: what a check found.
    case underline
    /// A fill behind the stretch, a share of the colour of its mark's tone, and no dot: the part of a line that is
    /// meant.
    case highlight
    /// The fill of `highlight` with a frame around it: the one stretch among several marked alike that the app is at.
    case current
}

/// What is said about a stretch of an editor's text. The mark's message shows while the caret is in the stretch or a
/// pointer is over it.
///
///     PantrixCodeRangeMark(fault.offset..<end, PantrixCodeMark(.danger, message: fault.message))
///
/// The places are those of the text the editor shows, and an edit does not move the mark: an app that checks the text
/// after each change gives the marks of the new text.
public struct PantrixCodeRangeMark {
    /// The stretch, in UTF-16 units of the text. One of nothing is marked as wide as a character, where something is
    /// missing.
    public var range: Range<Int>
    /// What the stretch is said to be: its tone, its message and what said so.
    public var mark: PantrixCodeMark
    /// How the stretch is marked.
    public var style: PantrixCodeRangeStyle

    /// - Parameters:
    ///   - range: The stretch, in UTF-16 units of the text.
    ///   - mark: What the stretch is said to be.
    ///   - style: How the stretch is marked.
    public init(_ range: Range<Int>, _ mark: PantrixCodeMark, style: PantrixCodeRangeStyle = .underline) {
        self.range = range
        self.mark = mark
        self.style = style
    }
}

extension PantrixCodeTone {
    /// How grave the tone is, the gravest first: the one a line's dot and a message show.
    var gravity: Int {
        switch self {
        case .danger: 0
        case .warning: 1
        case .info: 2
        case .success: 3
        case .primary: 4
        case .neutral: 5
        }
    }
}

/// The marks of an editor by line, kept inside its text.
@MainActor
struct EditorMarks {
    let lines: [Int: PantrixCodeMark]
    private(set) var ranges: [Int: [PantrixCodeRangeMark]] = [:]
    /// What a screen reader is told of each line beside its words, by the parts of it that it is told of.
    let descriptions: [Int: [Description]]

    /// What a screen reader is told of a part of a line, by its places on the line: they stay as they are while another
    /// line is changed.
    struct Description: Equatable {
        let range: Range<Int>
        let words: [String]
    }

    init(_ lines: [Int: PantrixCodeMark], _ ranges: [PantrixCodeRangeMark], in document: CodeDocument) {
        self.lines = lines.filter { $0.key >= 0 && $0.key < document.lineCount }
        for mark in ranges {
            var mark = mark
            mark.range = document.within(mark.range)
            for line in document.line(at: mark.range.lowerBound)...document.line(at: mark.range.upperBound) {
                self.ranges[line, default: []].append(mark)
            }
        }
        var descriptions: [Int: [Description]] = [:]
        for line in Set(self.lines.keys).union(self.ranges.keys) {
            let row = document.range(ofLine: line)
            let told = Self.descriptions(of: row, self.lines[line]?.description, self.ranges[line] ?? [])
            if !told.isEmpty { descriptions[line] = told }
        }
        self.descriptions = descriptions
    }

    /// What is told of the parts of a line: of each the line's own words, and those of the stretches it lies in.
    private static func descriptions(of row: Range<Int>, _ own: String?, _ marks: [PantrixCodeRangeMark])
        -> [Description]
    {
        let told = marks.compactMap { mark -> (range: Range<Int>, words: String)? in
            // A mark of nothing is on the character it stands before.
            let range = mark.range.lowerBound..<max(mark.range.upperBound, mark.range.lowerBound + 1)
            guard let words = mark.mark.description, range.overlaps(row) else { return nil }
            return (range.clamped(to: row), words)
        }
        let edges = Set([row.lowerBound, row.upperBound] + told.flatMap { [$0.range.lowerBound, $0.range.upperBound] })
        let sorted = edges.sorted()
        return zip(sorted, sorted.dropFirst()).compactMap { start, end in
            var words = own.map { [$0] } ?? []
            for (range, more) in told where range.contains(start) && !words.contains(more) { words.append(more) }
            let range = (start - row.lowerBound)..<(end - row.lowerBound)
            return words.isEmpty ? nil : Description(range: range, words: words)
        }
    }

    /// The tone of the gravest underlined stretch on a line, or nil where none lies on it.
    func dot(on line: Int) -> PantrixCodeTone? {
        ranges[line]?.filter { $0.style == .underline }.map(\.mark.tone).min { $0.gravity < $1.gravity }
    }

    /// The gravest stretch that holds a place, its ends included, or nil.
    func stretch(at place: Int, in document: CodeDocument) -> PantrixCodeRangeMark? {
        ranges[document.line(at: place)]?
            .filter { $0.range.lowerBound <= place && place <= $0.range.upperBound }
            .min { $0.mark.tone.gravity < $1.mark.tone.gravity }
    }

    /// The mark whose message is shown: the stretch a pointer is over, else the one the caret is in while the editor
    /// has the focus, else the mark of the caret's line. Only one with a message is.
    func note(at caret: Int, hover: Int?, isFocused: Bool, in document: CodeDocument) -> ShownNote? {
        let found =
            hover.flatMap { stretch(at: $0, in: document) } ?? (isFocused ? stretch(at: caret, in: document) : nil)
        if let found, found.mark.message != nil {
            return ShownNote(
                mark: found.mark,
                line: document.line(at: found.range.lowerBound),
                anchor: found.range.lowerBound
            )
        }
        let line = document.line(at: caret)
        guard isFocused, hover == nil, let own = lines[line], own.message != nil else { return nil }
        return ShownNote(mark: own, line: line, anchor: document.starts[line])
    }
}

/// The mark whose message an editor shows, and the place in the text the message stands under.
struct ShownNote: Equatable {
    let mark: PantrixCodeMark
    let line: Int
    let anchor: Int

    static func == (one: ShownNote, other: ShownNote) -> Bool {
        one.line == other.line && one.anchor == other.anchor && one.mark.message == other.mark.message
            && one.mark.tone == other.mark.tone && one.mark.source == other.mark.source
    }
}
