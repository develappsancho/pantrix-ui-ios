import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

struct FieldEditTests {
    /// What a field holds and shows after an edit, with the caret as a bar.
    private func edit(
        _ text: String,
        _ typed: String,
        _ rules: FieldRules = FieldRules(),
        caret: Int? = nil
    ) -> [String] {
        let edit = FieldEdit(of: text, typed: typed, typedCaret: caret, rules: rules)
        var shown = rules.shown(edit.text)
        shown.insert("|", at: edit.place(in: shown))
        return [edit.text, shown]
    }

    private let card = FieldRules(
        maxLength: 8,
        input: { $0.filter(\.isNumber) },
        output: { text in
            text.enumerated().map { ($0 > 0 && $0 % 4 == 0 ? " " : "") + String($1) }.joined()
        }
    )

    @Test func `an edit is taken as it was typed where nothing is asked of it`() {
        #expect(edit("", "a") == ["a", "a|"])
        #expect(edit("abc", "abxc") == ["abxc", "abx|c"])
        #expect(edit("abc", "ac") == ["ac", "a|c"])
        #expect(edit("abc", "") == ["", "|"])
        #expect(edit("aa", "aaa") == ["aaa", "aaa|"])
        #expect(edit("a👩🏽‍🚀", "a👩🏽‍🚀b") == ["a👩🏽‍🚀b", "a👩🏽‍🚀b|"])
    }

    @Test func `an edit past the limit is turned down whole, and one that shortens the text is not`() {
        let three = FieldRules(maxLength: 3)
        #expect(edit("abc", "abxc", three) == ["abc", "ab|c"])
        #expect(edit("ab", "abcd", three) == ["ab", "ab|"])
        #expect(edit("abcdef", "abcde", three) == ["abcde", "abcde|"], "a text that was too long may be cut")
        #expect(edit("abc", "abd", three) == ["abd", "abd|"])
    }

    @Test func `the caret tells a letter from its neighbour of the same kind`() {
        #expect(edit("aa", "aaa", caret: 1) == ["aaa", "a|aa"])
        #expect(edit("aa", "a", caret: 0) == ["a", "|a"])
        #expect(edit("1122", "11122", card, caret: 2) == ["11122", "11|12 2"])
        #expect(edit("ab", "acb", caret: 2) == ["acb", "ac|b"])
        #expect(edit("ab", "xy", caret: 0) == ["xy", "xy|"], "a caret that says nothing of the edit")
    }

    @Test func `what does not belong in the text is left out, and the caret stays`() {
        let digits = FieldRules(input: { $0.filter(\.isNumber) })
        #expect(edit("12", "1a2", digits) == ["12", "1|2"])
        #expect(edit("12", "1a92", digits) == ["192", "19|2"])
        let loud = FieldRules(input: { $0.uppercased() })
        #expect(edit("AB", "AcB", loud) == ["ACB", "AC|B"])
    }

    @Test func `a text shown in groups is typed as one`() {
        #expect(edit("1234", "12345", card) == ["12345", "1234 5|"])
        #expect(edit("12345", "12934 5", card) == ["129345", "129|3 45"])
        #expect(edit("12345", "1234 ", card) == ["1234", "1234|"])
        #expect(edit("123456", "12345 6", card) == ["123456", "1234 5|6"], "nothing is typed twice")
        #expect(edit("", "1234 5678", card) == ["12345678", "1234 5678|"])
        #expect(edit("12345678", "1234 56789", card) == ["12345678", "1234 5678|"])
    }

    @Test func `the character before a gap goes when the gap is deleted`() {
        #expect(edit("12345", "12345", card) == ["1235", "123|5"])
    }

    @Test func `a text is set smaller until it fits its room`() {
        let fit = TextFit(style: PantrixTypography.standard.headline, least: 12)
        #expect(fit.size(of: "1250", in: 300, .large) == 28)
        #expect(fit.size(of: "1250", in: CGFloat?.none, .large) == 28)
        let long = fit.size(of: "1250000000000000,00", in: 200, .large)
        #expect(long < 28 && long > 12)
        #expect(fit.size(of: String(repeating: "9", count: 90), in: 200, .large) == 12)
        #expect(fit.size(of: "1250000000000000,00", in: 200, .accessibility1) < long)
        #expect(fit.style(at: 14).lineHeight == 17)

        let lines = String(repeating: "word ", count: 40)
        let several = fit.size(of: lines, in: CGSize(width: 300, height: 100), .large)
        #expect(several < 28 && several >= 12)
        #expect(fit.size(of: lines, in: CGSize(width: 300, height: CGFloat.infinity), .large) == 28)
        #expect(fit.size(of: "a", in: CGSize(width: 300, height: 100), .large) == 28)
    }
}
