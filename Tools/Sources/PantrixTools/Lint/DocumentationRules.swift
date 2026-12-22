import SwiftSyntax

/// The lines of the `///` comment before a declaration, without their marks.
private func documentation(of node: some SyntaxProtocol) -> [String] {
    node.leadingTrivia.compactMap { piece in
        guard case .docLineComment(let line) = piece else { return nil }
        return String(line.dropFirst(3).drop { $0 == " " })
    }
}

/// A public declaration a user of the library calls or names, with its documentation and its parameters.
private struct Documented {
    let node: Syntax
    let name: String
    let lines: [String]
    let parameters: [FunctionParameterSyntax]

    /// The library's public declarations in a file.
    static func all(in file: LintFile) -> [Documented] {
        file.tree.all(DeclSyntax.self).compactMap { declaration in
            if let type = declaration.asProtocol((any DeclGroupSyntax).self), type.modifiers.isPublic,
                let named = declaration.asProtocol((any NamedDeclSyntax).self)
            {
                return make(declaration, named.name.text)
            }
            if let function = declaration.as(FunctionDeclSyntax.self), function.modifiers.isPublic {
                return make(declaration, function.name.text, Array(function.signature.parameterClause.parameters))
            }
            if let initializer = declaration.as(InitializerDeclSyntax.self), initializer.modifiers.isPublic {
                return make(declaration, "init", Array(initializer.signature.parameterClause.parameters))
            }
            if let variable = declaration.as(VariableDeclSyntax.self), variable.modifiers.isPublic {
                return make(declaration, variable.bindings.first?.pattern.trimmedDescription ?? "")
            }
            return nil
        }
        // What a protocol asks for says what it is in the protocol.
        .filter { !["body", "==", "<", "hash", "description", "debugDescription"].contains($0.name) && !$0.isAStyles }
    }

    /// Whether it is what `PantrixStyle` and `PantrixStyleKey` ask of every style.
    private var isAStyles: Bool {
        guard ["name", "preset", "brandOverride", "merged", "scaled"].contains(name) else { return false }
        let type = sequence(first: node, next: \.parent).lazy.compactMap { $0.asProtocol((any DeclGroupSyntax).self) }
            .first
        let parents = type?.inheritanceClause?.inheritedTypes.map(\.type.trimmedDescription) ?? []
        return parents.contains("PantrixStyle") || parents.contains("PantrixStyleKey")
    }

    private static func make(
        _ node: DeclSyntax,
        _ name: String,
        _ parameters: [FunctionParameterSyntax] = []
    ) -> Documented {
        Documented(node: Syntax(node), name: name, lines: documentation(of: node), parameters: parameters)
    }
}

/// What is public says in full sentences what it is for.
enum DocSentence: LintRule {
    static let name = "DocSentence"

    static func applies(to file: LintFile) -> Bool { file.module != nil && !file.isPreviews }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        Documented.all(in: file).compactMap { declaration in
            let first = declaration.lines.prefix { !$0.isEmpty && !$0.hasPrefix("- ") }.joined(separator: " ")
            // An initializer whose parameters are described needs no sentence on being one.
            if declaration.name == "init", !declaration.lines.isEmpty, first.isEmpty { return nil }
            guard !first.isEmpty else {
                return (declaration.node, "`\(declaration.name)` is public and says nothing of what it is for")
            }
            // `iOS's` starts a sentence as it is.
            let word = first.prefix { $0 != " " }
            guard first.first?.isLowercase == false || word.contains(where: \.isUppercase), let end = first.last,
                ".:?!`".contains(end)
            else {
                return (declaration.node, "the documentation of `\(declaration.name)` is not a full sentence: \(first)")
            }
            return nil
        }
    }
}

/// Each parameter of what is public is described: by a `- Parameter`, or named in the text.
enum UndocumentedParameter: LintRule {
    static let name = "UndocumentedParameter"

    static func applies(to file: LintFile) -> Bool { file.module != nil && !file.isPreviews }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        Documented.all(in: file).flatMap { declaration in
            let text = declaration.lines.joined(separator: "\n")
            return declaration.parameters.compactMap { parameter -> (node: Syntax, message: String)? in
                let name = (parameter.secondName ?? parameter.firstName).text
                if text.contains("- \(name):") || text.contains("- Parameter \(name):") || text.contains("`\(name)`") {
                    return nil
                }
                return (Syntax(parameter), "`\(name)` is not described")
            }
        }
    }
}
