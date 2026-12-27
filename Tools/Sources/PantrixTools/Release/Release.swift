import Foundation

/// A release of the library, which is a tag of this repository: an app's package manager takes the package by it.
///
/// It writes the version into the files that say it, and says what is left to do. The commit, the tag and the push are
/// the owner's: nothing here writes to git.
public struct Release {
    /// Why a version cannot be released.
    public struct Problem: Error, CustomStringConvertible {
        public let description: String

        public init(description: String) { self.description = description }
    }

    private static let address = "https://github.com/develappsancho/pantrix-ui-ios"

    let repository: Repository
    let version: Version

    /// - Parameters:
    ///   - version: The version, such as `1.0.0`.
    ///   - repository: The repository to release.
    /// - Throws: Where that is no version.
    public init(_ version: String, of repository: Repository) throws {
        guard let version = Version(version) else {
            throw Problem(description: "“\(version)” is no version: it is three numbers, such as 1.0.0")
        }
        self.version = version
        self.repository = repository
    }

    // MARK: Preparing

    /// Writes the version into the changelogs, the readmes, the skill and the demo.
    ///
    /// - Parameters:
    ///   - date: The day of the release.
    ///   - mayAdd: Whether a patch may add something, which the maintainer says for a small addition.
    /// - Returns: What is left for the owner to do.
    /// - Throws: Where the version is out of order, or has nothing to say.
    public func prepare(on date: Date = .now, mayAdd: Bool = false) throws -> [String] {
        let tags = try Shell.run(["git", "tag", "--list"], in: repository.root).split(separator: "\n").map(String.init)
        let last = tags.compactMap(Version.init).max()
        let day = date.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        var texts: [String: String] = [:]
        for (path, unreleased) in [("CHANGELOG.md", "Unreleased"), ("CHANGELOG.tr.md", "Yayınlanmamış")] {
            let changelog = Changelog(try text(of: path))
            let entries = changelog.section(unreleased) ?? ""
            if path == "CHANGELOG.md" {
                let broken = try last.map(broken(since:)) ?? []
                try Self.check(version, after: last, saying: entries, broken: broken, mayAdd: mayAdd)
            }
            texts[path] = changelog.releasing(version, from: unreleased, on: day)
        }
        let followed = try JSONDecoder().decode(
            Followed.self,
            from: Data(contentsOf: repository.root.appending(path: "Parity/pin.json"))
        )
        for path in ["README.md", "README.tr.md"] {
            texts[path] = try Self.mapping(version, to: followed.version, in: text(of: path))
        }
        for path in try documents() {
            let text = try texts[path] ?? text(of: path)
            texts[path] = text.replacing(#/(pantrix-ui-ios", from: ")\d+\.\d+\.\d+(")/#) {
                "\($0.output.1)\(version)\($0.output.2)"
            }
        }
        let demo = "Demo/Config/Demo.xcconfig"
        texts[demo] = try text(of: demo).replacing(
            #/(?m)^MARKETING_VERSION = .*$/#,
            with: "MARKETING_VERSION = \(version)"
        )
        for (path, text) in texts where try text != self.text(of: path) {
            try text.write(to: repository.root.appending(path: path), atomically: true, encoding: .utf8)
        }
        return [
            "Read what it says of \(version) in CHANGELOG.md and CHANGELOG.tr.md, and run ./pantrix check.",
            "Commit it: [RELEASE][Prepare \(version)], and push main.",
            "Try it as an app takes it: ./pantrix release try \(version) --revision <the commit>.",
            "Tag that commit and push the tag: git tag \(version) && git push origin \(version).",
            "Write its documents: ./pantrix release documents \(version).",
            "Write the release: ./pantrix release notes \(version), and the command it gives."
        ]
    }

    private struct Followed: Decodable { let version: String }

    /// Whether a version may come after the last one, by what has changed.
    ///
    /// - Parameters:
    ///   - version: The version.
    ///   - last: The last one that was released, or nil for the first release.
    ///   - entries: What the changelog has under Unreleased.
    ///   - broken: The calls that compiled with the last one and no longer do.
    ///   - mayAdd: Whether a patch may add something.
    static func check(
        _ version: Version,
        after last: Version?,
        saying entries: String,
        broken: [String],
        mayAdd: Bool = false
    ) throws {
        guard entries.contains("- ") else { throw Problem(description: "CHANGELOG.md has nothing under Unreleased") }
        guard let last else { return }
        guard version > last else {
            throw Problem(description: "\(version) does not come after \(last), the last release")
        }
        guard version.major == last.major else { return }
        guard broken.isEmpty else {
            throw Problem(
                description: "\(version) may break no call that compiles with \(last), and these no longer do:\n  "
                    + broken.joined(separator: "\n  ")
            )
        }
        if version.minor == last.minor, entries.contains("### Added"), !mayAdd {
            throw Problem(
                description: "what is added comes in \(last.major).\(last.minor + 1).0 and not in \(version), "
                    + "unless it is small and --with-additions says so"
            )
        }
    }

    /// The calls that compiled with a release and no longer do, by the dumps of the public API.
    private func broken(since last: Version) throws -> [String] {
        try Repository.modules.flatMap { module in
            let path = "API/\(module).txt"
            return PublicAPI.broken(
                from: try Shell.run(["git", "show", "\(last):\(path)"], in: repository.root),
                to: PublicAPI.symbols(in: try text(of: path), of: module)
            )
        }
    }

    /// The table of a readme with the version's row: which release of the Compose Multiplatform library it follows.
    static func mapping(_ version: Version, to followed: String, in readme: String) -> String {
        let row = "| \(version) | \(followed) |"
        var lines = readme.components(separatedBy: "\n")
        if let old = lines.firstIndex(where: { $0.hasPrefix("| \(version) ") }) {
            lines[old] = row
        } else if let head = lines.firstIndex(where: { $0.hasPrefix("| pantrix-ui-ios |") }) {
            // The newest stands first, under the table's head.
            lines.insert(row, at: head + 2)
        }
        return lines.joined(separator: "\n")
    }

    /// The documents that tell an app which version to take.
    private func documents() throws -> [String] {
        try repository.files().map(repository.relative).filter { path in
            path.hasSuffix(".md")
                && (!path.contains("/") || path.hasPrefix("docs/guides/") || path.hasPrefix("ai/skills/"))
        }
    }

    private func text(of path: String) throws -> String {
        try String(contentsOf: repository.root.appending(path: path), encoding: .utf8)
    }

    // MARK: The notes

    /// Writes the release's notes, as GitHub shows them, out of the changelog.
    ///
    /// - Returns: The file, from the root of the repository.
    public func notes() throws -> String {
        guard let section = Changelog(try text(of: "CHANGELOG.md")).section("\(version)") else {
            throw Problem(
                description: "CHANGELOG.md has no \(version): ./pantrix release prepare \(version) comes first"
            )
        }
        let notes = """
            \(Self.unwrapped(section))

            ### Taking it

            ```swift
            .package(url: "\(Self.address)", from: "\(version)")
            ```

            In Xcode: **File → Add Package Dependencies…**, with `\(Self.address)`.
            [What changed, in Turkish](\(Self.address)/blob/\(version)/CHANGELOG.tr.md)

            """
        let file = repository.build.appending(path: "release/notes-\(version).md")
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try notes.replacing(#/\]\(\.\/([^)]+)\)/#) { "](\(Self.address)/blob/\(version)/\($0.output.1))" }
            .write(to: file, atomically: true, encoding: .utf8)
        return repository.relative(file)
    }

    /// The text with each paragraph and each item of a list on one line: GitHub breaks a line of a release's notes
    /// where the file does.
    static func unwrapped(_ text: String) -> String {
        var lines: [String] = []
        for line in text.components(separatedBy: "\n") {
            let words = line.trimmingCharacters(in: .whitespaces)
            let starts = words.isEmpty || words.hasPrefix("- ") || words.hasPrefix("#") || words.hasPrefix("|")
            if starts || lines.last?.isEmpty ?? true || lines.last?.hasPrefix("#") == true {
                lines.append(words)
            } else {
                lines[lines.count - 1] += " " + words
            }
        }
        return lines.joined(separator: "\n")
    }
}

/// A version of three numbers.
public struct Version: Comparable, CustomStringConvertible, Sendable {
    let major: Int
    let minor: Int
    let patch: Int

    init?(_ text: String) {
        guard let match = text.wholeMatch(of: #/(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)/#),
            let major = Int(match.output.1), let minor = Int(match.output.2), let patch = Int(match.output.3)
        else { return nil }
        (self.major, self.minor, self.patch) = (major, minor, patch)
    }

    public var description: String { "\(major).\(minor).\(patch)" }

    public static func < (one: Version, other: Version) -> Bool {
        (one.major, one.minor, one.patch) < (other.major, other.minor, other.patch)
    }
}

/// A changelog by its versions, each under a title of its own: `## [1.0.0] - 2026-12-25`.
struct Changelog {
    let text: String

    init(_ text: String) { self.text = text }

    /// What stands under a version's title, or nil where there is no such version.
    func section(_ version: String) -> String? {
        guard let title = text.range(of: "\n## [\(version)]") else { return nil }
        let rest = text[title.upperBound...].drop { $0 != "\n" }
        return rest[..<(rest.range(of: "\n## [")?.lowerBound ?? rest.endIndex)]
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The changelog with what was under Unreleased under a version, and nothing under Unreleased.
    func releasing(_ version: Version, from unreleased: String, on day: String) -> String {
        text.replacingOccurrences(
            of: "\n## [\(unreleased)]\n",
            with: "\n## [\(unreleased)]\n\n## [\(version)] - \(day)\n"
        )
    }
}
