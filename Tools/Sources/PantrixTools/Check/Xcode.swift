import Foundation

/// The builds and the test run, each with its own products so that they can run side by side.
public struct Xcode: Sendable {
    /// A build that ended, with what the compiler said of the repository's own files.
    public struct Outcome: Sendable {
        public let succeeded: Bool
        public let findings: [Finding]
        public let log: URL
        /// The line that says how many tests ran, for a test run.
        public let summary: String?
    }

    let repository: Repository

    public init(repository: Repository) { self.repository = repository }

    private var project: String { repository.root.appending(path: "Demo/PantrixDemo.xcodeproj").path }

    /// Where the compiler writes the symbol graphs of the library's modules.
    public var graphs: URL { repository.build.appending(path: "graphs") }

    /// Builds the library as an app ships it, for a device, and writes its symbol graphs.
    public func buildLibrary() throws -> Outcome {
        try? FileManager.default.removeItem(at: graphs)
        try FileManager.default.createDirectory(at: graphs, withIntermediateDirectories: true)
        // The graphs come with a compilation: one that has nothing to compile writes none.
        try? FileManager.default.removeItem(at: products(of: "library").appending(path: "Build/Intermediates.noindex"))
        return try run(
            "library",
            [
                "build", "-scheme", "pantrix-ui-ios-Package", "-configuration", "Release",
                "-destination", "generic/platform=iOS",
                "OTHER_SWIFT_FLAGS=$(inherited) -emit-symbol-graph -emit-symbol-graph-dir \(graphs.path)"
            ]
        )
    }

    /// Builds the demo for the simulator.
    public func buildDemo() throws -> Outcome {
        try run(
            "demo",
            [
                "build", "-project", project, "-scheme", "PantrixDemo", "-destination", "generic/platform=iOS Simulator"
            ]
        )
    }

    /// Runs the library's tests in the test host, on a simulator.
    ///
    /// - Parameters:
    ///   - device: The simulator's name or its identifier.
    ///   - tests: The one suite or test to run, such as `HostedViewTests`, or nil for all of them.
    public func test(on device: String, only tests: String? = nil) throws -> Outcome {
        try ParityStore(repository: repository).takePictures(from: repository.compose)
        var command = [
            "test", "-project", project, "-scheme", "PantrixTests", "-destination", "id=\(try identifier(of: device))",
            // What they would collect after a test that failed takes a minute, and says nothing the log does not.
            "-collect-test-diagnostics", "never"
        ]
        if let tests { command.append("-only-testing:PantrixTests/\(tests)") }
        return try run("tests", command)
    }

    /// Draws the components and compares them with the pictures that are kept of them, or keeps them anew.
    ///
    /// - Parameters:
    ///   - device: The simulator's name or its identifier.
    ///   - records: Whether what is drawn is kept.
    public func screenshots(on device: String, records: Bool) throws -> Outcome {
        // Xcode hands what starts with this to the tests, without it.
        setenv("TEST_RUNNER_PANTRIX_RECORD", records ? "1" : "0", 1)
        defer { unsetenv("TEST_RUNNER_PANTRIX_RECORD") }
        return try test(on: device, only: "ScreenshotTests")
    }

    /// Runs the library's tests and keeps count of the lines they run through.
    ///
    /// - Parameter device: The simulator's name or its identifier.
    public func testWithCoverage(on device: String) throws -> Outcome {
        try ParityStore(repository: repository).takePictures(from: repository.compose)
        try? FileManager.default.removeItem(at: covered.appending(path: "Build/ProfileData"))
        return try run(
            "coverage",
            [
                "test", "-project", project, "-scheme", "PantrixTests", "-destination",
                "id=\(try identifier(of: device))", "-collect-test-diagnostics", "never", "-enableCodeCoverage", "YES",
                "ONLY_ACTIVE_ARCH=YES"
            ]
        )
    }

    /// Runs the tests that press the library from outside: with fingers, a pointer, keys and VoiceOver.
    ///
    /// - Parameters:
    ///   - device: The simulator's name or its identifier. The pointer's tests need an iPad.
    ///   - tests: The one class or test to run, such as `PointerTests`, or nil for all of them but the speed.
    public func uiTest(on device: String, only tests: String? = nil) throws -> Outcome {
        try run("uitests", uiCommand(on: device, tests.map { "-only-testing:PantrixUITests/\($0)" } ?? skipsSpeed))
    }

    /// Opens and moves the largest screens as an app ships them.
    ///
    /// - Parameter device: The simulator's or the phone's name or identifier.
    /// - Returns: How it went, and what each screen cost the main thread, a line a screen.
    public func speed(on device: String) throws -> (outcome: Outcome, lines: [String]) {
        let command = try uiCommand(on: device, "-only-testing:PantrixUITests/SpeedTests")
        let outcome = try run("speed", command + ["-configuration", "Release", "ONLY_ACTIVE_ARCH=YES"])
        let log = try String(contentsOf: outcome.log, encoding: .utf8)
        return (outcome, log.split(separator: "\n").filter { $0.hasPrefix("SPEED ") }.map { String($0.dropFirst(6)) })
    }

    /// Builds the demo, puts it on a simulator and presses it by the flows of `Demo/Maestro`. It needs Maestro.
    ///
    /// - Parameters:
    ///   - device: The simulator's name or its identifier.
    ///   - flows: The one flow or folder of them to run, from `Demo/Maestro/flows`, or nil for all of them.
    public func maestro(on device: String, only flows: String? = nil) throws -> Outcome {
        let device = try identifier(of: device)
        // Built for the one simulator: what `buildDemo()` makes is for every one of them, and takes twice as long.
        let built = try run(
            "maestro",
            [
                "build", "-project", project, "-scheme", "PantrixDemo", "-destination", "id=\(device)",
                "ONLY_ACTIVE_ARCH=YES"
            ]
        )
        guard built.succeeded else { return built }
        let app = products(of: "maestro").appending(path: "Build/Products/Debug-iphonesimulator/PantrixDemo.app")
        _ = try Shell.result(["xcrun", "simctl", "boot", device])
        try Shell.run(["xcrun", "simctl", "bootstatus", device])
        try Shell.run(["xcrun", "simctl", "install", device, app.path])
        let folder = "Demo/Maestro" + (flows.map { "/flows/\($0)" } ?? "")
        let log = repository.build.appending(path: "maestro-flows.log")
        let result = try Shell.result(["maestro", "--device", device, "test", folder], in: repository.root, log: log)
        let failed = result.text.split(separator: "\n").filter { $0.contains("[Failed]") }.map { line in
            Finding(file: folder, rule: "Maestro", message: line.trimmingCharacters(in: .whitespaces))
        }
        let summary = "\(result.text.split(separator: "\n").count { $0.contains("[Passed]") }) flows passed"
        return Outcome(succeeded: result.status == 0, findings: failed, log: log, summary: summary)
    }

    private var skipsSpeed: String { "-skip-testing:PantrixUITests/SpeedTests" }

    private func uiCommand(on device: String, _ choice: String) throws -> [String] {
        [
            "test", "-project", project, "-scheme", "PantrixUITests", "-destination",
            "id=\(try identifier(of: device))",
            "-collect-test-diagnostics", "never", choice
        ]
    }

    /// Where `testWithCoverage(on:)` keeps its products.
    public var covered: URL { products(of: "coverage") }

    /// Where `buildLibrary()` puts the modules.
    public var released: URL { products(of: "library").appending(path: "Build/Products/Release-iphoneos") }

    /// The simulator the screenshots belong to, and the one the tests run on unless another is asked for.
    public static let device = "iPhone 18 Pro Max"

    /// A simulator's identifier by its name: one that is running before one that is not, the newest system first.
    private func identifier(of device: String) throws -> String {
        struct List: Decodable {
            struct Device: Decodable {
                let udid: String
                let name: String
                let state: String
            }
            let devices: [String: [Device]]
        }
        let result = try Shell.result(["xcrun", "simctl", "list", "devices", "available", "-j"], mergesErrors: false)
        let all = try JSONDecoder().decode(List.self, from: result.output).devices
            .sorted { $0.key.compare($1.key, options: .numeric) == .orderedDescending }
            .flatMap(\.value)
        let found = all.filter { $0.name == device || $0.udid == device }
        guard let one = found.first(where: { $0.state == "Booted" }) ?? found.first else {
            throw ShellError(command: "simctl list", status: 1, output: "no simulator is called \(device)")
        }
        return one.udid
    }

    private func products(of name: String) -> URL { repository.build.appending(path: name) }

    private func run(_ name: String, _ arguments: [String]) throws -> Outcome {
        let log = repository.build.appending(path: "\(name).log")
        let result = try Shell.result(
            ["xcodebuild"] + arguments + ["-derivedDataPath", products(of: name).path],
            in: repository.root,
            log: log
        )
        let lines = result.text.split(separator: "\n")
        return Outcome(
            succeeded: result.status == 0,
            findings: Self.findings(in: lines, repository: repository),
            log: log,
            summary: lines.last { $0.contains("Test run with") || $0.contains("Executed ") }
                .map { String($0.drop { !$0.isLetter }) }
        )
    }

    /// What the compiler and the tests said of the repository's own files, each once.
    private static func findings(in lines: [Substring], repository: Repository) -> [Finding] {
        var findings: Set<Finding> = []
        for line in lines {
            if let match = line.wholeMatch(of: /(\/.+?):(\d+):\d+: (warning|error): (.*)/) {
                let file = repository.relative(URL(filePath: String(match.output.1)))
                guard !file.hasPrefix("/"), !file.hasPrefix("build/") else { continue }
                findings.insert(
                    Finding(
                        file: file,
                        line: Int(match.output.2) ?? 0,
                        rule: "Compiler",
                        message: String(match.output.4)
                    )
                )
            } else if line.hasPrefix("✘ Test"), line.contains("recorded an issue") {
                findings.insert(Finding(file: "Tests", rule: "Test", message: String(line.dropFirst(2))))
            }
        }
        return findings.sorted { ($0.file, $0.line) < ($1.file, $1.line) }
    }
}
