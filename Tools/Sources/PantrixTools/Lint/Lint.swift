import Foundation
import SwiftParser
import SwiftSyntax
import Synchronization

/// A Swift file, read for the rules.
struct LintFile {
    /// The path in the repository.
    let path: String
    let tree: SourceFileSyntax
    private let converter: SourceLocationConverter
    private let lines: [Substring]
    /// Every node of the file by its kind, in the order they are written: the tree is walked once for all the rules.
    private let nodes: [SyntaxKind: [Syntax]]

    init(path: String, source: String) {
        self.path = path
        tree = Parser.parse(source: source)
        converter = SourceLocationConverter(fileName: path, tree: tree)
        lines = source.split(separator: "\n", omittingEmptySubsequences: false)
        nodes = Dictionary(grouping: tree.all(Syntax.self), by: \.kind)
    }

    /// Every node of a kind in the file, in the order they are written.
    ///
    /// - Parameter kind: One type of node, or one that stands for many, such as `DeclSyntax` for every declaration.
    func all<Node: SyntaxProtocol>(_ kind: Node.Type) -> [Node] {
        // The nodes of one kind are all of one type, and are either all of what is asked for or none of them.
        let groups = nodes.values.filter { $0.first?.is(kind) == true }
        if groups.count > 1 { return tree.all(kind) }
        return groups.first?.compactMap { $0.as(kind) } ?? []
    }

    func place(of node: some SyntaxProtocol) -> (line: Int, column: Int) {
        let start = node.startLocation(converter: converter)
        return (start.line, start.column)
    }

    /// The module the file belongs to, or nil outside `Sources`.
    var module: String? {
        let parts = path.split(separator: "/")
        return parts.count > 2 && parts[0] == "Sources" ? String(parts[1]) : nil
    }

    /// Whether the file draws the library's components, its charts among them.
    var isComponents: Bool { module == "PantrixComponents" || module == "PantrixCharts" }

    var name: String { path.split(separator: "/").last.map(String.init) ?? path }

    /// Whether the file holds previews alone, which are code of the library's makers and not of its users.
    var isPreviews: Bool { name.hasSuffix("Previews.swift") }

    /// Whether the file holds a component's style, where its sizes and colours are written.
    var isStyle: Bool { name.hasSuffix("Style.swift") }

    /// The lines on which a rule is let off, by the rule's name, with where that is written.
    ///
    /// `// lint:allow FixedSide: A JSON document is laid out from the left in every language.` lets the rule off on its
    /// own line, or on the next one where it stands alone.
    fileprivate func allowances() -> [Allowance] {
        lines.enumerated().compactMap { index, line in
            guard let mark = line.firstRange(of: "// lint:allow ") else { return nil }
            let rest = line[mark.upperBound...]
            let rule = rest.prefix { $0 != ":" }.trimmingCharacters(in: .whitespaces)
            let reason = rest.drop { $0 != ":" }.dropFirst().trimmingCharacters(in: .whitespaces)
            let standsAlone = line[..<mark.lowerBound].allSatisfy(\.isWhitespace)
            return Allowance(rule: rule, reason: reason, line: index + 1, covers: standsAlone ? index + 2 : index + 1)
        }
    }
}

private struct Allowance: Hashable {
    let rule: String
    let reason: String
    let line: Int
    let covers: Int
}

/// A rule of the library's own, held in every one of its files.
protocol LintRule: SendableMetatype {
    /// The name a finding carries and an allowance names.
    static var name: String { get }

    /// Whether the rule holds in this file at all.
    static func applies(to file: LintFile) -> Bool

    /// What breaks the rule: where, and what to do instead.
    static func check(_ file: LintFile) -> [(node: Syntax, message: String)]
}

/// A rule as it is run over a file.
struct HeldRule {
    let name: String
    let check: (LintFile) -> [(node: Syntax, message: String)]
}

/// Runs the library's rules.
public enum Lint {
    static let rules: [any LintRule.Type] = [
        BareText.self, ColorOutsideTokens.self, DocSentence.self, FixedSide.self, ForeignImport.self, LiteralText.self,
        PrivateAPI.self, RawIdentifier.self, SettingInStrings.self, SizeOutsideStyle.self, TagFromVisibleText.self,
        TagKeyPlace.self, TypePrefix.self, UndocumentedParameter.self
    ]

    /// The names of the rules, as an allowance writes them.
    public static var ruleNames: [String] { rules.map { $0.name } }

    /// Everything that breaks a rule in the library's sources.
    ///
    /// - Parameter repository: The repository to read.
    public static func findings(in repository: Repository) throws -> [Finding] {
        try read(repository.swiftFiles(under: "Sources")) { file in
            try findings(in: String(contentsOf: file, encoding: .utf8), path: repository.relative(file))
        }
    }

    /// What is read out of some files, as many of them at a time as the machine has cores, in the files' order.
    ///
    /// - Parameters:
    ///   - files: The files.
    ///   - body: What reads one.
    static func read<File: Sendable, Found: Sendable>(
        _ files: [File],
        _ body: @escaping @Sendable (File) throws -> [Found]
    ) throws -> [Found] {
        let found = Mutex<[Int: Result<[Found], any Error>]>([:])
        DispatchQueue.concurrentPerform(iterations: files.count) { index in
            let result = Result { try body(files[index]) }
            found.withLock { $0[index] = result }
        }
        return try found.withLock { found in try files.indices.flatMap { try found[$0]?.get() ?? [] } }
    }

    static func findings(in source: String, path: String) -> [Finding] {
        let file = LintFile(path: path, source: source)
        return found(
            in: file,
            by: rules.filter { $0.applies(to: file) }.map { HeldRule(name: $0.name, check: $0.check) }
        )
        .map(\.finding)
    }

    /// What breaks some rules in a file, with where on its line it stands, but for what the file lets off.
    ///
    /// - Parameters:
    ///   - file: The file.
    ///   - rules: The rules.
    ///   - isAlone: Whether every allowance in the file is meant for these rules. Where other tools read the file too,
    ///     one with another name is theirs.
    static func found(in file: LintFile, by rules: [HeldRule], isAlone: Bool = true)
        -> [(finding: Finding, column: Int)]
    {
        let allowances = file.allowances().filter { allowance in
            isAlone || rules.contains { $0.name == allowance.rule }
        }
        var used: Set<Allowance> = []
        var found: [(finding: Finding, column: Int)] = []
        func add(_ rule: String, _ message: String, _ line: Int, _ column: Int = 1) {
            found.append((Finding(file: file.path, line: line, rule: rule, message: message), column))
        }
        for rule in rules {
            for (node, message) in rule.check(file) {
                let place = file.place(of: node)
                if let allowance = allowances.first(where: { $0.rule == rule.name && $0.covers == place.line }) {
                    used.insert(allowance)
                } else {
                    add(rule.name, message, place.line, place.column)
                }
            }
        }
        for allowance in allowances {
            if allowance.reason.isEmpty {
                add("Allowance", "an allowance says why: `// lint:allow \(allowance.rule): <reason>`", allowance.line)
            } else if !used.contains(allowance) {
                add("Allowance", "allows nothing: \(allowance.rule) finds nothing here", allowance.line)
            }
        }
        return found.sorted { ($0.finding.line, $0.finding.rule) < ($1.finding.line, $1.finding.rule) }
    }
}

extension SyntaxProtocol {
    /// Every node of a kind under this one, in the order they are written.
    ///
    /// - Parameters:
    ///   - kind: The kind.
    ///   - isLeftOut: Whether a node is passed by with all that is under it.
    func all<Node: SyntaxProtocol>(_ kind: Node.Type, except isLeftOut: (Syntax) -> Bool = { _ in false }) -> [Node] {
        var found: [Node] = []
        var rest: [Syntax] = [Syntax(self)]
        while let node = rest.popLast() {
            if isLeftOut(node) { continue }
            if let match = node.as(kind) { found.append(match) }
            rest.append(contentsOf: node.children(viewMode: .sourceAccurate).reversed())
        }
        return found
    }
}

extension FunctionCallExprSyntax {
    /// What is called, by its last name: `frame` in `view.frame(width: 4)`.
    var calledName: String {
        if let member = calledExpression.as(MemberAccessExprSyntax.self) { return member.declName.baseName.text }
        return calledExpression.trimmedDescription
    }

    /// Whether the call names what it calls alone, as `Text("a")` does and `view.text("a")` does not.
    var isBare: Bool { calledExpression.is(DeclReferenceExprSyntax.self) }
}

extension DeclModifierListSyntax {
    var isPublic: Bool { contains { ["public", "open"].contains($0.name.text) && $0.detail == nil } }
}

extension TypeSyntax {
    /// Whether the type is a closure's, whatever is written round it.
    var isClosure: Bool {
        if self.is(FunctionTypeSyntax.self) { return true }
        if let attributed = self.as(AttributedTypeSyntax.self) { return attributed.baseType.isClosure }
        if let optional = self.as(OptionalTypeSyntax.self) { return optional.wrappedType.isClosure }
        if let tuple = self.as(TupleTypeSyntax.self), tuple.elements.count == 1 {
            return tuple.elements.first?.type.isClosure ?? false
        }
        return false
    }
}
