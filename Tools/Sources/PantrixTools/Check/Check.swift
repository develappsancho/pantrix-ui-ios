import Foundation

/// Everything a change has to pass, in one command: what is read first, then the builds and the tests side by side,
/// then what is compared with the library as it was built.
public struct Check {
    /// The most columns a line of Swift has, as `.swift-format` says too.
    private static let lineLength = 120

    private let repository: Repository
    private let say: (String) -> Void

    /// - Parameters:
    ///   - repository: The repository to check.
    ///   - say: Takes each line the check has to say.
    public init(repository: Repository, say: @escaping (String) -> Void) {
        self.repository = repository
        self.say = say
    }

    /// Runs the check and gives whether everything passed.
    ///
    /// - Parameters:
    ///   - device: The simulator the tests run on.
    ///   - builds: Whether to build and test too, or only to read the files.
    public func run(on device: String, builds: Bool = true) async throws -> Bool {
        var passed = try report("Format", format())
        passed = try report("Lint", Lint.findings(in: repository) + demoFindings()) && passed
        passed = try report("Public content", PublicContent.findings(in: repository)) && passed
        passed = try report("Documents", DocumentCheck.findings(in: repository)) && passed
        guard builds else { return passed }

        let xcode = Xcode(repository: repository)
        async let library = Self.detached { try xcode.buildLibrary() }
        async let demo = Self.detached { try xcode.buildDemo() }
        async let tests = Self.detached { try xcode.testWithCoverage(on: device) }
        let built = try await library
        let tested = try await tests
        passed = report("Library", built) && passed
        let shown = try await demo
        passed = report("Demo", shown) && passed
        if shown.succeeded {
            let keys = try DemoCheck.unmatchedKeys(in: repository, builtIn: repository.build.appending(path: "demo"))
            passed = report("Demo's texts", keys) && passed
        }
        passed = report("Tests", tested) && passed
        passed = try report("Documents for assistants", assistantDocuments(["swift", "test"])) && passed
        passed = try report("Server for assistants", assistantDocuments(["swift", "test"], of: "ai/mcp")) && passed
        guard built.succeeded else { return false }
        if tested.succeeded { passed = try reportMeasures(of: xcode) && passed }

        let symbols = try symbols(of: xcode)
        passed = try report("Public API", PublicAPI(repository: repository).findings(for: symbols)) && passed
        let outcome = try parity(with: symbols)
        passed = report("Parity", outcome.findings) && passed
        say("  " + (outcome.report.split(separator: "\n").first.map(String.init) ?? ""))
        return passed
    }

    /// Runs a command of a package in `ai/`, which writes the library for coding assistants, and says what went wrong.
    ///
    /// - Parameters:
    ///   - command: The command, without the package it is for.
    ///   - package: The package: the documents, or the server that answers out of them.
    public func assistantDocuments(_ command: [String], of package: String = "ai") throws -> [Finding] {
        let run = command.prefix(2) + ["--package-path", package] + command.dropFirst(2)
        let result = try Shell.result(Array(run), in: repository.root)
        guard result.status != 0 else { return [] }
        let said = result.text.split(separator: "\n").filter { $0.contains("✘") || $0.contains("error:") }
        return (said.isEmpty ? result.text.split(separator: "\n").suffix(3) : said).map {
            Finding(file: package, rule: "Documents", message: String($0))
        }
    }

    /// What breaks a rule in the demo, as an app that is held to them, and what is missing of its pages.
    public func demoFindings() throws -> [Finding] {
        try AppLint.findingsInDemo(of: repository) + DemoCheck.findings(in: repository)
    }

    /// Measures each module and says it: the lines the tests run through, and what the module adds to an app.
    ///
    /// - Parameter device: The simulator the tests run on.
    public func measure(on device: String) async throws -> Bool {
        let xcode = Xcode(repository: repository)
        async let library = Self.detached { try xcode.buildLibrary() }
        async let tests = Self.detached { try xcode.testWithCoverage(on: device) }
        var passed = report("Library", try await library)
        passed = report("Tests", try await tests) && passed
        return try passed && reportMeasures(of: xcode)
    }

    /// Says each module's numbers and gives whether the tests run through enough of it.
    private func reportMeasures(of xcode: Xcode) throws -> Bool {
        let modules = try Measure(repository: repository).modules(products: xcode.released, tests: xcode.covered)
        let passed = report("Coverage and size", Measure.findings(for: modules))
        modules.filter { $0.lines > 0 }.forEach { say("  " + $0.description) }
        return passed
    }

    /// Each module's public symbols, out of the graphs the library's build wrote.
    ///
    /// - Parameter xcode: The build that wrote them.
    public func symbols(of xcode: Xcode) throws -> [String: [SwiftSymbol]] {
        try Dictionary(
            uniqueKeysWithValues: Repository.modules.map { ($0, try SymbolGraph.symbols(of: $0, in: xcode.graphs)) }
        )
    }

    /// Compares the library with the Compose Multiplatform library's and writes what is still to be written into
    /// `build/parity.txt`.
    ///
    /// - Parameter symbols: Each module's public symbols.
    public func parity(with symbols: [String: [SwiftSymbol]]) throws -> ParityCheck.Outcome {
        let store = ParityStore(repository: repository)
        let outcome = try store.check().compare(store.declarations(), with: symbols.values.flatMap { $0 })
        try FileManager.default.createDirectory(at: repository.build, withIntermediateDirectories: true)
        try outcome.report.write(to: repository.build.appending(path: "parity.txt"), atomically: true, encoding: .utf8)
        return outcome
    }

    /// What Xcode's own formatter would write another way, and the comments it leaves too long.
    public func format() throws -> [Finding] {
        let files = try repository.files().filter { $0.pathExtension == "swift" }.map(\.path)
        let long = try files.flatMap { path in
            try String(contentsOfFile: path, encoding: .utf8).split(separator: "\n", omittingEmptySubsequences: false)
                .enumerated().filter { $0.element.count > Self.lineLength }
                .map { index, line in
                    Finding(
                        file: repository.relative(URL(filePath: path)),
                        line: index + 1,
                        rule: "LineLength",
                        message: "\(line.count) columns, and \(Self.lineLength) are the most"
                    )
                }
        }
        let result = try Shell.result(
            ["xcrun", "swift-format", "lint", "--strict", "--parallel"] + files,
            in: repository.root
        )
        return long
            + result.text.split(separator: "\n").compactMap { line in
                guard let match = line.wholeMatch(of: /(.+?):(\d+):\d+: (?:warning|error): (.*)/) else { return nil }
                return Finding(
                    file: repository.relative(URL(filePath: String(match.output.1), relativeTo: repository.root)),
                    line: Int(match.output.2) ?? 0,
                    rule: "swift-format",
                    message: String(match.output.3)
                )
            }
    }

    /// Writes every Swift file the way Xcode's own formatter does, its comments no wider than its code.
    public func reformat() throws {
        let files = try repository.files().filter { $0.pathExtension == "swift" }.map(\.path)
        for path in files {
            let source = try String(contentsOfFile: path, encoding: .utf8)
            let wrapped = CommentWrapper.wrapped(source, width: Self.lineLength)
            if wrapped != source { try wrapped.write(toFile: path, atomically: true, encoding: .utf8) }
        }
        try Shell.run(["xcrun", "swift-format", "format", "--in-place", "--parallel"] + files, in: repository.root)
    }

    /// Says what a step found and gives whether it found nothing.
    ///
    /// - Parameters:
    ///   - step: The step's name.
    ///   - findings: What it found.
    @discardableResult
    public func report(_ step: String, _ findings: [Finding]) -> Bool {
        say("\(findings.isEmpty ? "✔" : "✘") \(step)\(findings.isEmpty ? "" : ": \(findings.count)")")
        findings.forEach { say("  \($0)") }
        return findings.isEmpty
    }

    /// Says how a build or a test run ended and gives whether it passed: a warning is a finding too.
    ///
    /// - Parameters:
    ///   - step: The step's name.
    ///   - outcome: How it ended.
    @discardableResult
    public func report(_ step: String, _ outcome: Xcode.Outcome) -> Bool {
        let passed = outcome.succeeded && outcome.findings.isEmpty
        say("\(passed ? "✔" : "✘") \(step)\(outcome.summary.map { ": \($0)" } ?? "")")
        outcome.findings.forEach { say("  \($0)") }
        if !passed { say("  the whole log: \(repository.relative(outcome.log))") }
        return passed
    }

    /// Runs work that waits for another program off the threads that everything else shares.
    private static func detached<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value
    ) async throws -> Value {
        try await withCheckedThrowingContinuation { continuation in
            Thread.detachNewThread { continuation.resume(with: Result { try work() }) }
        }
    }
}
