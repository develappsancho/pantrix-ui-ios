import Foundation

/// Looks for what must not stand in a public repository, whose whole history anyone can read: a path of somebody's
/// machine, a personal address, a signing team or a key.
public enum PublicContent {
    private static let binary: Set = ["png", "ttf", "otf", "jpg", "pdf", "xcuserstate"]
    /// Addresses at these stand for no one.
    private static let examples: Set = ["example.com", "company.com"]

    /// What stands in the repository's files and should not.
    ///
    /// - Parameter repository: The repository to read.
    public static func findings(in repository: Repository) throws -> [Finding] {
        try repository.files().filter { !binary.contains($0.pathExtension) }.flatMap { file in
            findings(in: String(decoding: try Data(contentsOf: file), as: UTF8.self), path: repository.relative(file))
        }
    }

    static func findings(in text: String, path: String) -> [Finding] {
        text.split(separator: "\n", omittingEmptySubsequences: false).enumerated().flatMap { index, line in
            messages(for: String(line)).map {
                Finding(file: path, line: index + 1, rule: "PublicContent", message: $0)
            }
        }
    }

    private static func messages(for line: String) -> [String] {
        var messages: [String] = []
        if line.contains(/\/(Users|home)\/[A-Za-z0-9]/) || line.contains(/\/private\/(tmp|var)\/[a-z]/) {
            messages.append("a path of one machine")
        }
        // The search tries every letter of a line again, which a long one without an @ is spared.
        if line.utf8.contains(UInt8(ascii: "@")) {
            for match in line.matches(of: /[A-Za-z0-9._%+\-]+@([A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[a-z]{2,})/)
            // `.example` is nobody's: it is set aside for examples (RFC 2606).
            where !examples.contains(String(match.output.1)) && !match.output.1.hasSuffix(".example") {
                messages.append("an address: \(match.output.0)")
            }
        }
        if line.contains(/DEVELOPMENT_TEAM\s*=\s*"?[A-Z0-9]{6,}/) {
            messages.append("a signing team, which belongs in Demo/Config/Local.xcconfig")
        }
        if line.contains(/-{5}BEGIN [A-Z ]*PRIVATE KEY/)
            || line.contains(/\b(ghp_|github_pat_|AKIA|xox[bp]-)[A-Za-z0-9]{8,}/)
        {
            messages.append("a key")
        }
        return messages
    }
}
