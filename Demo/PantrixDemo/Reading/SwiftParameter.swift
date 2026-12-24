import Foundation

/// A parameter of a function or of an initializer, as it is written.
nonisolated struct SwiftParameter: Hashable, Sendable {
    /// The name its documentation has it by.
    let name: String
    let type: String
    /// What it is where it is left out, or nil where it has to be given.
    let standard: String?

    /// The parameters in what is written of a function.
    static func all(in signature: String) -> [SwiftParameter] {
        guard let list = list(signature) else { return [] }
        return list.parts(at: ",").compactMap(SwiftParameter.init(written:))
    }

    private init?(written: String) {
        let parts = written.parts(at: ":", limit: 1)
        guard parts.count == 2 else { return nil }
        // An attribute stands before the names, and is a part of the type to whoever reads it.
        var words = parts[0].split(whereSeparator: \.isWhitespace).map(String.init)
        let attributes = words.filter { $0.hasPrefix("@") }
        words.removeAll { $0.hasPrefix("@") }
        guard let name = words.last else { return nil }
        self.name = name
        let value = parts[1].parts(at: "=", limit: 1)
        type = (attributes + [value[0].onOneLine]).joined(separator: " ")
        standard = value.count == 2 ? value[1].onOneLine : nil
    }

    /// What stands in the brackets of the parameters: the first round ones, past those of an attribute and of a
    /// generic.
    private static func list(_ signature: String) -> String? {
        var place = signature.startIndex
        for keyword in ["func ", "init", "subscript"] {
            if let found = signature.range(of: keyword) {
                place = found.upperBound
                break
            }
        }
        var angles = 0
        var depth = 0
        var from: String.Index?
        while place < signature.endIndex {
            let letter = signature[place]
            if letter == "<", depth == 0 { angles += 1 }
            if letter == ">", depth == 0 { angles -= 1 }
            if letter == "(", angles == 0 {
                if depth == 0 { from = signature.index(after: place) }
                depth += 1
            }
            if letter == ")", angles == 0 {
                depth -= 1
                if depth == 0, let from { return String(signature[from..<place]) }
            }
            place = signature.index(after: place)
        }
        return nil
    }
}

nonisolated extension SwiftDeclaration {
    /// What stands after its name, without the value it starts with: the type of a property, what a function takes and
    /// gives, what comes with a value of an `enum`.
    var type: String {
        let written = signature.onOneLine
        guard let name = written.range(of: name) else { return "" }
        let rest = written[name.upperBound...].trimmingCharacters(in: .whitespaces)
        guard kind != .function else { return rest }
        let type = rest.hasPrefix("=") ? "" : rest.parts(at: "=", limit: 1).first ?? ""
        return type.hasPrefix(":") ? type.dropFirst().trimmingCharacters(in: .whitespaces) : type
    }
}

nonisolated extension String {
    /// The text on one line, with one blank between two words and none within a bracket's ends.
    fileprivate var onOneLine: String {
        split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .replacingOccurrences(of: "( ", with: "(").replacingOccurrences(of: " )", with: ")")
    }

    /// The parts of the text at a letter that stands in no bracket and in no string.
    fileprivate func parts(at mark: Character, limit: Int = .max) -> [String] {
        var parts = [""]
        var depth = 0
        var isString = false
        var last: Character = " "
        for letter in self {
            if letter == "\"" { isString.toggle() }
            if !isString {
                if "([{<".contains(letter) { depth += 1 }
                if ")]}".contains(letter) || (letter == ">" && last != "-") { depth -= 1 }
            }
            let isMark = letter == mark && depth == 0 && !isString && parts.count <= limit
            if isMark, !(mark == "=" && last == "=") { parts.append("") } else { parts[parts.count - 1].append(letter) }
            last = letter
        }
        return parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }
}
