import Foundation
import Testing

@testable import PantrixDocuments

/// The documents as they are written from this repository, once for all the tests.
private let documents = Task { try await Documents().files }
private let english = Task { try await LibraryReader().document(in: .english) }
private let turkish = Task { try await LibraryReader().document(in: .turkish) }

@Suite("The documents for coding assistants say what the library is")
struct DocumentsTests {
    @Test("every page of the demo is there with its examples, its API and its components")
    func pages() async throws {
        let library = try await english.value
        #expect(library.pages.count == DemoPage.allCases.count)
        for page in library.pages {
            #expect(!page.summary.isEmpty, "\(page.key)")
            #expect(!page.api.isEmpty, "\(page.key)")
            #expect(!page.examples.isEmpty, "\(page.key)")
            #expect(page.examples.allSatisfy { !$0.code.isEmpty }, "\(page.key)")
        }
        let button = try #require(library.components.first { $0.name == "PantrixButton" })
        #expect(button.page == "button")
        #expect(button.module == "PantrixComponents")
        #expect(button.tags == ["Button"])
    }

    @Test("every public name of the library is a declaration, with its documentation and its file")
    func declarations() async throws {
        let library = try await english.value
        let names = Set(library.declarations.map(\.name))
        let public_ = try PublicNames(.around).all.map(\.name)
        #expect(public_.filter { !names.contains($0) } == [])
        #expect(Set(library.pages.flatMap(\.api)).subtracting(names) == [])
        let silent = library.declarations.filter { declared in
            declared.description == nil && (declared.calls ?? []).allSatisfy { $0.description == nil }
        }
        #expect(silent.map(\.name) == [])
        for declared in library.declarations {
            let file = LibraryFolder.around.root.appending(path: declared.source)
            #expect(FileManager.default.fileExists(atPath: file.path), "\(declared.name): \(declared.source)")
        }
    }

    @Test("the Turkish has the same pages, components and declarations, in Turkish")
    func turkishDocument() async throws {
        let (one, other) = (try await english.value, try await turkish.value)
        #expect(one.pages.map(\.key) == other.pages.map(\.key))
        #expect(one.pages.map(\.examples.count) == other.pages.map(\.examples.count))
        #expect(one.pages.flatMap { $0.examples.map(\.code) } == other.pages.flatMap { $0.examples.map(\.code) })
        #expect(one.declarations.map(\.name) == other.declarations.map(\.name))
        let same = zip(one.pages, other.pages).filter { $0.summary == $1.summary }.map(\.0.key)
        #expect(same == [])
        let words = zip(one.declarations, other.declarations)
            .filter { $0.description != nil && $0.description == $1.description }.map(\.0.name)
        #expect(words == [])
    }

    @Test("the library as data is as its schema says")
    func schema() async throws {
        let files = try await documents.value
        let schema = try Schema(#require(files["pantrix-ui-ios.schema.json"]))
        for path in ["pantrix-ui-ios.json", "tr/pantrix-ui-ios.json"] {
            let data = try JSONSerialization.jsonObject(with: Data(#require(files[path]).utf8))
            #expect(schema.problems(in: data).prefix(5) == [], "\(path)")
        }
    }

    @Test("the index leads to documents there are, and says the rules and the smallest app")
    func index() async throws {
        let files = try await documents.value
        let index = try #require(files["llms.txt"])
        let links = index.matches(of: #/\]\(([^)]+)\)/#).map { String($0.output.1) }
        #expect(links.count > 140)
        #expect(links.filter { files[$0] == nil } == [])
        #expect(index.contains("> Pantrix UI for iOS alone"), "the readme's first words, and not its badges")
        #expect(index.contains("PantrixTheme"))
        #expect(index.contains("tagKey"))
        #expect(index.contains("```swift\nimport "))
        #expect(index.utf8.count < 60_000)
        let whole = try #require(files["llms-full.txt"])
        let hasButton = whole.contains("## Button\n")
        #expect(hasButton)
        let isLinked = whole.contains("](./") || whole.contains("](http")
        #expect(!isLinked)
    }

    @Test("an address makes the index's links whole")
    func address() async throws {
        let index = try #require(try await Documents(servedFrom: "https://example.com/ios").files["llms.txt"])
        #expect(index.contains("](https://example.com/ios/pages/button.md)"))
    }

    @Test("the skill is whole: its references are linked, and the components are among them")
    func skill() async throws {
        let files = try await Documents.skill()
        let skill = try #require(files["pantrix-ui-ios/SKILL.md"])
        for link in skill.matches(of: #/\]\((references\/[^)#]+)/#) {
            #expect(files["pantrix-ui-ios/\(link.output.1)"] != nil, "\(link.output.1)")
        }
        let components = try #require(files["pantrix-ui-ios/references/components.md"])
        #expect(components.contains("`PantrixSnackbarHost`"))
        #expect(components.contains("toast"))
    }

    @Test("writing leaves nothing behind that is no longer a document, and nothing else gone")
    func writing() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        try Documents.write(["a.md": "a", "pages/b.md": "b", "files.txt": "a.md\nfiles.txt\npages/b.md\n"], to: folder)
        try "mine".write(to: folder.appending(path: "mine.md"), atomically: true, encoding: .utf8)
        try Documents.write(["a.md": "new", "files.txt": "a.md\nfiles.txt\n"], to: folder)
        #expect(try String(contentsOf: folder.appending(path: "a.md"), encoding: .utf8) == "new")
        #expect(!FileManager.default.fileExists(atPath: folder.appending(path: "pages/b.md").path))
        #expect(FileManager.default.fileExists(atPath: folder.appending(path: "mine.md").path))
    }
}

@Suite("A guide is written for where it stands among the documents")
struct GuideTests {
    @Test("the line to the other language goes, and links lead to documents or to the repository")
    func links() {
        let guide = Guide(
            key: "files",
            text: """
                # Files

                Türkçesi: [files.tr.md](./files.tr.md)

                How files come in. See [the clipboard](./clipboard.md#2-paste) and [the README](../../README.md).
                """
        )
        #expect(guide.title == "Files")
        #expect(!guide.text.contains("Türkçesi"))
        #expect(guide.text.contains("(./clipboard.md#2-paste)"))
        #expect(guide.text.contains("/pantrix-ui-ios/blob/main/README.md)"))
        #expect(guide.summary.hasPrefix("How files come in."))
        #expect(Guide(key: "a", text: "# A\n\n[b](./b.tr.md)").text.contains("(./b.md)"))
    }
}

/// As much of JSON Schema as this library's schema uses.
private struct Schema {
    private let root: [String: Any]

    init(_ text: String) throws {
        root = try #require(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
    }

    func problems(in value: Any) -> [String] { problems(in: value, root, at: "") }

    private func problems(in value: Any, _ schema: [String: Any], at path: String) -> [String] {
        if let name = (schema["$ref"] as? String)?.split(separator: "/").last,
            let part = (root["$defs"] as? [String: Any])?[String(name)] as? [String: Any]
        {
            return problems(in: value, part, at: path)
        }
        switch schema["type"] as? String {
        case "object":
            guard let object = value as? [String: Any] else { return ["\(path) is no object"] }
            let known = schema["properties"] as? [String: [String: Any]] ?? [:]
            let missing = (schema["required"] as? [String] ?? []).filter { object[$0] == nil }
            return missing.map { "\(path) has no \($0)" }
                + object.sorted { $0.key < $1.key }.flatMap { key, value in
                    known[key].map { problems(in: value, $0, at: "\(path)/\(key)") } ?? ["\(path)/\(key) is not known"]
                }
        case "array":
            guard let list = value as? [Any], let item = schema["items"] as? [String: Any] else {
                return ["\(path) is no list"]
            }
            if list.count < schema["minItems"] as? Int ?? 0 { return ["\(path) is too short"] }
            return list.enumerated().flatMap { problems(in: $1, item, at: "\(path)/\($0)") }
        case "string":
            guard let text = value as? String else { return ["\(path) is no text"] }
            if let kinds = schema["enum"] as? [String], !kinds.contains(text) { return ["\(path) is \(text)"] }
            if let only = schema["const"] as? String, only != text { return ["\(path) is \(text)"] }
            if text.count < schema["minLength"] as? Int ?? 0 { return ["\(path) is empty"] }
            if let pattern = schema["pattern"] as? String,
                text.range(of: pattern, options: .regularExpression) == nil
            {
                return ["\(path) is \(text)"]
            }
            return []
        default: return []
        }
    }
}
