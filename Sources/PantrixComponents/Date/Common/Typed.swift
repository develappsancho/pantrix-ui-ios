/// What the digits of a field make.
enum Typed<Value: Equatable>: Equatable {
    /// No digit.
    case nothing
    /// Fewer digits than a whole value.
    case part
    /// Whole digits that name no value: the 31st of February, or 25 o'clock.
    case noSuch
    /// A value: a day, a time.
    case whole(Value)

    /// The value, or nil where there is none.
    var value: Value? { if case .whole(let value) = self { value } else { nil } }
}

/// The digits of a text in any script, written as `0` to `9`.
func digits(of text: some StringProtocol) -> String {
    String(text.compactMap { $0.wholeNumberValue }.filter { $0 < 10 }.compactMap { "\($0)".first })
}

/// The runs of digits in a text, whatever stands between them.
func digitRuns(in text: some StringProtocol) -> [String] {
    text.split { $0.wholeNumberValue.map { $0 > 9 } ?? true }.map { digits(of: $0) }
}

/// Digits `0` to `9` in a language's own, with a mark after some of them as soon as so many are typed: `18` shows as
/// `18.` where a mark stands after two, and the next digit is the next part's.
///
/// - Parameters:
///   - digits: The digits, `0` to `9`.
///   - language: The language's ten digits, nought first.
///   - mark: The mark.
///   - ends: How many digits stand before each mark.
func marked(_ digits: String, in language: [Character], by mark: Character, after ends: [Int]) -> String {
    var shown = ""
    for (index, digit) in digits.enumerated() {
        shown.append(digit.wholeNumberValue.map { language[$0] } ?? digit)
        if ends.contains(index + 1) { shown.append(mark) }
    }
    return shown
}
