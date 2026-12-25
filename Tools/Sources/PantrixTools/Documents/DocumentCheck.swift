import Foundation

/// Reads what is written by hand for people and for coding assistants: the files at the root, the guides in
/// `docs/guides`, and the skill in `ai/skills`. No compiler reads a sentence, and no translator reads its original
/// again.
///
/// A file in English has its Turkish beside it, `x.md` and `x.tr.md`, of the same shape: the same headings, tables,
/// lists and code, and a third line that leads to the other. A link leads to a file there is, and to a heading in it.
/// The names of the library and its calls are as the library has them (`SnippetCheck`).
public enum DocumentCheck {
    /// Everything that is wrong with the documents.
    ///
    /// - Parameter repository: The repository they are in.
    public static func findings(in repository: Repository) throws -> [Finding] {
        let files = try repository.files().filter { $0.pathExtension == "md" }
        let texts = try Dictionary(
            uniqueKeysWithValues: files.map { file in
                let path = repository.relative(file)
                return (path, MarkdownText(path: path, text: try String(contentsOf: file, encoding: .utf8)))
            }
        )
        let samples = try repository.files().compactMap { file -> String? in
            let parts = repository.relative(file).split(separator: "/")
            return parts.count > 2 && ["Samples", "Demo"].contains(parts[0]) ? String(parts[1]) : nil
        }
        var check = SnippetCheck(library: try LibraryIndex(repository))
        check.others.formUnion(
            samples + ["PantrixDemo", "PantrixTestHost", "PantrixTests", "PantrixStage", "PantrixTools"]
        )
        let exists = { (path: String) in
            FileManager.default.fileExists(atPath: repository.root.appending(path: path).path)
        }
        return texts.keys.sorted().flatMap { path -> [Finding] in
            guard let text = texts[path] else { return [] }
            var found: [Finding] = []
            if isInTwoLanguages(path) { found += pair(text, texts) }
            if isInTwoLanguages(path) || path.hasPrefix("ai/") || path.hasPrefix("Samples/") {
                found += links(of: text, texts, exists) + code(of: text, check)
            }
            if path.hasPrefix("ai/skills/"), path.hasSuffix("/SKILL.md") { found += skill(text, texts) }
            return found
        }
    }

    /// Whether a file is one that is kept in English and in Turkish: those at the root but what an assistant reads as
    /// it works here, and the guides.
    private static func isInTwoLanguages(_ path: String) -> Bool {
        if ["AGENTS.md", "CLAUDE.md"].contains(path) { return false }
        return !path.contains("/") || path.hasPrefix("docs/guides/")
    }

    // MARK: Two languages

    private static func isTurkish(_ path: String) -> Bool { path.hasSuffix(".tr.md") }

    private static func other(of path: String) -> String {
        isTurkish(path) ? path.dropLast(".tr.md".count) + ".md" : path.dropLast(".md".count) + ".tr.md"
    }

    static func pair(_ text: MarkdownText, _ texts: [String: MarkdownText]) -> [Finding] {
        let path = other(of: text.path)
        guard let twin = texts[path] else {
            return [Finding(file: text.path, rule: "TwoLanguages", message: "has no \(path) beside it")]
        }
        let name = path.split(separator: "/").last.map(String.init) ?? path
        let line = "\(isTurkish(text.path) ? "English" : "Türkçesi"): [\(name)](./\(name))"
        var found: [Finding] = []
        if !text.lines.prefix(4).contains(line) {
            found.append(
                Finding(file: text.path, line: 3, rule: "TwoLanguages", message: "leads to the other language: \(line)")
            )
        }
        guard isTurkish(text.path) else { return found }
        for kind in MarkdownText.Part.Kind.allCases {
            let turkish = text.parts.filter { $0.kind == kind }
            let english = twin.parts.filter { $0.kind == kind }
            guard turkish != english else { continue }
            let place =
                zip(turkish, english).enumerated().first { $0.element.0 != $0.element.1 }?.offset
                ?? min(turkish.count, english.count)
            let said = turkish.indices.contains(place) ? turkish[place] : nil
            let meant = english.indices.contains(place) ? english[place] : nil
            found.append(
                Finding(
                    file: text.path,
                    line: said?.line ?? 0,
                    rule: "TwoLanguages",
                    message: "the \(kind.rawValue) \(place + 1) is not that of the English, line \(meant?.line ?? 0)"
                        + " (\(turkish.count) here, \(english.count) there)"
                )
            )
        }
        return found
    }

    // MARK: Links

    static func links(
        of text: MarkdownText,
        _ texts: [String: MarkdownText],
        _ exists: (String) -> Bool
    ) -> [Finding] {
        text.links.compactMap { link in
            guard !link.text.contains("://"), !link.text.hasPrefix("mailto:") else { return nil }
            let parts = link.text.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            let path = parts[0].isEmpty ? text.path : resolved(parts[0], from: text.path)
            func finding(_ message: String) -> Finding {
                Finding(file: text.path, line: link.line, rule: "Link", message: message)
            }
            guard exists(path) else { return finding("leads nowhere: \(link.text)") }
            // Both may be named beside one another.
            let beside = text.links.filter { $0.line == link.line }.map { resolved($0.text, from: text.path) }
            if isTurkish(text.path), !isTurkish(path), texts[other(of: path)] != nil, path != other(of: text.path),
                !beside.contains(other(of: path))
            {
                return finding("\(link.text) has a Turkish of its own")
            }
            guard parts.count > 1, let target = texts[path] else { return nil }
            let anchors = target.headings.map { MarkdownText.anchor(of: $0.text) }
            return anchors.contains(parts[1]) ? nil : finding("\(path) has no heading #\(parts[1])")
        }
    }

    /// A path written in a file, from the root of the repository.
    private static func resolved(_ path: String, from file: String) -> String {
        var parts = file.split(separator: "/").dropLast().map(String.init)
        for part in path.split(separator: "/") {
            if part == ".." { _ = parts.popLast() } else if part != "." { parts.append(String(part)) }
        }
        return parts.joined(separator: "/")
    }

    // MARK: Code

    static func code(of text: MarkdownText, _ check: SnippetCheck) -> [Finding] {
        let blocks = text.blocks.filter { $0.language == "swift" }
        let own = blocks.reduce(into: Set<String>()) { $0.formUnion(SnippetCheck.declared(in: $1.code)) }
        var known = check
        known.others.formUnion(own)
        known.added = blocks.reduce(into: []) {
            $0.formUnion(SnippetCheck.added(in: LintFile(path: "", source: $1.code)))
        }
        let inBlocks = blocks.flatMap { block in
            known.problems(in: block.code).map { (block.line + $0.line - 1, $0.message) }
        }
        let inSentences = text.spans.flatMap { span in
            span.text.matches(of: #/\bPantrix\w+(?:\.\w+)*/#).compactMap { name in
                known.problem(ofName: String(name.output)).map { (span.line, $0) }
            }
        }
        return (inBlocks + inSentences).map {
            Finding(file: text.path, line: $0.0, rule: "LibraryName", message: $0.1)
        }
    }

    // MARK: The skill

    /// What makes a folder a skill an assistant takes: a name that is its folder's, a description that is not too long,
    /// and references that are linked, a long one with its sections named at its top.
    static func skill(_ text: MarkdownText, _ texts: [String: MarkdownText]) -> [Finding] {
        let folder = text.path.split(separator: "/").dropLast().joined(separator: "/")
        var found: [Finding] = []
        func add(_ path: String, _ message: String) {
            found.append(Finding(file: path, rule: "Skill", message: message))
        }
        let head = text.lines.prefix(4)
        if !head.contains("name: \(folder.split(separator: "/").last ?? "")") {
            add(text.path, "its name is not its folder's")
        }
        let description = head.first { $0.hasPrefix("description: ") }?.dropFirst("description: ".count) ?? ""
        if description.isEmpty || description.count > 1024 {
            add(text.path, "its description has \(description.count) characters: from 1 to 1024 are taken")
        }
        if text.lines.count > 500 { add(text.path, "is \(text.lines.count) lines long, and 500 are the most") }
        for (path, reference) in texts where path.hasPrefix("\(folder)/references/") {
            if !text.links.contains(where: { resolved($0.text, from: text.path) == path }) {
                add(path, "is linked from nowhere in SKILL.md")
            }
            if reference.lines.count > 100, !reference.lines.prefix(12).contains(where: { $0.hasPrefix("Contents: ") })
            {
                add(path, "is longer than 100 lines and has no `Contents: A · B` at its top")
            }
        }
        return found
    }
}
