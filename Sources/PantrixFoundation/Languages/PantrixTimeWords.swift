/// The phrases that count time: "Last 15 minutes", "~ 2 hours ago".
///
/// A language counts by its own grammar, so a phrase is a function and not a template: English has one form for one and
/// another for more, Turkish one for every count, Arabic six.
///
/// The library's own come with their packs, and write their numbers in the pack's `digits`. An app's are written as the
/// app writes them.
public protocol PantrixTimeWords: Hashable, Sendable {
    /// This moment.
    var now: String { get }

    /// A unit after an amount that stands in a field of its own: `minutes`.
    ///
    /// - Parameters:
    ///   - unit: The unit.
    ///   - count: The amount it is written after.
    func unit(_ unit: PantrixTimeUnit, count: Int) -> String

    /// A unit of the past after such an amount: `minutes ago`.
    ///
    /// - Parameters:
    ///   - unit: The unit.
    ///   - count: The amount it is written after.
    func unitAgo(_ unit: PantrixTimeUnit, count: Int) -> String

    /// A unit of the time to come after such an amount: `minutes from now`.
    ///
    /// - Parameters:
    ///   - unit: The unit.
    ///   - count: The amount it is written after.
    func unitFromNow(_ unit: PantrixTimeUnit, count: Int) -> String

    /// A stretch that ends now: `Last 15 minutes`.
    ///
    /// - Parameters:
    ///   - amount: How many.
    ///   - unit: The unit.
    func last(_ amount: Int, _ unit: PantrixTimeUnit) -> String

    /// A stretch that starts now: `Next 15 minutes`.
    ///
    /// - Parameters:
    ///   - amount: How many.
    ///   - unit: The unit.
    func next(_ amount: Int, _ unit: PantrixTimeUnit) -> String

    /// A moment behind now: `15 minutes ago`.
    ///
    /// - Parameters:
    ///   - amount: How many.
    ///   - unit: The unit.
    ///   - approximate: Whether the amount is rounded: `~ 2 hours ago`.
    func ago(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String

    /// A moment ahead of now: `in 15 minutes`.
    ///
    /// - Parameters:
    ///   - amount: How many.
    ///   - unit: The unit.
    ///   - approximate: Whether the amount is rounded.
    func fromNow(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String

    /// The switch that rounds a moment to a unit: `Round to the hour`.
    ///
    /// - Parameter unit: The unit.
    func roundTo(_ unit: PantrixTimeUnit) -> String

    /// A phrase whose moment is rounded: `1 day ago, rounded to the day`.
    ///
    /// - Parameters:
    ///   - phrase: The phrase.
    ///   - unit: What its moment is rounded to.
    func rounded(_ phrase: String, to unit: PantrixTimeUnit) -> String

    /// A range between two phrases: `1 day ago to now`.
    ///
    /// - Parameters:
    ///   - start: What it starts at.
    ///   - end: What it ends at.
    func range(_ start: String, _ end: String) -> String
}

/// The library's own phrases, whose numbers are written in the digits of the pack that holds them. An app's phrases
/// have digits of their own.
protocol TimeWordsInDigits: PantrixTimeWords {
    /// The ten digits, from nought to nine.
    var digits: String { get set }
}

extension TimeWordsInDigits {
    fileprivate func number(_ amount: Int) -> String { String(amount).written(in: digits) }
}

extension PantrixTimeWords {
    /// These phrases with their numbers in a pack's digits, where the phrases are the library's own.
    func written(in digits: String) -> any PantrixTimeWords {
        guard var own = self as? any TimeWordsInDigits else { return self }
        own.digits = digits
        return own
    }
}

/// English's phrases.
struct EnglishTimeWords: TimeWordsInDigits {
    var digits = PantrixStrings.westernDigits
    let now = "now"

    func unit(_ unit: PantrixTimeUnit, count: Int) -> String { noun(unit, count) }

    func unitAgo(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit, count)) ago" }

    func unitFromNow(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit, count)) from now" }

    func last(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "Last \(counted(amount, unit))" }

    func next(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "Next \(counted(amount, unit))" }

    func ago(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "\(tilde(approximate))\(counted(amount, unit)) ago"
    }

    func fromNow(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "\(tilde(approximate))in \(counted(amount, unit))"
    }

    func roundTo(_ unit: PantrixTimeUnit) -> String { "Round to the \(singular(unit))" }

    func rounded(_ phrase: String, to unit: PantrixTimeUnit) -> String { "\(phrase), rounded to the \(singular(unit))" }

    func range(_ start: String, _ end: String) -> String { "\(start) to \(end)" }

    private func counted(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "\(number(amount)) \(noun(unit, amount))" }

    private func noun(_ unit: PantrixTimeUnit, _ count: Int) -> String { singular(unit) + (count == 1 ? "" : "s") }

    private func singular(_ unit: PantrixTimeUnit) -> String {
        switch unit {
        case .seconds: "second"
        case .minutes: "minute"
        case .hours: "hour"
        case .days: "day"
        case .weeks: "week"
        case .months: "month"
        case .years: "year"
        }
    }
}

/// Turkish's phrases: a noun after a number is not in the plural.
struct TurkishTimeWords: TimeWordsInDigits {
    var digits = PantrixStrings.westernDigits
    let now = "şimdi"

    func unit(_ unit: PantrixTimeUnit, count: Int) -> String { noun(unit).bare }

    func unitAgo(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit).bare) önce" }

    func unitFromNow(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit).bare) sonra" }

    func last(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "Son \(number(amount)) \(noun(unit).bare)" }

    func next(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "Önümüzdeki \(number(amount)) \(noun(unit).bare)" }

    func ago(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "\(tilde(approximate))\(number(amount)) \(noun(unit).bare) önce"
    }

    func fromNow(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "\(tilde(approximate))\(number(amount)) \(noun(unit).bare) sonra"
    }

    func roundTo(_ unit: PantrixTimeUnit) -> String {
        let dative = noun(unit).dative
        return "\(dative.prefix(1).uppercased())\(dative.dropFirst()) yuvarla"
    }

    func rounded(_ phrase: String, to unit: PantrixTimeUnit) -> String { "\(phrase), \(noun(unit).dative) yuvarlanmış" }

    func range(_ start: String, _ end: String) -> String { "\(start) – \(end)" }

    /// A unit's name, and the name as what is rounded to: `saat`, `saate`.
    private func noun(_ unit: PantrixTimeUnit) -> (bare: String, dative: String) {
        switch unit {
        case .seconds: ("saniye", "saniyeye")
        case .minutes: ("dakika", "dakikaya")
        case .hours: ("saat", "saate")
        case .days: ("gün", "güne")
        case .weeks: ("hafta", "haftaya")
        case .months: ("ay", "aya")
        case .years: ("yıl", "yıla")
        }
    }
}

/// Arabic's phrases: a noun's form goes by its count, and two of a thing is a form of its own, with no number.
struct ArabicTimeWords: TimeWordsInDigits {
    var digits = "٠١٢٣٤٥٦٧٨٩"
    let now = "الآن"

    func unit(_ unit: PantrixTimeUnit, count: Int) -> String { noun(unit).alone(count) }

    func unitAgo(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit).alone(count)) قبل الآن" }

    func unitFromNow(_ unit: PantrixTimeUnit, count: Int) -> String { "\(noun(unit).alone(count)) من الآن" }

    func last(_ amount: Int, _ unit: PantrixTimeUnit) -> String { "آخر \(noun(unit).counted(amount, number(amount)))" }

    func next(_ amount: Int, _ unit: PantrixTimeUnit) -> String { noun(unit).next(amount, number(amount)) }

    func ago(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "قبل \(about(approximate))\(noun(unit).counted(amount, number(amount)))"
    }

    func fromNow(_ amount: Int, _ unit: PantrixTimeUnit, approximate: Bool) -> String {
        "بعد \(about(approximate))\(noun(unit).counted(amount, number(amount)))"
    }

    func roundTo(_ unit: PantrixTimeUnit) -> String { "التقريب إلى \(noun(unit).definite)" }

    func rounded(_ phrase: String, to unit: PantrixTimeUnit) -> String { "\(phrase)، مقرّبًا إلى \(noun(unit).definite)" }

    func range(_ start: String, _ end: String) -> String { "من \(start) إلى \(end)" }

    private func about(_ approximate: Bool) -> String { approximate ? "حوالي " : "" }

    private struct Noun {
        let one: String
        /// Two of it where it stands alone, and after a word that governs it.
        let twoAlone: String
        let twoAfter: String
        let few: String
        let many: String
        let other: String
        let definite: String
        let isFeminine: Bool

        /// - Parameter written: The amount in the pack's digits.
        func counted(_ amount: Int, _ written: String) -> String {
            switch ArabicPlural(amount) {
            case .one: one
            case .two: twoAfter
            case .few: "\(written) \(few)"
            case .many: "\(written) \(many)"
            case .zero, .other: "\(written) \(other)"
            }
        }

        func alone(_ count: Int) -> String {
            switch ArabicPlural(count) {
            case .one: one
            case .two: twoAlone
            case .few: few
            case .many: many
            case .zero, .other: other
            }
        }

        func next(_ amount: Int, _ written: String) -> String {
            switch ArabicPlural(amount) {
            case .one: "\(definite) \(isFeminine ? "القادمة" : "القادم")"
            case .two: "ال\(twoAfter) \(isFeminine ? "القادمتين" : "القادمين")"
            case .few: "الـ\(written) \(few) القادمة"
            case .many: "الـ\(written) \(many) القادمة"
            case .zero, .other: "الـ\(written) \(other) القادمة"
            }
        }
    }

    private func noun(_ unit: PantrixTimeUnit) -> Noun {
        func noun(_ forms: [String], isFeminine: Bool) -> Noun {
            Noun(
                one: forms[0],
                twoAlone: forms[1],
                twoAfter: forms[2],
                few: forms[3],
                many: forms[4],
                other: forms[5],
                definite: forms[6],
                isFeminine: isFeminine
            )
        }
        return switch unit {
        case .seconds:
            noun(["ثانية", "ثانيتان", "ثانيتين", "ثوانٍ", "ثانية", "ثانية", "الثانية"], isFeminine: true)
        case .minutes:
            noun(["دقيقة", "دقيقتان", "دقيقتين", "دقائق", "دقيقة", "دقيقة", "الدقيقة"], isFeminine: true)
        case .hours:
            noun(["ساعة", "ساعتان", "ساعتين", "ساعات", "ساعة", "ساعة", "الساعة"], isFeminine: true)
        case .days:
            noun(["يوم", "يومان", "يومين", "أيام", "يومًا", "يوم", "اليوم"], isFeminine: false)
        case .weeks:
            noun(["أسبوع", "أسبوعان", "أسبوعين", "أسابيع", "أسبوعًا", "أسبوع", "الأسبوع"], isFeminine: false)
        case .months:
            noun(["شهر", "شهران", "شهرين", "أشهر", "شهرًا", "شهر", "الشهر"], isFeminine: false)
        case .years:
            noun(["سنة", "سنتان", "سنتين", "سنوات", "سنة", "سنة", "السنة"], isFeminine: true)
        }
    }
}

/// The forms Arabic's grammar has by count, as Unicode's CLDR tells them apart.
enum ArabicPlural: Hashable {
    case zero, one, two, few, many, other

    init(_ count: Int) {
        switch (count, count % 100) {
        case (0, _): self = .zero
        case (1, _): self = .one
        case (2, _): self = .two
        case (_, 3...10): self = .few
        case (_, 11...99): self = .many
        default: self = .other
        }
    }
}

extension String {
    /// A number with each of its digits as ten others have it.
    ///
    /// - Parameter digits: The ten, from nought to nine.
    func written(in digits: String) -> String {
        guard digits != PantrixStrings.westernDigits else { return self }
        let own = Array(digits)
        return String(map { sign in sign.wholeNumberValue.map { own[$0] } ?? sign })
    }
}

private func tilde(_ approximate: Bool) -> String { approximate ? "~ " : "" }
