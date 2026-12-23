/// Compares the public API of the Swift library with the Compose Multiplatform library's.
///
/// What Kotlin has and Swift has not is work still to be done, and the report lists it. What Swift has alone is a
/// mistake or a known difference. Neither may be left unsaid in a package that is declared complete.
public struct ParityCheck {
    /// What the comparison came to.
    public struct Outcome {
        /// How many of the Kotlin library's declarations the Swift one has.
        public internal(set) var written = 0
        /// The paths of what is still to be written, by the Kotlin package.
        public internal(set) var missing: [String: [String]] = [:]
        /// How many differences the list of known ones holds the reason of.
        public internal(set) var known = 0
        /// What stops the check.
        public internal(set) var findings: [Finding] = []

        /// The report of what is still to be written, with each package's count.
        public var report: String {
            let total = missing.values.reduce(0) { $0 + $1.count }
            var text = "\(written) written, \(known) known differences, \(total) to write\n"
            for (package, paths) in missing.sorted(by: { $0.key < $1.key }) {
                text += "\n\(package): \(paths.count)\n"
                text += paths.sorted().map { "  \($0)\n" }.joined()
            }
            return text
        }
    }

    private let mapping: ParityMapping
    private let known: KnownDifferences
    private let complete: [String]

    /// - Parameters:
    ///   - mapping: The text of `Parity/mapping.txt`.
    ///   - known: The text of `Parity/known-differences.txt`.
    ///   - complete: The text of `Parity/complete.txt`: a Kotlin package a line, in which nothing may be missing.
    public init(mapping: String, known: String, complete: String) throws {
        self.mapping = try ParityMapping(mapping)
        self.known = try KnownDifferences(known)
        self.complete = complete.split(separator: "\n").map(String.init).filter { !$0.hasPrefix("#") }
    }

    public func compare(_ kotlin: [KotlinDeclaration], with swift: [SwiftSymbol]) -> Outcome {
        var outcome = Outcome()
        var used: Set<KnownDifferences.Line> = []
        let index = SwiftIndex(swift, lookups: mapping.lookups)
        var claimed: Set<String> = []
        var claimedLabels: [String: Set<String>] = [:]
        for expectation in Set(kotlin.flatMap { ParityExpectation.all(of: $0, mapping: mapping) }) {
            claimed.insert(expectation.path)
            claimed.formUnion(index.enumCase(for: expectation.path).map { [$0.joined] } ?? [])
            if let (type, name) = expectation.path.splitAtLastDot, let other = mapping.lookups[type] {
                claimed.formUnion([other, "\(other).\(name)"])
            }
            if case .initializer(let labels) = expectation.kind {
                claimedLabels[expectation.path, default: []].formUnion(labels.map(\.name))
            }
            if index.has(expectation) {
                outcome.written += 1
            } else if let line = known.line(for: expectation.id) {
                used.insert(line)
                outcome.known += 1
            } else {
                outcome.missing[expectation.package, default: []].append(expectation.id)
            }
        }
        for (id, message) in index.extras(claimed: claimed, labels: claimedLabels) {
            if let line = known.line(for: id) {
                used.insert(line)
                outcome.known += 1
            } else {
                outcome.findings.append(Finding(file: id, rule: "Parity", message: message))
            }
        }
        for line in known.lines where !used.contains(line) {
            let message = "matches nothing any more: \(line.pattern)"
            outcome.findings.append(
                Finding(file: "Parity/known-differences.txt", line: line.number, rule: "Parity", message: message)
            )
        }
        for (package, paths) in outcome.missing where complete.contains(where: { matches(package, pattern: $0) }) {
            outcome.findings += paths.map {
                Finding(file: $0, rule: "Parity", message: "missing, in a package that is declared complete")
            }
        }
        outcome.findings.sort { ($0.file, $0.line, $0.message) < ($1.file, $1.line, $1.message) }
        return outcome
    }
}

/// The Swift library's symbols by their paths.
private struct SwiftIndex {
    private var types: [String: SwiftSymbol] = [:]
    private var members: [String: SwiftSymbol] = [:]
    private var initializers: [String: [SwiftSymbol]] = [:]
    private let lookups: [String: String]

    init(_ symbols: [SwiftSymbol], lookups: [String: String]) {
        self.lookups = lookups
        for symbol in symbols {
            let path = symbol.joined
            switch symbol.kind {
            case .type: types[path] = symbol
            case .initializer: initializers[symbol.owner ?? "", default: []].append(symbol)
            case .enumCase, .function, .property: members[path] = symbol
            case .other: break
            }
        }
    }

    func has(_ expectation: ParityExpectation) -> Bool {
        let path = expectation.path
        switch expectation.kind {
        case .type: return types[path] != nil || enumCase(for: path) != nil
        case .member:
            if members[path] != nil || types[path] != nil { return true }
            guard let (owner, name) = path.splitAtLastDot else { return false }
            if let other = lookups[owner], members["\(other).\(name)"] != nil { return true }
            return enumCase(for: owner).map { $0.labels.contains(name) || $0.labels == ["_"] } ?? false
        case .initializer(let labels):
            let ways = initializers[path] ?? enumCase(for: path).map { [$0] } ?? []
            return ways.contains { Self.takes(labels, in: $0.labels) }
        }
    }

    /// The enum's case that stands for a type inside another, as Kotlin's sealed types have them, or the function of
    /// the outer type that makes one: `.button(key:label:)`.
    ///
    /// - Parameter path: The path the type would have.
    func enumCase(for path: String) -> SwiftSymbol? {
        guard types[path] == nil, let (owner, name) = path.splitAtLastDot, let first = name.first else { return nil }
        let symbol = members["\(owner).\(first.lowercased())\(name.dropFirst())"]
        return symbol?.kind == .enumCase || symbol?.kind == .function ? symbol : nil
    }

    /// Whether an initializer takes each of the labels, those that are no closures in their order. One it takes without
    /// a label is its first.
    private static func takes(_ wanted: [ParityMapping.Label], in labels: [String]) -> Bool {
        var rest = labels[...]
        for (position, label) in wanted.enumerated() {
            if label.isClosure {
                guard labels.contains(label.name) else { return false }
            } else if let index = rest.firstIndex(of: label.name) {
                rest = rest[(index + 1)...]
            } else if position == 0, rest.first == "_" {
                rest = rest.dropFirst()
            } else {
                return false
            }
        }
        return true
    }

    /// What no Kotlin declaration asked for, by the name a known difference gives it.
    func extras(claimed: Set<String>, labels: [String: Set<String>]) -> [(id: String, message: String)] {
        // What a view, a comparable value or a described one has to have.
        let conformances: Set = ["body", "==", "<", "hash", "hashValue", "description", "debugDescription", "id"]
        var extras: [(String, String)] = []
        for (path, symbol) in types where !claimed.contains(path) {
            extras.append(("\(symbol.module)/\(path)", "a type the Kotlin library has not"))
        }
        for (path, symbol) in members where !claimed.contains(path) && !conformances.contains(symbol.baseName) {
            if let owner = symbol.owner, types[owner] != nil, !claimed.contains(owner) { continue }
            extras.append(("\(symbol.module)/\(path)", "a member the Kotlin library has not"))
        }
        for (owner, all) in initializers {
            guard let taken = labels[owner] else { continue }
            for label in Set(all.flatMap(\.labels)).subtracting(taken).subtracting(["_"]) {
                extras.append(("\(all[0].module)/\(owner)(\(label))", "a parameter the Kotlin library has not"))
            }
        }
        return extras.sorted { $0.0 < $1.0 }
    }
}

extension SwiftSymbol {
    /// The path the parity check knows the symbol by.
    fileprivate var joined: String { (path.dropLast() + [baseName]).joined(separator: ".") }
}

extension String {
    /// A path's owner and its last name.
    fileprivate var splitAtLastDot: (owner: String, name: String)? {
        lastIndex(of: ".").map { (String(self[..<$0]), String(self[index(after: $0)...])) }
    }
}
