import Foundation

/// What a page says of itself: read from the comments of its file of samples, and in Turkish from the text beside it.
struct PageText {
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
struct ExampleText {
    var title: String
    var description: [DocBlock] = []
    var code = ""
    /// The names in the code that are the app's own.
    var ownNames: [OwnName] = []
}

/// Reads the texts and the code of the pages from the files of samples, which the app carries as they are.
final class PageTexts {
    static let shared = PageTexts()

    private struct Key: Hashable {
        let page: DemoPage
        let language: DemoLanguage
    }

    private var texts: [Key: PageText] = [:]
    private var examples: [Key: [String: ExampleText]] = [:]

    /// The files of samples by their names.
    private lazy var files: [String: URL] = {
        guard let folder = Bundle.main.url(forResource: "Samples", withExtension: nil),
            let found = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)
        else { return [:] }
        let sources = found.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        return Dictionary(sources.map { ($0.deletingPathExtension().lastPathComponent, $0) }) { first, _ in first }
    }()

    private func source(of samples: any DemoSamples.Type) -> String {
        files[samples.file].flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
    }

    /// The text beside the samples: a heading for each example, over what is said of it.
    private func translation(of samples: any DemoSamples.Type, in language: DemoLanguage) -> [String]? {
        guard language != .english,
            let path = Bundle.main.path(
                forResource: samples.file,
                ofType: "md",
                inDirectory: nil,
                forLocalization: language.rawValue
            )
        else { return nil }
        return try? String(contentsOfFile: path, encoding: .utf8).components(separatedBy: "\n")
    }

    /// What a page says of itself in the language the app speaks.
    func text(of page: DemoPage, in language: DemoLanguage = DemoSpeech.shared.language) -> PageText {
        let key = Key(page: page, language: language)
        if let known = texts[key] { return known }
        guard let samples = page.samples else { return PageText([]) }
        let lines =
            translation(of: samples, in: language).map { Array($0.prefix { !$0.hasPrefix("## ") }) }
            ?? Self.docs(over: "enum \(samples.file)", in: source(of: samples))
        let text = PageText(lines)
        texts[key] = text
        return text
    }

    /// What an example says of itself, and its code.
    func text(
        of example: DemoExample,
        on page: DemoPage,
        in language: DemoLanguage = DemoSpeech.shared.language
    ) -> ExampleText {
        let key = Key(page: page, language: language)
        if let known = examples[key]?[example.key] { return known }
        guard let samples = page.samples else { return ExampleText(title: example.title) }
        let declared = SwiftFile(source(of: samples)).declarations
        let translated = translation(of: samples, in: language).map(Self.sections) ?? [:]
        let read = page.examples.map { example in
            let code = Self.code(of: example.name, in: declared)
            let docs = declared.first { $0.name == example.name }?.docs ?? []
            let text = ExampleText(
                title: translated[example.key]?.title ?? example.title,
                description: DocText(translated[example.key]?.lines ?? docs).blocks,
                code: code,
                ownNames: OwnName.all(in: code)
            )
            return (example.key, text)
        }
        examples[key] = Dictionary(read) { first, _ in first }
        return examples[key]?[example.key] ?? ExampleText(title: example.title)
    }

    // MARK: Reading

    /// The lines of documentation over a declaration, without reading the rest of the file.
    private static func docs(over declaration: String, in source: String) -> [String] {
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

    /// The code of an example: its `struct`, and what else of the file it is built with, in the order of the file.
    private static func code(of name: String, in declared: [SwiftDeclaration]) -> String {
        var names = [name]
        var used: Set<Int> = []
        while let next = names.popLast() {
            for (place, declaration) in declared.enumerated() where !used.contains(place) {
                guard declaration.name == next else { continue }
                used.insert(place)
                names += declared.filter { SwiftFile.isNamed($0.name, in: declaration.code) }.map(\.name)
            }
        }
        let own = used.sorted { (declared[$0].name == name ? 0 : 1, $0) < (declared[$1].name == name ? 0 : 1, $1) }
        return own.map { declared[$0].code }.joined(separator: "\n\n")
    }
}
