// swift-tools-version: 6.2
// The repository's own tools: the lint rules, the dump of the public API, the parity check and the `check` command.
// A package of its own, so that what the tools need never reaches an app that takes the library.
import PackageDescription

let package = Package(
    name: "PantrixTools",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", exact: "604.0.0")
    ],
    targets: [
        .target(
            name: "PantrixTools",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax")
            ]
        ),
        .executableTarget(name: "pantrix", dependencies: ["PantrixTools"]),
        // The rules an app keeps, run over the app's own sources.
        .executableTarget(name: "pantrix-lint", dependencies: ["PantrixTools"]),
        .testTarget(name: "PantrixToolsTests", dependencies: ["PantrixTools"])
    ],
    swiftLanguageModes: [.v6]
)
