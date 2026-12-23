import Foundation

// How a quantity is written: its rounding and its digits, reckoned here and not by the system's formatter, so that the
// three libraries write one value the same way.

extension PantrixStrings {
    /// A quantity as this language writes it: `1,234.5`, and `1.234,5` in Turkish.
    ///
    /// - Parameters:
    ///   - value: The quantity.
    ///   - fractionDigits: The most digits after its mark. A half is rounded away from nought.
    ///   - minFractionDigits: The fewest digits after its mark, noughts where the quantity has none.
    ///   - grouped: Whether the whole is written in groups of three.
    public func decimal(
        _ value: Double,
        fractionDigits: Int = 2,
        minFractionDigits: Int = 0,
        grouped: Bool = true
    ) -> String {
        guard value.isFinite else { return notFinite(value) }
        let digits = WrittenDigits(abs(value), fraction: checked(minFractionDigits, fractionDigits))
        return signed(value, digits, written(digits, grouped: grouped))
    }

    /// A quantity written short, by the thousand: `1.2K`, `2.5M`, and `1,2 B` in Turkish.
    ///
    /// - Parameters:
    ///   - value: The quantity.
    ///   - fractionDigits: The most digits after its mark.
    ///   - minFractionDigits: The fewest digits after its mark.
    public func compact(_ value: Double, fractionDigits: Int = 1, minFractionDigits: Int = 0) -> String {
        guard value.isFinite else { return notFinite(value) }
        let places = checked(minFractionDigits, fractionDigits)
        let templates = [
            self.thousandsTemplate, self.millionsTemplate, self.billionsTemplate, self.trillionsTemplate
        ]
        // The first kind of which the quantity, rounded, is under a thousand: 999,950 is a million, and not a thousand
        // thousands. The last kind takes whatever is left.
        var kind = 0
        var digits = WrittenDigits(abs(value), fraction: places)
        while kind < templates.count, digits.whole.count > 3 {
            kind += 1
            digits = WrittenDigits(abs(value) / Self.thousands[kind], fraction: places)
        }
        let number = written(digits, grouped: true)
        let short = kind == 0 ? number : templates[kind - 1].replacing("{number}", with: number)
        return signed(value, digits, short)
    }

    /// A share of a whole as a share of a hundred: `26%`, and `%26` in Turkish.
    ///
    /// - Parameters:
    ///   - share: The share, 1 for the whole.
    ///   - fractionDigits: The most digits after its mark.
    ///   - minFractionDigits: The fewest digits after its mark.
    public func percent(_ share: Double, fractionDigits: Int = 0, minFractionDigits: Int = 0) -> String {
        guard share.isFinite else { return notFinite(share) }
        let digits = WrittenDigits(abs(share) * 100, fraction: checked(minFractionDigits, fractionDigits))
        let number = written(digits, grouped: true)
        return signed(share, digits, self.percentTemplate.replacing("{number}", with: number))
    }

    /// A file's size: `512 B`, `1.2 KB`, `34 MB`. A size is counted by the thousand, as iOS counts it.
    ///
    /// - Parameter bytes: The size in bytes.
    public func fileSize(_ bytes: Int) -> String {
        precondition(bytes >= 0, "A file's size is no fewer than none bytes: \(bytes)")
        func sized(_ template: String, _ value: Double, places: Int) -> String {
            template.replacing("{number}", with: decimal(value, fractionDigits: places))
        }
        guard bytes >= 1000 else { return sized(self.bytesTemplate, Double(bytes), places: 0) }
        let kinds = [self.kilobytesTemplate, self.megabytesTemplate, self.gigabytesTemplate]
        var kind = 0
        var size = Double(bytes) / 1000
        while kind < kinds.count - 1, size.rounded() >= 1000 {
            size /= 1000
            kind += 1
        }
        return sized(kinds[kind], size, places: size < 10 ? 1 : 0)
    }

    private static let thousands = [1, 1e3, 1e6, 1e9, 1e12]

    private func checked(_ fewest: Int, _ most: Int) -> ClosedRange<Int> {
        precondition(fewest >= 0 && fewest <= most, "A fraction has no more digits at the least than at the most")
        return fewest...most
    }

    private func notFinite(_ value: Double) -> String { value.isNaN ? "NaN" : value < 0 ? self.minusSign + "∞" : "∞" }

    private func signed(_ value: Double, _ digits: WrittenDigits, _ text: String) -> String {
        value < 0 && !digits.isNought ? self.minusSign + text : text
    }

    private func written(_ digits: WrittenDigits, grouped: Bool) -> String {
        let isGrouped = grouped && !self.groupSeparator.isEmpty
        let whole = isGrouped ? self.grouped(digits.whole) : digits.whole
        let number = digits.fraction.isEmpty ? whole : whole + self.decimalSeparator + digits.fraction
        guard self.digits != Self.westernDigits else { return number }
        let own = Array(self.digits)
        return String(number.map { sign in sign.isASCII ? sign.wholeNumberValue.map { own[$0] } ?? sign : sign })
    }

    private func grouped(_ whole: String) -> String {
        let digits = Array(whole)
        let first = digits.count % 3
        var groups = first == 0 ? [] : [String(digits[..<first])]
        for start in stride(from: first, to: digits.count, by: 3) { groups.append(String(digits[start..<(start + 3)])) }
        return groups.joined(separator: self.groupSeparator)
    }
}

/// A quantity's digits before its mark and after it, rounded.
struct WrittenDigits: Hashable {
    let whole: String
    let fraction: String

    /// Whether every digit is a nought.
    var isNought: Bool { (whole + fraction).allSatisfy { $0 == "0" } }

    /// - Parameters:
    ///   - magnitude: The quantity without its sign.
    ///   - fraction: The fewest and the most digits after its mark.
    init(_ magnitude: Double, fraction: ClosedRange<Int>) {
        // A Double holds fifteen digits that can be trusted. A quantity that has them all before its mark has none
        // after it.
        let places = magnitude >= Self.trusted ? 0 : min(fraction.upperBound, 15)
        let digits = Self.wholeDigits(magnitude * pow(10, Double(places)))
        let all = String(repeating: "0", count: max(0, places + 1 - digits.count)) + digits
        var after = String(all.suffix(places))
        while after.hasSuffix("0") { after.removeLast() }
        whole = String(all.dropLast(places))
        self.fraction = after + String(repeating: "0", count: max(0, fraction.lowerBound - after.count))
    }

    private static let trusted = 1e15

    private static func wholeDigits(_ scaled: Double) -> String {
        // Of more digits than can be trusted, the fifteen that can are written, and noughts for the rest.
        var head = scaled
        var noughts = 0
        while head >= trusted {
            head /= 10
            noughts += 1
        }
        return String(Int(rounded(head))) + String(repeating: "0", count: noughts)
    }

    /// The nearest whole number, a half away from nought. What a Double holds a hair under a half, as it holds 1.005
    /// times a hundred, is the half it was written as.
    private static func rounded(_ scaled: Double) -> Double {
        let seen = scaled + min(scaled * 4.440892098500626e-16, 0.01)
        let below = seen.rounded(.down)
        return seen - below >= 0.5 ? below + 1 : below
    }
}
