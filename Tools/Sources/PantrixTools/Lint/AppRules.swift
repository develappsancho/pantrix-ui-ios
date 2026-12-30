import Foundation
import SwiftSyntax

/// Reads an app's sources for the rules an app built on the library keeps.
///
/// The library's own rules hold in its modules alone. These are about the calls an app writes.
public struct AppLint: Sendable {
    /// How much a finding weighs.
    public enum Weight: String, Sendable {
        /// The build goes on.
        case warning
        /// The command ends as one that failed.
        case error
    }

    /// Something in an app's sources that breaks a rule.
    public struct AppFinding: Sendable, CustomStringConvertible {
        /// What was found, and where.
        public let finding: Finding
        /// Where on its line it stands, counted from one.
        public let column: Int
        /// How much it weighs.
        public let weight: Weight

        /// The finding as Xcode reads it out of a build's log: it then stands beside its line in the editor.
        public var description: String {
            "\(finding.file):\(finding.line):\(column): \(weight): \(finding.message) [\(finding.rule)]"
        }
    }

    /// The names of the rules, as an allowance and `--without` write them.
    public static let ruleNames = [AppFixedSide.name, ImageWithoutDescription.name, UntaggedControl.name]

    /// The folders that hold no code of the app's own.
    private static let foreign: Set = [
        ".build", ".git", ".swiftpm", "build", "Carthage", "DerivedData", "Pods", "SourcePackages"
    ]

    private let isStrict: Bool
    private let excluded: [String]
    private let rules: [any AppRule]

    /// - Parameters:
    ///   - isStrict: Whether every finding is an error, not only a side that is fixed.
    ///   - controls: Controls of the app's own that take a `tagKey`, by name, held to it as the library's are.
    ///   - without: The rules that are off, by name.
    ///   - excluded: The files and folders left out, as patterns a path is matched against: `*/Previews/*`.
    public init(isStrict: Bool = false, controls: [String] = [], without: Set<String> = [], excluded: [String] = []) {
        self.isStrict = isStrict
        self.excluded = excluded
        let all: [any AppRule] = [AppFixedSide(), ImageWithoutDescription(), UntaggedControl(own: Set(controls))]
        rules = all.filter { !without.contains(type(of: $0).name) }
    }

    /// Everything that breaks a rule in some files and folders, in the order of their paths.
    ///
    /// Tests are left out: folders and targets whose name ends in `Tests`.
    ///
    /// - Parameter paths: The files and the folders to read, from the folder the command is run in or whole.
    public func findings(in paths: [String]) throws -> [AppFinding] {
        let files = try paths.flatMap(Self.swiftFiles)
            .filter { path in !excluded.contains { matches(path, pattern: $0) } }
        return try Lint.read(files) { try findings(in: String(contentsOfFile: $0, encoding: .utf8), path: $0) }
    }

    /// Everything that breaks a rule in the demo and the sample apps, which are held to them as any app is: none of
    /// them is only a warning.
    ///
    /// - Parameter repository: The repository they are in.
    public static func findingsInDemo(of repository: Repository) throws -> [Finding] {
        let lint = AppLint()
        let files = try ["Demo", "Samples"].flatMap(repository.swiftFiles)
            .filter { !repository.relative($0).contains("Tests/") }
        return try Lint.read(files) { file in
            try lint.findings(in: String(contentsOf: file, encoding: .utf8), path: repository.relative(file))
        }
        .map(\.finding)
    }

    func findings(in source: String, path: String) -> [AppFinding] {
        let held = rules.map { rule in HeldRule(name: type(of: rule).name, check: rule.check) }
        return Lint.found(in: LintFile(path: path, source: source), by: held, isAlone: false).map { finding, column in
            let isError = isStrict || finding.rule == AppFixedSide.name
            return AppFinding(finding: finding, column: column, weight: isError ? .error : .warning)
        }
    }

    private static func swiftFiles(under path: String) throws -> [String] {
        let files = FileManager.default
        var isFolder: ObjCBool = false
        guard files.fileExists(atPath: path, isDirectory: &isFolder) else { throw CocoaError(.fileNoSuchFile) }
        guard isFolder.boolValue else { return [path] }
        return try files.contentsOfDirectory(atPath: path).sorted().flatMap { name -> [String] in
            let inner = path == "." ? name : (path.hasSuffix("/") ? path + name : "\(path)/\(name)")
            var isFolder: ObjCBool = false
            guard files.fileExists(atPath: inner, isDirectory: &isFolder) else { return [] }
            guard isFolder.boolValue else { return name.hasSuffix(".swift") ? [inner] : [] }
            return foreign.contains(name) || name.hasSuffix("Tests") ? [] : try swiftFiles(under: inner)
        }
    }
}

/// A rule an app keeps, which may be told of more than the rule itself says.
protocol AppRule: Sendable {
    /// The name a finding carries and an allowance names.
    static var name: String { get }

    /// What breaks the rule: where, and what to do instead.
    func check(_ file: LintFile) -> [(node: Syntax, message: String)]
}

/// Layout keeps to the language's start and end: where it is written from the right, a side that is fixed lands wrong.
struct AppFixedSide: AppRule {
    static let name = "FixedSide"
    private static let anchors = ["leftAnchor": "leadingAnchor", "rightAnchor": "trailingAnchor"]
    private static let sides = ["left": "natural", "right": "natural"]
    /// The families of SF Symbols that have a sign for back and one for forward, which turn with the language.
    private static let turning = ["arrow", "arrowshape", "arrowtriangle", "chevron"]

    func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        let members = file.all(MemberAccessExprSyntax.self).compactMap {
            member -> (node: Syntax, message: String)? in
            let name = member.declName.baseName.text
            if let turning = Self.anchors[name], member.base != nil {
                return (Syntax(member), "`\(name)` keeps to one side in every language: `\(turning)`")
            }
            guard let turning = Self.sides[name], member.isTextAlignment else { return nil }
            return (Syntax(member), "`.\(name)` keeps to one side in every language: `.\(turning)`")
        }
        let symbols = file.all(LabeledExprSyntax.self).compactMap { argument -> (node: Syntax, message: String)? in
            guard ["systemName", "systemImage"].contains(argument.label?.text),
                let symbol = argument.expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue,
                let turning = Self.turning(symbol)
            else { return nil }
            return (Syntax(argument), "`\(symbol)` points one way in every language: `\(turning)`")
        }
        return members + symbols
    }

    /// The symbol that turns with the language in the place of one that does not, or nil where that is no matter.
    private static func turning(_ symbol: String) -> String? {
        var parts = symbol.split(separator: ".").map(String.init)
        guard parts.count > 1, turning.contains(parts[0]), parts.filter({ $0 == "left" || $0 == "right" }).count == 1,
            parts[1] == "left" || parts[1] == "right"
        else { return nil }
        parts[1] = parts[1] == "left" ? "backward" : "forward"
        return parts.joined(separator: ".")
    }
}

/// A picture says what it shows, or says that it is decoration.
struct ImageWithoutDescription: AppRule {
    static let name = "ImageWithoutDescription"
    private static let label = "accessibilityLabel"

    func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.callsOutsidePreviews.compactMap { call in
            let name = call.typeName
            guard name == "PantrixImage" || name == "PantrixIcon", call.standsAlone else { return nil }
            // `nil` that is written out says that the picture is decoration.
            guard let said = call.given(Self.label) else {
                // An icon mostly stands beside its word. A picture that says nothing has to say so.
                let isSaid = call.modifiers.contains { ["accessibilityLabel", "accessibilityHidden"].contains($0) }
                guard name == "PantrixImage", !isSaid else { return nil }
                let message =
                    "`\(name)` does not say what it shows: give it an `\(Self.label)`, or nil where it is "
                    + "decoration"
                return (Syntax(call), message)
            }
            guard let literal = said.as(StringLiteralExprSyntax.self)?.representedLiteralValue,
                literal.allSatisfy(\.isWhitespace)
            else { return nil }
            let message =
                "the `\(Self.label)` of `\(name)` is blank, and a screen reader says nothing for it: say what "
                + "it shows, or nil where it is decoration"
            return (Syntax(said), message)
        }
    }
}

/// A control a person acts on has a `tagKey`: a test finds it, and the analytics tell it apart, by a name that stays.
struct UntaggedControl: AppRule {
    static let name = "UntaggedControl"

    /// The components that are controls wherever they stand.
    static let controls: Set = [
        "PantrixAccordion", "PantrixAutoResizeTextField", "PantrixBackButton", "PantrixBreadcrumb", "PantrixButton",
        "PantrixCarousel", "PantrixCheckbox", "PantrixChoiceChip", "PantrixCodeEditor", "PantrixDataTable",
        "PantrixDateFilledTextField", "PantrixDatePicker", "PantrixDateTextField", "PantrixElasticDatePicker",
        "PantrixFileDrop", "PantrixFilledAutoResizeTextField", "PantrixFilledSecureTextField",
        "PantrixFilledTextArea", "PantrixFilledTextField", "PantrixGraph", "PantrixIconButton",
        "PantrixLazyTreeView", "PantrixLink", "PantrixMenuItem", "PantrixMultiSelect", "PantrixNavigationBar",
        "PantrixNavigationRail", "PantrixPageJump", "PantrixPageSize", "PantrixPagination", "PantrixRadioButton",
        "PantrixRadioGroup", "PantrixSecureTextField", "PantrixSegmentButton", "PantrixSelect", "PantrixSidebar",
        "PantrixStatusBar", "PantrixSwitchButton", "PantrixTabs", "PantrixTextArea", "PantrixTextField",
        "PantrixTimeFilledTextField", "PantrixTimePicker", "PantrixTimeTextField", "PantrixToolbar",
        "PantrixTreeView", "PantrixTriStateCheckbox", "pantrixCommandPalette"
    ]

    /// The components that are controls only where they are given one of these, and are read without: the first is the
    /// one a closure after the brackets is given to.
    static let pressed: [String: [String]] = {
        let charts = [
            "PantrixAreaChart", "PantrixBarChart", "PantrixCandlestickChart", "PantrixChart", "PantrixFunnelChart",
            "PantrixGanttChart", "PantrixHeatmap", "PantrixLineChart", "PantrixPieChart", "PantrixPolarChart",
            "PantrixRadarChart", "PantrixRangeChart", "PantrixSankeyChart", "PantrixScatterChart",
            "PantrixStatusTracker", "PantrixTreemap", "PantrixWaterfallChart"
        ]
        let others = [
            "PantrixCard": ["action"], "PantrixChip": ["action", "onRemove", "selected"],
            "PantrixListItem": ["action", "checked"], "PantrixTag": ["action"]
        ]
        return others.merging(charts.map { ($0, ["onSelect"]) }) { $1 }
    }()

    /// The components whose own content is what a lone closure after the brackets is given to.
    private static let content = ["PantrixCard": "content"]

    /// Controls of the app's own.
    var own: Set<String> = []

    func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.callsOutsidePreviews.compactMap { call in
            let name = call.typeName
            // `pantrixCommandPalette` is written after a view, the others by themselves.
            guard call.standsAlone || name.first?.isLowercase == true else { return nil }
            guard Self.controls.contains(name) || own.contains(name) || isPressed(call, name) else { return nil }
            guard call.argument("tagKey") == nil, call.argument("field") == nil else { return nil }
            guard !call.modifiers.contains(where: { ["accessibilityIdentifier", "pantrixTestTag"].contains($0) }) else {
                return nil
            }
            let message =
                "`\(name)` has no `tagKey` and carries no automation tag: neither a test nor the analytics "
                + "tell it from another"
            return (Syntax(call), message)
        }
    }

    private func isPressed(_ call: FunctionCallExprSyntax, _ name: String) -> Bool {
        guard let actions = Self.pressed[name] else { return false }
        if actions.contains(where: { call.argument($0) != nil }) { return true }
        guard call.trailingClosure != nil else { return false }
        guard let content = Self.content[name] else { return true }
        return call.argument(content) != nil || call.additionalTrailingClosures.contains { $0.label.text == content }
    }
}

extension MemberAccessExprSyntax {
    /// Whether the member is given to a text's alignment: `label.textAlignment = .left`, `NSTextAlignment.left`.
    fileprivate var isTextAlignment: Bool {
        if let base { return base.trimmedDescription.split(separator: ".").last == "NSTextAlignment" }
        guard let expressions = parent?.as(ExprListSyntax.self), let first = expressions.first else { return false }
        return first.as(MemberAccessExprSyntax.self)?.declName.baseName.text == "textAlignment"
    }
}

extension SyntaxProtocol {
    /// Every call under this node, but for those in a `#Preview`, which nobody runs but its writer.
    fileprivate var callsOutsidePreviews: [FunctionCallExprSyntax] {
        all(FunctionCallExprSyntax.self) { node in
            let macro =
                node.as(MacroExpansionDeclSyntax.self)?.macroName ?? node.as(MacroExpansionExprSyntax.self)?.macroName
            return macro?.text == "Preview"
        }
    }
}

extension FunctionCallExprSyntax {
    /// What is called, without the types it is told of: `PantrixSelect` in `PantrixSelect<Country>(…)`.
    fileprivate var typeName: String {
        calledExpression.as(GenericSpecializationExprSyntax.self)?.expression.trimmedDescription ?? calledName
    }

    /// Whether the call is no member's, as `store.PantrixButton()` is.
    fileprivate var standsAlone: Bool {
        let called = calledExpression.as(GenericSpecializationExprSyntax.self)?.expression ?? calledExpression
        return called.is(DeclReferenceExprSyntax.self)
    }

    /// What the call gives a parameter, in its brackets or after them, or nil where it gives nothing or `nil`.
    ///
    /// - Parameter label: The parameter's name.
    fileprivate func argument(_ label: String) -> ExprSyntax? {
        given(label).flatMap { $0.is(NilLiteralExprSyntax.self) ? nil : $0 }
    }

    /// What the call writes for a parameter, `nil` too.
    fileprivate func given(_ label: String) -> ExprSyntax? {
        arguments.first { $0.label?.text == label }?.expression
            ?? additionalTrailingClosures.first { $0.label.text == label }.map { ExprSyntax($0.closure) }
    }

    /// The names of the modifiers written after the call, the nearest first.
    fileprivate var modifiers: [String] {
        var names: [String] = []
        var node = Syntax(self)
        while let member = node.parent?.as(MemberAccessExprSyntax.self), let call = member.parent?.as(Self.self) {
            names.append(member.declName.baseName.text)
            node = Syntax(call)
        }
        return names
    }
}
