import Foundation
import SwiftParser
import SwiftSyntax

/// A Swift file, read for the rules.
struct LintFile {
    /// The path in the repository.
    let path: String
    let tree: SourceFileSyntax
    private let converter: SourceLocationConverter
    private let lines: [Substring]

    init(path: String, source: String) {
        self.path = path
        tree = Parser.parse(source: source)
        converter = SourceLocationConverter(fileName: path, tree: tree)
        lines = source.split(separator: "\n", omittingEmptySubsequences: false)
    }

    func line(of node: some SyntaxProtocol) -> Int {
        node.startLocation(converter: converter).line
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
        try repository.swiftFiles(under: "Sources").flatMap { file in
            try findings(in: String(contentsOf: file, encoding: .utf8), path: repository.relative(file))
        }
    }

    static func findings(in source: String, path: String) -> [Finding] {
        let file = LintFile(path: path, source: source)
        let allowances = file.allowances()
        var used: Set<Allowance> = []
        var findings: [Finding] = []
        for rule in rules where rule.applies(to: file) {
            for (node, message) in rule.check(file) {
                let line = file.line(of: node)
                if let allowance = allowances.first(where: { $0.rule == rule.name && $0.covers == line }) {
                    used.insert(allowance)
                } else {
                    findings.append(Finding(file: path, line: line, rule: rule.name, message: message))
                }
            }
        }
        for allowance in allowances {
            if allowance.reason.isEmpty {
                let message = "an allowance says why: `// lint:allow \(allowance.rule): <reason>`"
                findings.append(Finding(file: path, line: allowance.line, rule: "Allowance", message: message))
            } else if !used.contains(allowance) {
                let message = "allows nothing: \(allowance.rule) finds nothing here"
                findings.append(Finding(file: path, line: allowance.line, rule: "Allowance", message: message))
            }
        }
        return findings.sorted { ($0.line, $0.rule) < ($1.line, $1.rule) }
    }
}

extension SyntaxProtocol {
    /// Every node of a kind under this one, in the order they are written.
    func all<Node: SyntaxProtocol>(_ kind: Node.Type) -> [Node] {
        var found: [Node] = []
        var rest: [Syntax] = [Syntax(self)]
        while let node = rest.popLast() {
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
