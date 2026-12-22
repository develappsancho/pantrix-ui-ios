/// How the Kotlin library's names are written in Swift, read from `Parity/mapping.txt`.
///
/// What the file does not say follows the general rule: a type has the `Pantrix` prefix, everything else starts with a
/// small letter, and a parameter keeps its name.
public struct ParityMapping: Sendable {
    /// A value and the callback that changes it, which one binding takes the place of.
    struct Pair: Hashable, Sendable {
        let value: String
        let callback: String
        let label: String
    }

    /// Kotlin parameters by their Swift label, or nil where SwiftUI's own way takes their place.
    private(set) var parameters: [String: String?] = [:]
    private(set) var pairs: [Pair] = []
    /// Kotlin types an extension is called on, by the Swift type that stands for them.
    private(set) var receivers: [String: String] = [:]
    /// Single declarations by their Swift path, or nil for one that is not written. The last line that fits holds.
    private(set) var names: [(pattern: String, path: String?)] = []

    public struct Problem: Error, CustomStringConvertible {
        public let description: String
    }

    public init(_ text: String) throws {
        for (index, raw) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let line = raw.firstRange(of: " # ").map { raw[..<$0.lowerBound] } ?? raw
            let words = line.split(separator: " ").map(String.init)
            guard let first = words.first, !first.hasPrefix("#") else { continue }
            switch (first, words.count) {
            case ("parameter", 3): parameters[words[1]] = .some(words[2] == "-" ? nil : words[2])
            case ("pair", 4): pairs.append(.init(value: words[1], callback: words[2], label: words[3]))
            case ("receiver", 3): receivers[words[1]] = words[2]
            case ("name", 3): names.append((words[1], words[2] == "-" ? nil : words[2]))
            default: throw Problem(description: "Parity/mapping.txt:\(index + 1): not understood: \(raw)")
            }
        }
    }

    /// A parameter as an initializer in Swift is to take it.
    struct Label: Hashable, Sendable {
        let name: String
        /// Whether it is a closure, which a call may write after its brackets: it stands where Swift puts it, and not
        /// where Kotlin has it.
        let isClosure: Bool
    }

    /// The labels a Kotlin function's parameters have in Swift, in their order.
    func labels(of parameters: [KotlinDeclaration.Parameter]) -> [Label] {
        let names = Set(parameters.map(\.name))
        return parameters.compactMap { parameter in
            if let pair = pairs.first(where: { $0.value == parameter.name && names.contains($0.callback) }) {
                return Label(name: pair.label, isClosure: false)
            }
            if pairs.contains(where: { $0.callback == parameter.name && names.contains($0.value) }) { return nil }
            let mapped = self.parameters[parameter.name] ?? parameter.name
            return mapped.map { Label(name: $0, isClosure: parameter.type.contains("->")) }
        }
    }

    /// What a single declaration is said to be called; nil in the outer optional where nothing is said of it.
    func name(for path: String) -> String?? {
        names.last { matches(path, pattern: $0.pattern) }.map(\.path)
    }

    /// A Kotlin type's name in Swift: the prefix before the outermost type, and no companion.
    func type(_ name: String) -> String {
        if let mapped = receivers[name] { return mapped }
        let parts = name.split(separator: ".").filter { $0 != "Companion" }.map(String.init)
        guard let first = parts.first else { return name }
        return ([first.hasPrefix("Pantrix") ? first : "Pantrix\(first)"] + parts.dropFirst()).joined(separator: ".")
    }

    static func member(_ name: String) -> String {
        guard let first = name.first else { return name }
        return first.lowercased() + name.dropFirst()
    }
}
