import Foundation

/// Reads the library out of its repository: its declarations from the sources, its pages from the demo's files of
/// samples, and the words its components are also known by from `ai/keywords.txt`.
public struct LibraryReader: Sendable {
    /// Something in the repository that keeps the documents from being written.
    public struct Problem: Error, CustomStringConvertible {
        public let description: String
    }

    private let folder: LibraryFolder

    public init(_ folder: LibraryFolder = .around) { self.folder = folder }

    /// The library as data in a language.
    public func document(in language: DocumentLanguage) async throws -> LibraryDocument {
        let names = try PublicNames(folder)
        let pages = try pages(in: language)
        let source = LibrarySource(
            folder.root.appending(path: "Sources"),
            turkish: folder.files(in: "Demo/PantrixDemo/tr.lproj", endingWith: ".md")
                .filter { $0.contains("/api.") }.map { folder.root.appending(path: $0) },
            isWhole: true
        )
        // A page may document a member by itself, as `PantrixFormState.field`, beside its type.
        let known = Set(names.all.map(\.name))
        var isAdded: Set<String> = []
        let members = pages.flatMap(\.api).filter { !known.contains($0) && isAdded.insert($0).inserted }
        let entries = await source.entries(names.all.map(\.name) + members, inTurkish: language == .turkish)
        let missing = Set(names.all.map(\.name) + members).subtracting(entries.map(\.name))
        guard missing.isEmpty else {
            throw Problem(description: "not in the sources: \(missing.sorted().joined(separator: ", "))")
        }
        let documented = Dictionary(
            pages.flatMap { page in page.api.map { ($0, [page.key]) } },
            uniquingKeysWith: +
        )
        let components = try components(entries, pages, names, in: language)
        return LibraryDocument(
            schema: language == .english ? "pantrix-ui-ios.schema.json" : "../pantrix-ui-ios.schema.json",
            library: try library(in: language),
            categories: categories(in: language),
            pages: pages.map { $0.with(components.filter { [page = $0.key] in $0.page == page }.map(\.name)) },
            components: components,
            declarations: entries.map {
                Self.declaration($0, names.module(of: $0.name) ?? "", pages: documented[$0.name])
            },
            icons: Self.icons(entries)
        )
    }

    // MARK: The library

    private func library(in language: DocumentLanguage) throws -> LibraryDocument.Library {
        let readme = try folder.text("README\(language.ending)")
        let paragraphs = DocText(readme.components(separatedBy: "\n")).blocks.compactMap { block in
            if case .text(let text) = block, !text.hasPrefix("#"), !text.hasPrefix("Türkçesi:"),
                !text.hasPrefix("English:")
            {
                text
            } else {
                nil
            }
        }
        let rows = readme.matches(of: #/(?m)^\| `(Pantrix\w+)` \| (.+?) \|$/#)
        let modules = PublicNames.modules.compactMap { module in
            rows.first { $0.output.1 == module }.map { row in
                LibraryDocument.Module(name: module, description: String(row.output.2))
            }
        }
        guard let first = paragraphs.first, modules.count == PublicNames.modules.count else {
            throw Problem(description: "README\(language.ending) does not say what the library and its modules are")
        }
        return LibraryDocument.Library(
            name: "Pantrix UI iOS",
            package: LibraryFolder.address,
            version: try version(),
            platform: "iOS 18",
            description: first,
            modules: modules
        )
    }

    /// The version the changelog is at: the first one it names, or the one being written.
    private func version() throws -> String {
        let released = try folder.text("CHANGELOG.md").firstMatch(of: #/(?m)^## \[?(\d+\.\d+\.\d+\S*?)\]?(?:\s|$)/#)
        return released.map { String($0.output.1) } ?? "unreleased"
    }

    private func categories(in language: DocumentLanguage) -> [LibraryDocument.Category] {
        let words = language == .turkish ? folder.strings("DemoCategory") : [:]
        return DemoCategory.allCases.map {
            LibraryDocument.Category(
                key: $0.rawValue,
                title: words[$0.title] ?? $0.title,
                summary: words[$0.summary] ?? $0.summary
            )
        }
    }

    // MARK: The pages

    /// The demo's pages in its order, each read out of its file of samples.
    private func pages(in language: DocumentLanguage) throws -> [LibraryDocument.Page] {
        let samples = try folder.text("Demo/PantrixDemo/Catalog/DemoSamples.swift")
        let names = Dictionary(
            samples.matches(of: #/case \.(\w+): (\w+Samples)\.self/#).map { (String($0.output.1), String($0.output.2)) }
        ) { first, _ in first }
        let files = Dictionary(
            folder.files(in: "Demo/PantrixDemo/Samples", endingWith: "Samples.swift").map { path in
                (String(path.split(separator: "/").last?.dropLast(".swift".count) ?? ""), path)
            }
        ) { first, _ in first }
        let titles = language == .turkish ? folder.strings("DemoPage") : [:]
        let notes = language == .turkish ? folder.strings("OwnName") : [:]
        return try DemoPage.allCases.map { page in
            guard let name = names[page.rawValue], let path = files[name] else {
                throw Problem(description: "the page \(page.rawValue) has no file of samples")
            }
            let source = try folder.text(path)
            let turkish = language == .turkish ? try folder.text("Demo/PantrixDemo/tr.lproj/\(name).md") : nil
            let file = SampleFile(source, turkish: turkish)
            let text = file.page(name)
            let examples = Self.examples(in: source)
            let texts = file.examples(examples)
            let imports = source.components(separatedBy: "\n").filter { $0.hasPrefix("import ") }
                .map { String($0.dropFirst("import ".count)) }
            return LibraryDocument.Page(
                key: page.key,
                title: titles[page.title] ?? page.title,
                category: page.category.rawValue,
                path: "\(language.folder)pages/\(page.key).md",
                summary: Markdown.text(text.summary),
                features: text.features.isEmpty ? nil : text.features,
                components: nil,
                api: Self.api(in: source),
                examples: examples.compactMap { example in
                    texts[example.key].map { text in
                        let own = OwnName.all(in: text.code).map {
                            LibraryDocument.Note(name: $0.name, description: notes[$0.description] ?? $0.description)
                        }
                        return LibraryDocument.Example(
                            name: example.name,
                            title: text.title,
                            description: text.description.isEmpty ? nil : Markdown.text(text.description),
                            imports: imports,
                            code: text.code,
                            ownNames: own.isEmpty ? nil : own
                        )
                    }
                }
            )
        }
    }

    /// The examples a file of samples lists, in its order: `DemoExample("Sizes") { ButtonSizesSample() }`.
    static func examples(in source: String) -> [(key: String, name: String, title: String)] {
        source.matches(of: #/DemoExample\(\s*"((?:[^"\\]|\\.)*)"[^{]*\{\s*(\w+)\(/#).map { found in
            let name = String(found.output.2)
            let key = name.hasSuffix("Sample") ? String(name.dropLast("Sample".count)) : name
            return (key, name, found.output.1.replacingOccurrences(of: "\\\"", with: "\""))
        }
    }

    /// The names a file of samples lists as its page's API.
    static func api(in source: String) -> [String] {
        guard let list = source.firstMatch(of: #/static let api\b[^\[]*\[([^\]]*)\]/#) else { return [] }
        return list.output.1.matches(of: #/"([^"]+)"/#).map { String($0.output.1) }
    }

    // MARK: The components

    private func components(
        _ entries: [ApiEntry],
        _ pages: [LibraryDocument.Page],
        _ names: PublicNames,
        in language: DocumentLanguage
    ) throws -> [LibraryDocument.Component] {
        let keywords = try Keywords(folder.text("ai/keywords.txt"))
        let own = entries.filter { Self.isComponent($0, in: names.module(of: $0.name)) }
        let missing = Set(own.map(\.name)).symmetricDifference(keywords.words.keys)
        guard missing.isEmpty else {
            let names = missing.sorted().joined(separator: ", ")
            throw Problem(description: "ai/keywords.txt and the components are not the same: \(names)")
        }
        // The first page that documents a component is its own.
        var isTaken: Set<String> = []
        var components: [LibraryDocument.Component] = []
        for page in pages {
            for name in page.api {
                guard let entry = own.first(where: { $0.name == name }), isTaken.insert(name).inserted else { continue }
                components.append(try component(entry, page, names.module(of: name) ?? "", keywords, in: language))
            }
        }
        let undocumented = Set(own.map(\.name)).subtracting(isTaken)
        guard undocumented.isEmpty else {
            throw Problem(description: "no page documents \(undocumented.sorted().joined(separator: ", "))")
        }
        return components
    }

    private func component(
        _ entry: ApiEntry,
        _ page: LibraryDocument.Page,
        _ module: String,
        _ keywords: Keywords,
        in language: DocumentLanguage
    ) throws -> LibraryDocument.Component {
        let text = entry.text.blocks.isEmpty ? entry.calls.first?.text : entry.text
        guard case .text(let description)? = text?.blocks.first else {
            throw Problem(description: "\(entry.name) says nothing of itself")
        }
        let tags = Self.tags(of: entry)
        return LibraryDocument.Component(
            name: entry.name,
            module: module,
            category: page.category,
            page: page.key,
            description: description,
            keywords: keywords.words[entry.name]?[language] ?? [],
            tags: tags.isEmpty ? nil : tags
        )
    }

    /// Whether a declaration is a component: a view an app puts on a screen, or a modifier that opens one over it.
    static func isComponent(_ entry: ApiEntry, in module: String?) -> Bool {
        guard module == "PantrixComponents" || module == "PantrixCharts" else { return false }
        return entry.isView || overlays.contains(entry.name)
    }

    private static let overlays: Set = [
        "View.pantrixCommandPalette", "View.pantrixDialog", "View.pantrixModal", "View.pantrixSheet"
    ]

    /// What the tags of a component start with, as its documentation says it: `Button_<tagKey>`.
    private static func tags(of entry: ApiEntry) -> [String] {
        let texts = entry.calls.flatMap { $0.text.parameters.filter { $0.key == "tagKey" }.map(\.value) }
        let found = texts.flatMap { $0.matches(of: #/\b([A-Z]\w*?)_<\w+>/#).map { String($0.output.1) } }
        var known: Set<String> = []
        return found.filter { known.insert($0).inserted }
    }

    // MARK: The declarations

    private static func declaration(
        _ entry: ApiEntry,
        _ module: String,
        pages: [String]?
    ) -> LibraryDocument.Declaration {
        LibraryDocument.Declaration(
            name: entry.name,
            kind: entry.kind.rawValue,
            module: module,
            source: "Sources/\(entry.file)",
            isView: entry.isView ? true : nil,
            signature: entry.signature.isEmpty ? nil : entry.signature,
            description: Markdown.said(entry.text.blocks),
            calls: entry.calls.isEmpty
                ? nil
                : entry.calls.map { call in
                    LibraryDocument.Call(
                        signature: call.signature,
                        description: Markdown.said(call.text.blocks),
                        parameters: call.parameters.isEmpty
                            ? nil
                            : call.parameters.map {
                                LibraryDocument.Parameter(
                                    name: $0.name,
                                    type: $0.type,
                                    standard: $0.standard,
                                    description: call.text.parameters[$0.name] ?? ""
                                )
                            },
                        returns: call.text.returns.isEmpty ? nil : call.text.returns
                    )
                },
            members: entry.members.isEmpty
                ? nil
                : entry.members.map {
                    LibraryDocument.Member(
                        name: $0.name,
                        type: $0.type.isEmpty ? nil : $0.type,
                        description: Markdown.text($0.text.blocks)
                    )
                },
            pages: pages
        )
    }

    /// The icons the library draws with: the ones `PantrixVector` has by name.
    private static func icons(_ entries: [ApiEntry]) -> [LibraryDocument.Note] {
        let members = entries.first { $0.name == "PantrixVector" }?.members ?? []
        return members.filter { $0.type == "PantrixVector" || $0.type.isEmpty }
            .map { LibraryDocument.Note(name: $0.name, description: Markdown.text($0.text.blocks)) }
    }
}

extension LibraryDocument.Page {
    /// The same page, with the components it is the page of.
    fileprivate func with(_ components: [String]) -> Self {
        Self(
            key: key,
            title: title,
            category: category,
            path: path,
            summary: summary,
            features: features,
            components: components.isEmpty ? nil : components,
            api: api,
            examples: examples
        )
    }
}

/// The words each component is also known by, a line for each in `ai/keywords.txt`: its name, the words in English, and
/// the words in Turkish, with a bar between them and a comma between words.
struct Keywords {
    let words: [String: [DocumentLanguage: [String]]]

    init(_ text: String) throws {
        var words: [String: [DocumentLanguage: [String]]] = [:]
        for line in text.components(separatedBy: "\n") where !line.isEmpty && !line.hasPrefix("#") {
            let parts = line.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 3, words[parts[0]] == nil else {
                throw LibraryReader.Problem(description: "ai/keywords.txt cannot be read at: \(line)")
            }
            let lists = parts.dropFirst().map { list in
                list.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            }
            words[parts[0]] = [.english: lists[0], .turkish: lists[1]]
        }
        self.words = words
    }
}
