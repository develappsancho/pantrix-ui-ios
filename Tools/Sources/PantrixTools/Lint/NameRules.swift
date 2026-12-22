import SwiftSyntax

/// `tagKey` is the last parameter before the closures a call writes after its brackets.
///
/// A new parameter goes right before it, so that a component's calls read the same way everywhere.
enum TagKeyPlace: LintRule {
    static let name = "TagKeyPlace"

    static func applies(to file: LintFile) -> Bool { file.module != nil }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        let lists =
            file.tree.all(InitializerDeclSyntax.self).map(\.signature.parameterClause.parameters)
            + file.tree.all(FunctionDeclSyntax.self).map(\.signature.parameterClause.parameters)
        return lists.compactMap { list in
            guard let index = list.firstIndex(where: { $0.firstName.text == "tagKey" }) else { return nil }
            guard let after = list[list.index(after: index)...].first(where: { !$0.type.isClosure }) else { return nil }
            return (Syntax(after), "`\(after.firstName.text)` goes right before `tagKey`; only closures come after it")
        }
    }
}

/// A public type has the `Pantrix` prefix.
///
/// SwiftUI has a `ButtonStyle`, a `ToolbarItem` and more names of Pantrix's own, and gets new ones each year; without
/// the prefix a file that imports both cannot name either.
enum TypePrefix: LintRule {
    static let name = "TypePrefix"

    static func applies(to file: LintFile) -> Bool { file.module != nil }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.statements.compactMap { statement in
            let named: (name: TokenSyntax, modifiers: DeclModifierListSyntax)? =
                if let type = statement.item.as(StructDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else if let type = statement.item.as(ClassDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else if let type = statement.item.as(EnumDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else if let type = statement.item.as(ProtocolDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else if let type = statement.item.as(ActorDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else if let type = statement.item.as(TypeAliasDeclSyntax.self) {
                    (type.name, type.modifiers)
                } else {
                    nil
                }
            guard let named, named.modifiers.isPublic, !named.name.text.hasPrefix("Pantrix") else { return nil }
            return (Syntax(named.name), "a public type is named `Pantrix\(named.name.text)`")
        }
    }
}

/// An automation tag is made by the library's own tag functions, never written as an identifier by hand.
enum RawIdentifier: LintRule {
    static let name = "RawIdentifier"

    static func applies(to file: LintFile) -> Bool {
        file.module != nil && !file.path.hasPrefix("Sources/PantrixFoundation/Testing/") && !file.isPreviews
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(FunctionCallExprSyntax.self).filter { $0.calledName == "accessibilityIdentifier" }.map {
            (Syntax($0), "a component's tag goes on by `pantrixTestTag(_:)`, which keeps to the theme's policy")
        }
    }
}

/// A tag is never made of the text a person reads: that changes with the language.
enum TagFromVisibleText: LintRule {
    static let name = "TagFromVisibleText"
    private static let texts: Set = ["text", "title", "label", "placeholder", "header", "value", "accessibilityLabel"]

    static func applies(to file: LintFile) -> Bool { file.module != nil && !file.isPreviews }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(LabeledExprSyntax.self).filter { $0.label?.text == "tagKey" }.compactMap { argument in
            let read = argument.expression.all(DeclReferenceExprSyntax.self).map(\.baseName.text)
            guard let text = read.first(where: texts.contains) else { return nil }
            return (Syntax(argument), "`\(text)` is what a person reads: a tag's key is the same in every language")
        }
    }
}

/// `PantrixStrings` holds words. A setting is a component's parameter.
enum SettingInStrings: LintRule {
    static let name = "SettingInStrings"
    private static let words: Set = ["String", "[String]", "PantrixTimeWords"]

    static func applies(to file: LintFile) -> Bool { file.module != nil }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(StructDeclSyntax.self).filter { $0.name.text == "PantrixStrings" }
            .flatMap { $0.memberBlock.members.compactMap { $0.decl.as(VariableDeclSyntax.self) } }
            .filter { !$0.modifiers.contains { $0.name.text == "static" } }
            .flatMap(\.bindings)
            .compactMap { binding in
                guard let type = binding.typeAnnotation?.type.trimmedDescription, !words.contains(type) else {
                    return nil
                }
                let name = binding.pattern.trimmedDescription
                return (Syntax(binding), "`\(name)` is a \(type): `PantrixStrings` holds words only")
            }
    }
}
