import Foundation

/// What a page says of itself: read from the comments of its file of samples, and in Turkish from the text beside it.
nonisolated struct PageText: Sendable {
    var summary: [DocBlock] = []
    /// What the component can do, a line for each.
    var features: [String] = []

    /// The summary's first paragraph, without its marks: what a card of the catalogue has room for.
    var line: String {
        guard case .text(let text)? = summary.first else { return "" }
        return text.replacingOccurrences(of: "`", with: "").replacingOccurrences(of: "*", with: "")
    }

    fileprivate init(_ lines: [String]) {
        for block in DocText(lines).blocks {
            if case .bullet(let feature) = block, feature.hasPrefix("**") {
                features.append(feature)
            } else {
                summary.append(block)
            }
        }
    }
}

/// What an example says of itself, and how it is written.
nonisolated struct ExampleText: Sendable {
    var title: String
    var description: [DocBlock] = []
    var code = ""
}

/// A file of samples, read for what it says: over its `enum` of the page, and over each `struct` of an example. The
/// Turkish of it stands in a text of its own, with a heading for each example over what is said of it.
nonisolated struct SampleFile: Sendable {
    private let source: String
    private let turkish: [String]?

    /// - Parameters:
    ///   - source: The file.
    ///   - turkish: The text beside it, to say everything in Turkish, or nil to say it in English.
    init(_ source: String, turkish: String? = nil) {
        self.source = source
        self.turkish = turkish?.components(separatedBy: "\n")
    }

    /// What the page says of itself.
    ///
    /// - Parameter name: The name of its `enum`.
    func page(_ name: String) -> PageText {
        PageText(turkish.map { Array($0.prefix { !$0.hasPrefix("## ") }) } ?? docs(over: "enum \(name)"))
    }

    /// What each example says of itself, and its code, by the example's key.
    ///
    /// - Parameter examples: The examples: the key, the name of the `struct` and the title in English.
    func examples(_ examples: [(key: String, name: String, title: String)]) -> [String: ExampleText] {
        let file = SwiftFile(source)
        let translated = turkish.map(Self.sections) ?? [:]
        let read = examples.map { example in
            let docs = file.declarations.first { $0.name == example.name }?.docs ?? []
            let text = ExampleText(
                title: translated[example.key]?.title ?? example.title,
                description: DocText(translated[example.key]?.lines ?? docs).blocks,
                code: file.code(of: example.name)
            )
            return (example.key, text)
        }
        return Dictionary(read) { first, _ in first }
    }

    /// The lines of documentation over a declaration, without reading the rest of the file.
    private func docs(over declaration: String) -> [String] {
        guard let place = source.range(of: declaration) else { return [] }
        let lines = source[..<place.lowerBound].components(separatedBy: "\n").dropLast()
        let docs = lines.reversed().prefix { $0.hasPrefix("///") || $0.hasPrefix("@") }.reversed()
        return docs.filter { $0.hasPrefix("///") }.map {
            let line = $0.dropFirst(3)
            return String(line.first == " " ? line.dropFirst() : line)
        }
    }

    /// The parts of a text under their headings: `## ColorsRoles: Renk rolleri`.
    private static func sections(_ lines: [String]) -> [String: (title: String, lines: [String])] {
        var sections: [String: (title: String, lines: [String])] = [:]
        var open: String?
        for line in lines {
            if line.hasPrefix("## "), let colon = line.firstIndex(of: ":") {
                let key = String(line[..<colon].dropFirst(3))
                sections[key] = (line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces), [])
                open = key
            } else if let open {
                sections[open]?.lines.append(line)
            }
        }
        return sections
    }
}
