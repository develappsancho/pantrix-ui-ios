/// The differences that are meant, each with its reason: `Parity/known-differences.txt`.
///
/// A line is a path, in which a star stands for any run of characters, and its reason after ` # `.
struct KnownDifferences {
    struct Line: Hashable {
        let number: Int
        let pattern: String
    }

    private(set) var lines: [Line] = []

    init(_ text: String) throws {
        for (index, raw) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            guard !raw.hasPrefix("#"), !raw.allSatisfy(\.isWhitespace) else { continue }
            guard let reason = raw.firstRange(of: " # "), !raw[reason.upperBound...].allSatisfy(\.isWhitespace) else {
                throw ParityMapping.Problem(description: "Parity/known-differences.txt:\(index + 1): no reason: \(raw)")
            }
            lines.append(Line(number: index + 1, pattern: raw[..<reason.lowerBound].filter { !$0.isWhitespace }))
        }
    }

    func line(for id: String) -> Line? { lines.first { matches(id, pattern: $0.pattern) } }
}
