import Foundation

/// The dump of the library's public API that the repository keeps, one file a module, in `API/`.
///
/// A public declaration that changes without its dump stops `check`, so no change of the API goes in unseen.
public struct PublicAPI {
    let repository: Repository

    public init(repository: Repository) { self.repository = repository }

    private func file(of module: String) -> URL { repository.root.appending(path: "API/\(module).txt") }

    /// A module's dump: a line for each public symbol, in the order of their names.
    ///
    /// - Parameter symbols: The module's public symbols.
    public static func dump(_ symbols: [SwiftSymbol]) -> String {
        symbols.map { "\($0.path.joined(separator: ".")) | \($0.declaration)\n" }.joined()
    }

    /// The symbols a dump was written of, by what it says of them.
    static func symbols(in dump: String, of module: String) -> [SwiftSymbol] {
        lines(dump).compactMap { line in
            guard let bar = line.firstRange(of: " | ") else { return nil }
            return SwiftSymbol(
                module: module,
                kind: .other(""),
                path: path(String(line[..<bar.lowerBound])),
                declaration: String(line[bar.upperBound...])
            )
        }
    }

    /// The dump that is kept of a module: nothing for one that is new.
    private func kept(of module: String) throws -> String {
        let file = file(of: module)
        return FileManager.default.fileExists(atPath: file.path) ? try String(contentsOf: file, encoding: .utf8) : ""
    }

    /// What differs between the kept dumps and the library as it was built.
    ///
    /// - Parameter symbols: Each module's public symbols.
    public func findings(for symbols: [String: [SwiftSymbol]]) throws -> [Finding] {
        try Repository.modules.flatMap { module in
            let file = file(of: module)
            let kept = Self.lines(try kept(of: module))
            let built = Self.lines(Self.dump(symbols[module] ?? []))
            let path = repository.relative(file)
            return built.subtracting(kept).sorted().map {
                Finding(file: path, rule: "PublicAPI", message: "not in the dump: \($0)")
            }
                + kept.subtracting(built).sorted().map {
                    Finding(file: path, rule: "PublicAPI", message: "gone from the library: \($0)")
                }
        }
    }

    /// Writes the dumps anew, for a change of the API that is meant.
    ///
    /// - Parameter symbols: Each module's public symbols.
    /// - Returns: What was there before and can no longer be called as it was.
    @discardableResult
    public func update(with symbols: [String: [SwiftSymbol]]) throws -> [String] {
        try Repository.modules.flatMap { module in
            let kept = try kept(of: module)
            try Self.dump(symbols[module] ?? []).write(to: file(of: module), atomically: true, encoding: .utf8)
            return Self.broken(from: kept, to: symbols[module] ?? [])
        }
    }

    /// The symbols of a dump that a call can no longer use as it did: gone, or without a parameter it had, or with one
    /// more that has to be given.
    ///
    /// - Parameters:
    ///   - dump: The dump as it was.
    ///   - symbols: The module's public symbols as they are.
    static func broken(from dump: String, to symbols: [SwiftSymbol]) -> [String] {
        let now = Dictionary(grouping: symbols) { ([$0.owner ?? "", $0.baseName]).joined(separator: ".") }
        return lines(dump).sorted().compactMap { line in
            let name = line.firstRange(of: " | ").map { String(line[..<$0.lowerBound]) } ?? line
            let old = SwiftSymbol(module: "", kind: .other(""), path: path(name), declaration: "")
            let still = now[[old.owner ?? "", old.baseName].joined(separator: ".")] ?? []
            return still.contains { takes(old.labels, $0) } ? nil : name
        }
    }

    /// Whether a function still takes the arguments it took, in their order, and asks for no more.
    private static func takes(_ labels: [String], _ symbol: SwiftSymbol) -> Bool {
        var rest = labels[...]
        for label in symbol.labels {
            if rest.first == label {
                rest = rest.dropFirst()
            } else if !hasDefault(label, in: symbol.declaration) {
                return false
            }
        }
        return rest.isEmpty
    }

    /// Whether a parameter need not be given: `size: Size = .medium`, `@ViewBuilder icon: () -> Icon = { EmptyView()
    /// }`.
    private static func hasDefault(_ label: String, in declaration: String) -> Bool {
        let parameter = parameters(of: declaration).first { parameter in
            let words = parameter.split(separator: " ").drop { $0.hasPrefix("@") }
            return words.first.map { $0 == label || $0 == "\(label):" } ?? false
        }
        return parameter?.contains(" = ") == true
    }

    /// The parameters of a declaration, each as it is written: a comma inside a parameter's own type or value parts
    /// none.
    private static func parameters(of declaration: String) -> [Substring] {
        guard let opening = declaration.firstIndex(of: "(") else { return [] }
        var (parameters, depth, before) = ([Substring](), 0, Character(" "))
        var start = declaration.index(after: opening)
        for index in declaration.indices[opening...] {
            let sign = declaration[index]
            defer { before = sign }
            switch sign {
            case "(", "[", "{", "<": depth += 1
            // The end of an arrow closes nothing.
            case ">" where before == "-": break
            case ")", "]", "}", ">": depth -= 1
            case "," where depth == 1:
                parameters.append(declaration[start..<index])
                start = declaration.index(after: index)
            default: break
            }
            if depth == 0 { return parameters + [declaration[start..<index]] }
        }
        return parameters
    }

    /// A symbol's path out of its name in a dump, whose last part may hold dots of its own: `Range...(_:_:)`.
    private static func path(_ name: String) -> [String] {
        let labels = name.firstIndex(of: "(") ?? name.endIndex
        var parts = name[..<labels].split(separator: ".").map(String.init)
        guard let last = parts.popLast() else { return [name] }
        return parts + [last + name[labels...]]
    }

    private static func lines(_ text: String) -> Set<String> {
        Set(text.split(separator: "\n").map(String.init))
    }
}
