import Foundation

/// A declaration in a file of Swift, as a page shows it: what is said over it, how it is written, and what is in it.
nonisolated struct SwiftDeclaration: Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case structure = "struct"
        case classType = "class"
        case actorType = "actor"
        case enumeration = "enum"
        case protocolType = "protocol"
        case extended = "extension"
        case function = "func"
        case initializer = "init"
        case variable = "var"
        case constant = "let"
        case enumCase = "case"
        case alias = "typealias"
        case associated = "associatedtype"
        case subscripted = "subscript"

        /// Whether it holds other declarations.
        var isType: Bool {
            switch self {
            case .structure, .classType, .actorType, .enumeration, .protocolType, .extended: true
            default: false
            }
        }
    }

    let kind: Kind
    /// The name: of an extension, the type it extends.
    let name: String
    /// The words before the keyword: `public`, `static`.
    let modifiers: [String]
    /// The lines of its documentation, without their slashes.
    let docs: [String]
    /// How it is written, up to its body.
    let signature: String
    /// All of it, with its body and without its documentation.
    let code: String
    let members: [SwiftDeclaration]

    var isPublic: Bool { modifiers.contains("public") || modifiers.contains("open") }
    var isStatic: Bool { modifiers.contains("static") }
}

/// Reads a file of Swift for its declarations.
///
/// It is no compiler: it knows where strings, comments and brackets begin and end, and a declaration by its keyword at
/// the start of a line, which is how the formatter leaves every file of this repository.
nonisolated struct SwiftFile: Sendable {
    let declarations: [SwiftDeclaration]

    init(_ text: String) {
        var reader = SwiftReader(text)
        declarations = reader.declarations(from: 0, to: reader.count)
    }

    /// The code of one declaration, and after it what else of the file it is built with, in the file's order.
    ///
    /// A type is there where its name is, and an extension where one of its members is: `scale.shades` says nothing of
    /// the type `shades` was given to.
    func code(of name: String) -> String {
        let own = Set(declarations.filter { $0.kind != .extended }.map(\.name))
        var used: Set<Int> = []
        var codes = declarations.enumerated().filter { $1.name == name }.map { ($0, $1.code) }
        used.formUnion(codes.map(\.0))
        while let (_, code) = codes.popLast() {
            for (place, declared) in declarations.enumerated() where !used.contains(place) {
                let isNamed = Self.isNamed(declared.name, in: code)
                let isUsed =
                    declared.kind == .extended
                    ? own.contains(declared.name) && isNamed
                        || declared.members.contains { Self.isNamed($0.name, in: code) }
                    : isNamed
                guard isUsed else { continue }
                used.insert(place)
                codes.append((place, declared.code))
            }
        }
        return used.sorted { (declarations[$0].name == name ? 0 : 1, $0) < (declarations[$1].name == name ? 0 : 1, $1) }
            .map { declarations[$0].code }.joined(separator: "\n\n")
    }

    /// The name in the text, and nothing longer that holds it.
    static func isNamed(_ name: String, in code: String) -> Bool {
        var from = code.startIndex
        while let found = code.range(of: name, range: from..<code.endIndex) {
            let before = found.lowerBound == code.startIndex ? nil : code[code.index(before: found.lowerBound)]
            let after = found.upperBound == code.endIndex ? nil : code[found.upperBound]
            if !(before.map(isPartOfAName) ?? false), !(after.map(isPartOfAName) ?? false) { return true }
            from = found.upperBound
        }
        return false
    }

    private static func isPartOfAName(_ letter: Character) -> Bool {
        letter.isLetter || letter.isNumber || letter == "_"
    }
}

private nonisolated struct SwiftReader {
    private let text: [UInt8]
    /// The text with every letter of a comment and of a string blanked, so that a bracket is a bracket.
    private let plain: [UInt8]

    var count: Int { text.count }

    init(_ string: String) {
        text = Array(string.utf8)
        plain = Self.blanked(text)
    }

    // MARK: Declarations

    mutating func declarations(from start: Int, to end: Int) -> [SwiftDeclaration] {
        var found: [SwiftDeclaration] = []
        var docs: [String] = []
        var line = start
        while line < end {
            let next = min(endOfLine(line) + 1, end)
            let first = firstLetter(line, next)
            if let doc = docLine(line, next) {
                docs.append(doc)
                line = next
            } else if first == next {
                // Blank, or a comment of another kind.
                if isBlank(line, next) { docs = [] }
                line = next
            } else if isCondition(first) || plain[first] == UInt8(ascii: "}") {
                line = next
            } else {
                let last = endOfStatement(first, end)
                found += read(first, last, docs)
                docs = []
                line = min(endOfLine(last) + 1, end)
            }
        }
        return found
    }

    /// The declarations of one statement: more than one for `case first, second`.
    private mutating func read(_ start: Int, _ end: Int, _ docs: [String]) -> [SwiftDeclaration] {
        guard var head = Head(plain, start, end) else { return [] }
        let brace = body(start, end)
        var members: [SwiftDeclaration] = []
        if head.kind.isType, let brace { members = declarations(from: brace + 1, to: closing(brace, end)) }
        let indent = start - startOfLine(start)
        let written = head.kind == .enumCase ? end : (brace ?? end)
        let names = head.kind == .enumCase ? head.caseNames(plain, end) : [head.name(plain, end)]
        return names.map { name in
            SwiftDeclaration(
                kind: head.kind,
                name: name,
                modifiers: head.modifiers,
                docs: docs,
                signature: string(start, written, indent),
                code: string(start, end, indent),
                members: members
            )
        }
    }

    /// Where a declaration ends: at the end of a line where every bracket is closed and nothing is left to come.
    private func endOfStatement(_ start: Int, _ limit: Int) -> Int {
        var depth = 0
        var place = start
        while place < limit {
            switch plain[place] {
            case UInt8(ascii: "("), UInt8(ascii: "["), UInt8(ascii: "{"): depth += 1
            case UInt8(ascii: ")"), UInt8(ascii: "]"), UInt8(ascii: "}"): depth -= 1
            case UInt8(ascii: "\n") where depth <= 0 && !goesOn(start, place, limit): return place
            default: break
            }
            place += 1
        }
        return limit
    }

    /// Whether what stands before the end of a line goes on after it.
    private func goesOn(_ start: Int, _ end: Int, _ limit: Int) -> Bool {
        var last = end
        while last > start, plain[last - 1] <= 0x20 { last -= 1 }
        // Attributes alone stand over what they are for.
        if Head(plain, start, last) == nil, plain[start] == UInt8(ascii: "@") { return true }
        if last > start, "=,:&|<".utf8.contains(plain[last - 1]) { return true }
        if last > start + 1, plain[last - 2] == UInt8(ascii: "-"), plain[last - 1] == UInt8(ascii: ">") { return true }
        var next = end
        while next < limit, plain[next] <= 0x20 { next += 1 }
        guard next < limit else { return false }
        if "{.?:=&|>".utf8.contains(plain[next]) { return true }
        return ["->", "where ", "else "].contains { word in
            plain[next...].prefix(word.utf8.count).elementsEqual(word.utf8)
        }
    }

    /// Where the body of a declaration opens, or nil where it has none.
    private func body(_ start: Int, _ end: Int) -> Int? {
        var depth = 0
        for place in start..<end {
            switch plain[place] {
            case UInt8(ascii: "("), UInt8(ascii: "["): depth += 1
            case UInt8(ascii: ")"), UInt8(ascii: "]"): depth -= 1
            case UInt8(ascii: "{") where depth == 0: return place
            // A value in braces belongs to what is written.
            case UInt8(ascii: "=") where depth == 0 && plain[place - 1] == 0x20 && plain[place + 1] == 0x20: return nil
            default: break
            }
        }
        return nil
    }

    private func closing(_ brace: Int, _ end: Int) -> Int {
        var depth = 0
        for place in brace..<end {
            if plain[place] == UInt8(ascii: "{") { depth += 1 }
            if plain[place] == UInt8(ascii: "}") {
                depth -= 1
                if depth == 0 { return place }
            }
        }
        return end
    }

    // MARK: Lines

    private func endOfLine(_ place: Int) -> Int { text[place...].firstIndex(of: UInt8(ascii: "\n")) ?? text.count }

    private func startOfLine(_ place: Int) -> Int {
        (text[..<place].lastIndex(of: UInt8(ascii: "\n")) ?? -1) + 1
    }

    private func firstLetter(_ start: Int, _ end: Int) -> Int { plain[start..<end].firstIndex { $0 > 0x20 } ?? end }

    private func isBlank(_ start: Int, _ end: Int) -> Bool { text[start..<end].allSatisfy { $0 <= 0x20 } }

    /// `#if`, `#else` and `#endif`, which are passed.
    private func isCondition(_ place: Int) -> Bool {
        guard plain[place] == UInt8(ascii: "#") else { return false }
        return ["#if", "#else", "#endif"].contains { plain[place...].prefix($0.utf8.count).elementsEqual($0.utf8) }
    }

    private func docLine(_ start: Int, _ end: Int) -> String? {
        guard let first = text[start..<end].firstIndex(where: { $0 > 0x20 }),
            text[first..<end].prefix(3).elementsEqual("///".utf8)
        else { return nil }
        let line = String(decoding: text[(first + 3)..<end], as: UTF8.self).trimmingCharacters(in: .newlines)
        return line.first == " " ? String(line.dropFirst()) : line
    }

    /// The text from one place to another, moved to the first column.
    private func string(_ start: Int, _ end: Int, _ indent: Int) -> String {
        let written = String(decoding: text[start..<end], as: UTF8.self)
        guard indent > 0 else { return written.trimmingCharacters(in: .whitespacesAndNewlines) }
        let edge = String(repeating: " ", count: indent)
        return written.components(separatedBy: "\n")
            .map { $0.hasPrefix(edge) ? String($0.dropFirst(indent)) : $0 }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Strings and comments

    private static func blanked(_ text: [UInt8]) -> [UInt8] {
        var plain = text
        var place = 0
        func blank(to end: Int) {
            for at in place..<min(end, text.count) where text[at] != UInt8(ascii: "\n") { plain[at] = 0x20 }
            place = end
        }
        while place < text.count {
            let isSlash = text[place] == UInt8(ascii: "/") && place + 1 < text.count
            if isSlash, text[place + 1] == UInt8(ascii: "/") {
                blank(to: text[place...].firstIndex(of: UInt8(ascii: "\n")) ?? text.count)
            } else if isSlash, text[place + 1] == UInt8(ascii: "*") {
                var end = place + 2
                while end + 1 < text.count, text[end] != UInt8(ascii: "*") || text[end + 1] != UInt8(ascii: "/") {
                    end += 1
                }
                blank(to: end + 2)
            } else if text[place] == UInt8(ascii: "\"") {
                let end = endOfString(text, place)
                // The quotes stay, so that a value is still seen to be there.
                place += 1
                blank(to: end - 1)
                place = end
            } else {
                place += 1
            }
        }
        return plain
    }

    /// Where a string ends, past its last quote: what it says of a value may hold strings of its own.
    private static func endOfString(_ text: [UInt8], _ start: Int) -> Int {
        let quote = UInt8(ascii: "\"")
        var sharps = 0
        while start - sharps > 0, text[start - sharps - 1] == UInt8(ascii: "#") { sharps += 1 }
        let isLong = text[start...].prefix(3).elementsEqual([quote, quote, quote])
        let mark = Array(repeating: quote, count: isLong ? 3 : 1) + Array(repeating: UInt8(ascii: "#"), count: sharps)
        let escape = [UInt8(ascii: "\\")] + Array(repeating: UInt8(ascii: "#"), count: sharps)
        var place = start + (isLong ? 3 : 1)
        while place < text.count {
            if text[place...].prefix(mark.count).elementsEqual(mark) { return place + mark.count }
            if text[place] == UInt8(ascii: "\n"), !isLong { return place }
            if text[place...].prefix(escape.count).elementsEqual(escape) {
                place += escape.count
                if place < text.count, text[place] == UInt8(ascii: "(") {
                    place = endOfValue(text, place)
                } else {
                    place += 1
                }
            } else {
                place += 1
            }
        }
        return text.count
    }

    /// Where the brackets of a value in a string close.
    private static func endOfValue(_ text: [UInt8], _ start: Int) -> Int {
        var depth = 0
        var place = start
        while place < text.count {
            switch text[place] {
            case UInt8(ascii: "("): depth += 1
            case UInt8(ascii: ")"):
                depth -= 1
                if depth == 0 { return place + 1 }
            case UInt8(ascii: "\""):
                place = endOfString(text, place)
                continue
            default: break
            }
            place += 1
        }
        return text.count
    }
}

/// The words a declaration begins with, up to its name.
private nonisolated struct Head {
    let kind: SwiftDeclaration.Kind
    private(set) var modifiers: [String] = []
    /// Where the name starts.
    private let named: Int

    private static let modifiers: Set<String> = [
        "public", "open", "package", "internal", "fileprivate", "private", "static", "final", "mutating",
        "nonmutating", "nonisolated", "override", "lazy", "weak", "unowned", "indirect", "convenience", "required",
        "dynamic", "consuming", "borrowing", "infix", "prefix", "postfix"
    ]

    /// Reads the head of a declaration, or gives nil for what is none.
    init?(_ plain: [UInt8], _ start: Int, _ end: Int) {
        var place = start
        while place < end {
            if plain[place] <= 0x20 {
                place += 1
                continue
            }
            let isAttribute = plain[place] == UInt8(ascii: "@")
            if isAttribute { place += 1 }
            let from = place
            while place < end, Self.isLetter(plain[place]) { place += 1 }
            guard place > from else { return nil }
            let word = String(decoding: plain[from..<place], as: UTF8.self)
            let after = place
            if place < end, plain[place] == UInt8(ascii: "("), isAttribute || Self.modifiers.contains(word) {
                place = Self.closing(plain, place, end)
            }
            if isAttribute { continue }
            if Self.modifiers.contains(word) {
                modifiers.append(String(decoding: plain[from..<place], as: UTF8.self))
            } else if let kind = SwiftDeclaration.Kind(rawValue: word) {
                self.kind = kind
                named = after
                return
            } else {
                return nil
            }
        }
        return nil
    }

    /// The declaration's name.
    func name(_ plain: [UInt8], _ end: Int) -> String {
        switch kind {
        case .initializer: return "init"
        case .subscripted: return "subscript"
        default: break
        }
        var place = named
        while place < end, plain[place] <= 0x20 { place += 1 }
        // `extension [Row]` is one of `Array`.
        if place < end, plain[place] == UInt8(ascii: "[") { return "Array" }
        let isOperator = place < end && !Self.isLetter(plain[place]) && plain[place] != UInt8(ascii: "`")
        let from = place
        while place < end, plain[place] > 0x20, isOperator || !"(<:{=,".utf8.contains(plain[place]) {
            if isOperator, plain[place] == UInt8(ascii: "(") { break }
            place += 1
        }
        return String(decoding: plain[from..<place], as: UTF8.self).trimmingCharacters(in: ["`"])
    }

    /// The names of `case first, second(Int)`.
    mutating func caseNames(_ plain: [UInt8], _ end: Int) -> [String] {
        var depth = 0
        var parts: [[UInt8]] = [[]]
        for place in named..<end {
            let letter = plain[place]
            if letter == UInt8(ascii: "(") { depth += 1 }
            if letter == UInt8(ascii: ","), depth == 0 {
                parts.append([])
            } else {
                parts[parts.count - 1].append(letter)
            }
            if letter == UInt8(ascii: ")") { depth -= 1 }
        }
        return parts.map { part in
            let name = part.drop { $0 <= 0x20 }.prefix { Self.isLetter($0) || $0 == UInt8(ascii: "`") }
            return String(decoding: name, as: UTF8.self).trimmingCharacters(in: ["`"])
        }
        .filter { !$0.isEmpty }
    }

    private static func isLetter(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
            UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "_"), 0x80...:
            true
        default: false
        }
    }

    private static func closing(_ plain: [UInt8], _ start: Int, _ end: Int) -> Int {
        var depth = 0
        for place in start..<end {
            if plain[place] == UInt8(ascii: "(") { depth += 1 }
            if plain[place] == UInt8(ascii: ")") {
                depth -= 1
                if depth == 0 { return place + 1 }
            }
        }
        return end
    }
}
