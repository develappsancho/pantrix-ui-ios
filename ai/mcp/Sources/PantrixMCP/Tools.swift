import MCP
import PantrixDocuments

/// The tools of the server: what a client lists of each, and the question it asks the answers.
enum Tools {
    struct Entry: Sendable {
        let tool: Tool
        let answer: @Sendable (Answers, Arguments) throws -> Answer
    }

    /// What a call gives. A text that is empty is one that was not given.
    struct Arguments: Sendable {
        let values: [String: Value]

        func text(_ name: String) -> String? {
            values[name]?.stringValue.flatMap { text in text.allSatisfy(\.isWhitespace) ? nil : text }
        }

        func limit(_ standard: Int) -> Int { min(max(1, values["limit"]?.intValue ?? standard), 500) }

        var language: DocumentLanguage { text("language").flatMap(DocumentLanguage.init(rawValue:)) ?? .english }
    }

    static let all: [Entry] = [
        entry(
            "search_components",
            "Search components",
            """
            Finds Pantrix UI's components by what they are for, in English or in Turkish: words of a use case, the \
            name another library gives one (toast, dropdown, bottom sheet, DatePicker), or a part of its own. \
            Without a query it lists them all. Each comes with the module it is imported from, its page \
            and its automation tags.
            """,
            [
                "query": text("What the component is for: \"toast\", \"pick a range of dates\", \"bildirim\"."),
                "category": text(
                    "The components of one group of pages alone: elements, form, date, containers, navigation, "
                        + "overlays, data, charts or adaptive."
                ),
                "limit": number(20)
            ]
        ) { answers, call in
            try answers.components(
                for: call.text("query"),
                in: call.text("category"),
                limit: call.limit(20),
                call.language
            )
        },
        entry(
            "get_component",
            "Get a component's page",
            """
            A component's page in Markdown: what it is for, its features, examples that compile with their imports, \
            and its API with every parameter. Read it before calling the component.
            """,
            ["name": text(component)],
            needs: "name"
        ) { answers, call in answers.page(ofComponent: call.text("name") ?? "", call.language) },
        entry(
            "get_component_metadata",
            "Get a component as data",
            """
            A component as JSON: its module, its words, its automation tags, each way to make it with its parameters \
            in their order (name, type, default, description), and the names of the types its page documents beside \
            it. Shorter than its page.
            """,
            ["name": text(component)],
            needs: "name"
        ) { answers, call in try answers.metadata(ofComponent: call.text("name") ?? "", call.language) },
        entry(
            "search_api",
            "Search the API",
            """
            Finds what the library declares by its name or by what it does, in English or in Turkish: types, \
            functions, modifiers, and the members of types (PantrixSnackbarState.show).
            """,
            [
                "query": text("Words of the declaration's name or of what it does."),
                "module": text("One module's alone.", among: modules),
                "kind": text(
                    "One kind's alone.",
                    among: ["struct", "enum", "class", "protocol", "func", "var", "let", "typealias", "member"]
                ),
                "limit": number(20)
            ],
            needs: "query"
        ) { answers, call in
            try answers.api(
                for: call.text("query") ?? "",
                module: call.text("module"),
                kind: call.text("kind"),
                limit: call.limit(20),
                call.language
            )
        },
        entry(
            "get_api",
            "Get a declaration",
            """
            A declaration in full: how it is written, what it does, each parameter in its order with its default, its \
            values and its members, the module it is imported from and the file it stands in.
            """,
            [
                "name": text(
                    "The declaration: PantrixButtonVariant, View.pantrixMenu, or a member, PantrixSnackbarState.show."
                )
            ],
            needs: "name"
        ) { answers, call in try answers.declaration(call.text("name") ?? "", call.language) },
        entry(
            "search_icons",
            "Search icons",
            """
            Finds the library's icons by their names or by what they show, in English or in Turkish. Without a query \
            it lists them all.
            """,
            ["query": text("What the icon shows: \"close\", \"takvim\"."), "limit": number(60)]
        ) { answers, call in try answers.icons(for: call.text("query"), limit: call.limit(60), call.language) },
        entry(
            "search_documentation",
            "Search the documentation",
            """
            Searches every page (components, colors, adaptive-window, clipboard), the guides on how a part of an app \
            is done (guide/date-time, guide/testing) and the skill's references on how the parts fit together \
            (skill/forms). Gives each with its key and the line that holds the most of the query.
            """,
            ["query": text("Words to look for."), "limit": number(10)],
            needs: "query"
        ) { answers, call in
            try answers.documentation(for: call.text("query") ?? "", limit: call.limit(10), call.language)
        },
        entry(
            "get_documentation_page",
            "Get a document",
            """
            A document in Markdown by its key or its title: a page (colors, date-picker), a guide (guide/testing), a \
            reference of the skill (skill/setup, skill/theming, skill/layout, skill/forms, skill/overlays, \
            skill/charts, skill/platform, skill/accessibility, skill/testing), or skill for the skill itself.
            """,
            ["key": text("Its key or its title.")],
            needs: "key"
        ) { answers, call in answers.document(call.text("key") ?? "", call.language) },
        entry(
            "list_examples",
            "List examples",
            """
            The examples of a component or of a page, each with what it shows and the name get_example takes. Without \
            either, the pages and how many examples each has.
            """,
            ["component": text(component), "page": text("The key of a page: date-picker.")]
        ) { answers, call in
            try answers.examples(ofComponent: call.text("component"), page: call.text("page"), call.language)
        },
        entry(
            "get_example",
            "Get an example",
            "An example's whole code with its imports. The library's demo compiles it and draws it.",
            ["name": text("The name list_examples gives.")],
            needs: "name"
        ) { answers, call in try answers.example(call.text("name") ?? "", call.language) },
        entry(
            "get_changelog",
            "Get the changelog",
            "What changed in the library, all of it or in one version.",
            ["version": text("A version, \"1.0.0\", or \"Unreleased\".")]
        ) { answers, call in answers.changelog(call.text("version"), call.language) },
        entry(
            "get_rules",
            "Get the rules",
            """
            The skill pantrix-ui-ios: the rules that code with the library keeps to, SwiftUI's names beside Pantrix's, \
            and the steps of building a screen and of reviewing one. Read it before writing code with the library.
            """,
            [:]
        ) { answers, _ in Answer(answers.skill) }
    ]

    private static let modules = ["PantrixFoundation", "PantrixComponents", "PantrixCharts", "PantrixTesting"]
    private static let component = "The component: PantrixDatePicker, DatePicker or the key of its page, date-picker."

    private static func entry(
        _ name: String,
        _ title: String,
        _ description: String,
        _ parameters: [String: Value],
        needs required: String...,
        answer: @escaping @Sendable (Answers, Arguments) throws -> Answer
    ) -> Entry {
        var parameters = parameters
        // The skill is in English alone.
        if name != "get_rules" {
            parameters["language"] = text(
                "The language the answer says things in, en unless given. A search reads both.",
                among: DocumentLanguage.allCases.map(\.rawValue)
            )
        }
        return Entry(
            tool: Tool(
                name: name,
                description: description,
                inputSchema: [
                    "type": "object",
                    "properties": .object(parameters),
                    "required": .array(required.map { .string($0) }),
                    "additionalProperties": false
                ],
                title: title,
                annotations: [.readOnly, .idempotent]
            ),
            answer: answer
        )
    }

    private static func text(_ description: String, among values: [String]? = nil) -> Value {
        var schema: [String: Value] = ["type": "string", "description": .string(description)]
        if let values { schema["enum"] = .array(values.map { .string($0) }) }
        return .object(schema)
    }

    private static func number(_ standard: Int) -> Value {
        [
            "type": "integer", "minimum": 1, "default": .int(standard),
            "description": "How many to give at most."
        ]
    }
}
