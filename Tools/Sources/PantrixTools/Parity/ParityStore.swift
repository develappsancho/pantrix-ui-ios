import CryptoKit
import Foundation

/// The files of `Parity/`: the commit that is followed, and what was read out of the Compose Multiplatform library
/// there.
///
/// That library's repository is not public. What the check needs of it is therefore kept here, and only moving the pin
/// needs a checkout of it.
public struct ParityStore {
    /// The commit of the Compose Multiplatform library that this library follows.
    public struct Pin: Codable {
        public var commit: String
        public var version: String
        /// The digest of the file that has the phrases of time, `PantrixTimeWords`. They are functions and no words
        /// that can be read, and `TimeWordsTests` holds the same phrases by hand: another digest says to look at it.
        public var timeWords: String?
    }

    private struct API: Codable {
        var module: String
        var declarations: [KotlinDeclaration]
    }

    /// The Kotlin modules that are followed, by the Swift module that answers each.
    static let modules = ["foundation", "components", "testing"]

    let repository: Repository
    private var folder: URL { repository.root.appending(path: "Parity") }

    public init(repository: Repository) { self.repository = repository }

    public func pin() throws -> Pin {
        try JSONDecoder().decode(Pin.self, from: Data(contentsOf: folder.appending(path: "pin.json")))
    }

    /// The public declarations of the Kotlin library at the pin.
    public func declarations() throws -> [KotlinDeclaration] {
        let data = try Data(contentsOf: folder.appending(path: "api.json"))
        return try JSONDecoder().decode([API].self, from: data).flatMap(\.declarations)
    }

    /// The check, on the lists the repository keeps.
    public func check() throws -> ParityCheck {
        func text(_ name: String) throws -> String {
            try String(contentsOf: folder.appending(path: name), encoding: .utf8)
        }
        return try ParityCheck(
            mapping: text("mapping.txt"),
            known: text("known-differences.txt"),
            complete: text("complete.txt")
        )
    }

    /// Reads the Compose Multiplatform library at a commit and writes what the check needs of it.
    ///
    /// - Parameters:
    ///   - commit: The commit to follow from now on, or nil to read the pinned one again.
    ///   - checkout: A checkout of the library. It is only read, by git.
    /// - Returns: A line for each file written, with what it holds.
    public func follow(_ commit: String?, in checkout: URL) throws -> [String] {
        let wanted = try commit ?? pin().commit
        let full = try Shell.run(["git", "rev-parse", "--verify", "\(wanted)^{commit}"], in: checkout)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let copy = FileManager.default.temporaryDirectory.appending(path: "pantrix-parity-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: copy, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: copy) }
        let archive = copy.appending(path: "library.tar")
        let tokens = "tooling/design-system/project/tokens.json"
        try Shell.run(
            ["git", "archive", "--output", archive.path, full, "version.properties", tokens]
                + Self.modules.flatMap { ["ui/\($0)/api", "ui/\($0)/src/commonMain", "ui/\($0)/src/iosMain"] },
            in: checkout
        )
        try Shell.run(["tar", "-xf", archive.path, "-C", copy.path])

        var api: [API] = []
        for module in Self.modules {
            let base = copy.appending(path: "ui/\(module)")
            let declarations = try Self.declarations(under: base.appending(path: "src"))
            let dump = try KotlinDump(
                String(contentsOf: base.appending(path: "api/\(module).klib.api"), encoding: .utf8)
            )
            let missing = dump.missing(from: declarations)
            guard missing.isEmpty else {
                let list = missing.map { "\n  \($0)" }.joined()
                throw ParityMapping.Problem(
                    description: "The reader and the ABI dump of `\(module)` do not agree:\(list)"
                )
            }
            api.append(API(module: module, declarations: declarations))
        }
        let languages = copy.appending(path: "ui/foundation/src/commonMain/kotlin/com/pantrixui/foundation/l10n")
        let words = try KotlinWords(
            String(contentsOf: languages.appending(path: "PantrixStrings.kt"), encoding: .utf8)
        )
        let phrases = try Self.digest(of: Data(contentsOf: languages.appending(path: "PantrixTimeWords.kt")))
        let kept = try pin().timeWords
        let version = try String(contentsOf: copy.appending(path: "version.properties"), encoding: .utf8)
            .split(separator: "\n").first { $0.hasPrefix("version=") }?.dropFirst("version=".count)

        try write(Pin(commit: full, version: String(version ?? ""), timeWords: phrases), to: "pin.json")
        try writeAPI(api)
        try write(words.packs, to: "words.json")
        try Data(contentsOf: copy.appending(path: tokens)).write(to: folder.appending(path: "tokens.json"))
        let counts = api.map { "\($0.module) \($0.declarations.count)" }.joined(separator: ", ")
        let packs = words.packs.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value.count)" }.joined(separator: ", ")
        return [
            "pin.json: \(full.prefix(8)), \(version ?? "no version")",
            "api.json: \(counts) declarations, as many as the ABI dumps have",
            "words.json: \(packs) words; not words: \(words.unread.sorted().joined(separator: ", "))",
            "tokens.json"
        ]
            + (kept == nil || kept == phrases
                ? [] : ["The phrases of time changed: compare PantrixTimeWords.kt with TimeWordsTests by hand"])
    }

    /// The SHA-256 of a file, in hexadecimal digits.
    static func digest(of data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Puts the followed library's own pictures of iOS where the tests lay the components over them, `build/compose`:
    /// the ones of the pinned commit, whatever its checkout is at. Without a checkout there are none to compare with.
    ///
    /// - Parameter checkout: A checkout of the library. It is only read, by git.
    public func takePictures(from checkout: URL) throws {
        let folder = repository.build.appending(path: "compose")
        let (taken, wanted) = (folder.appending(path: "commit"), try pin().commit)
        guard (try? String(contentsOf: taken, encoding: .utf8)) != wanted else { return }
        // Another commit's are no measure, with a checkout or without.
        try? FileManager.default.removeItem(at: folder)
        guard FileManager.default.fileExists(atPath: checkout.path) else { return }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let (archive, pictures) = (
            folder.appending(path: "pictures.tar"), "ui/components/screenshots/iosSimulatorArm64"
        )
        try Shell.run(["git", "archive", "--output", archive.path, wanted, pictures], in: checkout)
        try Shell.run(["tar", "-xf", archive.path, "--strip-components", "4", "-C", folder.path])
        try FileManager.default.removeItem(at: archive)
        try wanted.write(to: taken, atomically: true, encoding: .utf8)
    }

    static func declarations(under folder: URL) throws -> [KotlinDeclaration] {
        var files: [URL] = []
        let walk = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)
        while let file = walk?.nextObject() as? URL {
            // The previews are private, but for the frames they stand in.
            if file.pathExtension == "kt" { files.append(file) }
        }
        return try files.sorted { $0.path < $1.path }
            .flatMap { try KotlinReader.declarations(in: String(contentsOf: $0, encoding: .utf8)) }
            .sorted { ($0.path, $0.parameters?.count ?? 0) < ($1.path, $1.parameters?.count ?? 0) }
    }

    private func write(_ value: some Encodable, to name: String) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let text = Self.visible(String(decoding: try encoder.encode(value), as: UTF8.self))
        try (text + "\n").write(to: folder.appending(path: name), atomically: true, encoding: .utf8)
    }

    /// Writes the declarations a line each, so that a moved pin shows what changed line by line.
    private func writeAPI(_ api: [API]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let modules = try api.map { module in
            let lines = try module.declarations.map { "  " + String(decoding: try encoder.encode($0), as: UTF8.self) }
            return "{\"module\":\"\(module.module)\",\"declarations\":[\n\(lines.joined(separator: ",\n"))\n]}"
        }
        let text = Self.visible("[\n\(modules.joined(separator: ",\n"))\n]\n")
        try text.write(to: folder.appending(path: "api.json"), atomically: true, encoding: .utf8)
    }

    /// The text with each mark that shows nothing, such as a no-break space, written as JSON's escape.
    static func visible(_ text: String) -> String {
        var written = ""
        for scalar in text.unicodeScalars {
            let category = scalar.properties.generalCategory
            if category == .format || (category == .spaceSeparator && scalar != " ") {
                written += scalar.utf16.map {
                    "\\u" + String(repeating: "0", count: 4 - String($0, radix: 16).count) + String($0, radix: 16)
                }.joined()
            } else {
                written.unicodeScalars.append(scalar)
            }
        }
        return written
    }
}
