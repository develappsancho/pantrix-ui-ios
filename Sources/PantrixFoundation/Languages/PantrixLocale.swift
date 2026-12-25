import SwiftUI

/// The language the components speak and lay out in.
public struct PantrixLocale: Hashable, Sendable {
    /// The language as BCP 47 writes it: `tr`, `en-GB`.
    public var languageTag: String
    /// The side a line of the language starts at.
    public var layoutDirection: LayoutDirection
    /// The day a week starts on, 1 for Monday to 7 for Sunday.
    public var firstDayOfWeek: Int

    /// - Parameters:
    ///   - languageTag: The language, `tr` or `en-GB`.
    ///   - layoutDirection: The side a line starts at: the language's own unless given. A layout from the right is
    ///     tried with `PantrixLocale("en", layoutDirection: .rightToLeft)`.
    ///   - firstDayOfWeek: The day a week starts on, 1 for Monday to 7 for Sunday: the language's own unless given.
    public init(_ languageTag: String, layoutDirection: LayoutDirection? = nil, firstDayOfWeek: Int? = nil) {
        let language = Self.language(of: languageTag)
        let first = firstDayOfWeek ?? Self.firstDays[language] ?? 7
        precondition(
            (1...7).contains(first),
            "A week starts on one of its days, 1 for Monday to 7 for Sunday: \(first)"
        )
        self.languageTag = languageTag
        self.layoutDirection = layoutDirection ?? (Self.fromTheRight.contains(language) ? .rightToLeft : .leftToRight)
        self.firstDayOfWeek = first
    }

    /// The language of one of the system's locales: what a theme speaks unless it is given another.
    ///
    /// - Parameter locale: The locale, such as the one of SwiftUI's environment.
    public init(_ locale: Locale) {
        let language = locale.language
        let parts = [language.languageCode?.identifier, language.script?.identifier, locale.region?.identifier]
        let tag = parts.compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "-")
        self.init(tag.isEmpty ? "en" : tag)
    }

    private static let fromTheRight: Set = ["ar", "fa", "he", "iw", "ur", "ps", "sd", "ug", "yi"]
    private static let firstDays = ["tr": 1, "ar": 6]

    /// English, left to right.
    public static let english = PantrixLocale("en")
    /// Turkish, left to right.
    public static let turkish = PantrixLocale("tr")
    /// Arabic, right to left.
    public static let arabic = PantrixLocale("ar")

    /// The language alone, without its script and its region: `en` of `en-GB`.
    public var language: String { Self.language(of: languageTag) }

    private static func language(of tag: String) -> String { tag.prefix { $0 != "-" }.lowercased() }

    /// The system's locale of the same language, for what the system orders and writes.
    package var locale: Locale { Locale(identifier: languageTag) }

    /// A text without the difference between its capitals and its small letters, as this language pairs them: `I` is
    /// `ı` in Turkish and in Azerbaijani, and `i` everywhere else.
    ///
    /// - Parameter text: The text to fold.
    public func fold(_ text: String) -> String {
        let isTurkic = language == "tr" || language == "az"
        var folded = ""
        for scalar in text.unicodeScalars {
            switch scalar {
            case "I" where isTurkic: folded += "ı"
            case "İ": folded += "i"
            default: folded += scalar.properties.lowercaseMapping
            }
        }
        return folded
    }

    /// Whether a text has another in it, whatever the capitals of either.
    ///
    /// - Parameters:
    ///   - text: The text that is searched.
    ///   - part: What is looked for.
    public func contains(_ text: String, _ part: String) -> Bool {
        part.isEmpty || fold(text).contains(fold(part))
    }

    /// Whether one text comes before another in this language's alphabet, whatever their capitals: `ç` after `c` and
    /// before `d` in Turkish. `names.sorted { locale.areInOrder($0, $1) }`.
    ///
    /// - Parameters:
    ///   - first: The text that is to come first.
    ///   - second: The text that is to come after it.
    public func areInOrder(_ first: String, _ second: String) -> Bool { textOrder(first, second) == .orderedAscending }

    /// How two texts stand to each other in this language's alphabet, whatever their capitals.
    ///
    /// - Parameters:
    ///   - first: The one text.
    ///   - second: The other text.
    public func textOrder(_ first: String, _ second: String) -> ComparisonResult {
        first.compare(second, options: .caseInsensitive, range: nil, locale: locale)
    }
}
