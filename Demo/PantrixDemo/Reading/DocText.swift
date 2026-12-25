import Foundation

/// A part of a text written as documentation is.
nonisolated enum DocBlock: Hashable, Sendable {
    /// A paragraph on one line, with its marks: `code`, **strong** and *slanted*.
    case text(String)
    /// An item of a list.
    case bullet(String)
    /// Lines of code.
    case code(String)
}

/// What the documentation of a declaration says.
nonisolated struct DocText: Sendable {
    var blocks: [DocBlock] = []
    /// What is said of each parameter.
    var parameters: [String: String] = [:]
    /// What is given back.
    var returns = ""

    /// Reads the lines of a documentation comment, or of a text beside the code written in the same way.
    init(_ lines: [String]) {
        var last = Last.none
        var fence: [String]?
        var isAfterBlank = true
        for line in lines {
            let words = line.trimmingCharacters(in: .whitespaces)
            if let code = fence {
                if words.hasPrefix("```") {
                    blocks.append(.code(code.joined(separator: "\n")))
                    fence = nil
                } else {
                    fence = code + [line]
                }
            } else if words.hasPrefix("```") {
                fence = []
                last = .none
            } else if words.isEmpty {
                // Two pieces of code with a blank line between them are one.
                if case .code = last { blankInCode += 1 } else { last = .none }
            } else if line.hasPrefix("    "), isAfterBlank || last == .code, !isInAList {
                addCode(String(line.dropFirst(4)), to: last)
                last = .code
            } else if words.hasPrefix("- ") {
                last = item(String(words.dropFirst(2)), isNested: line.hasPrefix(" "))
            } else {
                add(words, to: &last)
            }
            isAfterBlank = words.isEmpty
        }
    }

    /// The same text with other words for each paragraph, each item, and what is said of each parameter. Code stays as
    /// it is.
    func saying(_ words: (String) -> String) -> DocText {
        var said = self
        said.blocks = blocks.map { block in
            switch block {
            case .text(let text): .text(words(text))
            case .bullet(let text): .bullet(words(text))
            case .code: block
            }
        }
        said.parameters = parameters.mapValues(words)
        said.returns = returns.isEmpty ? "" : words(returns)
        return said
    }

    // MARK: Reading

    /// What the line before was a part of.
    private enum Last: Hashable {
        case none, text, bullet, code, parameters, returns, passed
        case parameter(String)
    }

    /// Whether the parameters are being listed, or an item of a list is written on.
    private var isInAList = false
    private var blankInCode = 0

    private mutating func addCode(_ line: String, to last: Last) {
        if last == .code, case .code(let before)? = blocks.last {
            let blanks = String(repeating: "\n", count: blankInCode + 1)
            blocks[blocks.count - 1] = .code(before + blanks + line)
        } else {
            blocks.append(.code(line))
        }
        blankInCode = 0
    }

    private mutating func item(_ words: String, isNested: Bool) -> Last {
        isInAList = true
        if isNested, isListingParameters, let (name, text) = Self.named(words) {
            parameters[name] = text
            return .parameter(name)
        }
        isListingParameters = false
        if words == "Parameters:" {
            isListingParameters = true
            return .parameters
        }
        if words.hasPrefix("Parameter "), let (name, text) = Self.named(String(words.dropFirst(10))) {
            parameters[name] = text
            return .parameter(name)
        }
        if words.hasPrefix("Returns:") {
            returns = words.dropFirst(8).trimmingCharacters(in: .whitespaces)
            return .returns
        }
        // Tests in the documentation's sense: `- Throws:` and the like are said as they stand.
        blocks.append(.bullet(words))
        return .bullet
    }

    private var isListingParameters = false

    private static func named(_ words: String) -> (String, String)? {
        guard let colon = words.firstIndex(of: ":") else { return nil }
        let name = words[..<colon].trimmingCharacters(in: ["`", " "])
        return (name, words[words.index(after: colon)...].trimmingCharacters(in: .whitespaces))
    }

    private mutating func add(_ words: String, to last: inout Last) {
        switch last {
        case .text:
            guard case .text(let before)? = blocks.last else { break }
            blocks[blocks.count - 1] = .text("\(before) \(words)")
            return
        case .bullet:
            guard case .bullet(let before)? = blocks.last else { break }
            blocks[blocks.count - 1] = .bullet("\(before) \(words)")
            return
        case .parameter(let name):
            parameters[name] = [parameters[name] ?? "", words].filter { !$0.isEmpty }.joined(separator: " ")
            return
        case .returns:
            returns = [returns, words].filter { !$0.isEmpty }.joined(separator: " ")
            return
        case .none, .code, .parameters, .passed: break
        }
        isInAList = false
        isListingParameters = false
        blankInCode = 0
        blocks.append(.text(words))
        last = .text
    }
}
