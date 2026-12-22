// swift-tools-version: 6.2
import PackageDescription

/// The library's own code runs on the main actor unless it says otherwise, as SwiftUI's views do.
let settings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InternalImportsByDefault")
]

let package = Package(
    name: "pantrix-ui-ios",
    defaultLocalization: "en",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "PantrixFoundation", targets: ["PantrixFoundation"]),
        .library(name: "PantrixComponents", targets: ["PantrixComponents"]),
        .library(name: "PantrixTesting", targets: ["PantrixTesting"])
    ],
    targets: [
        .target(
            name: "PantrixFoundation",
            resources: [.process("Resources")],
            swiftSettings: settings
        ),
        .target(
            name: "PantrixComponents",
            dependencies: ["PantrixFoundation"],
            swiftSettings: settings
        ),
        .target(
            name: "PantrixTesting",
            dependencies: ["PantrixFoundation", "PantrixComponents"],
            swiftSettings: settings
        )
    ],
    swiftLanguageModes: [.v6]
)
