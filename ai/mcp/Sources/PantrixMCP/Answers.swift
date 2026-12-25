import Foundation
import PantrixDocuments

/// The answers to the tools' questions, out of the library's documents.
///
/// A search reads both languages, so that a question in Turkish finds what one in English does; the language of a call
/// is the one its answer says things in. Names and code are the same in both.
struct Answers: Sendable {
    typealias Component = LibraryDocument.Component
    typealias Page = LibraryDocument.Page
    typealias Declaration = LibraryDocument.Declaration
    typealias Language = DocumentLanguage

    /// The library in one language, by what names a thing in both.
    private struct Said: Sendable {
        let components: [String: Component]
        let pages: [String: Page]
        let declarations: [String: Declaration]
        let icons: [String: LibraryDocument.Note]
        let guides: [String: Guide]

        init(_ library: LibraryDocument, _ guides: [Guide]) {
            func by<Item>(_ items: [Item], _ key: (Item) -> String) -> [String: Item] {
                Dictionary(items.map { (key($0), $0) }) { first, _ in first }
            }
            components = by(library.components, \.name)
            pages = by(library.pages, \.key)
            declarations = by(library.declarations, \.name)
            icons = by(library.icons, \.name)
            self.guides = by(guides, \.key)
        }
    }

    /// A declaration as a search finds it: a type, or a member of one by the type's name and its own.
    struct Named: Sendable {
        let name: String
        let declaration: Declaration
        let member: String?
    }

    /// A page, a guide or a reference of the skill, by the key it is asked for with.
    struct Text: Sendable {
        enum Kind: String, Encodable, Sendable { case page, guide, reference }

        let key: String
        let kind: Kind
        /// Its path among the documents, without the folder of its language.
        let path: String
        let title: String
        let summary: String
    }

    let documents: Documents
    let library: LibraryDocument
    private let said: [Language: Said]
    private let components: Search.Shelf<Component>
    private let names: Search.Shelf<Named>
    private let icons: Search.Shelf<LibraryDocument.Note>
    private let texts: Search.Shelf<Text>

    /// - Throws: Where the documents have no English, which they always do.
    init(_ documents: Documents) throws {
        struct Missing: Error {}
        guard let library = documents.library[.english], let turkish = documents.library[.turkish] else {
            throw Missing()
        }
        self.documents = documents
        self.library = library
        let guides = documents.guides
        let other = Said(turkish, guides[.turkish] ?? [])
        said = [.english: Said(library, guides[.english] ?? []), .turkish: other]
        let titles = Dictionary(library.pages.map { ($0.key, $0.title) }) { first, _ in first }
        // Of two that a question finds alike, the plain one comes before the ones named for what they add to it.
        components = Search.Shelf(library.components.sorted { $0.name.count < $1.name.count }) { component in
            let turkish = other.components[component.name]
            return [
                Search.Text(Self.short(component.name), weighs: 12),
                Search.Text(component.keywords, weighs: 8),
                Search.Text(turkish?.keywords ?? [], weighs: 8),
                Search.Text([titles[component.page] ?? "", other.pages[component.page]?.title ?? ""], weighs: 6),
                Search.Text(component.description, weighs: 3),
                Search.Text(turkish?.description ?? "", weighs: 3)
            ]
        }
        let named = library.declarations.flatMap { declaration in
            [Named(name: declaration.name, declaration: declaration, member: nil)]
                + (declaration.members ?? []).map {
                    Named(name: "\(declaration.name).\($0.name)", declaration: declaration, member: $0.name)
                }
        }
        names = Search.Shelf(named) { item in
            let turkish = other.declarations[item.declaration.name]
            return [
                Search.Text(item.member ?? Self.short(item.name), weighs: 12),
                Search.Text(Self.short(item.name), weighs: 8),
                Search.Text(Self.description(of: item, in: item.declaration), weighs: 3),
                Search.Text(turkish.map { Self.description(of: item, in: $0) } ?? "", weighs: 3)
            ]
        }
        icons = Search.Shelf(library.icons) { icon in
            [
                Search.Text(icon.name, weighs: 12),
                Search.Text([icon.description, other.icons[icon.name]?.description ?? ""], weighs: 3)
            ]
        }
        let pages = library.pages.map {
            Text(key: $0.key, kind: .page, path: $0.path, title: $0.title, summary: $0.summary)
        }
        let guideTexts = (guides[.english] ?? []).map {
            Text(
                key: "guide/\($0.key)",
                kind: .guide,
                path: "guides/\($0.key).md",
                title: $0.title,
                summary: $0.summary
            )
        }
        let home = "skills/\(Documents.skillName)/references/"
        let references = documents.files.keys.filter { $0.hasPrefix(home) }.sorted().map { path in
            let guide = Guide(key: String(path.dropFirst(home.count).dropLast(3)), text: documents.files[path] ?? "")
            return Text(
                key: "skill/\(guide.key)",
                kind: .reference,
                path: path,
                title: guide.title,
                summary: guide.summary
            )
        }
        texts = Search.Shelf(pages + guideTexts + references) { text in
            let page = other.pages[text.key]
            let guide = other.guides[String(text.key.dropFirst("guide/".count))]
            let turkish = documents.files[Language.turkish.folder + text.path]
            return [
                Search.Text([text.title, (text.kind == .page ? page?.title : guide?.title) ?? ""], weighs: 12),
                Search.Text([text.summary, (text.kind == .page ? page?.summary : guide?.summary) ?? ""], weighs: 6),
                Search.Text(body: documents.files[text.path] ?? "", weighs: 1),
                Search.Text(body: turkish ?? "", weighs: 1)
            ]
        }
    }

    /// A name without what every one of them starts with: `Sheet` of `View.pantrixSheet`.
    private static func short(_ name: String) -> String {
        name.replacing("View.pantrix", with: "").replacing("Pantrix", with: "")
    }

    /// The first paragraph said of a declaration, or of the member of it that was found.
    private static func description(of item: Named, in declaration: Declaration) -> String {
        let text: String? =
            if let member = item.member {
                declaration.members?.first { $0.name == member }?.description
            } else {
                declaration.description ?? declaration.calls?.first?.description
            }
        return text?.components(separatedBy: "\n\n").first ?? ""
    }

    // MARK: Components

    private struct Components: Encodable {
        struct Item: Encodable { let name, module, category, page, description: String, keywords, tags: [String] }

        let total: Int
        let components: [Item]
    }

    func components(for question: String?, in category: String?, limit: Int, _ language: Language) throws -> Answer {
        let categories = library.categories.map(\.key).filter { key in
            library.components.contains { $0.category == key }
        }
        if let category, !categories.contains(category) {
            return .mistake("No component is in “\(category)”. The groups: \(categories.joined(separator: ", ")).")
        }
        let isWanted = { (component: Component) in category == nil || component.category == category }
        let found = question.map { components.find($0, where: isWanted) } ?? library.components.filter(isWanted)
        let shown = found.prefix(limit).map { said[language]?.components[$0.name] ?? $0 }
        let data = Components(
            total: found.count,
            components: shown.map {
                .init(
                    name: $0.name,
                    module: $0.module,
                    category: $0.category,
                    page: $0.page,
                    description: $0.description,
                    keywords: $0.keywords,
                    tags: $0.tags ?? []
                )
            }
        )
        guard !found.isEmpty else {
            return try Answer(
                "No component is found by “\(question ?? "")”. `search_api` looks in all the library declares.",
                data: data
            )
        }
        let lines = shown.map {
            "- **\($0.name)** (`import \($0.module)`, page `\($0.page)`): \($0.description)"
                + " Also: \($0.keywords.joined(separator: ", "))."
        }
        return try Answer(
            """
            \(count(found.count, shown.count, "components"))

            \(lines.joined(separator: "\n"))

            `get_component` gives a component's page with its examples, `get_component_metadata` its parameters.
            """,
            data: data
        )
    }

    /// The component a name stands for: `PantrixButton`, `Button`, or the key of its page.
    func component(_ name: String) -> Component? {
        let wanted = Search.letters(Self.short(name))
        return library.components.first { Search.letters(Self.short($0.name)) == wanted }
            ?? library.components.first { Search.letters($0.page) == Search.letters(name) }
    }

    func page(ofComponent name: String, _ language: Language) -> Answer {
        guard let component = component(name) else { return noComponent(name) }
        return Answer(text("pages/\(component.page).md", language))
    }

    private struct Metadata: Encodable {
        let component: Component
        let declaration: Declaration?
        /// The types its page documents beside it: its style, its colours, the values its parameters take.
        let related: [String]
    }

    func metadata(ofComponent name: String, _ language: Language) throws -> Answer {
        guard let own = component(name) else { return noComponent(name) }
        let component = said[language]?.components[own.name] ?? own
        let page = said[language]?.pages[component.page]
        let data = Metadata(
            component: component,
            declaration: said[language]?.declarations[component.name],
            related: (page?.api ?? []).filter { $0 != component.name }
        )
        return try Answer(try json(data), data: data)
    }

    private func noComponent(_ name: String) -> Answer {
        var near = Search.nearest(to: Self.short(name), among: library.components.map { Self.short($0.name) })
            .compactMap { short in library.components.first { Self.short($0.name) == short }?.name }
        if near.isEmpty { near = components.find(name).prefix(5).map(\.name) }
        return .mistake(
            "No component is called “\(name)”.\(didYouMean(near)) `search_components` finds one by what it is for."
        )
    }

    // MARK: The API

    private struct Declarations: Encodable {
        struct Item: Encodable { let name, kind, module, description: String }

        let total: Int
        let declarations: [Item]
    }

    func api(for question: String, module: String?, kind: String?, limit: Int, _ language: Language) throws -> Answer {
        let found = names.find(question) { item in
            (module == nil || item.declaration.module == module)
                && (kind == nil || (item.member == nil ? item.declaration.kind : "member") == kind)
        }
        let shown = found.prefix(limit).map { item in
            let declaration = said[language]?.declarations[item.declaration.name] ?? item.declaration
            return Declarations.Item(
                name: item.name,
                kind: item.member == nil ? item.declaration.kind : "member",
                module: item.declaration.module,
                description: Markdown.firstSentence(Self.description(of: item, in: declaration))
            )
        }
        let data = Declarations(total: found.count, declarations: shown)
        guard !found.isEmpty else {
            return try Answer("Nothing the library declares is found by “\(question)”.", data: data)
        }
        return try Answer(
            """
            \(count(found.count, shown.count, "declarations"))

            \(shown.map { "- `\($0.name)` (\($0.kind), `\($0.module)`): \($0.description)" }.joined(separator: "\n"))

            `get_api` gives a declaration in full: its parameters, its values and what it has.
            """,
            data: data
        )
    }

    private struct Declared: Encodable { let declarations: [Declaration] }

    func declaration(_ name: String, _ language: Language) throws -> Answer {
        let wanted = name.trimmingCharacters(in: .whitespaces)
        let all = library.declarations
        var found = all.filter { $0.name == wanted || $0.name.hasSuffix(".\(wanted)") }
        if found.isEmpty {
            found = all.filter { Search.letters(Self.short($0.name)) == Search.letters(Self.short(wanted)) }
        }
        if found.isEmpty, let point = wanted.lastIndex(of: ".") {
            let (owner, member) = (wanted[..<point], wanted[wanted.index(after: point)...])
            found = all.filter { declaration in
                Search.letters(Self.short(declaration.name)) == Search.letters(Self.short(String(owner)))
                    && declaration.members?.contains { $0.name.prefix { $0 != "(" } == member } == true
            }
        }
        guard !found.isEmpty else {
            var near = Search.nearest(to: Self.short(wanted), among: all.map { Self.short($0.name) }).compactMap {
                short in
                all.first { Self.short($0.name) == short }?.name
            }
            if near.isEmpty { near = names.find(wanted).prefix(5).map(\.name) }
            return .mistake("The library declares nothing called “\(wanted)”.\(didYouMean(near))")
        }
        let declarations = found.map { said[language]?.declarations[$0.name] ?? $0 }
        let parts = declarations.map { declaration in
            documents.text(of: declaration, in: language)
                + "\n\n`import \(declaration.module)` · `\(declaration.source)`"
        }
        return try Answer(parts.joined(separator: "\n\n"), data: Declared(declarations: declarations))
    }

    private struct Icons: Encodable {
        let total: Int
        let icons: [LibraryDocument.Note]
    }

    func icons(for question: String?, limit: Int, _ language: Language) throws -> Answer {
        let found = question.map { icons.find($0) } ?? library.icons
        let shown = found.prefix(limit).map { said[language]?.icons[$0.name] ?? $0 }
        let data = Icons(total: found.count, icons: shown)
        guard !found.isEmpty else {
            return try Answer(
                "No icon is found by “\(question ?? "")”. `search_icons` without a query lists them all. An app's own"
                    + " is a `PantrixVector`.",
                data: data
            )
        }
        return try Answer(
            """
            \(count(found.count, shown.count, "icons"))

            \(shown.map { "- `.\($0.name)`: \($0.description)" }.joined(separator: "\n"))

            `PantrixIcon(.check)` draws one.
            """,
            data: data
        )
    }

    // MARK: Pages, guides and the skill

    private struct Texts: Encodable {
        struct Item: Encodable { let key: String, kind: Text.Kind, title, summary: String, line: String? }

        let total: Int
        let documents: [Item]
    }

    func documentation(for question: String, limit: Int, _ language: Language) throws -> Answer {
        let found = texts.find(question)
        let words = Set(Search.words(question))
        let shown = found.prefix(limit).map { item in
            let page = said[language]?.pages[item.key]
            let guide = said[language]?.guides[String(item.key.dropFirst("guide/".count))]
            return Texts.Item(
                key: item.key,
                kind: item.kind,
                title: (item.kind == .page ? page?.title : guide?.title) ?? item.title,
                summary: Markdown.firstSentence((item.kind == .page ? page?.summary : guide?.summary) ?? item.summary),
                line: line(with: words, in: text(item.path, language)) ?? line(
                    with: words,
                    in: text(item.path, .turkish)
                )
                    ?? line(with: words, in: text(item.path, .english))
            )
        }
        let data = Texts(total: found.count, documents: shown)
        guard !found.isEmpty else { return try Answer("No document is found by “\(question)”.", data: data) }
        let lines = shown.map {
            "- **\($0.title)** (`\($0.key)`): \($0.summary)" + ($0.line.map { "\n  > \($0)" } ?? "")
        }
        return try Answer(
            """
            \(count(found.count, shown.count, "documents"))

            \(lines.joined(separator: "\n"))

            `get_documentation_page` gives one by its key.
            """,
            data: data
        )
    }

    /// The line of a document that holds the most of the words, outside its code.
    private func line(with words: Set<String>, in text: String) -> String? {
        var isCode = false
        var best: (line: Substring, held: Int)?
        for line in text.split(separator: "\n") {
            if line.hasPrefix("```") { isCode.toggle() }
            guard !isCode, !line.hasPrefix("#"), !line.hasPrefix("```") else { continue }
            let held = words.intersection(Search.words(String(line))).count
            if held > best?.held ?? 0 { best = (line, held) }
        }
        return best.map { $0.line.count > 220 ? $0.line.prefix(220) + "…" : String($0.line) }
    }

    /// A page by its key or its title, `guide/<key>`, `skill/<key>` or the skill itself.
    func document(_ key: String, _ language: Language) -> Answer {
        let wanted = key.trimmingCharacters(in: .whitespaces)
        if wanted == "skill" || wanted == Documents.skillName { return Answer(skill) }
        // The skill's own links: references/forms.md.
        let plain = wanted.replacing("references/", with: "skill/").replacing(".md", with: "")
        let all = texts.items
        let turkish = said[.turkish]
        let found =
            all.first { $0.key == plain }
            ?? all.first { $0.key.hasSuffix("/\(plain)") }
            ?? all.first { item in
                let titles = [
                    item.title, turkish?.pages[item.key]?.title,
                    turkish?.guides[String(item.key.dropFirst("guide/".count))]?.title
                ]
                return Search.letters(item.key) == Search.letters(plain)
                    || titles.contains { $0.map(Search.letters) == Search.letters(plain) }
            }
        guard let found else {
            func keys(_ kind: Text.Kind) -> String {
                all.filter { $0.kind == kind }.map { "`\($0.key)`" }.joined(separator: ", ")
            }
            return .mistake(
                """
                No document is called “\(key)”. The pages: \(keys(.page)). The guides: \(keys(.guide)). The skill's \
                references: \(keys(.reference)), and `skill` for the skill itself.
                """
            )
        }
        return Answer(text(found.path, language))
    }

    /// The skill without what stands before its title, which is for whoever chooses among skills.
    var skill: String {
        let text = documents.files["skills/\(Documents.skillName)/SKILL.md"] ?? ""
        return text.replacing(#/\A---\n[\s\S]*?\n---\n+/#, with: "")
    }

    /// The rules of the skill, which code that uses the library keeps to.
    var rules: String { section("## Core rules", of: skill) ?? "" }

    func changelog(_ version: String?, _ language: Language) -> Answer {
        let text = text("CHANGELOG.md", language)
        let answeredBy = "The documents are of \(library.library.name) \(library.library.version)."
        guard let version else { return Answer("\(answeredBy)\n\n\(text)") }
        let titles = text.split(separator: "\n").filter { $0.hasPrefix("## ") }.map(String.init)
        guard let title = titles.first(where: { $0.lowercased().contains(version.lowercased()) }) else {
            let versions = titles.map { $0.dropFirst(3) }.joined(separator: ", ")
            return .mistake("The changelog has no “\(version)”. It has: \(versions).")
        }
        return Answer("\(answeredBy)\n\n\(section(title, of: text) ?? "")")
    }

    // MARK: Examples

    private struct Pages: Encodable {
        struct Item: Encodable { let key, title: String, examples: Int }

        let pages: [Item]
    }

    private struct Examples: Encodable {
        struct Item: Encodable { let name, title, description: String }

        let page: String
        let examples: [Item]
    }

    func examples(ofComponent name: String?, page key: String?, _ language: Language) throws -> Answer {
        let pages = library.pages.map { said[language]?.pages[$0.key] ?? $0 }
        let wanted: String
        switch (name, key) {
        case (let name?, _):
            guard let component = component(name) else { return noComponent(name) }
            wanted = component.page
        case (nil, let key?): wanted = key
        case (nil, nil):
            let data = Pages(pages: pages.map { .init(key: $0.key, title: $0.title, examples: $0.examples.count) })
            return try Answer(
                data.pages.map { "- `\($0.key)` (\($0.title)): \($0.examples)" }.joined(separator: "\n"),
                data: data
            )
        }
        guard let page = pages.first(where: { Search.letters($0.key) == Search.letters(wanted) }) else {
            return .mistake("No page has the key “\(wanted)”. `list_examples` without one lists the pages.")
        }
        let data = Examples(
            page: page.key,
            examples: page.examples.map {
                .init(name: $0.name, title: $0.title, description: Markdown.firstSentence($0.description ?? ""))
            }
        )
        return try Answer(
            """
            The examples of \(page.title) (`\(page.key)`):

            \(data.examples.map { "- `\($0.name)`: \($0.title). \($0.description)" }.joined(separator: "\n"))

            `get_example` gives one's code with its imports.
            """,
            data: data
        )
    }

    private struct Shown: Encodable {
        let page: String
        let example: LibraryDocument.Example
    }

    func example(_ name: String, _ language: Language) throws -> Answer {
        let wanted = name.split(separator: "/").last.map(String.init) ?? name
        for page in library.pages {
            let place = page.examples.firstIndex { example in
                [wanted, "\(wanted)Sample"].contains { Search.letters($0) == Search.letters(example.name) }
            }
            guard let place else { continue }
            let page = said[language]?.pages[page.key] ?? page
            let example = page.examples[place]
            return try Answer(
                documents.text(of: example, in: language) + "\n\nPage: `\(page.key)`.",
                data: Shown(page: page.key, example: example)
            )
        }
        let near = Search.nearest(to: wanted, among: library.pages.flatMap { $0.examples.map(\.name) })
        return .mistake("No example is called “\(name)”.\(didYouMean(near)) `list_examples` lists a page's.")
    }

    // MARK: What the answers share

    /// A document in a language, or in English where it is in no other.
    func text(_ path: String, _ language: Language) -> String {
        documents.files[language.folder + path] ?? documents.files[path] ?? ""
    }

    func json(_ data: some Encodable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return String(decoding: try encoder.encode(data), as: UTF8.self)
    }

    private func section(_ title: String, of text: String) -> String? {
        guard let start = text.range(of: title + "\n") else { return nil }
        let rest = text[start.upperBound...]
        let end = rest.range(of: "\n## ")?.lowerBound ?? rest.endIndex
        return "\(title)\n\(rest[..<end])".trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func count(_ found: Int, _ shown: Int, _ what: String) -> String {
        "\(found) \(found == 1 ? String(what.dropLast()) : what)" + (shown < found ? ", the first \(shown):" : ":")
    }

    private func didYouMean(_ names: [String]) -> String {
        names.isEmpty ? "" : " Did you mean \(names.map { "`\($0)`" }.joined(separator: ", "))?"
    }
}
