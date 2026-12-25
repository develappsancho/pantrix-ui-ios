import Foundation
import SwiftParser
import SwiftSyntax

/// What the library declares, by name, read out of the dumps of its public API: what a guide says of the library is
/// held against it, since no compiler reads a guide.
struct LibraryIndex {
    /// A way to call a declaration.
    struct Form {
        struct Parameter {
            /// What its argument is called, or `_`.
            let label: String
            /// The type without what stands round it: `PantrixButtonVariant` for `PantrixButtonVariant?`.
            let type: String
            let canBeLeftOut: Bool
            /// Whether it takes any number of values.
            var repeats = false
        }

        let parameters: [Parameter]
    }

    /// The kinds of values of a type or of a function: what a name after a dot leads to.
    struct Member {
        /// The type of a property, where it is one of the library's own.
        let type: String?
        let form: Form?
    }

    /// The members of each type, by the type's name and theirs: `["PantrixButton": ["init": …]]`. What stands in no
    /// type, a function of its own, has the empty name for its type.
    private(set) var members: [String: [String: [Member]]] = [:]
    /// The names that stand in no type.
    private(set) var names: Set<String> = []

    /// - Parameter dumps: The dumps, a line for each symbol: `PantrixBadge.count | let count: Int`.
    init(_ dumps: [String]) {
        for line in dumps.flatMap({ $0.split(separator: "\n") }) {
            guard let bar = line.firstRange(of: " | ") else { continue }
            let path = Self.parts(of: line[..<bar.lowerBound])
            guard let last = path.last else { continue }
            let owner = path.dropLast().joined(separator: ".")
            if owner.isEmpty { names.insert(last) }
            let member = Self.member(String(line[bar.upperBound...]))
            members[owner, default: [:]][last, default: []].append(member)
            // `PantrixButton` is called by its initializer, and a type inside another is found by its own name too.
            if owner.isEmpty == false, members[path.joined(separator: ".")] == nil, last.first?.isUppercase == true {
                members[path.joined(separator: ".")] = [:]
            }
        }
    }

    init(_ repository: Repository) throws {
        self.init(
            try Repository.modules.map { module in
                try String(contentsOf: repository.root.appending(path: "API/\(module).txt"), encoding: .utf8)
            }
        )
    }

    /// The members a type has under a name: more than one where a function has several forms.
    ///
    /// - Parameters:
    ///   - name: The member's name, without its labels.
    ///   - type: The type it is asked of, as the library names it.
    func members(_ name: String, of type: String) -> [Member] { members[type]?[name] ?? [] }

    /// Whether a value of a type is reached by a name another type has it under, as `.system` of a protocol gives the
    /// class that adopts it.
    func isGiven(_ name: String, as type: String) -> Bool {
        members.values.contains { $0[name]?.contains { $0.type == type } == true }
    }

    /// Whether the library has a type or a function of this name in no other.
    func has(_ name: String) -> Bool { names.contains(name) }

    /// The forms of what the library adds to the types of others, by its name: `pantrixMenu` of `View`.
    func extensions(_ name: String) -> [Form] {
        members.filter { !$0.key.isEmpty && !names.contains(String($0.key.prefix { $0 != "." })) }
            .flatMap { $0.value[name] ?? [] }.compactMap(\.form)
    }

    // MARK: Reading

    /// `View.pantrixMenu(isPresented:content:)` as `View` and `pantrixMenu`.
    private static func parts(of path: Substring) -> [String] {
        path.prefix { $0 != "(" }.split(separator: ".").map(String.init)
    }

    private static func member(_ declaration: String) -> Member {
        let source =
            declaration.hasPrefix("case ") || declaration.hasPrefix("indirect case ")
            ? "enum It { \(declaration) }" : "protocol It { \(declaration) }"
        let tree = Parser.parse(source: source)
        if let made = tree.all(InitializerDeclSyntax.self).first {
            return Member(type: nil, form: form(made.signature.parameterClause))
        }
        if let function = tree.all(FunctionDeclSyntax.self).first {
            return Member(
                type: function.signature.returnClause.flatMap { own($0.type) },
                form: form(function.signature.parameterClause)
            )
        }
        if let value = tree.all(EnumCaseElementSyntax.self).first {
            let parameters = value.parameterClause?.parameters.map { parameter in
                Form.Parameter(
                    label: parameter.firstName?.text ?? "_",
                    type: own(parameter.type) ?? "",
                    canBeLeftOut: parameter.defaultValue != nil
                )
            }
            return Member(type: nil, form: parameters.map(Form.init))
        }
        let type = tree.all(PatternBindingSyntax.self).first?.typeAnnotation?.type
        return Member(type: type.flatMap(own), form: nil)
    }

    private static func form(_ clause: FunctionParameterClauseSyntax) -> Form {
        Form(
            parameters: clause.parameters.map { parameter in
                Form.Parameter(
                    label: parameter.firstName.text,
                    type: own(parameter.type) ?? "",
                    canBeLeftOut: parameter.defaultValue != nil || parameter.ellipsis != nil,
                    repeats: parameter.ellipsis != nil
                )
            }
        )
    }

    /// The library's own type a type names, without what may stand round it: `PantrixTag?`, `Binding<PantrixTag>`.
    private static func own(_ type: TypeSyntax) -> String? {
        if let optional = type.as(OptionalTypeSyntax.self) { return own(optional.wrappedType) }
        if let attributed = type.as(AttributedTypeSyntax.self) { return own(attributed.baseType) }
        guard type.is(IdentifierTypeSyntax.self) || type.is(MemberTypeSyntax.self) else { return nil }
        let name = type.trimmedDescription.prefix { $0 != "<" }
        return name.hasPrefix("Pantrix") ? String(name) : nil
    }
}
