import Foundation
import SwiftParser
import SwiftSyntax

/// Holds the demo's pages together: what a page is made of stands in several files, and none of them may be forgotten.
///
/// A text in the demo's code has its Turkish in `tr.lproj/<file>.strings`, and one that nothing says any more goes. A
/// file of samples has the Turkish of its descriptions in `tr.lproj/<file>.md`, with a heading for each example. Every
/// example has a description, every name of the page's API is a public one, and a flow for Maestro tries the page.
public enum DemoCheck {
    private static let demo = "Demo/PantrixDemo"
    /// The pages the demo had before; they go one by one, and have their Turkish in the string catalogue.
    private static let earlier = "\(demo)/Earlier/"

    /// Everything that is missing or left over in the demo.
    ///
    /// - Parameter repository: The repository the demo is in.
    public static func findings(in repository: Repository) throws -> [Finding] {
        let api = try Repository.modules.reduce(into: Set<String>()) { names, module in
            let dump = try String(contentsOf: repository.root.appending(path: "API/\(module).txt"), encoding: .utf8)
            names.formUnion(publicNames(in: dump))
        }
        let flows = try repository.files()
            .filter { repository.relative($0).hasPrefix("Demo/Maestro/flows/") }
            .map { try String(contentsOf: $0, encoding: .utf8) }.joined(separator: "\n")
        let files = try repository.swiftFiles(under: demo).filter { !repository.relative($0).hasPrefix(earlier) }
        return try Lint.read(files) { url in
            let file = LintFile(path: repository.relative(url), source: try String(contentsOf: url, encoding: .utf8))
            let name = String(file.name.dropLast(".swift".count))
            var found = translation(of: file, turkish(name, "strings", in: repository))
            if file.path.contains("/Samples/") {
                found += page(in: file, turkish(name, "md", in: repository), api: api, flows: flows)
            }
            return found
        }
    }

    /// The Turkish that stands beside a file, if there is any.
    private static func turkish(_ name: String, _ type: String, in repository: Repository) -> Text? {
        let path = "\(demo)/tr.lproj/\(name).\(type)"
        let text = try? String(contentsOf: repository.root.appending(path: path), encoding: .utf8)
        return text.map { Text(path: path, text: $0) }
    }

    /// A file that is no Swift, read whole.
    struct Text {
        let path: String
        let text: String

        /// The line a piece of it stands on, counted from one.
        func line(of piece: String) -> Int {
            guard let place = text.range(of: piece) else { return 0 }
            return text[..<place.lowerBound].count { $0 == "\n" } + 1
        }
    }

    // MARK: Texts

    /// The texts of a file that have no Turkish, and the Turkish of texts it has no more.
    static func translation(of file: LintFile, _ turkish: Text?) -> [Finding] {
        let said = file.all(FunctionCallExprSyntax.self).compactMap { call -> (String, Int)? in
            guard call.calledName == "String", let text = call.arguments.first, text.label?.text == "localized",
                let literal = text.expression.as(StringLiteralExprSyntax.self)
            else { return nil }
            return (key(of: literal), file.place(of: call).line)
        }
        let known = turkish.map { entries(in: $0.text) } ?? []
        let translated = Set(known.map { plain($0) })
        let missing = said.filter { !translated.contains($0.0) }.map { text, line in
            Finding(file: file.path, line: line, rule: "Untranslated", message: "has no Turkish: \"\(text)\"")
        }
        let texts = Set(said.map(\.0))
        let left = known.filter { !texts.contains(plain($0)) }.map { key in
            Finding(
                file: turkish?.path ?? "",
                line: turkish?.line(of: "\"\(key)\"") ?? 0,
                rule: "Unsaid",
                message: "nothing says \"\(key)\" any more"
            )
        }
        return missing + left
    }

    /// The text of a literal, with a star where a value stands.
    private static func key(of literal: StringLiteralExprSyntax) -> String {
        if let whole = literal.representedLiteralValue { return whole }
        return literal.segments.map { segment in
            switch segment {
            case .stringSegment(let text): unescaped(text.content.text)
            case .expressionSegment: "*"
            }
        }.joined()
    }

    /// The keys of a table of strings, as they are written.
    private static func entries(in table: String) -> [String] {
        table.matches(of: #/(?m)^"((?:[^"\\]|\\.)*)"\s*=/#).map { String($0.output.1) }
    }

    /// A key of a table as `key(of:)` says it: `%lld pages` is `* pages`.
    private static func plain(_ key: String) -> String {
        let value = #/%(?:\d+\$)?(?:@|lld|llu|lf)/#
        let text = unescaped(key)
        guard text.contains(value) else { return text }
        // Beside a value a sign for a hundredth is written twice, or the text is not found.
        let parts = text.replacing(value, with: "*").components(separatedBy: "%%")
        return parts.contains { $0.contains("%") } ? key : parts.joined(separator: "%")
    }

    private static func unescaped(_ text: String) -> String {
        text.replacing(#/\\u\{([0-9A-Fa-f]+)\}/#) { found in
            UInt32(found.output.1, radix: 16).flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? ""
        }
        .replacing("\\n", with: "\n").replacing("\\\"", with: "\"").replacing("\\\\", with: "\\")
    }

    /// The texts that have no Turkish under the very key the compiler gives them, once the demo is built: it knows
    /// which of `%@` and `%lld` a value is, which the code alone does not tell.
    ///
    /// - Parameters:
    ///   - repository: The repository the demo is in.
    ///   - products: Where the demo was built.
    public static func unmatchedKeys(in repository: Repository, builtIn products: URL) throws -> [Finding] {
        struct Texts: Decodable {
            struct Text: Decodable {
                struct Place: Decodable { let startingLine: Int }
                let key: String
                let location: Place
            }
            let source: String
            let tables: [String: [Text]]
        }
        let built =
            FileManager.default.enumerator(at: products, includingPropertiesForKeys: nil)?
            .compactMap { $0 as? URL }.filter { $0.pathExtension == "stringsdata" } ?? []
        return try built.flatMap { file -> [Finding] in
            let texts = try JSONDecoder().decode(Texts.self, from: Data(contentsOf: file))
            let path = repository.relative(URL(filePath: texts.source))
            let name = file.deletingPathExtension().lastPathComponent
            guard path.hasPrefix("\(demo)/"), !path.hasPrefix(earlier),
                let known = turkish(name, "strings", in: repository).map({ Set(entries(in: $0.text).map(unescaped)) })
            else { return [] }
            return texts.tables.values.joined().filter { !known.contains($0.key) }.map { text in
                Finding(
                    file: path,
                    line: text.location.startingLine,
                    rule: "Untranslated",
                    message: "the compiler looks for this key, which the Turkish does not have: \"\(text.key)\""
                )
            }
        }
        .sorted { ($0.file, $0.line) < ($1.file, $1.line) }
    }

    // MARK: Pages

    /// What is missing of the page a file of samples makes.
    ///
    /// - Parameters:
    ///   - file: The file of samples.
    ///   - turkish: The Turkish of its descriptions.
    ///   - api: The names of the library's public declarations.
    ///   - flows: What the flows for Maestro say.
    static func page(in file: LintFile, _ turkish: Text?, api: Set<String>, flows: String) -> [Finding] {
        let structs = Dictionary(
            file.all(StructDeclSyntax.self).map { ($0.name.text, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        var found: [Finding] = []
        func add(_ node: some SyntaxProtocol, _ rule: String, _ message: String) {
            found.append(Finding(file: file.path, line: file.place(of: node).line, rule: rule, message: message))
        }
        for name in apiNames(in: file) where !api.contains(name.text) {
            add(name.node, "UnknownAPI", "\(name.text) is no public declaration of the library")
        }
        let sections = turkish.map { headings(in: $0.text) } ?? []
        var keys: [String] = []
        for example in file.all(FunctionCallExprSyntax.self) where example.calledName == "DemoExample" {
            guard let made = example.trailingClosure?.statements.first?.item.as(FunctionCallExprSyntax.self) else {
                add(example, "Example", "an example is made in the closure: `DemoExample(\"Title\") { NameSample() }`")
                continue
            }
            let name = made.calledName
            let key = name.hasSuffix("Sample") ? String(name.dropLast("Sample".count)) : name
            keys.append(key)
            let docs = structs[name].map { paragraphs(in: documentation(of: $0)) } ?? 0
            if docs == 0 { add(example, "Example", "\(name) says nothing of itself in its documentation") }
            if let section = sections.first(where: { $0.key == key }) {
                if docs > 0, section.paragraphs != docs {
                    let message = "\(key) has \(section.paragraphs) paragraphs in Turkish and \(docs) in English"
                    add(example, "PageText", message)
                }
            } else {
                add(example, "PageText", "\(key) has no `## \(key): …` in its Turkish text")
            }
            let tagged = taggedKey(key)
            if !flows.contains("KEY: \"\(tagged)\"") {
                add(example, "Untried", "no flow in Demo/Maestro opens the card \(tagged)")
            }
        }
        if let turkish {
            for section in sections where !keys.contains(section.key) {
                let line = turkish.line(of: "## \(section.key):")
                let message = "\(file.name) has no example \(section.key)"
                found.append(Finding(file: turkish.path, line: line, rule: "PageText", message: message))
            }
            found += head(of: file, turkish)
        }
        return found
    }

    /// An example's key as its card's tags have it: `view_<key>`, of which a tag keeps 32 letters.
    private static func taggedKey(_ key: String) -> String {
        String("view_\(key.lowercased())".prefix(32).dropFirst("view_".count))
    }

    /// Whether the page's own text says as much in Turkish as in English: its paragraphs, and its features.
    private static func head(of file: LintFile, _ turkish: Text) -> [Finding] {
        guard let page = file.all(EnumDeclSyntax.self).first(where: { $0.name.text.hasSuffix("Samples") }) else {
            return []
        }
        let english = documentation(of: page)
        let own = turkish.text.components(separatedBy: "\n").prefix { !$0.hasPrefix("## ") }
        let counts = [paragraphs(in: english), paragraphs(in: Array(own))]
        guard counts[0] != counts[1] else { return [] }
        let message = "the page has \(counts[1]) paragraphs and features in Turkish and \(counts[0]) in English"
        return [Finding(file: file.path, line: file.place(of: page).line, rule: "PageText", message: message)]
    }

    private static func apiNames(in file: LintFile) -> [(text: String, node: StringLiteralExprSyntax)] {
        file.all(PatternBindingSyntax.self)
            .filter { $0.pattern.trimmedDescription == "api" }
            .flatMap { $0.initializer?.value.all(StringLiteralExprSyntax.self) ?? [] }
            .compactMap { literal in literal.representedLiteralValue.map { ($0, literal) } }
    }

    /// The names in a dump of the public API, without the labels of what they take.
    static func publicNames(in dump: String) -> [String] {
        dump.split(separator: "\n").compactMap { line in
            let parts = line.components(separatedBy: " | ")
            return parts.count > 1 ? String(parts[0].prefix { $0 != "(" }) : nil
        }
    }

    private static func documentation(of node: some SyntaxProtocol) -> [String] {
        node.leadingTrivia.compactMap { piece in
            guard case .docLineComment(let line) = piece else { return nil }
            return String(line.dropFirst(3))
        }
    }

    /// How many paragraphs and items of a list some lines have.
    private static func paragraphs(in lines: [String]) -> Int {
        var count = 0
        var isInside = false
        for line in lines.map({ $0.trimmingCharacters(in: .whitespaces) }) {
            if line.isEmpty {
                isInside = false
            } else if !isInside || line.hasPrefix("- ") {
                count += 1
                isInside = true
            }
        }
        return count
    }

    /// The examples a Turkish text has a heading for, and how much it says of each.
    private static func headings(in text: String) -> [(key: String, paragraphs: Int)] {
        text.components(separatedBy: "\n## ").dropFirst().map { part in
            let lines = part.components(separatedBy: "\n")
            return (String(lines[0].prefix { $0 != ":" }), paragraphs(in: Array(lines.dropFirst())))
        }
    }
}
