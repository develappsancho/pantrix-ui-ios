import Foundation

/// A check on a field's value, which says what is wrong in the reader's language: `.notBlank(String(localized:
/// "Required"))`.
public struct PantrixRule<Value>: Sendable {
    /// Gives what is wrong with a value, or nil where nothing is.
    public let check: @Sendable (Value) -> String?

    /// - Parameter check: Gives what is wrong with a value, or nil where nothing is.
    public init(_ check: @escaping @Sendable (Value) -> String?) { self.check = check }

    /// The value fits a condition of the app's own.
    ///
    /// - Parameters:
    ///   - message: What is said where it does not.
    ///   - predicate: The condition.
    public static func satisfies(_ message: String, _ predicate: @escaping @Sendable (Value) -> Bool) -> PantrixRule {
        PantrixRule { predicate($0) ? nil : message }
    }
}

extension PantrixRule where Value == String {
    /// Something is written, more than spaces.
    ///
    /// - Parameter message: What is said where nothing is.
    public static func notBlank(_ message: String) -> PantrixRule {
        PantrixRule { $0.allSatisfy(\.isWhitespace) ? message : nil }
    }

    /// The text has at least a number of characters, the spaces at its ends aside.
    ///
    /// - Parameters:
    ///   - length: The fewest characters.
    ///   - message: What is said where it has fewer.
    public static func minLength(_ length: Int, _ message: String) -> PantrixRule {
        PantrixRule { $0.trimmingCharacters(in: .whitespacesAndNewlines).count < length ? message : nil }
    }

    /// The text has at most a number of characters.
    ///
    /// - Parameters:
    ///   - length: The most characters.
    ///   - message: What is said where it has more.
    public static func maxLength(_ length: Int, _ message: String) -> PantrixRule {
        PantrixRule { $0.count > length ? message : nil }
    }

    /// The whole text fits a regular expression.
    ///
    /// - Parameters:
    ///   - pattern: The expression, as `NSRegularExpression` writes one. One that cannot be read fits nothing.
    ///   - message: What is said where the text does not fit.
    public static func matches(_ pattern: String, _ message: String) -> PantrixRule {
        PantrixRule { text in
            guard let expression = try? NSRegularExpression(pattern: "\\A(?:\(pattern))\\z") else { return message }
            let whole = NSRange(text.startIndex..., in: text)
            return expression.firstMatch(in: text, range: whole) == nil ? message : nil
        }
    }
}

extension PantrixRule where Value == Bool {
    /// The box is checked: the terms are accepted.
    ///
    /// - Parameter message: What is said where it is not.
    public static func mustBeTrue(_ message: String) -> PantrixRule { PantrixRule { $0 ? nil : message } }
}

extension PantrixRule {
    /// Something is chosen.
    ///
    /// - Parameter message: What is said where nothing is.
    public static func required<Wrapped>(_ message: String) -> PantrixRule where Value == Wrapped? {
        PantrixRule { $0 == nil ? message : nil }
    }
}
