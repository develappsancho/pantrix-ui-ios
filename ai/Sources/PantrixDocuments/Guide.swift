import Foundation

/// A guide for apps, as the documents have it: in one language, without the line that leads to the other, and with
/// links that lead to where things stand among the documents.
public struct Guide: Sendable {
    public let key: String
    public let title: String
    /// Its first paragraph: what it is about.
    public let summary: String
    /// What it says, as Markdown.
    public let text: String

    /// The guides in a language, by their keys: `docs/guides/date-time.tr.md` is `date-time`.
    static func all(in folder: LibraryFolder, _ language: DocumentLanguage) throws -> [Guide] {
        try folder.files(in: "docs/guides", endingWith: ".md")
            .filter { $0.hasSuffix(".tr.md") == (language == .turkish) }
            .map { path in
                let name = path.split(separator: "/").last.map(String.init) ?? path
                return Guide(key: String(name.dropLast(language.ending.count)), text: try folder.text(path))
            }
    }

    public init(key: String, text: String) {
        self.key = key
        var lines = text.components(separatedBy: "\n")
        title = String(lines.first?.drop { $0 == "#" || $0 == " " } ?? "")
        if let other = lines.firstIndex(where: { $0.hasPrefix("Türkçesi: ") || $0.hasPrefix("English: ") }), other < 5 {
            lines.removeSubrange(other...(other + 1))
        }
        self.text = Self.linked(lines.joined(separator: "\n"))
        summary =
            DocText(Array(lines.dropFirst())).blocks.lazy.compactMap { block in
                if case .text(let text) = block, !text.hasPrefix("#") { text } else { nil }
            }.first ?? ""
    }

    /// The text with links between guides that lead to the document in the same language, and with links to the rest of
    /// the repository that lead to where it is read.
    private static func linked(_ text: String) -> String {
        text.replacing(#/\]\(([^)\s:]+)\)/#) { link in
            let target = String(link.output.1)
            if target.hasPrefix("#") { return "](\(target))" }
            if target.hasPrefix("./"), !target.dropFirst(2).contains("/") {
                return "](\(target.replacingOccurrences(of: ".tr.md", with: ".md")))"
            }
            var path = ["docs", "guides"]
            for part in target.split(separator: "/") {
                if part == ".." { _ = path.popLast() } else if part != "." { path.append(String(part)) }
            }
            return "](\(LibraryFolder.address)/blob/main/\(path.joined(separator: "/")))"
        }
    }
}
