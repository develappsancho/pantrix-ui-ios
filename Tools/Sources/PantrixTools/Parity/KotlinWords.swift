/// The words of the library's language packs, read out of `PantrixStrings.kt`.
struct KotlinWords {
    /// What a word is in a pack: one text, or a list such as the months'.
    enum Value: Codable, Hashable, Sendable {
        case text(String)
        case list([String])

        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let list = try? container.decode([String].self) {
                self = .list(list)
            } else {
                self = .text(try container.decode(String.self))
            }
        }

        func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            switch self {
            case .text(let text): try container.encode(text)
            case .list(let list): try container.encode(list)
            }
        }
    }

    /// Each pack's words by the names of their fields. English's are all of them; another's are the ones it writes.
    private(set) var packs: [String: [String: Value]] = [:]
    /// The fields whose value is code and not a word, such as another class's pack.
    private(set) var unread: Set<String> = []

    private let tokens: [KotlinToken]
    private var constants: [String: Value] = [:]

    init(_ source: String) {
        tokens = KotlinLexer.tokens(of: source)
        readConstants()
        readEnglish()
        readPacks()
    }

    private mutating func readConstants() {
        for index in tokens.indices.dropLast(4) where tokens[index].text == "val" && tokens[index + 2].text == "=" {
            if let value = value(at: index + 3) { constants[tokens[index + 1].text] = value }
        }
    }

    /// `public var close: String by word("Close")`.
    private mutating func readEnglish() {
        for index in tokens.indices.dropLast(3)
        where tokens[index].text == "by" && tokens[index + 1].text == "word" && tokens[index + 2].text == "(" {
            guard let start = tokens[..<index].lastIndex(where: { $0.text == "var" }) else { continue }
            set(tokens[start + 1].text, to: value(at: index + 3), in: "English")
        }
    }

    /// `public val Turkish: PantrixStrings = English.copy { close = "Kapat" }`.
    private mutating func readPacks() {
        for index in tokens.indices.dropLast(8)
        where tokens[index].text == "val" && tokens[index + 2].text == ":" && tokens[index + 5].text == "English"
            && tokens[index + 7].text == "copy" && tokens[index + 8].text == "{"
        {
            let pack = tokens[index + 1].text
            var position = index + 9
            var depth = 0
            while position < tokens.count - 2 {
                let token = tokens[position]
                if token.kind == .mark, "({[".contains(token.text) { depth += 1 }
                if token.kind == .mark, ")}]".contains(token.text) {
                    if depth == 0 { break }
                    depth -= 1
                }
                if depth == 0, token.kind == .word, tokens[position + 1].text == "=" {
                    set(token.text, to: value(at: position + 2), in: pack)
                }
                position += 1
            }
        }
    }

    private mutating func set(_ field: String, to value: Value?, in pack: String) {
        if let value {
            packs[pack, default: [:]][field] = value
        } else {
            unread.insert(field)
        }
    }

    private func value(at start: Int) -> Value? {
        let first = tokens[start]
        if first.kind == .literal { return .text(text(at: start)) }
        if first.text == "listOf" {
            var list: [String] = []
            var position = start + 2
            while position < tokens.count, tokens[position].text != ")" {
                if tokens[position].kind == .literal { list.append(Self.unescaped(tokens[position].text)) }
                position += 1
            }
            return .list(list)
        }
        return constants[first.text]
    }

    /// A literal, with the ones added to it by `+`.
    private func text(at start: Int) -> String {
        var text = Self.unescaped(tokens[start].text)
        var position = start + 1
        while position + 1 < tokens.count, tokens[position].text == "+", tokens[position + 1].kind == .literal {
            text += Self.unescaped(tokens[position + 1].text)
            position += 2
        }
        return text
    }

    static func unescaped(_ literal: String) -> String {
        var text = ""
        var scalars = Array(literal.unicodeScalars.dropFirst().dropLast())[...]
        while let scalar = scalars.popFirst() {
            guard scalar == "\\", let escape = scalars.popFirst() else {
                text.unicodeScalars.append(scalar)
                continue
            }
            switch escape {
            case "n": text += "\n"
            case "t": text += "\t"
            case "u":
                let digits = String(String.UnicodeScalarView(scalars.prefix(4)))
                scalars = scalars.dropFirst(4)
                if let code = UInt32(digits, radix: 16), let value = Unicode.Scalar(code) {
                    text.unicodeScalars.append(value)
                }
            default: text.unicodeScalars.append(escape)
            }
        }
        return text
    }
}
