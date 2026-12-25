import Foundation

/// An app with nothing of its own that takes the package as somebody else's does: from its address on GitHub, by a
/// version or a commit. It is made under `build/`, built as an app ships and opened on a simulator.
public struct EmptyApp {
    /// What of the package it takes.
    public enum Requirement: Equatable, Sendable {
        case version(String)
        case revision(String)

        var requirement: [String: String] {
            switch self {
            case .version(let version): ["kind": "exactVersion", "version": version]
            case .revision(let revision): ["kind": "revision", "revision": revision]
            }
        }
    }

    private static let name = "EmptyApp"
    private static let identifier = "com.pantrixui.ios.emptyapp"
    private static let products = ["PantrixFoundation", "PantrixComponents", "PantrixCharts"]

    let repository: Repository

    public init(repository: Repository) { self.repository = repository }

    private var folder: URL { repository.build.appending(path: "release/app") }

    /// Makes the app, builds it for a simulator and opens it there.
    ///
    /// - Parameters:
    ///   - requirement: What of the package it takes.
    ///   - address: Where the package is taken from.
    ///   - device: The simulator's name or its identifier.
    ///   - stays: Whether the app is left open and on the simulator, to be looked at.
    /// - Returns: What went wrong, and what the app said of itself.
    public func run(
        _ requirement: Requirement,
        from address: String = "https://github.com/develappsancho/pantrix-ui-ios",
        on device: String,
        stays: Bool = false
    ) throws -> (findings: [Finding], said: String) {
        let device = try Xcode(repository: repository).identifier(of: device)
        try? FileManager.default.removeItem(at: folder)
        try write(requirement, address)
        let log = repository.build.appending(path: "release/app.log")
        let built = try Shell.result(
            [
                "xcodebuild", "build", "-project", "\(Self.name).xcodeproj", "-scheme", Self.name, "-configuration",
                "Release", "-destination", "id=\(device)", "-derivedDataPath", "products", "ONLY_ACTIVE_ARCH=YES"
            ],
            in: folder,
            log: log
        )
        guard built.status == 0 else {
            let errors = built.text.split(separator: "\n").filter { $0.contains("error:") }
            return ((errors.isEmpty ? built.text.split(separator: "\n").suffix(5) : errors).map(finding), "")
        }
        let app = folder.appending(path: "products/Build/Products/Release-iphonesimulator/\(Self.name).app")
        _ = try Shell.result(["xcrun", "simctl", "boot", device])
        try Shell.run(["xcrun", "simctl", "bootstatus", device])
        try Shell.run(["xcrun", "simctl", "install", device, app.path])
        if stays {
            try Shell.run(["xcrun", "simctl", "launch", "--terminate-running-process", device, Self.identifier, "-stay"]
            )
            return ([], "it is open on the simulator")
        }
        // The app says what it has drawn with, and ends.
        let opened = try Shell.result(["xcrun", "simctl", "launch", "--console-pty", device, Self.identifier])
        _ = try Shell.result(["xcrun", "simctl", "uninstall", device, Self.identifier])
        let said = opened.text.split(whereSeparator: \.isNewline).first { $0.hasPrefix("pantrix: ") }
        guard let said else { return ([finding("it did not open: \(opened.text.suffix(400))")], "") }
        return (said.contains("typeface true") ? [] : [finding(said)], String(said.dropFirst("pantrix: ".count)))
    }

    private func finding(_ message: some StringProtocol) -> Finding {
        Finding(file: "build/release/app", rule: "EmptyApp", message: String(message))
    }

    // MARK: Its files

    private func write(_ requirement: Requirement, _ address: String) throws {
        let sources = folder.appending(path: Self.name)
        let project = folder.appending(path: "\(Self.name).xcodeproj")
        for folder in [sources, project] {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        try Self.source.write(to: sources.appending(path: "App.swift"), atomically: true, encoding: .utf8)
        try PropertyListSerialization.data(
            fromPropertyList: Self.project(requirement, address),
            format: .xml,
            options: 0
        )
        .write(to: project.appending(path: "project.pbxproj"))
    }

    /// A screen that is drawn with something of each module, and with what they bring beside their code: the typeface.
    private static let source = """
        import PantrixCharts
        import PantrixComponents
        import PantrixFoundation
        import SwiftUI

        @main
        struct EmptyApp: App {
            var body: some Scene {
                WindowGroup { PantrixTheme { Screen() } }
            }
        }

        struct Screen: View {
            @Environment(\\.pantrixTheme) private var theme
            @State private var email = ""

            var body: some View {
                VStack(alignment: .leading, spacing: theme.spacing.md) {
                    PantrixIcon(.check)
                    PantrixText("Taken from its address", style: theme.typography.title)
                    PantrixTextField(text: $email, label: "Email", tagKey: "email")
                    PantrixSparkline(values: [3, 5, 4, 8, 6, 9], accessibilityLabel: "Visits")
                    PantrixButton("Save", tagKey: "save") {}
                }
                .padding(theme.spacing.lg)
                .task {
                    guard !CommandLine.arguments.contains("-stay") else { return }
                    try? await Task.sleep(for: .seconds(2))
                    let hasTypeface = UIFont.familyNames.contains("Plus Jakarta Sans")
                    print("pantrix: opened, close is “\\(theme.strings.close)”, typeface \\(hasTypeface)")
                    exit(0)
                }
            }
        }

        """

    /// Xcode's project of the app, as the property list it is.
    static func project(_ requirement: Requirement, _ address: String) -> [String: Any] {
        var objects: [String: [String: Any]] = [
            "PROJECT": [
                "isa": "PBXProject", "buildConfigurationList": "PROJECT_CONFIGURATIONS", "developmentRegion": "en",
                "knownRegions": ["en", "Base"], "mainGroup": "GROUP", "packageReferences": ["PACKAGE"],
                "preferredProjectObjectVersion": "77", "productRefGroup": "PRODUCTS", "projectDirPath": "",
                "projectRoot": "", "targets": ["TARGET"]
            ],
            "GROUP": ["isa": "PBXGroup", "children": ["SOURCES", "PRODUCTS"], "sourceTree": "<group>"],
            "PRODUCTS": ["isa": "PBXGroup", "children": ["APP"], "name": "Products", "sourceTree": "<group>"],
            "SOURCES": ["isa": "PBXFileSystemSynchronizedRootGroup", "path": name, "sourceTree": "<group>"],
            "APP": [
                "isa": "PBXFileReference", "explicitFileType": "wrapper.application", "path": "\(name).app",
                "sourceTree": "BUILT_PRODUCTS_DIR"
            ],
            "TARGET": [
                "isa": "PBXNativeTarget", "buildConfigurationList": "TARGET_CONFIGURATIONS",
                "buildPhases": ["COMPILE", "LINK", "COPY"], "buildRules": [String](), "dependencies": [String](),
                "fileSystemSynchronizedGroups": ["SOURCES"], "name": name,
                "packageProductDependencies": products, "productName": name, "productReference": "APP",
                "productType": "com.apple.product-type.application"
            ],
            "COMPILE": ["isa": "PBXSourcesBuildPhase", "files": [String]()],
            "LINK": ["isa": "PBXFrameworksBuildPhase", "files": products.map { "\($0)_LINKED" }],
            "COPY": ["isa": "PBXResourcesBuildPhase", "files": [String]()],
            "PACKAGE": [
                "isa": "XCRemoteSwiftPackageReference", "repositoryURL": address,
                "requirement": requirement.requirement
            ],
            "PROJECT_CONFIGURATIONS": [
                "isa": "XCConfigurationList", "buildConfigurations": ["PROJECT_RELEASE"],
                "defaultConfigurationName": "Release"
            ],
            "TARGET_CONFIGURATIONS": [
                "isa": "XCConfigurationList", "buildConfigurations": ["TARGET_RELEASE"],
                "defaultConfigurationName": "Release"
            ],
            "PROJECT_RELEASE": [
                "isa": "XCBuildConfiguration", "name": "Release",
                "buildSettings": ["SDKROOT": "iphoneos", "IPHONEOS_DEPLOYMENT_TARGET": "18.0", "SWIFT_VERSION": "6.0"]
            ],
            "TARGET_RELEASE": [
                "isa": "XCBuildConfiguration", "name": "Release",
                "buildSettings": [
                    "GENERATE_INFOPLIST_FILE": "YES", "INFOPLIST_KEY_UILaunchScreen_Generation": "YES",
                    "PRODUCT_BUNDLE_IDENTIFIER": identifier, "PRODUCT_NAME": "$(TARGET_NAME)",
                    "TARGETED_DEVICE_FAMILY": "1,2"
                ]
            ]
        ]
        for product in products {
            objects[product] = [
                "isa": "XCSwiftPackageProductDependency", "package": "PACKAGE", "productName": product
            ]
            objects["\(product)_LINKED"] = ["isa": "PBXBuildFile", "productRef": product]
        }
        return [
            "archiveVersion": "1", "objectVersion": "77", "rootObject": "PROJECT", "classes": [String: String](),
            "objects": objects
        ]
    }
}
