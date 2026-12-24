import Foundation

/// What a line of a JSON view is of its value.
enum JsonLineKind: Hashable {
    /// The whole of a value that cannot be folded: one that holds no other, and an object or an array of nothing.
    case leaf
    /// The line an open object or array starts with.
    case open
    /// The whole of an object or an array that is folded: its name, both brackets and how many things it holds.
    case folded
    /// The line an open object or array ends with.
    case close
    /// A line of a text that is not JSON, as it is.
    case raw
}

/// One line of a JSON view.
struct JsonLine: Identifiable, Equatable {
    /// The line's number in the document when all of it is open, from one: a folded value keeps the number of the line
    /// it opens with.
    let number: Int
    /// How many objects and arrays the value is inside.
    let level: Int
    var kind: JsonLineKind
    /// The member's name as JSON writes it, or nil for an item of an array and for the text's own value.
    var name: String?
    /// What stands after the name: a value that holds no other, a bracket, or both brackets of what is folded or empty.
    var value: String
    /// What the value is where it holds no other, and nil where it is a bracket.
    var scalar: JsonKind?
    /// How many things what is folded here holds.
    var count = 0
    /// Whether a comma ends the line.
    var comma = false
    /// Whether what is folded here holds something a search looks for.
    var holdsMatch = false
    /// The path of what holds the line's value, and the value's own step under it, or nil for the text's own value.
    var above = ""
    var step: String?

    var id: Int { number }

    /// The path of the value the line belongs to, put together when it is asked for: most lines of a long document
    /// never are.
    var path: String { step.map { "\(above)/\($0)" } ?? above }

    /// The member's name as it is, without its quotes and escapes: what a screen reader is told of the line.
    var said: String? {
        guard name != nil else { return nil }
        return step?.replacingOccurrences(of: "~1", with: "/").replacingOccurrences(of: "~0", with: "~")
    }

    /// Whether a press on the line folds what it opens, or unfolds what it holds.
    var folds: Bool { kind == .open || kind == .folded }

    /// Whether the keys can stand on the line: where a value starts. The bracket that closes one says nothing of its
    /// own.
    var isWalked: Bool { folds || kind == .leaf }

    /// Whether the value is one a search looks through: a bracket is nothing to look for.
    var isSearched: Bool { scalar != nil || kind == .raw }

    /// The line as a pretty-printer writes it.
    var text: String {
        String(repeating: "  ", count: level) + (name.map { $0 + ": " } ?? "") + value + (comma ? "," : "")
    }

    /// Whether the line shows something a search looks for.
    func matches(_ search: JsonSearch) -> Bool {
        holdsMatch || name.map(search.isIn) == true || isSearched && search.isIn(value)
    }
}

/// What is looked for in a document, in capitals or in small letters as a language has them.
struct JsonSearch: Equatable {
    let words: String
    let language: String
    private let folded: String

    init(_ words: String, language: String) {
        self.words = words
        self.language = language
        folded = words.folded(for: language)
    }

    /// Whether nothing is looked for.
    var isEmpty: Bool { words.allSatisfy(\.isWhitespace) }

    func isIn(_ text: String) -> Bool { !isEmpty && text.folded(for: language).contains(folded) }

    /// Where the words start in a text, each time they are there, counted in characters.
    func places(in text: String) -> [Int] {
        guard !isEmpty else { return [] }
        let text = text.folded(for: language)
        var (places, from) = ([Int](), text.startIndex)
        while let found = text.range(of: folded, options: .literal, range: from..<text.endIndex) {
            places.append(text.distance(from: text.startIndex, to: found.lowerBound))
            from = found.upperBound
        }
        return places
    }

    /// How many characters the words are.
    var length: Int { words.count }
}

extension JsonNode {
    /// The lines the value is written on, a value to a line, with what is not open folded onto one.
    ///
    /// - Parameters:
    ///   - holding: The paths of what holds something a search looks for: a folded one of them says so on its line.
    ///   - isOpen: Whether the object or the array at a path and a level is open. It is not asked about an empty one.
    func lines(holding: Set<String> = [], isOpen: (_ path: String, _ level: Int) -> Bool) -> [JsonLine] {
        var lines: [JsonLine] = []
        write(into: &lines, JsonLine(number: 1, level: 0, kind: .leaf, value: ""), holding, isOpen)
        return lines
    }

    /// Writes the value after the lines there are, from the line it starts on: its number, its name and where it is.
    ///
    /// It calls itself for what the value holds: the reader lets a text nest no deeper than `JsonDocument.deepest`.
    private func write(
        into lines: inout [JsonLine],
        _ start: JsonLine,
        _ holding: Set<String>,
        _ isOpen: (String, Int) -> Bool
    ) {
        var line = start
        let isObject: Bool
        switch self {
        case .scalar(let kind, let text):
            line.value = text
            line.scalar = kind
            return lines.append(line)
        case .object: isObject = true
        case .array: isObject = false
        }
        let (opener, closer) = isObject ? ("{", "}") : ("[", "]")
        if count == 0 {
            line.value = opener + closer
            return lines.append(line)
        }
        let path = line.path
        guard isOpen(path, line.level) else {
            line.kind = .folded
            line.value = "\(opener) … \(closer)"
            line.count = count
            line.holdsMatch = holding.contains(path)
            return lines.append(line)
        }
        line.kind = .open
        line.value = opener
        line.comma = false
        lines.append(line)
        var next = line.number + 1
        func child(_ value: JsonNode, _ name: String?, _ step: String, isLast: Bool) {
            var inside = JsonLine(number: next, level: line.level + 1, kind: .leaf, name: name, value: "")
            inside.comma = !isLast
            inside.above = path
            inside.step = step
            value.write(into: &lines, inside, holding, isOpen)
            next += value.lineCount
        }
        switch self {
        case .object(let members, _):
            for (place, member) in members.enumerated() {
                child(member.value, member.written, member.step, isLast: place == members.count - 1)
            }
        case .array(let items, _):
            for (place, item) in items.enumerated() { child(item, nil, "\(place)", isLast: place == items.count - 1) }
        case .scalar: break
        }
        var end = JsonLine(number: next, level: line.level, kind: .close, value: closer)
        end.comma = start.comma
        end.above = line.above
        end.step = line.step
        lines.append(end)
    }

    /// The value as a pretty-printer writes it: every line of it, open, one under another.
    var text: String { lines { _, _ in true }.map(\.text).joined(separator: "\n") }

    /// The paths of the objects and arrays under and at the value that hold something, down to some levels.
    func foldingPaths(depth: Int) -> [String] {
        lines { $1 < depth }.compactMap { $0.kind == .open ? $0.path : nil }
    }

    /// The paths of the objects and arrays that hold something a search looks for, in a name or in a value, however
    /// deep inside them: what a view opens to show what was found.
    func paths(holding search: JsonSearch) -> Set<String> {
        var found: Set<String> = []
        if !search.isEmpty { _ = holds(search, at: "", &found) }
        return found
    }

    /// Whether something under the value is what a search looks for. Every value is asked, also after one beside it has
    /// answered yes: what holds a match further in is put among the found as it is met.
    private func holds(_ search: JsonSearch, at path: String, _ found: inout Set<String>) -> Bool {
        var holds = false
        switch self {
        case .scalar(_, let text): return search.isIn(text)
        case .object(let members, _):
            for member in members {
                let isInside = member.value.holds(search, at: "\(path)/\(member.step)", &found)
                if isInside || search.isIn(member.written) { holds = true }
            }
        case .array(let items, _):
            for (place, item) in items.enumerated() where item.holds(search, at: "\(path)/\(place)", &found) {
                holds = true
            }
        }
        if holds { found.insert(path) }
        return holds
    }

    /// The paths of the objects and arrays that hold the value at a path, from this value in: what is opened to show
    /// its line. Nil where the path leads to nothing.
    func way(to path: String) -> [String]? {
        if path.isEmpty { return [] }
        guard path.hasPrefix("/") else { return nil }
        var (node, at, way) = (self, "", [String]())
        for step in path.dropFirst().split(separator: "/", omittingEmptySubsequences: false) {
            guard let under = node.under(String(step)) else { return nil }
            way.append(at)
            at += "/\(step)"
            node = under
        }
        return way
    }

    /// What the value holds one step in: a member by its name as a path writes it, an item by its place. Of two members
    /// of one name the first is the one a path leads to.
    private func under(_ step: String) -> JsonNode? {
        switch self {
        case .object(let members, _): members.first { $0.step == step }?.value
        case .array(let items, _): Int(step).flatMap { "\($0)" == step && items.indices.contains($0) ? items[$0] : nil }
        case .scalar: nil
        }
    }
}

extension JsonDocument {
    /// The lines a view of the document shows: its value's, or the text's own where it could not be read, so that
    /// nothing of the text is kept from its reader.
    func lines(of text: String, holding: Set<String>, isOpen: (String, Int) -> Bool) -> [JsonLine] {
        if let root { return root.lines(holding: holding, isOpen: isOpen) }
        return text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).enumerated().map {
            JsonLine(number: $0 + 1, level: 0, kind: .raw, value: String($1))
        }
    }
}

extension [JsonLine] {
    /// The place of the line the keys are on: the one they were on last while it is shown, the nearest before it where
    /// it was folded away, and the first where they were nowhere. Nil where no line can hold them.
    func stop(after number: Int?) -> Int? {
        let before = number.flatMap { number in lastIndex { $0.isWalked && $0.number <= number } }
        return before ?? firstIndex(where: \.isWalked)
    }

    /// The place of the line the walk goes to from another, or nil at the end of its way.
    func walk(_ step: JsonStep, from index: Int) -> Int? {
        switch step {
        case .down: self[(index + 1)...].firstIndex(where: \.isWalked)
        case .up: self[..<index].lastIndex(where: \.isWalked)
        case .first: firstIndex(where: \.isWalked)
        case .last: lastIndex(where: \.isWalked)
        case .inside: self[index].kind == .open ? index + 1 : nil
        case .outside:
            self[..<index].lastIndex { $0.kind == .open && $0.level == self[index].level - 1 }
        }
    }
}

/// Where the keys go in a document.
enum JsonStep {
    case down, up, first, last
    /// To the first thing an open line holds.
    case inside
    /// To the line that opened what holds this one.
    case outside
}
