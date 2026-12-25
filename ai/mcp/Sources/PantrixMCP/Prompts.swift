import MCP

/// The messages a person starts from: a component to find, a screen to build, a test to write.
enum Prompts {
    struct Entry: Sendable {
        let prompt: Prompt
        let text: @Sendable (Answers, [String: String]) throws -> String
    }

    static let all: [Entry] = [
        Entry(
            prompt: Prompt(
                name: "find_component_for_use_case",
                title: "Find a component",
                description: "Which of Pantrix UI's components a use case takes, and how it is used.",
                arguments: [
                    Prompt.Argument(name: "use_case", description: "What the screen needs, in words.", isRequired: true)
                ]
            )
        ) { answers, given in
            let need = given["use_case"] ?? ""
            let near = try answers.components(for: need, in: nil, limit: 5, .english).text
                .components(separatedBy: "\n").filter { $0.hasPrefix("- ") }
            return """
                I am building an iOS app in SwiftUI with Pantrix UI iOS, and I need this: \(need)

                \(near.isEmpty
                    ? "No component shares a word with it: look further with `search_components`."
                    : "These components share words with it, the nearest first:\n\n\(near.joined(separator: "\n"))")

                Choose the one that fits and say why in a sentence. Read its parameters with \
                `get_component_metadata` and its page with `get_component`, then show how it is used, with its \
                imports, as the page's examples write it.

                \(answers.rules)
                """
        },
        Entry(
            prompt: Prompt(
                name: "implement_screen",
                title: "Build a screen",
                description: "A screen written with Pantrix UI, step by step, by the library's rules.",
                arguments: [
                    Prompt.Argument(
                        name: "description",
                        description: "What the screen shows and does.",
                        isRequired: true
                    )
                ]
            )
        ) { answers, given in
            """
            Build this screen in SwiftUI with Pantrix UI iOS: \(given["description"] ?? "")

            1. Find the component for each part of the screen with `search_components`.
            2. Read each one's parameters with `get_component_metadata`, and its examples with `get_component`.
            3. Read how the parts fit with `get_documentation_page`: `skill/layout` for the frame and the window, \
            `skill/forms` for a form, `skill/overlays` for what opens over it, `skill/theming` for its look.
            4. Write the screen as a `View` inside the app's `PantrixTheme`, with a `tagKey` on every control.
            5. Look every name and parameter up with `get_api` where you are not sure of it, and build: Swift takes \
            the parameters in their order alone.

            \(answers.rules)
            """
        },
        Entry(
            prompt: Prompt(
                name: "write_ui_test",
                title: "Write a test",
                description: "A test of a screen that uses a component, by its automation tags.",
                arguments: [
                    Prompt.Argument(name: "component", description: "The component: PantrixSelect.", isRequired: true),
                    Prompt.Argument(name: "behavior", description: "What the test is to show.")
                ]
            )
        ) { answers, given in
            let name = given["component"] ?? ""
            let component = answers.component(name)
            let tags = (component?.tags ?? []).map { "`\($0)_<tagKey>`" }.joined(separator: ", ")
            let known =
                component == nil
                ? "No component is called “\(name)”: find it with `search_components` first."
                : tags.isEmpty ? "It has no tag of its own: find it by what it says." : "Its automation tags: \(tags)."
            return """
                Write a test of a screen that uses `\(component?.name ?? name)`, with `PantrixTesting`.
                \(given["behavior"].map { "\nThe test is to show this: \($0)\n" } ?? "")
                \(known) The screen gives it a `tagKey`, and `pantrixTestTagOf` gives the tag to the test.

                Draw the screen in `PantrixTestTheme`, which is the same on every machine. `get_documentation_page` \
                with `skill/testing` says how a test is set up inside the app and from outside, `guide/testing` what \
                makes a test differ from machine to machine, and `get_api` gives each helper in full.

                \(answers.rules)
                """
        }
    ]
}
