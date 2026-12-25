// swift-tools-version: 6.2
// The library's documents for coding assistants, answered a question at a time over the Model Context Protocol. The
// protocol is its own Swift SDK's. It is a package by itself, so that the SDK reaches neither an app nor the documents
// beside it.
import PackageDescription

let package = Package(
    name: "PantrixMCP",
    platforms: [.macOS(.v15)],
    products: [.executable(name: "pantrix-mcp", targets: ["pantrix-mcp"])],
    dependencies: [
        .package(name: "PantrixAssistants", path: ".."),
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "PantrixMCP",
            dependencies: [
                .product(name: "PantrixDocuments", package: "PantrixAssistants"),
                .product(name: "MCP", package: "swift-sdk")
            ]
        ),
        .executableTarget(name: "pantrix-mcp", dependencies: ["PantrixMCP"]),
        .testTarget(name: "PantrixMCPTests", dependencies: ["PantrixMCP"])
    ],
    swiftLanguageModes: [.v6]
)
