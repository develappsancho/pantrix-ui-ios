import Foundation
import MCP
import PantrixDocuments
import Testing

@testable import PantrixMCP

/// The answers out of this repository's documents, read once for all the tests.
private let answers = Task { try Answers(await Documents()) }

/// Asks a server as a client does, in this process.
private func asking<Result: Sendable>(_ ask: (Client) async throws -> Result) async throws -> Result {
    let server = try await PantrixServer.make(version: "1.0.0") { try await answers.value }
    let (mine, its) = InMemoryTransport.makePair()
    try await server.start(transport: its)
    let client = Client(name: "tests", version: "1.0.0")
    try await client.connect(transport: mine)
    let result = try await ask(client)
    await client.disconnect()
    await server.stop()
    return result
}

private func call(_ tool: String, _ arguments: [String: Value] = [:]) async throws -> (text: String, isMistake: Bool) {
    let result = try await asking { try await $0.callTool(name: tool, arguments: arguments) }
    return (result.content.compactMap(\.textValue).joined(), result.isError)
}

@Suite("The server answers an assistant's questions out of the library's documents")
struct ServerTests {
    @Test("a client is offered the tools, the documents and the prompts")
    func offers() async throws {
        let (tools, resources, prompts) = try await asking { client in
            (
                try await client.listTools().tools, try await client.listResources().resources,
                try await client.listPrompts().prompts
            )
        }
        #expect(
            Set(tools.map(\.name)) == [
                "search_components", "get_component", "get_component_metadata", "search_api", "get_api", "search_icons",
                "search_documentation", "get_documentation_page", "list_examples", "get_example", "get_changelog",
                "get_rules"
            ]
        )
        #expect(tools.allSatisfy { $0.annotations.readOnlyHint == true })
        #expect(resources.contains { $0.uri == "pantrix://llms.txt" })
        #expect(prompts.map(\.name).sorted() == ["find_component_for_use_case", "implement_screen", "write_ui_test"])
    }

    @Test(
        "a component is found by what it is for, in both languages and by the names others give it",
        arguments: [
            ("toast", "PantrixSnackbarHost"), ("bildirim", "PantrixSnackbarHost"), ("dropdown", "PantrixSelect"),
            ("bottom sheet", "View.pantrixSheet"), ("pick a range of dates", "PantrixDatePicker"),
            ("tarih seçici", "PantrixDatePicker"), ("DatePicker", "PantrixDatePicker"),
            ("Toggle", "PantrixSwitchButton"),
            ("sortable table", "PantrixDataTable"), ("pie", "PantrixPieChart"), ("şifre", "PantrixSecureTextField")
        ]
    )
    func components(question: String, name: String) async throws {
        let found = try await call("search_components", ["query": .string(question), "limit": 3])
        #expect(found.text.contains("**\(name)**"), "\(question): \(found.text)")
    }

    @Test("a component gives its page, and its parameters in their order")
    func component() async throws {
        let page = try await call("get_component", ["name": "Button"])
        #expect(page.text.hasPrefix("# Button"))
        #expect(page.text.contains("import PantrixComponents") && page.text.contains("## API"))
        #expect(try await call("get_component", ["name": "Sheet"]).text.contains("pantrixSheet"))
        let turkish = try await call("get_component", ["name": "date-picker", "language": "tr"])
        #expect(turkish.text.contains("## Örnekler"))
        let result = try await asking {
            try await $0.callTool(name: "get_component_metadata", arguments: ["name": "Select"])
        }
        let calls = result.structuredContent?.objectValue?["declaration"]?.objectValue?["calls"]?.arrayValue
        #expect(calls?.first?.objectValue?["parameters"]?.arrayValue?.isEmpty == false)
    }

    @Test("a name nobody has is answered with the ones near it, and an empty question with what it needs")
    func mistakes() async throws {
        let near = try await call("get_component", ["name": "PantrixButon"])
        #expect(near.isMistake && near.text.contains("`PantrixButton`"), "\(near.text)")
        let none = try await call("get_api", ["name": "PantrixButtonVarient"])
        #expect(none.isMistake && none.text.contains("`PantrixButtonVariant`"), "\(none.text)")
        let empty = try await call("get_component")
        #expect(empty.isMistake && empty.text.contains("`name`"))
        let group = try await call("search_components", ["category": "widgets"])
        #expect(group.isMistake && group.text.contains("overlays"))
        #expect(try await call("get_documentation_page", ["key": "nothing-like-it"]).isMistake)
        #expect(try await call("get_example", ["name": "Nothing"]).isMistake)
        #expect(try await call("get_changelog", ["version": "99.0.0"]).isMistake)
    }

    @Test("a declaration is found by a word of it, and given by its name or by a member's")
    func api() async throws {
        let found = try await call("search_api", ["query": "snackbar show", "limit": 5])
        #expect(found.text.contains("PantrixSnackbarState.show"), "\(found.text)")
        let charts = try await call("search_api", ["query": "legend", "module": "PantrixCharts"])
        #expect(charts.text.contains("`PantrixCharts`") && !charts.text.contains("`PantrixComponents`"))
        let type = try await call("get_api", ["name": "PantrixSnackbarState.show"])
        #expect(type.text.hasPrefix("## `PantrixSnackbarState`") && type.text.contains("`import PantrixComponents`"))
        #expect(try await call("get_api", ["name": "pantrixMenu"]).text.contains("pantrixMenu"))
    }

    @Test("every page, guide and reference is given by its key, and every example by its name")
    func documents() async throws {
        let answers = try await answers.value
        for page in answers.library.pages {
            #expect(!answers.document(page.key, .turkish).isMistake, "\(page.key)")
            for example in page.examples {
                #expect(try answers.example(example.name, .english).text.contains(example.code), "\(example.name)")
            }
        }
        for guide in answers.documents.guides[.english] ?? [] {
            #expect(answers.document("guide/\(guide.key)", .english).text.contains(guide.title), "\(guide.key)")
        }
        #expect(answers.document("references/forms.md", .english).text.hasPrefix("# "))
        #expect(answers.document("skill", .english).text.hasPrefix("# Pantrix UI iOS"))
        for component in answers.library.components {
            #expect(!answers.page(ofComponent: component.name, .english).text.isEmpty, "\(component.name)")
        }
    }

    @Test("the documentation is searched in both languages, and the line that answers comes with it")
    func documentation() async throws {
        let english = try await call("search_documentation", ["query": "test tags in a form", "limit": 5])
        #expect(english.text.contains("(`test-tags`)"), "\(english.text)")
        let turkish = try await call("search_documentation", ["query": "karanlık tema renkleri", "language": "tr"])
        #expect(turkish.text.contains("  > "), "\(turkish.text)")
    }

    @Test("the resources and the prompts are the documents too")
    func resources() async throws {
        let (index, guide, prompt) = try await asking { client in
            (
                try await client.readResource(uri: "pantrix://llms.txt").contents,
                try await client.readResource(uri: "pantrix://documents/guide/testing").contents,
                try await client.getPrompt(name: "find_component_for_use_case", arguments: ["use_case": "a toast"])
                    .messages
            )
        }
        func text(_ contents: [Resource.Content]) -> String {
            if case .text(let text)? = contents.first?.body { text } else { "" }
        }
        #expect(text(index).hasPrefix("# Pantrix UI iOS"))
        #expect(text(guide).hasPrefix("# "))
        guard case .text(let text, _, _)? = prompt.first?.content else { return #expect(Bool(false), "no text") }
        #expect(text.contains("PantrixSnackbarHost") && text.contains("## Core rules"))
    }

    @Test("a word is found without the Turkish letters, by its start and by a part of a name")
    func words() {
        #expect(Search.words("İptal seçici") == ["iptal", "secici"])
        #expect(Search.words("PantrixSnackbarState").contains("snackbar"))
        let shelf = Search.Shelf(["one", "two"]) {
            [Search.Text($0 == "one" ? "bottom sheet" : "sheet, bottom", weighs: 1)]
        }
        #expect(shelf.find("bottom sheet") == ["one", "two"])
        #expect(shelf.find("the") == [])
    }
}
