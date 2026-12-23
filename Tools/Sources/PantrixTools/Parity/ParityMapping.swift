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
    /// The labels of single declarations' parameters, by a path with stars in it or without. The last line that fits
    /// holds.
    private(set) var labels: [(pattern: String, parameter: String, label: String?)] = []
    /// Kotlin types by the Swift type that stands for them, where the general rule names another.
    private(set) var receivers: [String: String] = [:]
    /// Single declarations by their Swift path, or nil for one that is not written. The last line that fits holds.
    private(set) var names: [(pattern: String, path: String?)] = []
    /// Members of any type by their Swift name.
    private(set) var members: [String: String] = [:]
    /// Swift types whose members are looked up in another type as well.
    private(set) var lookups: [String: String] = [:]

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
            case ("label", 4): labels.append((words[1], words[2], words[3] == "-" ? nil : words[3]))
            case ("member", 3): members[words[1]] = words[2]
            case ("lookup", 3): lookups[words[1]] = words[2]
            case ("name", 3) where !words[2].contains("*") || words[1].filter { $0 == "*" }.count == 1:
                names.append((words[1], words[2] == "-" ? nil : words[2]))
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
    ///
    /// - Parameters:
    ///   - parameters: The parameters of the function, or of the type's constructor.
    ///   - path: The path of the declaration they belong to.
    func labels(of parameters: [KotlinDeclaration.Parameter], in path: String) -> [Label] {
        let names = Set(parameters.map(\.name))
        return parameters.compactMap { parameter in
            // What is said of a single declaration stands before what is said of all.
            if let own = labels.last(where: { $0.parameter == parameter.name && matches(path, pattern: $0.pattern) }) {
                return own.label.map { Label(name: $0, isClosure: parameter.type.contains("->")) }
            }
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
        guard let line = names.last(where: { matches(path, pattern: $0.pattern) }) else { return nil }
        guard let swift = line.path, swift.contains("*") else { return .some(line.path) }
        // The star stands for the same thing on both sides.
        let sides = line.pattern.split(separator: "*", omittingEmptySubsequences: false)
        let star = path.dropFirst(sides[0].count).dropLast(sides[1].count)
        let parts = swift.split(separator: ".").map { $0 == "*" ? member(String(star)) : String($0) }
        return .some(parts.joined(separator: "."))
    }

    /// A Kotlin type's name in Swift: the prefix before the outermost type, and no companion.
    func type(_ name: String) -> String {
        if let mapped = receivers[name] { return mapped }
        let parts = name.split(separator: ".").filter { $0 != "Companion" }.map(String.init)
        guard let first = parts.first else { return name }
        return ([first.hasPrefix("Pantrix") ? first : "Pantrix\(first)"] + parts.dropFirst()).joined(separator: ".")
    }

    /// A member's name in Swift: a small first letter, and a constant's words written together.
    func member(_ name: String) -> String {
        if let mapped = members[name] { return mapped }
        if name.contains("_"), name == name.uppercased() {
            let words = name.split(separator: "_").map { $0.lowercased() }
            return words[0] + words.dropFirst().map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        }
        guard let first = name.first else { return name }
        return first.lowercased() + name.dropFirst()
    }
}
