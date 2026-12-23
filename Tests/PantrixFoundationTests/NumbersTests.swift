import Testing

@testable import PantrixFoundation

struct NumbersTests {
    private let english = PantrixStrings.english
    private let turkish = PantrixStrings.turkish
    private let arabic = PantrixStrings.arabic

    @Test func `a quantity is written with its language's marks and digits`() {
        #expect(english.decimal(1_234_567.891) == "1,234,567.89")
        #expect(turkish.decimal(1_234_567.891) == "1.234.567,89")
        #expect(arabic.decimal(1_234_567.891) == "١\u{066C}٢٣٤\u{066C}٥٦٧\u{066B}٨٩")
        #expect(turkish.decimal(0.5) == "0,5")
    }

    @Test func `the whole is grouped by three from its end`() {
        let wholes: [Double] = [1, 12, 123, 1_234, 12_345, 123_456, 1_234_567, 12_345_678, 123_456_789]
        let grouped = [
            "1", "12", "123", "1,234", "12,345", "123,456", "1,234,567", "12,345,678", "123,456,789"
        ]
        #expect(wholes.map { english.decimal($0) } == grouped)
        #expect(english.decimal(1_234_567.5, grouped: false) == "1234567.5")
        #expect(english.copy { $0.groupSeparator = "" }.decimal(1_234_567.5) == "1234567.5")
        #expect(english.copy { $0.groupSeparator = " . " }.decimal(1_234_567) == "1 . 234 . 567")
    }

    @Test func `a fraction has as many digits as it is asked and no noughts at its end`() {
        #expect(english.decimal(2.50) == "2.5")
        #expect(english.decimal(2.0) == "2")
        #expect(english.decimal(2.5, minFractionDigits: 2) == "2.50")
        #expect(english.decimal(3.14159265, fractionDigits: 5) == "3.14159")
        #expect(english.decimal(3.14159265, fractionDigits: 0) == "3")
        #expect(english.decimal(0.000012345, fractionDigits: 8) == "0.00001235")
        #expect(english.decimal(0.1 + 0.2) == "0.3")
        #expect(english.decimal(1.5, fractionDigits: 3, minFractionDigits: 3) == "1.500")
    }

    @Test func `a half is rounded away from nought, as it was written`() {
        #expect([0.5, 1.5, 2.5, 3.5].map { english.decimal($0, fractionDigits: 0) } == ["1", "2", "3", "4"])
        #expect([-0.5, -1.5, -2.5].map { english.decimal($0, fractionDigits: 0) } == ["-1", "-2", "-3"])
        #expect(english.decimal(999.995) == "1,000")
        #expect([1.005, 0.615, 1.255, 8.345].map { english.decimal($0) } == ["1.01", "0.62", "1.26", "8.35"])
        #expect(english.decimal(4.35, fractionDigits: 1) == "4.4")
        #expect(english.decimal(25_000_000_000.005) == "25,000,000,000.01")
        #expect(english.decimal(1.0049) == "1")
        #expect(english.decimal(100.49999999999993, fractionDigits: 0) == "100")
    }

    @Test func `every hundredth is written back and every half after it goes up`() throws {
        func text(_ hundredths: Int) -> String {
            let rest = hundredths % 100
            return "\(hundredths / 100).\(rest < 10 ? "0" : "")\(rest)"
        }
        func written(_ text: String) throws -> String {
            let value = try #require(Double(text))
            return english.decimal(value, fractionDigits: 2, minFractionDigits: 2, grouped: false)
        }
        for hundredths in stride(from: 0, through: 200_000, by: 7) {
            #expect(try written(text(hundredths)) == text(hundredths))
            #expect(try written("\(text(hundredths))5") == text(hundredths + 1))
            #expect(try written("\(text(hundredths))49") == text(hundredths))
        }
    }

    @Test func `what is under nought has a minus and what rounds to nought has none`() {
        #expect(turkish.decimal(-1234.5) == "-1.234,5")
        #expect(english.copy { $0.minusSign = "−" }.decimal(-5) == "−5")
        #expect(arabic.decimal(-12.5) == "\u{061C}-١٢\u{066B}٥")
        #expect(english.decimal(-0.006) == "-0.01")
        #expect(english.decimal(-100.5) == "-100.5")
        #expect(english.compact(-10_000) == "-10K")
        #expect(english.percent(-0.1) == "-10%")
        #expect(english.decimal(-0.004) == "0")
        #expect(english.decimal(-0.0) == "0")
        #expect(english.decimal(-0.004, minFractionDigits: 2) == "0.00")
    }

    @Test func `what a Double does not hold is not written`() {
        #expect(english.decimal(123_456_789_012_345.678) == "123,456,789,012,346")
        #expect(english.decimal(1.0 / 3, fractionDigits: 20) == "0.333333333333333")
        #expect(english.decimal(9_007_199_254_740_992.0) == "9,007,199,254,740,990")
        #expect(english.decimal(12345.678901234567, fractionDigits: 15) == "12,345.6789012346")
        #expect(
            english.decimal(12345.678901234567, fractionDigits: 15, minFractionDigits: 12) == "12,345.678901234600"
        )
        #expect(english.decimal(.leastNonzeroMagnitude) == "0")
        let largest = "179769313486232" + String(repeating: "0", count: 294)
        #expect(english.decimal(.greatestFiniteMagnitude, grouped: false) == largest)
        #expect(english.decimal(.nan) == "NaN")
        #expect(english.compact(.infinity) == "\u{221E}")
        #expect(arabic.decimal(-.infinity) == "\u{061C}-\u{221E}")
    }

    @Test func `a quantity is written short by the thousand`() {
        let quantities: [Double] = [0, 7, 999, 1000, 1234, 12_500, 125_000, 1_000_000, 2_500_000, 3.4e9, 7.8e12]
        let short = ["0", "7", "999", "1K", "1.2K", "12.5K", "125K", "1M", "2.5M", "3.4B", "7.8T"]
        #expect(quantities.map { english.compact($0) } == short)
        #expect(english.compact(1.5e15) == "1,500T")
        #expect(english.compact(999.94) == "999.9")
        #expect([999_949, 999_950, 999.96, 999.96e12].map { english.compact($0) } == ["999.9K", "1M", "1K", "1,000T"])
        #expect(english.compact(1_250_000, fractionDigits: 2) == "1.25M")
        #expect(english.compact(1_250_000) == "1.3M")
        #expect(english.compact(1499, fractionDigits: 0) == "1K")
        #expect(english.compact(319_000, minFractionDigits: 1) == "319.0K")
        #expect(turkish.compact(319_000, minFractionDigits: 1) == "319,0\u{00A0}B")
        let turkishShort = ["1,2\u{00A0}B", "2,5\u{00A0}Mn", "3,4\u{00A0}Mr", "7,8\u{00A0}Tn"]
        #expect([1234, 2.5e6, 3.4e9, 7.8e12].map { turkish.compact($0) } == turkishShort)
        #expect(arabic.compact(1234) == "١\u{066B}٢\u{00A0}ألف")
    }

    @Test func `a share is written as a share of a hundred`() {
        #expect(english.percent(0.256) == "26%")
        #expect(english.percent(0.256, fractionDigits: 1) == "25.6%")
        #expect(english.percent(0.07) == "7%")
        #expect(english.percent(12.5) == "1,250%")
        #expect(english.percent(-0.001) == "0%")
        #expect(turkish.percent(0.256) == "%26")
        #expect(turkish.percent(-0.05) == "-%5", "the minus stands before the sign, as Turkish writes it")
        #expect(arabic.percent(0.5) == "٥٠\u{066A}\u{061C}")
        #expect(english.percent(0.05, fractionDigits: 1, minFractionDigits: 1) == "5.0%")
    }

    @Test func `a pack writes with the marks and the words it is given`() {
        let swiss = english.copy {
            $0.groupSeparator = "'"
            $0.percentTemplate = "{number} %"
        }
        #expect(swiss.decimal(1_234_567.5) == "1'234'567.5")
        #expect(swiss.percent(0.256) == "26 %")
        #expect(english.copy { $0.digits = "abcdefghij" }.decimal(120.5) == "bca.f")
        let german = english.copy {
            $0.decimalSeparator = ","
            $0.groupSeparator = "."
            $0.thousandsTemplate = "{number} Tsd."
        }
        #expect(german.compact(1234) == "1,2 Tsd.")
        #expect(german.compact(3.4e9) == "3,4B", "what it has no word of its own for is said as English says it")
    }
}
