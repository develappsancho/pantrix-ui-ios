import Foundation
import SwiftParser
import SwiftSyntax

/// Holds a piece of code in a document against the library: a parameter that was renamed or taken away stays in a guide
/// no compiler reads, and the guide is what somebody copies.
///
/// Every `Pantrix…` name has to be one of the library's, what follows a dot a member of the type before it, and the
/// arguments of a call those of one of the forms the library has, in their order. A name the code declares itself is
/// its own, and what is none of the library's is left alone.
struct SnippetCheck {
    struct Problem: Equatable {
        /// The line in the code, counted from one.
        let line: Int
        let message: String
    }

    let library: LibraryIndex
    /// Names that are not the library's and are no mistake: its modules, its demo.
    var others: Set<String> = Set(Repository.modules)
    /// What an app adds to the library's types: `extension PantrixVector { static let globe = … }`.
    var added: Set<String> = []

    /// What is wrong with a piece of Swift.
    ///
    /// - Parameter code: The code, whole declarations or some lines of a body.
    func problems(in code: String) -> [Problem] {
        var check = self
        check.added.formUnion(Self.added(in: LintFile(path: "", source: code)))
        return check.read(code)
    }

    private func read(_ code: String) -> [Problem] {
        let file = LintFile(path: "", source: code)
        guard !file.tree.hasError else {
            // The lines of a manifest are arguments, and stand in no call of their own.
            return Parser.parse(source: "it(\n\(code)\n)").hasError
                ? [Problem(line: 1, message: "the code does not parse")] : []
        }
        let own = others.union(Self.declared(in: file))
        var found: [Problem] = []
        func add(_ node: some SyntaxProtocol, _ message: String) {
            found.append(Problem(line: file.place(of: node).line, message: message))
        }
        for type in file.all(IdentifierTypeSyntax.self) where isUnknown(type.name.text, own) {
            add(type, "\(type.name.text) is no public name of the library")
        }
        for name in file.all(DeclReferenceExprSyntax.self) where !name.isMember && isUnknown(name.baseName.text, own) {
            add(name, "\(name.baseName.text) is no public name of the library")
        }
        let types = values(in: file)
        for access in file.all(MemberAccessExprSyntax.self) {
            if let message = problem(of: access, types) { add(access.declName, message) }
        }
        for path in file.all(KeyPathPropertyComponentSyntax.self) {
            let name = path.declName.baseName.text
            if name.hasPrefix("pantrix"), library.members(name, of: "EnvironmentValues").isEmpty {
                add(path, "\(name) is no value of the environment")
            }
        }
        for call in file.all(FunctionCallExprSyntax.self) {
            found += problems(of: call, own, in: file)
        }
        return found.sorted { $0.line < $1.line }
    }

    /// What is wrong with a name in a sentence, `PantrixButton.init(label:)` or `PantrixTheme.colors`, or nil.
    func problem(ofName text: String, own: Set<String> = []) -> String? {
        let path = text.prefix { $0 != "(" }.split(separator: ".").map(String.init)
        guard let first = path.first, first.hasPrefix("Pantrix"), !own.contains(first), !others.contains(first) else {
            return nil
        }
        guard library.has(first) else { return "\(first) is no public name of the library" }
        var type = first
        for name in path.dropFirst() {
            if ["init", "self", "Type"].contains(name) { continue }
            let members = library.members(name, of: type)
            if members.isEmpty { return "\(type) has no \(name)" }
            guard
                let next = members.compactMap(\.type).first
                    ?? (name.first?.isUppercase == true ? "\(type).\(name)" : nil)
            else { break }
            type = next
        }
        return nil
    }

    // MARK: Names

    private func isUnknown(_ name: String, _ own: Set<String>) -> Bool {
        name.hasPrefix("Pantrix") && !own.contains(name) && !library.has(name)
    }

    static func declared(in file: LintFile) -> Set<String> {
        Set(file.all(DeclSyntax.self).compactMap { $0.asProtocol((any NamedDeclSyntax).self)?.name.text })
    }

    static func declared(in code: String) -> Set<String> { declared(in: LintFile(path: "", source: code)) }

    /// The names a file adds to the library's types in its extensions of them.
    static func added(in file: LintFile) -> Set<String> {
        file.all(ExtensionDeclSyntax.self)
            .filter { $0.extendedType.trimmedDescription.hasPrefix("Pantrix") }
            .reduce(into: []) { names, extended in
                for member in extended.memberBlock.members {
                    if let variable = member.decl.as(VariableDeclSyntax.self) {
                        names.formUnion(variable.bindings.map(\.pattern.trimmedDescription))
                    } else if let named = member.decl.asProtocol((any NamedDeclSyntax).self) {
                        names.insert(named.name.text)
                    }
                }
            }
    }

    /// The types of the values the code reads out of the environment, by their names; `theme` is the theme everywhere.
    private func values(in file: LintFile) -> [String: String] {
        var types = ["theme": type(ofValue: "pantrixTheme"), "window": type(ofValue: "pantrixWindow")].compactMapValues
        { $0 }
        var others = Set(file.all(ClosureShorthandParameterSyntax.self).map(\.name.text))
        others.formUnion(file.all(FunctionParameterSyntax.self).map { ($0.secondName ?? $0.firstName).text })
        for variable in file.all(VariableDeclSyntax.self) {
            guard let name = variable.bindings.first?.pattern.trimmedDescription else { continue }
            if let path = variable.attributes.trimmedDescription.firstMatch(of: #/@Environment\(\\\.(\w+)\)/#) {
                types[name] = type(ofValue: String(path.output.1))
            } else {
                others.insert(name)
            }
        }
        // Where another thing has the same name, it is not known which of the two is meant.
        others.forEach { types[$0] = nil }
        return types
    }

    private func type(ofValue name: String) -> String? {
        library.members(name, of: "EnvironmentValues").compactMap(\.type).first
    }

    /// The type of the library an expression has, where its names say it.
    private func type(of expression: ExprSyntax, _ values: [String: String]) -> String? {
        if let name = expression.as(DeclReferenceExprSyntax.self)?.baseName.text {
            return values[name] ?? (library.has(name) ? name : nil)
        }
        if let access = expression.as(MemberAccessExprSyntax.self), let base = access.base {
            guard let owner = type(of: base, values) else { return nil }
            return library.members(access.declName.baseName.text, of: owner).compactMap(\.type).first
        }
        return nil
    }

    private func problem(of access: MemberAccessExprSyntax, _ values: [String: String]) -> String? {
        let name = access.declName.baseName.text
        guard let base = access.base, let owner = type(of: base, values),
            library.has(owner), !["init", "self", "Type", "allCases", "rawValue"].contains(name), !added.contains(name),
            library.members(name, of: owner).isEmpty,
            // The words of the theme are reached through a subscript, by their names.
            library.members("subscript", of: owner).isEmpty, !library.isGiven(name, as: owner)
        else { return nil }
        // What is called on a value may come from a protocol of Apple's, which the dumps do not follow.
        let isType = base.as(DeclReferenceExprSyntax.self).map { library.has($0.baseName.text) } ?? false
        if !isType, access.parent?.as(FunctionCallExprSyntax.self)?.calledExpression.id == ExprSyntax(access).id {
            return nil
        }
        return "\(owner) has no \(name)"
    }

    // MARK: Calls

    private func problems(of call: FunctionCallExprSyntax, _ own: Set<String>, in file: LintFile) -> [Problem] {
        let (name, forms) = forms(of: call)
        guard !forms.isEmpty, !own.contains(name) else { return [] }
        let arguments = call.arguments.map { ($0.label?.text ?? "_", $0.expression) }
        let closures = call.additionalTrailingClosures.map(\.label.text)
        let trailing = closures.count + (call.trailingClosure == nil ? 0 : 1)
        let results = forms.map { fit(arguments, closures, trailing: trailing, to: $0, of: name) }
        // The form that comes the nearest says what is wrong.
        guard let least = results.min(by: { $0.count < $1.count }), !least.isEmpty else { return [] }
        return least.map { problem in
            Problem(line: file.place(of: problem.node ?? Syntax(call.calledExpression)).line, message: problem.message)
        }
    }

    /// The forms a call may mean, and the name it calls them by.
    private func forms(of call: FunctionCallExprSyntax) -> (String, [LibraryIndex.Form]) {
        if let name = call.calledExpression.as(DeclReferenceExprSyntax.self)?.baseName.text {
            return (name, library.members("init", of: name).compactMap(\.form))
        }
        guard let access = call.calledExpression.as(MemberAccessExprSyntax.self) else { return ("", []) }
        let name = access.declName.baseName.text
        if let owner = access.base?.as(DeclReferenceExprSyntax.self)?.baseName.text, library.has(owner) {
            let nested = library.members("init", of: "\(owner).\(name)")
            return ("\(owner).\(name)", (nested + library.members(name, of: owner)).compactMap(\.form))
        }
        // What is called on an app's own object is the app's, unless its name says it is the library's.
        let isLibrary =
            name.hasPrefix("pantrix") || access.base == nil || access.base?.is(FunctionCallExprSyntax.self) == true
        return (name, isLibrary && access.base != nil ? library.extensions(name) : [])
    }

    private struct Misfit {
        let node: Syntax?
        let message: String
    }

    private func fit(
        _ arguments: [(String, ExprSyntax)],
        _ closures: [String],
        trailing: Int,
        to form: LibraryIndex.Form,
        of name: String
    ) -> [Misfit] {
        var problems: [Misfit] = []
        var next = 0
        var given: Set<Int> = []
        for (label, value) in arguments {
            guard let place = form.parameters[next...].firstIndex(where: { $0.label == label }) else {
                let isLater = form.parameters.contains { $0.label == label }
                let message = isLater ? "\(name) takes \(label): in another place" : "\(name) takes no \(label):"
                problems.append(Misfit(node: Syntax(value), message: message))
                continue
            }
            given.insert(place)
            next = form.parameters[place].repeats ? place : place + 1
            problems += misfits(of: value, in: form.parameters[place].type)
        }
        for label in closures {
            if let place = form.parameters.firstIndex(where: { $0.label == label }) {
                given.insert(place)
            } else {
                problems.append(Misfit(node: nil, message: "\(name) takes no \(label):"))
            }
        }
        let missing = form.parameters.indices.filter { !given.contains($0) && !form.parameters[$0].canBeLeftOut }
        // The first closure after a call has no name, and stands for one that is missing.
        if missing.count > trailing - closures.count {
            let labels = missing.map { form.parameters[$0].label + ":" }.joined(separator: ", ")
            problems.append(Misfit(node: nil, message: "\(name) is not given \(labels)"))
        }
        return problems
    }

    /// What is wrong with a value written by its name alone, `.primary`, for a type of the library's.
    private func misfits(of value: ExprSyntax, in type: String) -> [Misfit] {
        if let choice = value.as(TernaryExprSyntax.self) {
            return misfits(of: choice.thenExpression, in: type) + misfits(of: choice.elseExpression, in: type)
        }
        let called = value.as(FunctionCallExprSyntax.self)?.calledExpression ?? value
        guard let access = called.as(MemberAccessExprSyntax.self), access.base == nil, library.has(type) else {
            return []
        }
        let name = access.declName.baseName.text
        guard !["init", "some", "none"].contains(name), !added.contains(name), library.members(name, of: type).isEmpty
        else { return [] }
        return [Misfit(node: Syntax(value), message: "\(type) has no \(name)")]
    }

    // MARK: Words

    /// The code without its comments and without what stands in its strings, so that two languages of it are equal.
    static func words(of code: String) -> String {
        Parser.parse(source: code).tokens(viewMode: .sourceAccurate).compactMap { token in
            if case .stringSegment = token.tokenKind { return nil }
            return token.text
        }.joined(separator: " ")
    }
}

extension DeclReferenceExprSyntax {
    /// Whether it is what a dot leads to, and not a name of its own.
    fileprivate var isMember: Bool { parent?.as(MemberAccessExprSyntax.self)?.declName.id == id }
}
