import Foundation
import PantrixComponents

/// The coloured runs of a piece of Swift: its comments, strings, numbers, keywords, attributes and types.
nonisolated enum SwiftTokens {
    static func tokens(of code: String) -> [PantrixCodeToken] {
        let letters = Array(code.utf16)
        var tokens: [PantrixCodeToken] = []
        var place = 0
        while place < letters.count {
            let (end, kind) = token(letters, place)
            if let kind { tokens.append(PantrixCodeToken(start: place, end: end, kind: kind)) }
            place = max(end, place + 1)
        }
        return tokens
    }

    /// Where what starts at a place ends, and what it is: nothing for what is not coloured.
    private static func token(_ code: [UInt16], _ at: Int) -> (Int, PantrixCodeTokenKind?) {
        let letter = code[at]
        if starts(code, at, "//") { return (code[at...].firstIndex(of: newline) ?? code.count, .comment) }
        if starts(code, at, "/*") { return (end(of: "*/", in: code, from: at + 2), .comment) }
        if starts(code, at, "\"\"\"") { return (end(of: "\"\"\"", in: code, from: at + 3), .stringLiteral) }
        if letter == quote { return (endOfString(code, at), .stringLiteral) }
        if letter == UInt16(ascii: "@") || letter == UInt16(ascii: "#"), at + 1 < code.count, isLetter(code[at + 1]) {
            return (endOfWord(code, at + 1), letter == UInt16(ascii: "@") ? .annotation : .keyword)
        }
        if isDigit(letter) { return (endOfNumber(code, at), .number) }
        guard isLetter(letter) else { return (at + 1, nil) }
        let end = endOfWord(code, at)
        let word = String(decoding: code[at..<end], as: UTF16.self)
        // `.default` and `.in` are names, and so is a label that a keyword stands for.
        let isMember = at > 0 && code[at - 1] == UInt16(ascii: ".")
        let isLabel = end < code.count && code[end] == UInt16(ascii: ":") && word != "default"
        if keywords.contains(word), !isMember || word == "self" || word == "init", !isLabel { return (end, .keyword) }
        return (end, word.first?.isUppercase == true ? .type : nil)
    }

    private static let newline = UInt16(ascii: "\n")
    private static let quote = UInt16(ascii: "\"")

    private static let keywords = Set(
        """
        actor any as associatedtype async await break case catch class continue default defer deinit do else enum \
        extension fallthrough false fileprivate final for func get guard if import in indirect init inout internal is \
        lazy let mutating nil nonisolated open operator override private protocol public repeat return self Self set \
        some static struct subscript super switch throw throws true try typealias unowned var weak where while
        """
        .split(separator: " ").map(String.init)
    )

    private static func starts(_ code: [UInt16], _ at: Int, _ text: String) -> Bool {
        code[at...].prefix(text.utf16.count).elementsEqual(text.utf16)
    }

    private static func end(of text: String, in code: [UInt16], from: Int) -> Int {
        var place = from
        while place < code.count {
            if starts(code, place, text) { return place + text.utf16.count }
            place += 1
        }
        return code.count
    }

    /// Where a string on one line ends: a quote after a backslash does not close it, nor does one in a value it says.
    private static func endOfString(_ code: [UInt16], _ at: Int) -> Int {
        var place = at + 1
        while place < code.count, code[place] != newline {
            if code[place] == quote { return place + 1 }
            if code[place] == UInt16(ascii: "\\") {
                place += 1
                if place < code.count, code[place] == UInt16(ascii: "(") {
                    place = endOfValue(code, place)
                    continue
                }
            }
            place += 1
        }
        return min(place, code.count)
    }

    private static func endOfValue(_ code: [UInt16], _ at: Int) -> Int {
        var depth = 0
        var place = at
        while place < code.count {
            switch code[place] {
            case UInt16(ascii: "("): depth += 1
            case UInt16(ascii: ")"):
                depth -= 1
                if depth == 0 { return place + 1 }
            case quote:
                place = endOfString(code, place)
                continue
            default: break
            }
            place += 1
        }
        return code.count
    }

    private static func endOfWord(_ code: [UInt16], _ at: Int) -> Int {
        var place = at
        while place < code.count, isLetter(code[place]) || isDigit(code[place]) { place += 1 }
        return place
    }

    /// Where a number ends: the point of `0.5` is the number's, and that of `16.formatted()` is not.
    private static func endOfNumber(_ code: [UInt16], _ at: Int) -> Int {
        var place = at
        while place < code.count {
            let isPoint = code[place] == UInt16(ascii: ".") && place + 1 < code.count && isDigit(code[place + 1])
            guard isDigit(code[place]) || isLetter(code[place]) || isPoint else { break }
            place += 1
        }
        return place
    }

    private static func isDigit(_ letter: UInt16) -> Bool {
        (UInt16(ascii: "0")...UInt16(ascii: "9")).contains(letter)
    }

    private static func isLetter(_ letter: UInt16) -> Bool {
        let small = letter | 0x20
        return (UInt16(ascii: "a")...UInt16(ascii: "z")).contains(small) || letter == UInt16(ascii: "_")
            || letter > 0x7F
    }
}

extension UInt16 {
    fileprivate nonisolated init(ascii: Unicode.Scalar) { self = UInt16(UInt8(ascii: ascii)) }
}
