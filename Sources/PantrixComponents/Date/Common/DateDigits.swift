import PantrixFoundation

/// A part of a typed day.
enum DatePart: Hashable {
    case day
    case month
    case year

    /// How many digits it is.
    var digits: Int { self == .year ? 4 : 2 }
}

/// How a date field reads and writes the digits of a day.
extension PantrixDateFieldFormat {
    /// How many digits a whole day is.
    static let digitCount = 8

    /// The parts in the order this format types them.
    var parts: [DatePart] {
        switch order {
        case .dayMonthYear: [.day, .month, .year]
        case .monthDayYear: [.month, .day, .year]
        case .yearMonthDay: [.year, .month, .day]
        }
    }

    /// The eight digits a day is typed as, or none for a year that four digits cannot hold.
    func digits(of day: PantrixDate) -> String {
        guard (0...9999).contains(day.year) else { return "" }
        return parts.map { part in
            let value =
                switch part {
                case .day: String(day.day)
                case .month: String(day.month)
                case .year: String(day.year)
                }
            return String(repeating: "0", count: part.digits - value.count) + value
        }
        .joined()
    }

    /// What digits written as `0` to `9` in this order make.
    func read(_ digits: String) -> Typed<PantrixDate> {
        guard !digits.isEmpty else { return .nothing }
        guard digits.count >= Self.digitCount else { return .part }
        var rest = digits[...]
        var values: [DatePart: Int] = [:]
        for part in parts {
            values[part] = Int(rest.prefix(part.digits))
            rest = rest.dropFirst(part.digits)
        }
        return Self.day(values).map(Typed.whole) ?? .noSuch
    }

    /// How digits are shown: in the language's own, with the mark after each part as soon as the part is whole.
    func shown(_ digits: String, in language: [Character]) -> String {
        let first = parts[0].digits
        return marked(digits, in: language, by: separator, after: [first, first + parts[1].digits])
    }

    /// The day a text writes where it is a whole day written out, as one pastes it, or nil: its three parts in this
    /// format's order, or else the year first, as ISO 8601 writes it.
    ///
    /// The parts are set apart, and may be stood around, by any marks but letters. A day or a month may be one digit; a
    /// year of two digits is the one of the hundred years around today that ends in them, from 80 years before it to 19
    /// after.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - today: Today.
    func day(writtenAs text: String, today: PantrixDate) -> PantrixDate? {
        guard !text.contains(where: \.isLetter) else { return nil }
        let runs = digitRuns(in: text)
        if runs.count == 1, runs[0].count == Self.digitCount {
            return read(runs[0]).value ?? Self.iso.read(runs[0]).value
        }
        guard runs.count == 3 else { return nil }
        return Self.day(of: runs, as: parts, shortYearNear: today.year)
            ?? Self.day(of: runs, as: Self.iso.parts, shortYearNear: nil)
    }

    private static func day(of runs: [String], as parts: [DatePart], shortYearNear thisYear: Int?) -> PantrixDate? {
        var values: [DatePart: Int] = [:]
        for (part, run) in zip(parts, runs) {
            let isShortYear = part == .year && run.count == 2
            guard part == .year ? run.count == 4 || (isShortYear && thisYear != nil) : run.count <= 2 else {
                return nil
            }
            values[part] = Int(run)
            if isShortYear, let thisYear, let lastTwo = Int(run) {
                values[part] = year(endingIn: lastTwo, near: thisYear)
            }
        }
        return day(values)
    }

    private static func day(_ values: [DatePart: Int]) -> PantrixDate? {
        guard let year = values[.year], let month = values[.month], let day = values[.day], (1...12).contains(month),
            (1...PantrixDate.daysInMonth(year: year, month: month)).contains(day)
        else { return nil }
        return PantrixDate(year: year, month: month, day: day)
    }

    /// The year that ends in two digits, of the hundred from 80 years before a year to 19 after it.
    static func year(endingIn lastTwo: Int, near thisYear: Int) -> Int {
        let first = thisYear - 80
        let year = first - first % 100 + lastTwo
        return year < first ? year + 100 : year
    }

    /// The pattern a field of this format shows while it is empty, in the language's letters: `DD/MM/YYYY`.
    func pattern(in strings: PantrixStrings) -> String {
        named(strings.dayLetters, strings.monthLetters, strings.yearLetters).joined(separator: String(separator))
    }

    /// The order of the parts in words, as a screen reader is told it: "Day, Month, Year".
    func partsSaid(in strings: PantrixStrings) -> String {
        named(strings.day, strings.words.month, strings.year).joined(separator: strings.listSeparator)
    }

    private func named(_ day: String, _ month: String, _ year: String) -> [String] {
        parts.map { $0 == .day ? day : $0 == .month ? month : year }
    }
}
