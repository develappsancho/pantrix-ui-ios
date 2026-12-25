import Foundation

/// A Markdown file, read for what a check asks of it: its headings, its code, its tables, its lists and its links.
struct MarkdownText {
    /// A fenced block.
    struct Block {
        let language: String
        /// The line of its first line of code, counted from one.
        let line: Int
        let code: String
    }

    /// Something a line holds, with the line.
    struct Piece {
        let line: Int
        let text: String
    }

    /// What a translation has as well, in the order it stands: what kind of part, and what has to be the same in it.
    struct Part: Equatable {
        enum Kind: String, CaseIterable { case heading, table, block = "block of code", item = "item of a list", image }

        let kind: Kind
        let line: Int
        let value: String

        static func == (one: Part, other: Part) -> Bool { one.kind == other.kind && one.value == other.value }
    }

    let path: String
    let lines: [String]
    private(set) var blocks: [Block] = []
    private(set) var headings: [Piece] = []
    /// What stands between a pair of backticks.
    private(set) var spans: [Piece] = []
    /// Where the links lead, an image's file among them.
    private(set) var links: [Piece] = []
    private(set) var parts: [Part] = []
    /// The last number of each numbered list, by how far it stands in.
    private var numbers: [Int: Int] = [:]

    init(path: String, text: String) {
        self.path = path
        lines = text.components(separatedBy: "\n")
        var index = 0
        var rows = 0
        while index < lines.count {
            let line = lines[index]
            if let fence = line.firstMatch(of: #/^(\s*)(`{3,})(\w*)/#) {
                let end = lines[(index + 1)...].firstIndex { $0.trimmingCharacters(in: .whitespaces) == fence.output.2 }
                let last = end ?? lines.count
                let indent = fence.output.1.count
                let code = lines[(index + 1)..<last].map {
                    $0.prefix(indent).allSatisfy(\.isWhitespace) ? String($0.dropFirst(indent)) : $0
                }
                let block = Block(language: String(fence.output.3), line: index + 2, code: code.joined(separator: "\n"))
                blocks.append(block)
                parts.append(Part(kind: .block, line: index + 1, value: "\(block.language)\n\(Self.bare(block))"))
                index = last + 1
                rows = 0
                continue
            }
            read(line, at: index + 1, rows: &rows)
            index += 1
        }
    }

    private mutating func read(_ line: String, at place: Int, rows: inout Int) {
        if line.hasPrefix("|") {
            rows += 1
            if rows == 1 {
                parts.append(Part(kind: .table, line: place, value: "1"))
            } else if let table = parts.lastIndex(where: { $0.kind == .table }) {
                parts[table] = Part(kind: .table, line: parts[table].line, value: String(rows))
            }
        } else {
            rows = 0
        }
        if let heading = line.wholeMatch(of: #/(#{1,6}) (.+)/#) {
            headings.append(Piece(line: place, text: String(heading.output.2)))
            let count = heading.output.2.prefix { $0.isNumber || $0 == "." }
            parts.append(Part(kind: .heading, line: place, value: "\(heading.output.1) \(count)"))
        }
        if let item = line.firstMatch(of: #/^(\s*)([*-]|(\d+)\.) /#) {
            let indent = item.output.1.count
            let number = item.output.3.flatMap { Int($0) }
            // A sentence may go on with "5. " on its next line: only the number that comes next is an item's.
            if number == nil || number == 1 || number == (numbers[indent] ?? 0) + 1 {
                numbers[indent] = number
                parts.append(Part(kind: .item, line: place, value: "\(indent)\(number == nil ? "-" : "1.")"))
            }
        }
        spans += line.matches(of: #/`([^`]+)`/#).map { Piece(line: place, text: String($0.output.1)) }
        let plain = line.replacing(#/`[^`]+`/#, with: "")
        for link in plain.matches(of: #/(!?)\[[^\]]*\]\(([^)\s]+)\)/#) {
            links.append(Piece(line: place, text: String(link.output.2)))
            if link.output.1 == "!" {
                let name = link.output.2.replacing(".tr.", with: ".")
                parts.append(Part(kind: .image, line: place, value: String(name)))
            }
        }
    }

    /// The code of a block without what is written in a language: its comments and what stands in its strings.
    private static func bare(_ block: Block) -> String {
        if block.language == "swift" { return SnippetCheck.words(of: block.code) }
        // What is in no language is an outline or a message, and its words are translated.
        if block.language.isEmpty || block.language == "text" { return "" }
        return block.code.components(separatedBy: "\n")
            .map { $0.replacing(#/(^|\s)(#|//).*$/#, with: "").trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// The name GitHub gives a heading for a link to lead to: `## 4. What it is` is `4-what-it-is`.
    static func anchor(of heading: String) -> String {
        heading.replacing(#/\[([^\]]*)\]\([^)]*\)/#) { String($0.output.1) }
            .lowercased(with: Locale(identifier: "en"))
            .filter { $0.isLetter || $0.isNumber || $0 == " " || $0 == "-" || $0 == "_" }
            .replacing(" ", with: "-")
    }
}
