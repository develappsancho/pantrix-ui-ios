import MCP
import PantrixDocuments

/// The library's documents as a server of the Model Context Protocol.
public enum PantrixServer {
    static let instructions = """
        Pantrix UI iOS's own documents: a design system for iOS apps in SwiftUI, on Apple's frameworks alone. Read \
        get_rules before writing code with it. search_components finds a component by what it is for, get_component \
        gives its page with examples that compile, get_component_metadata its parameters in their order, and get_api \
        any declaration. search_documentation looks through the pages, the guides (guide/testing) and the skill's \
        references on how the parts fit together (skill/forms), which get_documentation_page gives. What these do \
        not know is not in the library.
        """

    /// Makes the server. It answers a client at once and reads the documents meanwhile, which takes some seconds: the
    /// first question waits for them.
    ///
    /// - Parameter folder: The library's repository, or the checkout of it an app has.
    public static func make(from folder: LibraryFolder = .around) async throws -> Server {
        let reading = Task { try Answers(await Documents(folder)) }
        return try await make(version: try folder.version()) { try await reading.value }
    }

    static func make(
        version: String,
        _ answers: @escaping @Sendable () async throws -> Answers
    ) async throws -> Server {
        let server = Server(
            info: Implementation(name: "pantrix-ui-ios", version: version, title: "Pantrix UI iOS"),
            instructions: instructions
        )
        for entry in Tools.all {
            await server.addTool(entry.tool) { arguments, _ in
                let required = entry.tool.inputSchema.objectValue?["required"]?.arrayValue ?? []
                let call = Tools.Arguments(values: arguments)
                if let missing = required.compactMap(\.stringValue).first(where: { call.text($0) == nil }) {
                    return .error("`\(entry.tool.name)` needs `\(missing)`.")
                }
                return try entry.answer(await answers(), call).result
            }
        }
        for entry in Resources.all {
            await server.addResource(entry.resource) { _ in
                [.text(try entry.text(await answers()), uri: entry.resource.uri, mimeType: entry.resource.mimeType)]
            }
        }
        try await server.addResourceTemplate(Resources.document) { uri, variables, _ in
            let found = try await answers().document(variables["key"] ?? "", .english)
            guard !found.isMistake else { throw MCPError.resourceNotFound(uri: uri) }
            return [.text(found.text, uri: uri, mimeType: "text/markdown")]
        }
        for entry in Prompts.all {
            await server.addPrompt(entry.prompt) { arguments, _ in
                GetPrompt.Result(
                    messages: [.user(.text(try entry.text(await answers(), arguments)))],
                    description: entry.prompt.description
                )
            }
        }
        return server
    }
}
