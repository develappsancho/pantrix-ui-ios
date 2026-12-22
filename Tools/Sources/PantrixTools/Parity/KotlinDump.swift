import Foundation

/// What the Kotlin library's own ABI dump counts, to hold the reader of its sources to.
///
/// The dump names no parameter, so it cannot be compared with Swift; it knows of every public declaration, so a
/// declaration the reader missed shows here.
struct KotlinDump {
    /// The paths of the types, nested ones with their owners'.
    private(set) var types: Set<String> = []
    /// The paths of the enums' entries.
    private(set) var entries: Set<String> = []
    /// How many functions of one path stand outside a type.
    private(set) var functions: [String: Int] = [:]
    /// The paths of the properties outside a type.
    private(set) var properties: Set<String> = []

    init(_ text: String) {
        // The composition's compiler writes a function whose parameter is a value class twice, the second time with a
        // question mark after its type: one function.
        var signatures: Set<String> = []
        var isOtherPlatforms = false
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.contains("// Targets: [") {
                isOtherPlatforms = !line.contains("ios")
            } else if line.isEmpty {
                isOtherPlatforms = false
            }
            guard !isOtherPlatforms else { continue }
            // Each line ends with its declaration's signature: `// com.pantrixui.foundation/PantrixTheme|null[0]`.
            guard let comment = line.range(of: " // ", options: .backwards) else { continue }
            let signature = line[comment.upperBound...]
            guard let bar = signature.firstIndex(of: "|"), signature.contains("/") else { continue }
            let path = String(signature[..<bar])
            guard !path.contains("$"), !path.contains("<") else { continue }
            let isOutside = !line.hasPrefix(" ")
            let header = line[..<comment.lowerBound].drop { $0 == " " }
            let words = header.split(separator: " ").prefix(4)
            if words.contains("entry") {
                entries.insert(path)
            } else if words.contains("class") || words.contains("interface") || words.contains("object") {
                types.insert(path)
            } else if words.contains("fun"), isOutside {
                if signatures.insert(String(signature.filter { $0 != "?" })).inserted {
                    functions[path, default: 0] += 1
                }
            } else if words.contains("val") || words.contains("var"), isOutside {
                properties.insert(path)
            }
        }
    }

    /// Everything the dump knows and the reader did not find, or found another number of.
    ///
    /// - Parameter declarations: What the reader found in the same module.
    func missing(from declarations: [KotlinDeclaration]) -> [String] {
        var readTypes: Set<String> = []
        var readEntries: Set<String> = []
        var readFunctions: [String: Int] = [:]
        var readProperties: Set<String> = []
        for declaration in declarations {
            let path = "\(declaration.package)/\(declaration.name)"
            switch declaration.kind {
            case .type, .enumeration, .interface, .object:
                readTypes.insert(path)
                declaration.entries?.forEach { readEntries.insert("\(path).\($0)") }
            case .function: readFunctions[path, default: 0] += 1
            case .property: readProperties.insert(path)
            case .alias: break
            }
        }
        var missing = types.subtracting(readTypes).map { "type \($0)" }
        missing += entries.subtracting(readEntries).map { "entry \($0)" }
        missing += properties.subtracting(readProperties).map { "property \($0)" }
        for (path, count) in functions where readFunctions[path] != count {
            missing.append("function \(path): \(count) in the dump, \(readFunctions[path] ?? 0) read")
        }
        return missing.sorted()
    }
}
