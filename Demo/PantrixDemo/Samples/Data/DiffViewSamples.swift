import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Two texts compared line by line: the lines the second took out of the first, put in and wrote otherwise, side by
/// side in a wide view and in one column in a narrow one. The two columns scroll together. Two versions of a file, a
/// change to a setting, a response against the one before it are read this way.
///
/// - **Lines.** A line taken out is on the danger role's soft fill with a − before it; one put in on the success
///   role's, with a +. A line written otherwise stands across from the line it was; its changed words are on a stronger
///   fill of the same role. Across from a line one text alone has, the room is crossed with thin lines.
/// - **Layout.** `layout` sets the texts out by the view's own width, at the window's breakpoints: side by side from
///   `medium`, in one column below it (`PantrixDiffLayout.adaptive`); `.sideBySide` and `.unified` always set them out
///   so. In one column a change's lines taken out come first, and the lines it put in under them.
/// - **Folded lines.** `context` unchanged lines, three by default, stay before and after each change; the rest fold
///   into one row that says how many there are, and a press opens it. `context: nil` folds nothing.
/// - **Numbers and colours.** Each line carries its number in its own text; in one column an unchanged line carries
///   both. `highlighter` colours the unchanged lines as a code editor's does; the changed lines are written in the one
///   colour that reads on their fill.
/// - **Long lines.** A line too long for its column goes on under itself, and the row takes the taller side's height.
///   `softWrap: false` scrolls the two columns sideways together.
/// - **Changes.** `PantrixDiffViewState` is the view's state, which the screen keeps with `@State`: `changes` gives the
///   changes, each with the lines of both texts it takes; `scrollToChange(_:)` brings a change into view the shorter
///   way and shows it with a bar in the primary colour at its start (`shownChange`). With a keyboard attached and the
///   focus in the view, `⌥↓` goes to the next change and `⌥↑` to the one before, and VoiceOver is told which it is.
/// - **Titles.** `beforeTitle` and `afterTitle` write the two texts' names over their columns, or in one column both
///   with an arrow between them; at the row's end stands how many lines were put in and taken out.
/// - **Comparison.** The difference is found by `PantrixDiffLine.lines(from:to:)`, Myers' shortest edit: texts of a few
///   thousand lines at once, longer ones away from the main actor. An app gives its own comparison, of what a document
///   means for example, as a list of `PantrixDiffLine`s. `ignoreWhitespace` counts lines that differ only in their
///   spaces as the same.
/// - **Marks.** Each side of a line carries a mark of its own, `beforeMark` and `afterMark`: a finding a review
///   reports, the line a reader was sent to. A mark is drawn as in a code block: a bar at the side's start, and its
///   message, what said so and its actions under the line; an unchanged line stands on the mark's band, and a line
///   taken out or put in keeps its own fill. A marked line does not fold: like a change, it stands with `context`
///   lines. An app sets the marks on the lines `PantrixDiffLine.lines(from:to:)` gives it.
/// - **Copying.** A finger held on a line copies it, whole, by the system's own menu; the numbers and the signs are not
///   copied. `selectable: false` turns it off.
/// - **VoiceOver.** After a changed line's words it is told which side it is and its number: "Removed, line 4". An
///   unchanged line is read once. The titles' summary is read in the theme's words.
/// - **Automation.** With `tagKey` the view is `DiffView_<tagKey>`, a row `Row_<line>`, in one column a changed line's
///   two sides `Row_<line>_before` and `Row_<line>_after`, a row of folded lines `Fold_<line>`, the titles
///   `Header_titles`, a mark's message `Note_<line>_before` or `Note_<line>_after`, and its actions
///   `NoteAction_<line>_<side>_<n>`. A folded row opened is reported as `expand`, a change gone to by its keys as
///   `change`.
/// - **Style and colour.** `PantrixDiffViewStyle` gives the room, the edge and the bar, `PantrixDiffViewColors` the
///   fills, the writing and the code's colours; what is not given stays the theme's.
enum DiffViewSamples: DemoSamples {
    static let api = [
        "PantrixDiffView", "PantrixDiffLine", "PantrixDiffKind", "PantrixDiffChange", "PantrixDiffLine.lines",
        "PantrixDiffLayout", "PantrixDiffViewState", "PantrixDiffViewStyle", "PantrixDiffViewColors"
    ]

    static let examples = [
        DemoExample("Two versions of a file") { DiffViewTwoVersionsSample() },
        DemoExample("One column") { DiffViewUnifiedSample() },
        DemoExample("Going to the changes") { DiffViewChangesSample() },
        DemoExample("The app's own comparison") { DiffViewOwnLinesSample() },
        DemoExample("Findings on the lines") { DiffViewMarksSample() },
        DemoExample("Spaces and lines that do not wrap") { DiffViewWhitespaceSample() },
        DemoExample("Its own colours and style") { DiffViewOwnLookSample() }
    ]
}

/// Two versions of a settings file, which four of the examples compare.
private enum MemberFile {
    static let saved = """
        {
          "name": "Ada",
          "age": 36,
          "city": "London",
          "active": true
        }
        """
    static let edited = """
        {
          "name": "Ada",
          "age": 37,
          "active": true,
          "team": "engines"
        }
        """
}

/// Reads a line of JSON: the names before a colon, the strings, the numbers, the words of the language and its signs. A
/// line hands nothing on to the next.
private struct JsonHighlighter: PantrixCodeHighlighter {
    /// Each kind of token with the expression that finds it. Of two that start at one place the first is taken.
    private static let kinds: [(kind: PantrixCodeTokenKind, pattern: String)] = [
        (.property, #""(?:\\.|[^"\\])*"(?=\s*:)"#),
        (.stringLiteral, #""(?:\\.|[^"\\])*""#),
        (.number, #"-?\d[\d.eE+-]*"#),
        (.keyword, "true|false|null"),
        (.punctuation, #"[{}\[\],:]"#)
    ]
    private static let expression = try? NSRegularExpression(
        pattern: kinds.map { "(\($0.pattern))" }.joined(separator: "|")
    )

    let initialState = 0

    func highlight(_ line: String, from state: Int) -> PantrixCodeHighlight<Int> {
        let whole = NSRange(location: 0, length: line.utf16.count)
        let found = Self.expression?.matches(in: line, range: whole) ?? []
        let tokens = found.compactMap { match in
            let place = Self.kinds.indices.first { match.range(at: $0 + 1).length > 0 }
            return place.map {
                PantrixCodeToken(
                    start: match.range.lowerBound,
                    end: match.range.upperBound,
                    kind: Self.kinds[$0].kind
                )
            }
        }
        return PantrixCodeHighlight(tokens, state: state)
    }
}

/// Two versions of a settings file, with their names. The `age` line is written otherwise, `city` is taken out and
/// `team` put in, and with it a comma after `active`; the rest is the same. The unchanged lines are coloured by a short
/// JSON highlighter of the page's own. A wide view sets them side by side, a narrow one in one column.
private struct DiffViewTwoVersionsSample: View {
    var body: some View {
        PantrixDiffView(
            before: MemberFile.saved,
            after: MemberFile.edited,
            highlighter: JsonHighlighter(),
            beforeTitle: "saved.json",
            afterTitle: "edited.json",
            tagKey: "versions"
        )
    }
}

/// The same two versions in one column: each change's lines taken out first, the lines it put in under them; every
/// unchanged line with both texts' numbers.
private struct DiffViewUnifiedSample: View {
    var body: some View {
        PantrixDiffView(before: MemberFile.saved, after: MemberFile.edited, layout: .unified, tagKey: "unified")
    }
}

/// A long text in a room given a height: three changes in sixty lines. Three lines stay before and after each change,
/// and those between fold into an "Unchanged lines" row; press one and it opens.
///
/// The buttons come from the state's `changes` list: press one and the view scrolls to that change the shorter way and
/// shows it with a bar at its start. With a keyboard attached and the focus in the view, `⌥↓` goes to the next one too.
private struct DiffViewChangesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var compare = PantrixDiffViewState()

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(Array(compare.changes.enumerated()), id: \.offset) { place, change in
                PantrixButton(
                    String(localized: "Line \(change.afterLines.lowerBound)"),
                    variant: compare.shownChange == place ? .solid : .outline,
                    size: .small,
                    tagKey: "change_\(place)"
                ) {
                    compare.scrollToChange(place)
                    log(String(localized: "Change \(place + 1): +\(change.added) −\(change.removed)"))
                }
            }
        }
        PantrixDiffView(before: JobLog.before, after: JobLog.after, state: compare, tagKey: "log")
            .frame(height: 320)
    }
}

/// A log of sixty lines, a time and a job on each, and the same log with three changes: a line written otherwise, one
/// taken out and one put in.
private enum JobLog {
    static let before = (0..<60).map { "12:\($0 < 10 ? "0" : "")\($0) job \($0 + 1) done" }.joined(separator: "\n")
    static let after: String = {
        var lines = before.components(separatedBy: "\n")
        lines[9] = "12:09 job 10 failed"
        lines.remove(at: 30)
        lines.insert("12:50 job 51 retried", at: 50)
        return lines.joined(separator: "\n")
    }()
}

/// The app's own comparison: an app that compares what two documents mean gives the lines as `PantrixDiffLine`s. Here
/// the order of the keys is no difference; only the value of `total` changed and `note` was put in.
private struct DiffViewOwnLinesSample: View {
    private let lines = [
        PantrixDiffLine(
            .unchanged,
            before: "\"id\": 4821,",
            after: "\"id\": 4821,",
            beforeNumber: 2,
            afterNumber: 3
        ),
        PantrixDiffLine(
            .changed,
            before: "\"total\": 249.90,",
            after: "\"total\": 259.90,",
            beforeNumber: 3,
            afterNumber: 2
        ),
        PantrixDiffLine(.added, before: nil, after: "\"note\": \"gift\"", afterNumber: 4)
    ]

    var body: some View {
        PantrixDiffView(lines: lines, layout: .sideBySide, context: nil, tagKey: "meaning")
    }
}

/// A review's findings, on their lines. The lines `PantrixDiffLine.lines(from:to:)` gives are marked by setting their
/// `afterMark`: the `team` line put in carries a danger bar, with its message, what said so and an action under it; the
/// unchanged `name` line stands on an info band, with its message. Press the action, and the event is written below.
private struct DiffViewMarksSample: View {
    @Environment(\.exampleLog) private var log

    private var lines: [PantrixDiffLine] {
        PantrixDiffLine.lines(from: MemberFile.saved, to: MemberFile.edited).map { line in
            var line = line
            if line.after?.contains("name") == true {
                line.afterMark = PantrixCodeMark(.info, message: String(localized: "The reviewer was sent here."))
            } else if line.after?.contains("team") == true {
                line.afterMark = PantrixCodeMark(
                    .danger,
                    message: String(localized: "The team was put in without a review."),
                    source: "policy",
                    actions: [
                        PantrixCodeMarkAction(String(localized: "Open the issue")) {
                            log(String(localized: "Issue opened: team"))
                        }
                    ]
                )
            }
            return line
        }
    }

    var body: some View {
        PantrixDiffView(
            lines: lines,
            highlighter: JsonHighlighter(),
            beforeTitle: "saved.json",
            afterTitle: "edited.json",
            tagKey: "marks"
        )
    }
}

/// With `ignoreWhitespace` on, lines whose indent alone changed count as the same, but are shown as written. With
/// `softWrap` off, long lines stay on one line and the two columns scroll sideways together.
/// `PantrixDiffLine.lines(from:to:ignoreWhitespace:)` makes the same comparison outside the view: here to say how many
/// lines changed.
private struct DiffViewWhitespaceSample: View {
    private static let before = """
        fun total(items: List<Item>): Double {
            return items.sumOf { it.price * it.count }
        }
        """
    private static let after = """
        fun total(items: List<Item>): Double {
                return items.sumOf { it.price * it.count }
        }
        fun totalWithTax(items: List<Item>, rate: Double): Double = total(items) * (1 + rate)
        """

    @State private var ignoresSpaces = true
    @State private var wraps = false

    private var changed: Int {
        PantrixDiffLine.lines(from: Self.before, to: Self.after, ignoreWhitespace: ignoresSpaces)
            .count { $0.kind != .unchanged }
    }

    var body: some View {
        let changed = changed
        PantrixSwitchButton(
            checked: $ignoresSpaces,
            label: changed == 1
                ? String(localized: "Ignore spaces: 1 changed line")
                : String(localized: "Ignore spaces: \(changed) changed lines"),
            tagKey: "ignore"
        )
        PantrixSwitchButton(checked: $wraps, label: String(localized: "Wrap the lines"), tagKey: "wrap")
        PantrixDiffView(
            before: Self.before,
            after: Self.after,
            layout: .sideBySide,
            ignoreWhitespace: ignoresSpaces,
            softWrap: wraps,
            tagKey: "code"
        )
    }
}

/// Its own colours and style: the lines taken out and put in in the app's colours, a thicker bar for the change shown,
/// more room before the code, and no line numbers.
private struct DiffViewOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixDiffView(
            before: MemberFile.saved,
            after: MemberFile.edited,
            layout: .unified,
            lineNumbers: false,
            style: PantrixDiffViewStyle(gutterGap: 12, barWidth: 4),
            colors: PantrixDiffViewColors(
                removed: theme.colors.warning.container,
                added: theme.colors.info.container
            ),
            tagKey: "own"
        )
    }
}
