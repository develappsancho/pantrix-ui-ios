import Foundation

/// What is looked for in a code editor's text: a text as it is written or a regular expression, within a line. A match
/// of no characters is passed over.
///
///     let search = PantrixCodeSearch(#""name":\s*"(\w+)""#, regex: true)
///     code.replaceAll(search, with: #""name": "$1-copy""#)
public struct PantrixCodeSearch: Hashable, Sendable {
    /// What is looked for. Nothing is found for an empty one.
    public var text: String
    /// Whether a capital matches only a capital, and a small letter only a small one.
    public var matchCase: Bool
    /// Whether a match stands only where no letter, digit or underscore is beside it.
    public var wholeWord: Bool
    /// Whether `text` is a regular expression, as `NSRegularExpression` reads it.
    public var regex: Bool

    /// - Parameters:
    ///   - text: What is looked for.
    ///   - matchCase: Whether capitals and small letters are told apart.
    ///   - wholeWord: Whether a match stands only where no letter, digit or underscore is beside it.
    ///   - regex: Whether the text is a regular expression.
    public init(_ text: String = "", matchCase: Bool = false, wholeWord: Bool = false, regex: Bool = false) {
        self.text = text
        self.matchCase = matchCase
        self.wholeWord = wholeWord
        self.regex = regex
    }

    /// Whether the text can be looked for: it is not a regular expression, or it is one that can be read.
    public var isValid: Bool { !regex || (try? NSRegularExpression(pattern: text)) != nil }
}

/// A match in a line, counted in UTF-16 units of it.
struct CodeMatch {
    let range: Range<Int>
    /// What each group of a regular expression matched, the whole first, or nil for a text.
    let groups: [String]?

    /// What is put in place of the match: as it is, or with a regular expression's groups in it.
    func replaced(by replacement: String) -> String {
        guard let groups else { return replacement }
        var (written, rest) = ("", Substring(replacement))
        while let letter = rest.popFirst() {
            guard letter == "$", let next = rest.first else {
                written.append(letter)
                continue
            }
            if next == "$" {
                written.append("$")
                rest.removeFirst()
            } else if let group = next.wholeNumberValue, next.isASCII, group < groups.count {
                written += groups[group]
                rest.removeFirst()
            } else {
                written.append(letter)
            }
        }
        return written
    }
}

/// Looks for a search's matches a line at a time.
struct CodeFinder: @unchecked Sendable {
    private let search: PantrixCodeSearch
    private let pattern: NSRegularExpression

    /// Nil where the search finds nothing: it is empty, or an expression that cannot be read.
    init?(_ search: PantrixCodeSearch) {
        let text = search.regex ? search.text : NSRegularExpression.escapedPattern(for: search.text)
        guard !search.text.isEmpty,
            let pattern = try? NSRegularExpression(pattern: text, options: search.matchCase ? [] : .caseInsensitive)
        else { return nil }
        self.search = search
        self.pattern = pattern
    }

    /// The first match in a line that starts at a place or after it.
    func next(in line: String, from: Int) -> CodeMatch? {
        let letters = line as NSString
        var at = from
        while at <= letters.length {
            let rest = NSRange(location: at, length: letters.length - at)
            guard
                let raw = pattern.firstMatch(
                    in: line,
                    options: [.withTransparentBounds, .withoutAnchoringBounds],
                    range: rest
                )
            else { return nil }
            if raw.range.length > 0, !search.wholeWord || isWord(raw.range, in: letters) {
                let groups = (0..<raw.numberOfRanges).map { place in
                    let group = raw.range(at: place)
                    return group.location == NSNotFound ? "" : letters.substring(with: group)
                }
                return CodeMatch(
                    range: raw.range.lowerBound..<raw.range.upperBound,
                    groups: search.regex ? groups : nil
                )
            }
            at = raw.range.location + 1
        }
        return nil
    }

    /// Whether no letter, digit or underscore stands beside a part of a line.
    private func isWord(_ range: NSRange, in line: NSString) -> Bool {
        func isLetter(_ place: Int) -> Bool {
            guard place >= 0, place < line.length else { return false }
            guard let scalar = Unicode.Scalar(line.character(at: place)) else { return true }
            return CharacterSet.alphanumerics.contains(scalar) || scalar == "_"
        }
        return !isLetter(range.lowerBound - 1) && !isLetter(range.upperBound)
    }

    private func matches(in line: String) -> [CodeMatch] {
        var (found, at) = ([CodeMatch](), 0)
        while let match = next(in: line, from: at) {
            found.append(match)
            at = match.range.upperBound
        }
        return found
    }

    /// The matches in lines that start where they are told to.
    func all(lines: some Sequence<(start: Int, text: String)>, limit: Int = .max) -> [Range<Int>] {
        var found: [Range<Int>] = []
        for (start, text) in lines {
            for match in matches(in: text) {
                found.append((match.range.lowerBound + start)..<(match.range.upperBound + start))
                if found.count == limit { return found }
            }
            if Task.isCancelled { return found }
        }
        return found
    }

    @MainActor
    func all(in document: CodeDocument, limit: Int) -> [Range<Int>] {
        all(lines: document.starts.indices.lazy.map { (document.starts[$0], document.line($0)) }, limit: limit)
    }

    /// The first match that starts at a place or after it, going on from the text's start where there is none.
    @MainActor
    func first(in document: CodeDocument, after place: Int) -> Range<Int>? {
        let (first, count) = (document.line(at: place), document.lineCount)
        for step in 0...count {
            let index = (first + step) % count
            let start = document.starts[index]
            // The line the search starts on is read from the caret on, and once more at the end up to the caret.
            let match = next(in: document.line(index), from: step == 0 ? place - start : 0)
            if let range = match?.range, step < count || range.lowerBound + start < place {
                return (range.lowerBound + start)..<(range.upperBound + start)
            }
        }
        return nil
    }

    /// The last match that ends at a place or before it, going on from the text's end where there is none.
    @MainActor
    func last(in document: CodeDocument, before place: Int) -> Range<Int>? {
        let (first, count) = (document.line(at: place), document.lineCount)
        for step in 0...count {
            let index = (first - step + count) % count
            let start = document.starts[index]
            let found = matches(in: document.line(index)).last { step > 0 || $0.range.upperBound + start <= place }
            if let range = found?.range { return (range.lowerBound + start)..<(range.upperBound + start) }
        }
        return nil
    }

    /// A line with every match in it replaced, and how many there were.
    func replaced(in line: String, with replacement: String) -> (text: String, count: Int) {
        let found = matches(in: line)
        guard !found.isEmpty else { return (line, 0) }
        let letters = line as NSString
        var (written, at) = ("", 0)
        for match in found {
            written += letters.substring(with: NSRange(at..<match.range.lowerBound)) + match.replaced(by: replacement)
            at = match.range.upperBound
        }
        return (written + letters.substring(from: at), found.count)
    }
}
