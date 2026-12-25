import Foundation

/// The names of the library's public declarations, read out of the dumps in `API/`: what stands in no other type, what
/// is added to Apple's types, and the types inside others.
struct PublicNames {
    struct Name: Hashable {
        let name: String
        let module: String
    }

    static let modules = ["PantrixFoundation", "PantrixComponents", "PantrixCharts", "PantrixTesting"]

    /// The names a module at a time, in the order of the alphabet.
    let all: [Name]
    private let modules: [String: String]

    init(_ folder: LibraryFolder) throws {
        var all: [Name] = []
        for module in Self.modules {
            let lines = try folder.text("API/\(module).txt").components(separatedBy: "\n")
            let symbols = lines.compactMap { line -> (path: String, declaration: Substring)? in
                guard let bar = line.range(of: " | ") else { return nil }
                return (String(line[..<bar.lowerBound].prefix { $0 != "(" }), line[bar.upperBound...])
            }
            let own = Set(symbols.map(\.path).filter { !$0.contains(".") })
            var known: Set<String> = []
            for (path, declaration) in symbols where known.insert(path).inserted {
                let owner = path.prefix { $0 != "." }
                let isType = declaration.contains(
                    #/^(@MainActor |indirect |final )*(struct|class|enum|actor|protocol) /#
                )
                // `PantrixTheme` may be declared in one module and be given more in another.
                let isAdded = path.contains(".") && !own.contains(String(owner)) && !owner.hasPrefix("Pantrix")
                if !path.contains(".") || isAdded || isType { all.append(Name(name: path, module: module)) }
            }
        }
        self.all = all
        modules = Dictionary(all.map { ($0.name, $0.module) }) { first, _ in first }
    }

    /// The module of a declaration, or of the type it is in.
    func module(of name: String) -> String? { modules[name] ?? modules[String(name.prefix { $0 != "." })] }
}
