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

    /// What differs between the kept dumps and the library as it was built.
    ///
    /// - Parameter symbols: Each module's public symbols.
    public func findings(for symbols: [String: [SwiftSymbol]]) throws -> [Finding] {
        try Repository.modules.flatMap { module in
            let file = file(of: module)
            let kept = try Self.lines(String(contentsOf: file, encoding: .utf8))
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
    public func update(with symbols: [String: [SwiftSymbol]]) throws {
        for module in Repository.modules {
            try Self.dump(symbols[module] ?? []).write(to: file(of: module), atomically: true, encoding: .utf8)
        }
    }

    private static func lines(_ text: String) -> Set<String> {
        Set(text.split(separator: "\n").map(String.init))
    }
}
