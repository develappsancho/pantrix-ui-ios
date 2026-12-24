// swift-tools-version: 6.2
import PackageDescription

let settings: [SwiftSetting] = [
    .enableUpcomingFeature("MemberImportVisibility")
]

let package = Package(
    name: "pantrix-ui-ios",
    defaultLocalization: "en",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "PantrixFoundation", targets: ["PantrixFoundation"]),
        .library(name: "PantrixComponents", targets: ["PantrixComponents"]),
        .library(name: "PantrixCharts", targets: ["PantrixCharts"]),
        .library(name: "PantrixTesting", targets: ["PantrixTesting"])
    ],
    targets: [
        .target(
            name: "PantrixFoundation",
            resources: [
                .process("Resources/PrivacyInfo.xcprivacy"),
                .copy("Resources/Fonts"),
                .copy("Resources/Licenses")
            ],
            swiftSettings: settings
        ),
        .target(
            name: "PantrixComponents",
            dependencies: ["PantrixFoundation"],
            swiftSettings: settings
        ),
        .target(
            name: "PantrixCharts",
            dependencies: ["PantrixFoundation", "PantrixComponents"],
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
