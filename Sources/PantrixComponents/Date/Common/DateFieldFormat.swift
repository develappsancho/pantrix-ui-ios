import PantrixFoundation

/// The order a date field takes a day's parts in.
public enum PantrixDateFieldOrder: CaseIterable, Hashable, Sendable {
    /// The day, the month, then the year: `18.10.2026`.
    case dayMonthYear
    /// The month, the day, then the year: `10/18/2026`.
    case monthDayYear
    /// The year, the month, then the day: `2026-10-18`, as ISO 8601 writes a day.
    case yearMonthDay
}

/// How a date field takes a day: the order of its parts, and the mark that stands between them. The day and the month
/// are two digits each and the year four, whatever the order, so a whole day is eight digits.
///
/// Only the digits are typed: the field puts the mark in itself as each part is filled, and a press on the delete key
/// after it takes the digit before it away.
public struct PantrixDateFieldFormat: Hashable, Sendable {
    /// The order the parts are typed and shown in.
    public let order: PantrixDateFieldOrder
    /// What stands between the parts on the screen: a mark, never a letter, a digit or a space.
    public let separator: Character

    /// - Parameters:
    ///   - order: The order the parts are typed and shown in.
    ///   - separator: What stands between the parts: a mark, never a letter, a digit or a space.
    public init(order: PantrixDateFieldOrder, separator: Character) {
        precondition(
            !separator.isLetter && !separator.isNumber && !separator.isWhitespace,
            "The parts of a date are set apart by a mark: '\(separator)'"
        )
        self.order = order
        self.separator = separator
    }

    /// `18.10.2026`: Turkish, German, Russian, Polish and the Nordic languages but Swedish.
    public static let dayMonthYearDots = PantrixDateFieldFormat(order: .dayMonthYear, separator: ".")

    /// `18/10/2026`: British English, French, Spanish, Italian, Portuguese, Greek and Arabic.
    public static let dayMonthYearSlashes = PantrixDateFieldFormat(order: .dayMonthYear, separator: "/")

    /// `10/18/2026`: American English.
    public static let monthDayYearSlashes = PantrixDateFieldFormat(order: .monthDayYear, separator: "/")

    /// `2026-10-18`: ISO 8601, and Swedish and Lithuanian.
    public static let iso = PantrixDateFieldFormat(order: .yearMonthDay, separator: "-")

    /// The format a language writes a day in with digits, and for English its region: the United States and an English
    /// with no region name the month first, Canada writes ISO 8601, and the rest of the English speaking world the day
    /// first. A language Pantrix knows no order for is given ISO 8601, which reads the same everywhere.
    ///
    /// - Parameter locale: The language.
    public static func of(_ locale: PantrixLocale) -> PantrixDateFieldFormat {
        // A tag written with underscores is read as one written with hyphens.
        let parts = locale.languageTag.split { $0 == "-" || $0 == "_" }.map { $0.lowercased() }
        switch parts.first {
        case "en": return english(in: region(of: parts.dropFirst()))
        case "tr", "de", "ru", "pl", "cs", "sk", "fi", "nb", "no", "nn", "da", "ro", "uk", "az", "kk":
            return dayMonthYearDots
        case "fr", "es", "it", "pt", "el", "ar", "he", "id", "vi", "ms", "ur": return dayMonthYearSlashes
        case "nl": return PantrixDateFieldFormat(order: .dayMonthYear, separator: "-")
        case "ja", "zh": return PantrixDateFieldFormat(order: .yearMonthDay, separator: "/")
        case "ko", "hu": return PantrixDateFieldFormat(order: .yearMonthDay, separator: ".")
        default: return iso
        }
    }

    private static func english(in region: String?) -> PantrixDateFieldFormat {
        switch region {
        case nil, "us", "ph": monthDayYearSlashes
        case "ca": iso
        default: dayMonthYearSlashes
        }
    }

    /// The region a language's tag names: two letters for a country, three digits for a region of the world.
    private static func region(of parts: some Sequence<String>) -> String? {
        parts.first {
            ($0.count == 2 && $0.allSatisfy(\.isLetter)) || ($0.count == 3 && $0.allSatisfy(\.isNumber))
        }
    }
}
