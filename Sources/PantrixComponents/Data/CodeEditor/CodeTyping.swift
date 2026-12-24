import Foundation

/// The help an editor gives with what is typed: the indent a line feed carries on, the bracket or the quote that closes
/// the one typed, the closing one typed over, and the empty pair taken out at once.
@MainActor
struct CodeAids {
    let syntax: PantrixCodeSyntax
    /// One step of indent: spaces, or a tab.
    let indent: String
    let closesPairs: Bool
    let quiet: CodeQuiet

    private var document: CodeDocument { quiet.document }

    /// What is put in for what was typed.
    struct Aid {
        let range: Range<Int>
        let text: String
        let selection: Range<Int>
        /// The place of the closing bracket or quote the editor put in, which is typed over.
        var closed: Int?
    }

    /// What is to be put in for a text typed over a range, or nil where it goes in as it was typed.
    ///
    /// - Parameter isTypedOver: Whether the closing bracket or quote at a place is one the editor put in.
    func aid(for typed: String, in range: Range<Int>, selection: Range<Int>, isTypedOver: (Int) -> Bool) -> Aid? {
        if typed.isEmpty {
            return selection.isEmpty && selection.lowerBound == range.upperBound && range.count == 1
                ? pairTakenOut(range.lowerBound) : nil
        }
        guard selection == range else { return nil }
        if typed == "\n" { return lineFeed(range) }
        guard typed.count == 1, let letter = typed.first else { return nil }
        let start = range.lowerBound
        if range.isEmpty, document.character(at: start) == letter, isTypedOver(start) {
            return Aid(range: range, text: "", selection: (start + 1)..<(start + 1))
        }
        guard closes(letter, range), let closer = syntax.closing(of: letter) else { return nil }
        let inner = (start + 1)..<(range.upperBound + 1)
        return Aid(
            range: range,
            text: "\(letter)\(document.substring(range))\(closer)",
            selection: inner,
            closed: inner.upperBound
        )
    }

    /// A line feed that carries the indent of its line on, with one step more after an opening bracket; where the
    /// bracket's closing one followed the caret, that goes on a line of its own.
    private func lineFeed(_ range: Range<Int>) -> Aid? {
        let line = document.line(at: range.lowerBound)
        let start = document.starts[line]
        let before = document.substring(start..<range.lowerBound)
        let lead = String(before.prefix { $0 == " " || $0 == "\t" })
        let trimmed = before.replacing(/\s+$/, with: "")
        let closer = trimmed.last.flatMap(syntax.closer).flatMap { closer in
            quiet.isIn(start + trimmed.utf16.count - 1) ? nil : closer
        }
        let endLine = document.line(at: range.upperBound)
        let after = document.substring(range.upperBound..<document.range(ofLine: endLine).upperBound)
        let spaces = after.prefix(while: \.isWhitespace).utf16.count
        let inner = closer == nil ? lead : lead + indent
        let caret = range.lowerBound + 1 + inner.utf16.count
        if let closer, after.dropFirst(spaces).first == closer {
            return Aid(
                range: range.lowerBound..<(range.upperBound + spaces),
                text: "\n\(inner)\n\(lead)",
                selection: caret..<caret
            )
        }
        return inner.isEmpty ? nil : Aid(range: range, text: "\n\(inner)", selection: caret..<caret)
    }

    /// Whether what was typed is closed at once: not in a string or a comment, typed over a selection or before a
    /// space, a closing bracket or the line's end; a quote not after a letter or a digit.
    private func closes(_ typed: Character, _ range: Range<Int>) -> Bool {
        guard closesPairs, syntax.closing(of: typed) != nil, !quiet.isCaretIn(range.lowerBound) else { return false }
        if !range.isEmpty { return true }
        let before = document.character(at: range.lowerBound - 1)
        if syntax.quotes.contains(typed), before?.isLetter == true || before?.isNumber == true { return false }
        guard let next = document.character(at: range.lowerBound) else { return true }
        return next.isWhitespace || syntax.opener(of: next) != nil || ",;:".contains(next)
    }

    /// Backspace on an opening bracket or a quote with its closing one after it: the closing one goes too.
    private func pairTakenOut(_ start: Int) -> Aid? {
        guard closesPairs, let closer = document.character(at: start).flatMap(syntax.closing),
            document.character(at: start + 1) == closer
        else { return nil }
        return Aid(range: start..<(start + 2), text: "", selection: start..<start)
    }

    // MARK: Brackets

    /// The bracket by a caret and the one it pairs with: the one before the caret, else the one after it. Nil where
    /// neither is a bracket, where it is in a string or a comment, or where the other is not within a few thousand
    /// lines.
    func match(at caret: Int) -> (near: Int, far: Int)? {
        for place in [caret - 1, caret] where place >= 0 {
            guard let bracket = document.character(at: place) else { continue }
            let (closer, opener) = (syntax.closer(of: bracket), syntax.opener(of: bracket))
            guard closer != nil || opener != nil, !quiet.isIn(place) else { continue }
            if let far = pair(of: place, bracket, closer ?? opener ?? bracket, isForward: closer != nil) {
                return (place, far)
            }
        }
        return nil
    }

    /// The bracket that pairs with one, counting how many more of the kind have been opened than closed since.
    private func pair(of place: Int, _ bracket: Character, _ other: Character, isForward: Bool) -> Int? {
        guard let own = bracket.utf16.first, let wanted = other.utf16.first else { return nil }
        let first = document.line(at: place)
        let (count, last) = (document.lineCount, isForward ? first + 5000 : first - 5000)
        var (line, depth, budget) = (first, 0, 500_000)
        while line >= 0, line < count, isForward ? line < last : line > last, budget > 0 {
            let text = Array(document.line(line).utf16.prefix(CodeHighlights.longLine))
            budget -= text.count
            if text.contains(own) || text.contains(wanted) {
                let start = document.starts[line]
                let quietRuns = quiet.runs(on: line)
                var column = line == first ? place - start + (isForward ? 1 : -1) : isForward ? 0 : text.count - 1
                while column >= 0, column < text.count {
                    let unit = text[column]
                    if unit == own || unit == wanted,
                        !quietRuns.contains(where: { column >= $0.start && column < $0.end })
                    {
                        if unit == own { depth += 1 } else if depth == 0 { return start + column } else { depth -= 1 }
                    }
                    column += isForward ? 1 : -1
                }
            }
            line += isForward ? 1 : -1
        }
        return nil
    }
}

/// The closing brackets and quotes an editor put in on the caret's line, which a closing one typed there types over.
/// They are forgotten once the caret leaves the line.
struct CodeClosers {
    private var places: [Int] = []

    func has(_ place: Int) -> Bool { places.contains(place) }

    /// Moves the places along with some changes, and takes a new one on.
    @MainActor
    mutating func follow(_ changes: [CodeChange], closed: Int?, caret: Int, in document: CodeDocument) {
        for change in changes {
            places = places.compactMap { place in
                if place < change.start { return place }
                guard place >= change.removedRange.upperBound else { return nil }
                return place + change.insertedRange.count - change.removedRange.count
            }
        }
        if let closed { places.append(closed) }
        stay(on: caret, in: document)
    }

    @MainActor
    mutating func stay(on caret: Int, in document: CodeDocument) {
        guard !places.isEmpty else { return }
        let line = document.range(ofLine: document.line(at: caret))
        places = places.filter { line.lowerBound <= $0 && $0 <= line.upperBound }
    }
}
