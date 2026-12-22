import Foundation

/// A public symbol of one of the library's modules, as the compiler's symbol graph gives it.
public struct SwiftSymbol: Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case type
        case initializer
        case enumCase
        case function
        case property
        case other(String)
    }

    public let module: String
    public let kind: Kind
    /// The symbol's name after the types it stands in: `["PantrixButton", "init(_:tagKey:action:)"]`.
    public let path: [String]
    /// The declaration as Xcode shows it, with its labels, types and defaults.
    public let declaration: String

    public init(module: String, kind: Kind, path: [String], declaration: String) {
        self.module = module
        self.kind = kind
        self.path = path
        self.declaration = declaration
    }

    /// The name without the labels of its arguments.
    public var baseName: String { path.last?.split(separator: "(").first.map(String.init) ?? "" }

    /// The types the symbol stands in, joined by dots, or nil for one that stands in none.
    public var owner: String? { path.count > 1 ? path.dropLast().joined(separator: ".") : nil }

    /// The labels of the arguments, `_` for one without.
    public var labels: [String] {
        guard let name = path.last, let open = name.firstIndex(of: "("), name.hasSuffix(")") else { return [] }
        return name[name.index(after: open)...].dropLast().split(separator: ":").map(String.init)
    }
}

/// Reads the symbol graphs the compiler wrote while it built the library.
public enum SymbolGraph {
    private struct File: Decodable {
        struct Module: Decodable { let name: String }
        struct Symbol: Decodable {
            struct Kind: Decodable { let identifier: String }
            struct Fragment: Decodable { let spelling: String }
            struct Identifier: Decodable { let precise: String }
            let kind: Kind
            let identifier: Identifier
            let pathComponents: [String]
            let declarationFragments: [Fragment]?
            let accessLevel: String
        }
        let module: Module
        let symbols: [Symbol]
    }

    /// Every public symbol of a module, its extensions of other modules' types among them.
    ///
    /// - Parameters:
    ///   - module: The module's name.
    ///   - folder: The folder the compiler wrote the graphs into.
    public static func symbols(of module: String, in folder: URL) throws -> [SwiftSymbol] {
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { name in
                let file = name.lastPathComponent
                return file == "\(module).symbols.json"
                    || (file.hasPrefix("\(module)@") && file.hasSuffix(".symbols.json"))
            }
        guard !files.isEmpty else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: "\(folder.path)/\(module).symbols.json"])
        }
        return try files.flatMap { try symbols(in: Data(contentsOf: $0), module: module) }
            .sorted {
                ($0.path.joined(separator: "."), $0.declaration) < ($1.path.joined(separator: "."), $1.declaration)
            }
    }

    static func symbols(in data: Data, module: String) throws -> [SwiftSymbol] {
        try JSONDecoder().decode(File.self, from: data).symbols
            .filter { $0.accessLevel == "public" || $0.accessLevel == "open" }
            // What a type gets from a protocol of another module, such as every modifier of SwiftUI's `View`.
            .filter { !$0.identifier.precise.contains("::SYNTHESIZED::") }
            .map { symbol in
                let kind: SwiftSymbol.Kind =
                    switch symbol.kind.identifier {
                    case "swift.struct", "swift.class", "swift.enum", "swift.protocol", "swift.typealias",
                        "swift.actor":
                        .type
                    case "swift.init": .initializer
                    case "swift.enum.case": .enumCase
                    case "swift.func", "swift.method", "swift.type.method", "swift.func.op",
                        "swift.subscript", "swift.type.subscript":
                        .function
                    case "swift.var", "swift.property", "swift.type.property": .property
                    default: .other(symbol.kind.identifier)
                    }
                let declaration = (symbol.declarationFragments ?? []).map(\.spelling).joined()
                return SwiftSymbol(
                    module: module,
                    kind: kind,
                    path: symbol.pathComponents,
                    declaration: declaration.split(whereSeparator: \.isWhitespace).joined(separator: " ")
                )
            }
    }
}
