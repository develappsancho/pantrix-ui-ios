import Foundation

/// How much of each module the tests run through, and how much each module adds to an app.
public struct Measure {
    /// A module's numbers.
    public struct Module: Equatable, Sendable {
        public let name: String
        /// How many of the module's lines the tests ran, and how many it has.
        public var coveredLines = 0
        public var lines = 0
        /// The code and the data of the release build for a device, before an app's linker leaves out what it does not
        /// use.
        public var codeBytes = 0
        /// The files that come with it, such as a font.
        public var resourceBytes = 0

        public var coverage: Double { lines == 0 ? 0 : Double(coveredLines) / Double(lines) * 100 }

        /// The module's line of the report.
        public var description: String {
            let padded = name.padding(toLength: 20, withPad: " ", startingAt: 0)
            return padded + String(format: "%5.1f%% of %5d lines", coverage, lines)
                + String(
                    format: "   %6.1f KB of code   %5.1f KB of files",
                    kilobytes(codeBytes),
                    kilobytes(resourceBytes)
                )
        }

        private func kilobytes(_ bytes: Int) -> Double { Double(bytes) / 1000 }
    }

    /// The least of a module's lines that the tests are to run through, in a hundred.
    static let leastCoverage = 88.0

    /// The most code and data a module is to have, in kilobytes, before an app's linker leaves out what it does not
    /// use. The owner sets it: the components' grows with each stage of the plan.
    static let budgets = ["PantrixFoundation": 1200, "PantrixComponents": 7200, "PantrixCharts": 2200]

    let repository: Repository

    /// The modules the tests run through too little of, and the ones that are larger than they are to be. One with no
    /// code yet is none of them.
    ///
    /// - Parameter modules: What was measured.
    static func findings(for modules: [Module]) -> [Finding] {
        modules.flatMap { module -> [Finding] in
            var findings: [Finding] = []
            if module.lines > 0, module.coverage < leastCoverage {
                let message = String(
                    format: "the tests run through %.1f%% of it, and are to run through %.0f%%",
                    module.coverage,
                    leastCoverage
                )
                findings.append(Finding(file: "Sources/\(module.name)", rule: "Coverage", message: message))
            }
            if let budget = budgets[module.name], module.codeBytes > budget * 1000 {
                let message = "it has \(module.codeBytes / 1000) KB of code, and is to have \(budget) at the most"
                findings.append(Finding(file: "Sources/\(module.name)", rule: "Size", message: message))
            }
            return findings
        }
    }

    public init(repository: Repository) { self.repository = repository }

    /// Measures every module, from a release build and a test run that were just made.
    ///
    /// - Parameters:
    ///   - products: The folder the release build put its products in.
    ///   - tests: The folder the test run kept its own products and its profile in.
    public func modules(products: URL, tests: URL) throws -> [Module] {
        let covered = try coverage(in: tests)
        return try Repository.modules.map { name in
            var module = covered[name] ?? Module(name: name)
            let size = try Shell.run(["xcrun", "size", products.appending(path: "\(name).o").path])
            module.codeBytes = Self.codeBytes(in: size)
            let files = products.appending(path: "pantrix-ui-ios_\(name).bundle")
            module.resourceBytes = try Self.bytes(of: files)
            return module
        }
    }

    /// The code and the data of the table `size` writes: the names of its columns, and the numbers under them.
    static func codeBytes(in table: String) -> Int {
        let rows = table.split(separator: "\n").map { $0.split(separator: "\t").map { $0.filter { $0 != " " } } }
        guard rows.count > 1 else { return 0 }
        return zip(rows[0], rows[1]).filter { ["__TEXT", "__DATA"].contains($0.0) }.compactMap { Int($0.1) }.reduce(
            0,
            +
        )
    }

    private static func bytes(of folder: URL) throws -> Int {
        let files = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.fileSizeKey])
        var bytes = 0
        while let file = files?.nextObject() as? URL {
            bytes += try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        }
        return bytes
    }

    /// What the test run's profile says of the files under `Sources/`. Xcode's own report leaves out a package that is
    /// linked into the tests.
    private func coverage(in tests: URL) throws -> [String: Module] {
        let profiles = tests.appending(path: "Build/ProfileData")
        let runs = try FileManager.default.contentsOfDirectory(at: profiles, includingPropertiesForKeys: nil)
        guard
            let profile = runs.map({ $0.appending(path: "Coverage.profdata") })
                .first(where: { FileManager.default.fileExists(atPath: $0.path) })
        else { throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: profiles.path]) }
        let bundle = "Build/Products/Debug-iphonesimulator/PantrixTestHost.app/PlugIns/PantrixTests.xctest/PantrixTests"
        let report = try Shell.result(
            [
                "xcrun", "llvm-cov", "export", "-summary-only", "-instr-profile", profile.path,
                tests.appending(path: bundle).path
            ],
            mergesErrors: false
        )
        return try Self.coverage(in: report.output)
    }

    static func coverage(in report: Data) throws -> [String: Module] {
        struct Report: Decodable {
            struct Lines: Decodable {
                let count: Int
                let covered: Int
            }
            struct Summary: Decodable { let lines: Lines }
            struct File: Decodable {
                let filename: String
                let summary: Summary
            }
            struct Export: Decodable { let files: [File] }
            let data: [Export]
        }
        var modules: [String: Module] = [:]
        for file in try JSONDecoder().decode(Report.self, from: report).data.flatMap(\.files)
        // Xcode's previews are drawn by a person who looks at them, and no app has them.
        where !file.filename.hasSuffix("Previews.swift") {
            guard let name = Repository.modules.first(where: { file.filename.contains("/Sources/\($0)/") }) else {
                continue
            }
            modules[name, default: Module(name: name)].lines += file.summary.lines.count
            modules[name, default: Module(name: name)].coveredLines += file.summary.lines.covered
        }
        return modules
    }
}
