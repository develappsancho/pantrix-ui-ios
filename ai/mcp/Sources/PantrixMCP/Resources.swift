import MCP
import PantrixDocuments

/// The documents a client reads whole, where a tool answers one question.
enum Resources {
    struct Entry: Sendable {
        let resource: Resource
        let text: @Sendable (Answers) throws -> String
    }

    static let all: [Entry] = [
        entry(
            "components",
            "Components",
            "Every component: its module, what it is for, its words, its page and its tags."
        ) {
            try $0.json($0.library.components)
        },
        entry("icons", "Icons", "Every icon of the library and what it shows.") { try $0.json($0.library.icons) },
        entry("library", "pantrix-ui-ios.json", "The library as data: pages, examples, components and declarations.") {
            $0.text("pantrix-ui-ios.json", .english)
        },
        entry("schema", "pantrix-ui-ios.schema.json", "The JSON Schema of the library as data.") {
            $0.text("pantrix-ui-ios.schema.json", .english)
        },
        entry("llms.txt", "llms.txt", "The index of the documents, in the format of llmstxt.org.", isMarkdown: true) {
            $0.text("llms.txt", .english)
        },
        entry("llms-full.txt", "llms-full.txt", "Every document in one file. It is long.", isMarkdown: true) {
            $0.text("llms-full.txt", .english)
        },
        entry(
            "skill",
            "The skill pantrix-ui-ios",
            "The rules, SwiftUI's names beside Pantrix's, the steps of building a screen, and every reference.",
            isMarkdown: true
        ) { answers in
            let home = "skills/\(Documents.skillName)/references/"
            let references = answers.documents.files.keys.filter { $0.hasPrefix(home) }.sorted()
            return ([answers.skill] + references.map { answers.text($0, .english) }).joined(separator: "\n\n")
        }
    ]

    /// A document by its key, as `get_documentation_page` gives it.
    static let document = Resource.Template(
        uriTemplate: "pantrix://documents/{+key}",
        name: "A document",
        description:
            "A page (date-picker), a guide (guide/testing) or a reference of the skill (skill/forms), by its key.",
        mimeType: "text/markdown"
    )

    private static func entry(
        _ path: String,
        _ name: String,
        _ description: String,
        isMarkdown: Bool = false,
        text: @escaping @Sendable (Answers) throws -> String
    ) -> Entry {
        Entry(
            resource: Resource(
                name: name,
                uri: "pantrix://\(path)",
                description: description,
                mimeType: isMarkdown ? "text/markdown" : "application/json"
            ),
            text: text
        )
    }
}
