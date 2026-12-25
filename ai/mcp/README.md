# The MCP server

`pantrix-mcp` answers a coding assistant's questions about Pantrix UI iOS over the
[Model Context Protocol](https://modelcontextprotocol.io): which component a use case takes, what its parameters are, an
example that compiles. It runs on a Mac and answers out of the documents that the package in [`ai`](..) writes from the
library's sources. It is written with the protocol's [Swift SDK](https://github.com/modelcontextprotocol/swift-sdk).

It is a package of its own, so that the SDK never reaches an app: the demo's Xcode project does not show it. To work on
it, open this folder in Xcode, with **My Mac** as the destination.

From the root of the repository, build it and tell Claude Code where it is:

```bash
swift build -c release --package-path ai/mcp
claude mcp add pantrix-ui-ios -- "$PWD/ai/mcp/.build/release/pantrix-mcp"
```

Build it again when the library changes its version. Other assistants, the list of the tools and an app's own checkout
are in the guide, in [English](../../docs/guides/ai.md#the-mcp-server) and in
[Turkish](../../docs/guides/ai.tr.md#mcp-sunucusu).

| File in `Sources` | What is there |
| :--- | :--- |
| `main.swift` | The program |
| `Tools.swift`, `Resources.swift`, `Prompts.swift` | What a client is offered |
| `Answers.swift` | The answers, out of the documents |
| `Search.swift` | The search, in English and Turkish |

The tests ask it an assistant's questions, by the SDK's own client: `swift test --package-path ai/mcp`.
