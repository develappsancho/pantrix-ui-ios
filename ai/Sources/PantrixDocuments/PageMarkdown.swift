import Foundation

/// The library's pages and its API as Markdown, in one language.
struct PageMarkdown {
    let document: LibraryDocument
    let language: DocumentLanguage
    private let declarations: [String: LibraryDocument.Declaration]

    init(_ document: LibraryDocument, in language: DocumentLanguage) {
        self.document = document
        self.language = language
        declarations = Dictionary(document.declarations.map { ($0.name, $0) }) { first, _ in first }
    }

    /// The words of the documents' own, which are in neither the demo nor the library.
    private struct Words {
        let features, examples, keywords, tags, returns, standard, demoNames, moreAPI: String
    }

    private var words: Words {
        switch language {
        case .english:
            Words(
                features: "Features",
                examples: "Examples",
                keywords: "Also known as",
                tags: "Tags",
                returns: "Returns",
                standard: "default",
                demoNames: "Names in this code that are the demo's and not the library's:",
                moreAPI: "What no page of the demo documents, and what each page does, by its name."
            )
        case .turkish:
            Words(
                features: "Özellikler",
                examples: "Örnekler",
                keywords: "Şu adlarla da bilinir",
                tags: "Etiketler",
                returns: "Döndürdüğü",
                standard: "varsayılan",
                demoNames: "Bu kodda kütüphanenin değil demonun olan adlar:",
                moreAPI: "Demonun hiçbir sayfasının anlatmadıkları ve her sayfanın anlattıkları, adlarıyla."
            )
        }
    }

    // MARK: Pages

    /// A page: what it is about, its features, its examples and the API it documents.
    ///
    /// - Parameters:
    ///   - page: The page.
    ///   - level: How deep its title stands.
    func page(_ page: LibraryDocument.Page, level: Int = 1) -> String {
        var parts = ["\(marks(level)) \(page.title)", page.summary]
        let components = document.components.filter { $0.page == page.key }
        if !components.isEmpty { parts.append(components.map(line).joined(separator: "\n")) }
        if let features = page.features {
            parts.append("\(marks(level + 1)) \(words.features)")
            parts.append(features.map { "- \($0)" }.joined(separator: "\n"))
        }
        if !page.examples.isEmpty {
            parts.append("\(marks(level + 1)) \(words.examples)")
            parts += page.examples.map { example($0, level: level + 2) }
        }
        let api = page.api.compactMap { declarations[$0] }
        if !api.isEmpty {
            parts.append("\(marks(level + 1)) API")
            parts += api.map { declaration($0, level: level + 2) }
        }
        return parts.joined(separator: "\n\n") + "\n"
    }

    /// A component on a line: what it is, the words it is also known by, and its tags.
    func line(_ component: LibraryDocument.Component) -> String {
        let tags = (component.tags ?? []).map { "`\($0)_<tagKey>`" }.joined(separator: ", ")
        return "- `\(component.name)` (`\(component.module)`): \(component.description)"
            + " \(words.keywords): \(component.keywords.joined(separator: ", "))."
            + (tags.isEmpty ? "" : " \(words.tags): \(tags).")
    }

    func example(_ example: LibraryDocument.Example, level: Int) -> String {
        var parts = ["\(marks(level)) \(example.title)"]
        if let description = example.description { parts.append(description) }
        parts.append(code(example))
        if let own = example.ownNames {
            parts.append(
                ([words.demoNames, ""] + own.map { "- `\($0.name)`: \($0.description)" }).joined(separator: "\n")
            )
        }
        return parts.joined(separator: "\n\n")
    }

    /// An example's code with what it imports, as a file has it.
    func code(_ example: LibraryDocument.Example) -> String {
        "```swift\n" + example.imports.map { "import \($0)\n" }.joined() + "\n\(example.code)\n```"
    }

    // MARK: API

    /// A declaration: what it is, how it is written, each way to make it with its parameters, and what it has.
    func declaration(_ declaration: LibraryDocument.Declaration, level: Int) -> String {
        var parts = ["\(marks(level)) `\(declaration.name)`"]
        if let description = declaration.description { parts.append(description) }
        if let signature = declaration.signature { parts.append("```swift\n\(signature)\n```") }
        for call in declaration.calls ?? [] {
            if let description = call.description { parts.append(description) }
            parts.append("```swift\n\(call.signature)\n```")
            let lines = (call.parameters ?? []).map { parameter in
                let standard = parameter.standard.map { ", \(words.standard) `\($0)`" } ?? ""
                return "- `\(parameter.name)` (`\(parameter.type)`\(standard))"
                    + (parameter.description.isEmpty ? "" : ": \(parameter.description)")
            }
            if !lines.isEmpty { parts.append(lines.joined(separator: "\n")) }
            if let returns = call.returns { parts.append("\(words.returns): \(returns)") }
        }
        let members = (declaration.members ?? []).map { member in
            let type = member.type.map { " (`\($0)`)" } ?? ""
            // A member's own code is in the API of its module, not in a list.
            let text = member.description.components(separatedBy: "\n\n").filter { !$0.hasPrefix("```") }
                .joined(separator: " ").replacingOccurrences(of: "\n", with: " ")
            return "- `\(member.name)`\(type): \(text)"
        }
        if !members.isEmpty { parts.append(members.joined(separator: "\n")) }
        return parts.joined(separator: "\n\n")
    }

    /// A module's whole public API.
    func api(of module: LibraryDocument.Module) -> String {
        let own = document.declarations.filter { $0.module == module.name }
        return (["# \(module.name)", "\(module.description)."] + own.map { declaration($0, level: 2) })
            .joined(separator: "\n\n") + "\n"
    }

    private func marks(_ level: Int) -> String { String(repeating: "#", count: min(level, 6)) }

    // MARK: Components

    /// Every component on a line, under the groups of the demo's pages: a reference of the skill.
    func components() -> String {
        let groups = document.categories.map { category in
            (category, document.components.filter { $0.category == category.key })
        }
        .filter { !$0.1.isEmpty }
        var parts = [
            "# Components",
            """
            Every component of Pantrix UI iOS, under the group of its page: the module it is imported from, what it \
            is for, the words it is also known by, what its automation tags start with, and the key of its page. This \
            file is written from the library's sources.
            """,
            "Contents: " + (groups.map(\.0.title) + ["Icons"]).joined(separator: " · ")
        ]
        for (category, components) in groups {
            parts.append("## \(category.title)")
            parts.append(components.map { "\(line($0)) Page: `\($0.page)`." }.joined(separator: "\n"))
        }
        parts.append("## Icons")
        parts.append("The icons `PantrixVector` has, each by its name: `PantrixIcon(.check)`.")
        parts.append(document.icons.map { "- `.\($0.name)`: \($0.description)" }.joined(separator: "\n"))
        return parts.joined(separator: "\n\n") + "\n"
    }
}
