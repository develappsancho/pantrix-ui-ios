import Foundation

/// What a value that holds no other is, which is what it is coloured by.
enum JsonKind: Hashable, Sendable {
    case string
    case number
    /// `true`, `false` or `null`.
    case literal
}

/// A value of a JSON text, as it was read.
indirect enum JsonNode: Sendable {
    /// The members in the order they were written, a name that was written twice among them twice, and how many lines
    /// the value is written on when all of it is open.
    case object([JsonMember], lines: Int)
    case array([JsonNode], lines: Int)
    /// A value that holds no other, as a view writes it. A string is in its quotes, with only the escapes it needs to
    /// be one line of JSON. A number is as the text wrote it, to its last digit.
    case scalar(JsonKind, String)

    /// How many lines the value is written on when all of it is open.
    var lineCount: Int {
        switch self {
        case .object(_, let lines), .array(_, let lines): lines
        case .scalar: 1
        }
    }

    /// How many values this one holds.
    var count: Int {
        switch self {
        case .object(let members, _): members.count
        case .array(let items, _): items.count
        case .scalar: 0
        }
    }
}

/// A member of an object.
struct JsonMember: Sendable {
    let value: JsonNode
    /// The name as JSON writes it, in its quotes.
    let written: String
    /// The name as a step of a path, as RFC 6901 writes it: a slash in it stays apart from the ones between steps.
    let step: String

    init(_ name: String, _ value: JsonNode) {
        self.value = value
        written = name.asJsonString
        step =
            name.utf8.contains { $0 == UInt8(ascii: "~") || $0 == UInt8(ascii: "/") }
            ? name.replacingOccurrences(of: "~", with: "~0").replacingOccurrences(of: "/", with: "~1") : name
    }
}

/// Where a text stopped being JSON: the character that could not be there, or the end of a text that ends too soon.
/// Both count from one, the column in UTF-16 units.
struct JsonFault: Error, Hashable {
    let line: Int
    let column: Int
}

/// A JSON text that was read, or where the reading stopped.
///
/// It is read as RFC 8259 writes it and no looser: no comment, no comma after a last item, no name without quotes. A
/// text that nests deeper than `deepest` is refused where it goes deeper.
struct JsonDocument {
    /// The text's value, or nil where the text is not JSON.
    let root: JsonNode?
    /// Where the reading stopped, or nil where the text was read to its end.
    let fault: JsonFault?

    /// How many objects and arrays a text may open one inside another.
    static let deepest = 256

    init(_ text: String) {
        let bytes = Array(text.utf8)
        var reader = JsonReader(bytes)
        do throws(JsonStop) {
            root = try reader.document()
            fault = nil
        } catch {
            root = nil
            let before = bytes[..<min(error.at, bytes.count)]
            let start = before.lastIndex(of: 10).map { $0 + 1 } ?? 0
            fault = JsonFault(
                line: before.count { $0 == 10 } + 1,
                column: String(decoding: before[start...], as: UTF8.self).utf16.count + 1
            )
        }
    }
}

/// The reading stopped here: what is here cannot be.
private struct JsonStop: Error { let at: Int }

/// Reads one JSON text from its start to its end.
///
/// The objects and arrays that are being read are kept in a list, the innermost last, and not in calls that call
/// themselves: how deep a text nests is the text's to say.
private struct JsonReader {
    /// An object or an array that is being read: what it holds so far.
    private struct Frame {
        let isObject: Bool
        /// The name of the member whose value is read next.
        var name = ""
        var members: [JsonMember] = []
        var items: [JsonNode] = []

        var closer: UInt8 { isObject ? UInt8(ascii: "}") : UInt8(ascii: "]") }

        mutating func add(_ value: JsonNode) {
            if isObject { members.append(JsonMember(name, value)) } else { items.append(value) }
        }

        var node: JsonNode {
            if isObject {
                let lines = members.isEmpty ? 1 : members.reduce(2) { $0 + $1.value.lineCount }
                return .object(members, lines: lines)
            }
            return .array(items, lines: items.isEmpty ? 1 : items.reduce(2) { $0 + $1.lineCount })
        }
    }

    private let bytes: [UInt8]
    private var at: Int
    private var open: [Frame] = []

    init(_ bytes: [UInt8]) {
        self.bytes = bytes
        // A byte order mark before the text is passed over, since files carry one.
        at = bytes.starts(with: [0xEF, 0xBB, 0xBF]) ? 3 : 0
    }

    mutating func document() throws(JsonStop) -> JsonNode {
        var read = try value()
        while true {
            if let node = read {
                if open.isEmpty {
                    skipSpace()
                    if at < bytes.count { throw JsonStop(at: at) }
                    return node
                }
                read = try placed(node)
            } else {
                read = try value()
            }
        }
    }

    /// The byte here, or nought at the end of the text: no JSON text holds that one unescaped.
    private var here: UInt8 { at < bytes.count ? bytes[at] : 0 }

    private mutating func skipSpace() { while here == 32 || here == 10 || here == 13 || here == 9 { at += 1 } }

    /// Puts a value into the innermost of what is open. What comes back is that one itself where it ends here, and nil
    /// where a comma says that another value follows.
    private mutating func placed(_ value: JsonNode) throws(JsonStop) -> JsonNode? {
        let last = open.count - 1
        open[last].add(value)
        skipSpace()
        let next = here
        if next == UInt8(ascii: ",") {
            at += 1
            if open[last].isObject { open[last].name = try name() }
            return nil
        }
        guard next == open[last].closer else { throw JsonStop(at: at) }
        at += 1
        return open.removeLast().node
    }

    /// The value that starts here, or nil where what starts here holds something: it is then the innermost of what is
    /// open, and its first value is read next.
    private mutating func value() throws(JsonStop) -> JsonNode? {
        skipSpace()
        switch here {
        case UInt8(ascii: "{"): return try opened(Frame(isObject: true))
        case UInt8(ascii: "["): return try opened(Frame(isObject: false))
        case UInt8(ascii: "\""): return .scalar(.string, try string().asJsonString)
        case UInt8(ascii: "t"): return try literal("true")
        case UInt8(ascii: "f"): return try literal("false")
        case UInt8(ascii: "n"): return try literal("null")
        default: return try number()
        }
    }

    private mutating func opened(_ frame: Frame) throws(JsonStop) -> JsonNode? {
        if open.count == JsonDocument.deepest { throw JsonStop(at: at) }
        var frame = frame
        at += 1
        skipSpace()
        if here == frame.closer {
            at += 1
            return frame.node
        }
        if frame.isObject { frame.name = try name() }
        open.append(frame)
        return nil
    }

    /// A member's name and the colon after it.
    private mutating func name() throws(JsonStop) -> String {
        skipSpace()
        guard here == UInt8(ascii: "\"") else { throw JsonStop(at: at) }
        let name = try string()
        skipSpace()
        guard here == UInt8(ascii: ":") else { throw JsonStop(at: at) }
        at += 1
        return name
    }

    /// The string that starts at the quote here, with its escapes read. The end of the text stops the reading, and so
    /// does a line break or a tab written as it is.
    private mutating func string() throws(JsonStop) -> String {
        at += 1
        let start = at
        while here >= 32, here != UInt8(ascii: "\""), here != UInt8(ascii: "\\") { at += 1 }
        var read = String(decoding: bytes[start..<at], as: UTF8.self)
        guard here != UInt8(ascii: "\"") else {
            at += 1
            return read
        }
        // The codes of escapes one after another, which two by two stand for one character.
        var codes: [UInt16] = []
        while true {
            let byte = here
            if byte == UInt8(ascii: "\\") {
                at += 1
                codes.append(try escaped())
                continue
            }
            if !codes.isEmpty {
                read += String(decoding: codes, as: UTF16.self)
                codes = []
            }
            if byte == UInt8(ascii: "\"") {
                at += 1
                return read
            }
            if byte < 32 { throw JsonStop(at: at) }
            let run = at
            while here >= 32, here != UInt8(ascii: "\""), here != UInt8(ascii: "\\") { at += 1 }
            read += String(decoding: bytes[run..<at], as: UTF8.self)
        }
    }

    /// The code the escape here stands for: the one after the backslash, which is already read.
    private mutating func escaped() throws(JsonStop) -> UInt16 {
        let byte = here
        let code: UInt16
        switch byte {
        case UInt8(ascii: "\""), UInt8(ascii: "\\"), UInt8(ascii: "/"): code = UInt16(byte)
        case UInt8(ascii: "b"): code = 8
        case UInt8(ascii: "f"): code = 12
        case UInt8(ascii: "n"): code = 10
        case UInt8(ascii: "r"): code = 13
        case UInt8(ascii: "t"): code = 9
        case UInt8(ascii: "u"):
            var read: UInt16 = 0
            for _ in 0..<4 {
                at += 1
                guard let digit = Self.hex(here) else { throw JsonStop(at: at) }
                read = read << 4 | digit
            }
            code = read
        default: throw JsonStop(at: at)
        }
        at += 1
        return code
    }

    private static func hex(_ byte: UInt8) -> UInt16? {
        switch byte {
        case 48...57: UInt16(byte - 48)
        case 65...70: UInt16(byte - 55)
        case 97...102: UInt16(byte - 87)
        default: nil
        }
    }

    private mutating func literal(_ word: String) throws(JsonStop) -> JsonNode {
        for letter in word.utf8 {
            guard here == letter else { throw JsonStop(at: at) }
            at += 1
        }
        return .scalar(.literal, word)
    }

    /// A number as the text writes it: a sign, digits with no zero before them, a fraction, an exponent.
    private mutating func number() throws(JsonStop) -> JsonNode {
        let start = at
        if here == UInt8(ascii: "-") { at += 1 }
        if here == UInt8(ascii: "0") { at += 1 } else { try digits() }
        if here == UInt8(ascii: ".") {
            at += 1
            try digits()
        }
        if here == UInt8(ascii: "e") || here == UInt8(ascii: "E") {
            at += 1
            if here == UInt8(ascii: "+") || here == UInt8(ascii: "-") { at += 1 }
            try digits()
        }
        return .scalar(.number, String(decoding: bytes[start..<at], as: UTF8.self))
    }

    /// One digit or more.
    private mutating func digits() throws(JsonStop) {
        guard (48...57).contains(here) else { throw JsonStop(at: at) }
        while (48...57).contains(here) { at += 1 }
    }
}

extension String {
    /// This string as JSON writes it on one line: in quotes, with a quote, a backslash and whatever would break the
    /// line or cannot be seen escaped, and every other character as it is.
    var asJsonString: String {
        // Most strings hold nothing that is escaped. The two separators and the delete character are looked for by the
        // bytes they start with.
        let isPlain = !utf8.contains { $0 < 32 || $0 == 34 || $0 == 92 || $0 == 0x7F || $0 == 0xE2 }
        if isPlain { return "\"\(self)\"" }
        var written = "\""
        for scalar in unicodeScalars {
            switch scalar {
            case "\"": written += "\\\""
            case "\\": written += "\\\\"
            case "\n": written += "\\n"
            case "\r": written += "\\r"
            case "\t": written += "\\t"
            case "\u{8}": written += "\\b"
            case "\u{C}": written += "\\f"
            case _ where scalar.value < 32 || scalar == "\u{7F}" || scalar == "\u{2028}" || scalar == "\u{2029}":
                let code = String(scalar.value, radix: 16)
                written += "\\u" + String(repeating: "0", count: 4 - code.count) + code
            default: written.unicodeScalars.append(scalar)
            }
        }
        return written + "\""
    }
}
