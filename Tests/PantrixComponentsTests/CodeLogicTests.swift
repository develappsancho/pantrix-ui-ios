import Foundation
import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

struct CodeLogicTests {
    // MARK: Lines and tokens

    @Test(arguments: [
        ("", [""]), ("a", ["a"]), ("a\n", ["a"]), ("a\n\n", ["a", ""]), ("a\r\nb\rc", ["a", "b", "c"]), ("\n", [""])
    ]) func `a text is its lines, and the break that ends it starts none`(_ text: String, _ lines: [String]) {
        #expect(PantrixCodeLine.lines(of: text).map(\.text) == lines)
    }

    @Test func `a token that goes over a line's end is cut into one for each`() {
        let lines = PantrixCodeLine.lines(
            of: "a /* b\nc */ d",
            tokens: [
                PantrixCodeToken(start: 2, end: 11, kind: .comment),
                PantrixCodeToken(start: 12, end: 99, kind: .keyword)
            ]
        )
        #expect(lines[0].tokens == [PantrixCodeToken(start: 2, end: 6, kind: .comment)])
        #expect(
            lines[1].tokens == [
                PantrixCodeToken(start: 0, end: 4, kind: .comment), PantrixCodeToken(start: 5, end: 6, kind: .keyword)
            ]
        )
    }

    @Test func `the later of two tokens colours the letters, and a tab is four spaces`() {
        let paint = CodeBlockPaint(nil, around: nil, in: .light)
        let type = CodeType(PantrixTextStyle(size: 14), for: .large)
        let line = PantrixCodeLine(
            "\tlet x",
            tokens: [
                PantrixCodeToken(start: 0, end: 6, kind: .comment), PantrixCodeToken(start: 1, end: 4, kind: .keyword)
            ]
        )
        let written = line.written(in: paint, type)
        #expect(String(written.characters) == "    let x")
        let colours = written.runs.map(\.swiftUI.foregroundColor)
        #expect(colours == [paint.comment, paint.keyword, paint.comment])
    }

    @Test func `the widest line is found among many, from where each starts`() {
        let type = CodeType(PantrixTextStyle(size: 14), for: .large)
        let lines = (0..<500).map { (start: CGFloat(0), text: String(repeating: "m", count: $0 % 40)) }
        #expect(type.widest(of: lines) == type.width(of: String(repeating: "m", count: 39)))
        #expect(
            type.widest(of: [(start: CGFloat(100), text: "m"), (start: 0, text: "mm")]) == 100 + type.width(of: "m")
        )
        #expect(type.widest(of: [(start: CGFloat, text: String)]()) == 0)
    }

    // MARK: JSON

    @Test func `a document is read as the text writes it`() throws {
        let document = JsonDocument(
            #" {"a": 1.0, "b": [true, null, "x\n\u00e9\ud83d\ude00"], "c/d~": {}, "e": -2E+3} "#
        )
        let root = try #require(document.root)
        #expect(
            root.text == """
                {
                  "a": 1.0,
                  "b": [
                    true,
                    null,
                    "x\\né😀"
                  ],
                  "c/d~": {},
                  "e": -2E+3
                }
                """
        )
        #expect(root.lineCount == 10)
        #expect(root.foldingPaths(depth: .max) == ["", "/b"])
        #expect(root.way(to: "/b/2") == ["", "/b"])
        #expect(root.way(to: "/c~1d~0") == [""])
        #expect(root.way(to: "/b/7") == nil)
        #expect(root.way(to: "/b/01") == nil)
        #expect(root.way(to: "b") == nil)
    }

    @Test(arguments: [
        ("", 1, 1), ("{", 1, 2), ("[1,]", 1, 4), ("{\"a\" 1}", 1, 6), ("[01]", 1, 3), ("[1.]", 1, 4), ("[tru]", 1, 5),
        ("{\n  \"é\": x\n}", 2, 8), ("[1] 2", 1, 5), ("[\"a\nb\"]", 1, 4), ("[\"\\q\"]", 1, 4), ("[\"\\u12g4\"]", 1, 7),
        ("{a: 1}", 1, 2), ("[1 2]", 1, 4), ("[-]", 1, 3), ("[1e]", 1, 4)
    ]) func `a text that is not JSON says where the reading stopped`(_ text: String, _ line: Int, _ column: Int) {
        let document = JsonDocument(text)
        #expect(document.root == nil)
        #expect(document.fault == JsonFault(line: line, column: column))
    }

    @Test func `a text nests as deep as it may and no deeper`() {
        func nested(_ depth: Int) -> String {
            String(repeating: "[", count: depth) + String(repeating: "]", count: depth)
        }
        #expect(JsonDocument(nested(JsonDocument.deepest)).root != nil)
        #expect(JsonDocument(nested(JsonDocument.deepest + 1)).fault != nil)
        #expect(JsonDocument("\u{FEFF}[]").root != nil)
    }

    @Test func `folded values keep their numbers, and a search opens what holds it`() throws {
        let root = try #require(JsonDocument(#"{"a": {"City": "İstanbul"}, "b": [1, [2]], "c": 3}"#).root)
        let folded = root.lines { _, level in level < 1 }
        #expect(folded.map(\.number) == [1, 2, 5, 11, 12])
        #expect(folded.map(\.value) == ["{", "{ … }", "[ … ]", "3", "}"])
        #expect(folded.map(\.count) == [0, 1, 2, 0, 0])
        #expect(folded.map(\.path) == ["", "/a", "/b", "/c", ""])
        #expect(root.paths(holding: JsonSearch("ist", language: "tr")) == ["", "/a"])
        #expect(root.paths(holding: JsonSearch("ıst", language: "tr")).isEmpty)
        #expect(root.paths(holding: JsonSearch("city", language: "en")) == ["", "/a"])
        #expect(root.paths(holding: JsonSearch("  ", language: "en")).isEmpty)
        #expect(PantrixJsonView.paths(of: #"{"a": [1]}"#, depth: 1) == [""])
        #expect(PantrixJsonView.paths(of: #"{"a": [1]}"#, holding: "1") == ["", "/a"])
        #expect(PantrixJsonView.paths(of: "no").isEmpty)
        #expect(JsonSearch("aa", language: "en").places(in: "Aaaaa") == [0, 2])
    }

    @Test func `the keys walk the lines a value starts on`() throws {
        let lines = try #require(JsonDocument(#"{"a": [1, 2], "b": 3}"#).root).lines { _, _ in true }
        #expect(lines.map(\.kind) == [.open, .open, .leaf, .leaf, .close, .leaf, .close])
        #expect(lines.walk(.down, from: 3) == 5)
        #expect(lines.walk(.up, from: 5) == 3)
        #expect(lines.walk(.inside, from: 1) == 2)
        #expect(lines.walk(.inside, from: 2) == nil)
        #expect(lines.walk(.outside, from: 3) == 1)
        #expect(lines.walk(.outside, from: 5) == 0)
        #expect(lines.walk(.first, from: 5) == 0)
        #expect(lines.walk(.last, from: 0) == 5)
        #expect(lines.stop(after: nil) == 0)
        #expect(lines.stop(after: 5) == 3, "the nearest before the line that closes a value")
    }

    // MARK: Comparing

    @Test func `two texts are compared by the shortest edit`() {
        let lines = PantrixDiffLine.lines(from: "a\nb\nc\nd\n", to: "a\nx\nc\nd\ne")
        #expect(lines.map(\.kind) == [.unchanged, .changed, .unchanged, .unchanged, .added])
        #expect(lines[1].beforeMarks == [0..<1])
        #expect(lines[4].afterNumber == 5)
        let changes = lines.changes
        #expect(changes.map(\.firstLine) == [1, 4])
        #expect(changes[1].beforeLines == 5..<5)
        #expect(changes[1].afterLines == 5..<6)
        #expect(changes[1].added == 1 && changes[1].removed == 0)
        #expect(PantrixDiffLine.lines(from: "", to: "").isEmpty)
        #expect(PantrixDiffLine.lines(from: "a", to: "").map(\.kind) == [.removed])
    }

    @Test func `the lines most alike stand side by side`() {
        let lines = PantrixDiffLine.lines(
            from: "let first = 1\nlet city = \"London\"",
            to: "print(city)\nlet city = \"Paris\""
        )
        let pair = lines.first { $0.kind == .changed && $0.before?.contains("London") == true }
        #expect(pair?.after == "let city = \"Paris\"")
        #expect(pair?.beforeMarks == [12..<18])
        #expect(pair?.afterMarks == [12..<17])
    }

    @Test func `spaces are passed over where they are asked to be`() {
        #expect(PantrixDiffLine.lines(from: "a  b ", to: "a b").map(\.kind) == [.changed])
        #expect(PantrixDiffLine.lines(from: "a  b ", to: "a b", ignoreWhitespace: true).map(\.kind) == [.unchanged])
        #expect(LineDiff.changedWords("a  b", "a b c", ignoreWhitespace: true).before.isEmpty)
    }

    @Test func `the edit keeps as much as two lists have in common`() {
        var random = SystemRandomNumberGenerator()
        for _ in 0..<200 {
            let a = (0..<Int.random(in: 0...12, using: &random)).map { _ in Int.random(in: 0...3, using: &random) }
            let b = (0..<Int.random(in: 0...12, using: &random)).map { _ in Int.random(in: 0...3, using: &random) }
            let kept = KeptItems(a, b)
            let (x, y) = (zip(a, kept.before).filter(\.1).map(\.0), zip(b, kept.after).filter(\.1).map(\.0))
            #expect(x == y, "\(a) and \(b)")
            #expect(x.count == longestInCommon(a, b), "\(a) and \(b)")
        }
    }

    private func longestInCommon(_ a: [Int], _ b: [Int]) -> Int {
        var best = [[Int]](repeating: Array(repeating: 0, count: b.count + 1), count: a.count + 1)
        for (i, x) in a.enumerated() {
            for (j, y) in b.enumerated() {
                best[i + 1][j + 1] = x == y ? best[i][j] + 1 : max(best[i][j + 1], best[i + 1][j])
            }
        }
        return best[a.count][b.count]
    }

    @Test func `unchanged lines far from a change fold, and a marked one does not`() {
        let before = (1...30).map(String.init).joined(separator: "\n")
        var lines = PantrixDiffLine.lines(from: before, to: before.replacing("15", with: "x"))
        func folds(_ rows: [DiffRow]) -> [DiffRow] { rows.filter { if case .fold = $0.kind { true } else { false } } }
        let rows = lines.rows(context: 3, opened: [], isUnified: true)
        #expect(folds(rows).map(\.at) == [0, 18])
        #expect(folds(rows).map(\.kind) == [.fold(11), .fold(12)])
        #expect(rows.filter { $0.change == 0 }.map(\.name) == ["14_before", "14_after"])
        #expect(folds(lines.rows(context: 3, opened: [0], isUnified: false)).map(\.at) == [18])
        #expect(folds(lines.rows(context: nil, opened: [], isUnified: false)).isEmpty)
        lines[25].afterMark = PantrixCodeMark(.info)
        #expect(folds(lines.rows(context: 3, opened: [], isUnified: false)).map(\.at) == [0, 18, 29].dropLast())
    }

    @Test func `a highlighter is read from the state the line before ended in`() {
        let content = DiffContent(
            PantrixDiffLine.lines(from: "/*\na\n*/\nb", to: "/*\na\n*/\nb"),
            AnyHighlighter(Comments())
        )
        #expect(content.before.map { $0.first?.kind } == [.comment, .comment, .comment, nil])
        #expect(AnyHighlighter(Comments()) == AnyHighlighter(Comments()))
    }
}

/// A language that has comments of several lines and nothing else.
struct Comments: PantrixCodeHighlighter, Hashable {
    let initialState = false

    func highlight(_ line: String, from isInside: Bool) -> PantrixCodeHighlight<Bool> {
        let isComment = isInside || line.hasPrefix("/*")
        let all = PantrixCodeToken(start: 0, end: line.utf16.count, kind: .comment)
        return PantrixCodeHighlight(isComment ? [all] : [], state: isComment && !line.hasSuffix("*/"))
    }
}
