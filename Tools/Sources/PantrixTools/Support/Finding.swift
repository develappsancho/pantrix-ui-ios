/// Something a check found: where it stands and what is wrong with it.
public struct Finding: Hashable, Sendable, CustomStringConvertible {
    /// The file, as a path in the repository.
    public let file: String
    /// The line in the file, counted from one, or 0 for the file as a whole.
    public let line: Int
    /// The rule that found it, by the name a suppression gives.
    public let rule: String
    public let message: String

    public init(file: String, line: Int = 0, rule: String, message: String) {
        self.file = file
        self.line = line
        self.rule = rule
        self.message = message
    }

    public var description: String { "\(file)\(line > 0 ? ":\(line)" : ""): \(message) [\(rule)]" }
}

/// Matches a name against a pattern in which a star stands for any run of characters.
///
/// - Parameters:
///   - name: The name to match, whole.
///   - pattern: The pattern.
public func matches(_ name: String, pattern: String) -> Bool {
    let parts = pattern.split(separator: "*", omittingEmptySubsequences: false)
    guard parts.count > 1 else { return name == pattern }
    var rest = Substring(name)
    guard rest.hasPrefix(parts[0]) else { return false }
    rest = rest.dropFirst(parts[0].count)
    for part in parts.dropFirst().dropLast() where !part.isEmpty {
        guard let range = rest.firstRange(of: part) else { return false }
        rest = rest[range.upperBound...]
    }
    return rest.hasSuffix(parts[parts.count - 1])
}
