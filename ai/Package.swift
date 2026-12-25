// swift-tools-version: 6.2
// The library for coding assistants: its pages, its API and its guides as documents, read out of the sources beside
// this package. It needs nothing but Foundation, so that it builds in seconds from the checkout an app already has.
import PackageDescription

let package = Package(
    name: "PantrixAssistants",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "PantrixDocuments", targets: ["PantrixDocuments"]),
        .executable(name: "pantrix-documents", targets: ["pantrix-documents"])
    ],
    targets: [
        // `Reading` and `Demo` are links to the demo's own files: what the demo shows of a page is what the documents
        // say.
        .target(name: "PantrixDocuments", exclude: ["Reading/SwiftTokens.swift"]),
        .executableTarget(name: "pantrix-documents", dependencies: ["PantrixDocuments"]),
        .testTarget(name: "PantrixDocumentsTests", dependencies: ["PantrixDocuments"])
    ],
    swiftLanguageModes: [.v6]
)
