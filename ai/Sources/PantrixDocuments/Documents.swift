import Foundation

/// The library for coding assistants, as files: an index, a page for each of the demo's, the API a module at a time,
/// the guides, the library as data, the changelog and the skill, in English and most of them in Turkish.
public struct Documents: Sendable {
    /// The documents by their paths in the folder they are written to.
    public let files: [String: String]
    /// The library as data, in each language.
    public let library: [DocumentLanguage: LibraryDocument]
    /// The guides for apps, in each language.
    public let guides: [DocumentLanguage: [Guide]]

    /// - Parameters:
    ///   - folder: The library's repository, or the checkout of it an app has.
    ///   - address: Where the documents are served from, or nothing for links between files that stand beside one
    ///     another.
    public init(_ folder: LibraryFolder = .around, servedFrom address: String = "") async throws {
        let reader = LibraryReader(folder)
        async let english = reader.document(in: .english)
        async let turkish = reader.document(in: .turkish)
        let base = address.isEmpty || address.hasSuffix("/") ? address : address + "/"
        var files: [String: String] = [:]
        library = [.english: try await english, .turkish: try await turkish]
        guides = [.english: try Guide.all(in: folder, .english), .turkish: try Guide.all(in: folder, .turkish)]
        for (document, language) in [(try await english, DocumentLanguage.english), (try await turkish, .turkish)] {
            let writer = PageMarkdown(document, in: language)
            for page in document.pages { files[page.path] = writer.page(page) }
            for module in document.library.modules {
                files["\(language.folder)api/\(module.name).md"] = writer.api(of: module)
            }
            for guide in guides[language] ?? [] {
                files["\(language.folder)guides/\(guide.key).md"] = guide.text
            }
            files["\(language.folder)pantrix-ui-ios.json"] = String(decoding: try document.json(), as: UTF8.self) + "\n"
            files["\(language.folder)CHANGELOG.md"] =
                Guide(key: "", text: try folder.text("CHANGELOG\(language.ending)")).text
        }
        files["pantrix-ui-ios.schema.json"] = try folder.text("ai/schema/pantrix-ui-ios.schema.json")
        let index = Index(
            try await english,
            guides: guides[.english] ?? [],
            skill: try Self.skill(in: folder)
        )
        files["llms.txt"] = index.short(base)
        files["llms-full.txt"] = index.whole()
        for (path, text) in Self.skillFiles(index.skill, try await english) { files["skills/\(path)"] = text }
        files["files.txt"] = (files.keys + ["files.txt"]).sorted().joined(separator: "\n") + "\n"
        self.files = files
    }

    /// A declaration of the library in full, as the documents write it.
    public func text(of declaration: LibraryDocument.Declaration, in language: DocumentLanguage) -> String {
        library[language].map { PageMarkdown($0, in: language).declaration(declaration, level: 2) } ?? ""
    }

    /// An example with its description and its code, as the documents write it.
    public func text(of example: LibraryDocument.Example, in language: DocumentLanguage) -> String {
        library[language].map { PageMarkdown($0, in: language).example(example, level: 1) } ?? ""
    }

    /// The skill alone, by its paths in the folder an assistant reads its skills from.
    public static func skill(_ folder: LibraryFolder = .around) async throws -> [String: String] {
        skillFiles(try skill(in: folder), try await LibraryReader(folder).document(in: .english))
    }

    /// Writes files into a folder, and takes away what an earlier run left there and is no longer written.
    ///
    /// - Parameters:
    ///   - files: The files by their paths in the folder.
    ///   - folder: The folder, which is made where there is none.
    /// - Throws: Where the folder holds something these documents never wrote.
    public static func write(_ files: [String: String], to folder: URL) throws {
        let manager = FileManager.default
        let list = folder.appending(path: "files.txt")
        if manager.fileExists(atPath: folder.path) {
            let kept = (try? String(contentsOf: list, encoding: .utf8))?.components(separatedBy: "\n") ?? []
            for old in kept where !old.isEmpty && files[old] == nil && !old.contains("..") {
                try? manager.removeItem(at: folder.appending(path: old))
            }
        }
        for (path, text) in files {
            let file = folder.appending(path: path)
            try manager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: file, atomically: true, encoding: .utf8)
        }
    }

    // MARK: The skill

    public static let skillName = "pantrix-ui-ios"

    /// The skill as it is written by hand: `SKILL.md` and its references.
    private static func skill(in folder: LibraryFolder) throws -> [String: String] {
        let home = "ai/skills/"
        let files = folder.files(in: "ai/skills/\(skillName)", endingWith: ".md")
        return try Dictionary(
            uniqueKeysWithValues: files.map { (String($0.dropFirst(home.count)), try folder.text($0)) }
        )
    }

    /// The skill with the reference that is written from the library: every component on a line.
    private static func skillFiles(_ skill: [String: String], _ document: LibraryDocument) -> [String: String] {
        var files = skill
        files["\(skillName)/references/components.md"] = PageMarkdown(document, in: .english).components()
        return files
    }
}

/// The documents an assistant reads first: the index, in the format of llmstxt.org, and all of it in one file.
struct Index {
    let document: LibraryDocument
    let guides: [Guide]
    let skill: [String: String]

    init(_ document: LibraryDocument, guides: [Guide], skill: [String: String]) {
        self.document = document
        self.guides = guides
        self.skill = skill
    }

    /// The rules of the skill, which code that uses the library keeps to: its list under `## Core rules`.
    private var rules: String {
        let text = skill["\(Documents.skillName)/SKILL.md"] ?? ""
        guard let start = text.range(of: "## Core rules\n") else { return "" }
        let rest = text[start.upperBound...]
        return rest[..<(rest.range(of: "\n## ")?.lowerBound ?? rest.endIndex)].trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }

    /// The smallest app: the first piece of Swift in the skill's reference for setting up.
    private var start: String {
        let text = skill["\(Documents.skillName)/references/setup.md"] ?? ""
        guard let found = text.firstMatch(of: #/```swift\nimport [\s\S]*?\n```/#) else { return "" }
        return String(found.output)
    }

    private var opening: [String] {
        let library = document.library
        return [
            "# \(library.name)",
            "> \(library.description)",
            "Version `\(library.version)`, for \(library.platform) and newer. The package is \(library.package):",
            library.modules.map { "- `\($0.name)`: \($0.description)." }.joined(separator: "\n"),
            start,
            "Code that uses \(library.name) keeps to these rules:",
            rules
        ]
    }

    /// A line for each document.
    ///
    /// - Parameter base: What stands before each path.
    func short(_ base: String) -> String {
        var parts = opening
        for category in document.categories {
            parts.append("## \(category.title)")
            parts.append(
                document.pages.filter { $0.category == category.key }.map { page in
                    let names = (page.components ?? []).map { "`\($0)`" }.joined(separator: ", ")
                    return "- [\(page.title)](\(base)\(page.path)): \(Markdown.firstSentence(page.summary))"
                        + (names.isEmpty ? "" : " \(names).")
                }
                .joined(separator: "\n")
            )
        }
        if !guides.isEmpty {
            parts.append("## Guides")
            parts.append(
                guides.map { "- [\($0.title)](\(base)guides/\($0.key).md): \(Markdown.firstSentence($0.summary))" }
                    .joined(separator: "\n")
            )
        }
        parts.append("## API")
        parts.append(
            document.library.modules.map { "- [\($0.name)](\(base)api/\($0.name).md): every public declaration of it." }
                .joined(separator: "\n")
        )
        parts.append("## Optional")
        parts.append(
            [
                "- [All of it in one file](\(base)llms-full.txt)",
                "- [The library as data](\(base)pantrix-ui-ios.json)",
                "- [The schema of the data](\(base)pantrix-ui-ios.schema.json)",
                "- [The skill](\(base)skills/\(Documents.skillName)/SKILL.md)",
                "- [What changed](\(base)CHANGELOG.md)"
            ]
            .joined(separator: "\n")
        )
        return parts.joined(separator: "\n\n") + "\n"
    }

    /// The pages, the guides, and then the API that no page documents. It holds no links, for they lead nowhere in it.
    func whole() -> String {
        let writer = PageMarkdown(document, in: .english)
        var parts = opening
        parts += document.pages.map { writer.page($0, level: 2) }
        parts += guides.map { guide in
            guide.text.replacing(#/(?m)^(#+ )/#) { "#\($0.output.1)" }
        }
        for module in document.library.modules {
            let own = document.declarations.filter { $0.module == module.name && $0.pages == nil }
            guard !own.isEmpty else { continue }
            parts.append("## \(module.name): what no page documents")
            parts += own.map { writer.declaration($0, level: 3) }
        }
        return parts.joined(separator: "\n\n").replacing(#/\[([^\]]+)\]\((?:\.|https?:)[^)\s]*\)/#) {
            String($0.output.1)
        }
            + "\n"
    }
}
