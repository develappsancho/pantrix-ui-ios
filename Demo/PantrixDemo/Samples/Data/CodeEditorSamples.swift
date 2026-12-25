import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Code to be written and changed: a text of any length, a line at a time, each run of it in the colour of what it is,
/// its lines numbered. A settings file, a query box, a script or a JSON document is edited this way.
///
/// The editor does not know the language it shows. What colours the code is the highlighter its caller gives
/// (`highlighter`): it reads a line from the state the line before ended in, and says its runs. On this page a short
/// highlighter of JSON, which stands in the code of the examples that use it, colours most of them.
///
/// - **State.** The text, the selection and the history are in a `PantrixCodeEditorState`, which the screen keeps with
///   `@State`. The state knows where each line of the text starts: a long text opens at once and is typed in as a short
///   one is. It says the text (`text`), how many lines it has (`lineCount`), a line (`line(_:)`), the line a place is
///   on (`lineOf(_:)`) and where a line starts (`lineStart(_:)`); `revision` grows with each change. `revealLines(_:)`
///   brings lines onto the screen without moving the caret.
/// - **The app's changes.** `replace(_:with:)` changes one place, `setText(_:)` the whole text, and `edit(_:)` several
///   places in one step; each is undone. `undo()` and `redo()` take back and make again a word of typing at a time;
///   `canUndo` and `canRedo` say whether there is anything to do. The system's own ways, `⌘Z`, a shake and three
///   fingers, go through the same history.
/// - **Highlighter.** A `PantrixCodeHighlighter` takes a line and the state the line before ended in, and gives the
///   line's runs and the state it ends in (`PantrixCodeHighlight`). The editor reads the lines a few at a time between
///   two frames, and after a change only as far as the change altered the state the next line is read from.
/// - **Syntax.** `PantrixCodeSyntax` names the language's brackets, quotes and comments: a bracket or a quote that is
///   typed is closed at once (`closesPairs`), and a closing one the editor put in is typed over; `⌘/` comments the
///   lines out.
/// - **Indent.** `indent` is one step of indent: two spaces unless given, other spaces or a tab. Tab indents and `⇧Tab`
///   outdents, the lines of a selection together; Return carries the line's indent on, and one step more after an
///   opening bracket.
/// - **Keys for lines.** With a keyboard attached `⌥↑` and `⌥↓` move the lines, and with `⇧` copy them; `⇧⌘K` deletes
///   them; `⇧⌘\` goes to the matching bracket.
/// - **Marks.** A line's mark (`lineMarks`) draws its tone's fill behind the line and a bar at its edge; the bar can
///   have a tone of its own (`bar`) or be left out (`showBar`), and the number can have a sign before it (`gutter`).
///   With the caret on a marked line, the line stays on its own band. A stretch's mark (`PantrixCodeRangeMark`) puts a
///   wavy line under it and a dot at the start of its line, or a fill behind it (`PantrixCodeRangeStyle`). A mark's
///   message shows while the caret is there, and a stretch's while a pointer is over it or over the message itself,
///   whose buttons it can press.
/// - **Find and replace.** `⌘F` opens the find bar, and `⌥⌘F` opens it with its replace row; matching case, whole words
///   and regular expressions are chosen there. Every match is marked in the text, and by a tick at the editor's side.
///   The app opens the bar with `find`, as it has to on a phone, and does the same without it with `findNext(_:)`,
///   `findAll(_:)`, `replaceNext(_:with:)` and `replaceAll(_:with:)`.
/// - **A row of keys.** While the editor has the focus a row of keys stands on the keyboard: Tab, the brackets and
///   signs code is written with, undo, redo and the arrows. The app gives its own row with `keyRow` (`PantrixCodeKey`),
///   and an empty one shows none.
/// - **Long lines.** A line that does not fit is not broken: the code scrolls sideways, and the line numbers stay where
///   they are. With `softWrap` the line goes on under itself as wide as the editor, its number by its first row. A line
///   is kept and shown whole, however long it is.
/// - **Colour and style.** A colour given with `PantrixCodeEditorColors` is used, and the theme's stays for the rest;
///   `PantrixCodeEditorStyle` changes the corners, the spacing and the edge's width.
/// - **Keyboard.** Tab indents; after Escape, Tab leaves the editor, so that the keyboard is never held in it.
/// - **VoiceOver.** The editor's name is `accessibilityLabel`, "Code editor" in the theme's language where it is not
///   given. A mark's message and the find bar's count are said as they change, and its `description` after the words of
///   the line it is on, as the caret comes there; the line numbers are not read.
/// - **Automation.** With `tagKey` the editor's text is `CodeEditor_<tagKey>`, a mark's message
///   `CodeEditor_<tagKey>.Note_<number>` and its actions `CodeEditor_<tagKey>.NoteAction_<n>`, the search field
///   `CodeEditor_<tagKey>.TextField_find`, and the keys of the row `CodeEditor_<tagKey>.IconButton_<name>` and
///   `CodeEditor_<tagKey>.Button_text<place>`.
enum CodeEditorSamples: DemoSamples {
    static let api = [
        "PantrixCodeEditor", "PantrixCodeEditorState", "PantrixCodeEditorBuffer", "PantrixCodeHighlighter",
        "PantrixCodeHighlight", "PantrixCodeSyntax", "PantrixCodeRangeMark", "PantrixCodeRangeStyle",
        "PantrixCodeMarkAction", "PantrixCodeSearch", "PantrixCodeEditorState.findNext",
        "PantrixCodeEditorState.findAll", "PantrixCodeEditorState.replaceNext", "PantrixCodeEditorState.replaceAll",
        "PantrixCodeFind", "PantrixCodeKey", "PantrixCodeEditorStyle", "PantrixCodeEditorColors"
    ]

    static let examples = [
        DemoExample("A JSON document") { CodeEditorJsonSample() },
        DemoExample("Find and replace with the app's buttons") { CodeEditorFindSample() },
        DemoExample("A query with a row of keys of its own") { CodeEditorQuerySample() },
        DemoExample("The state in the app's hands") { CodeEditorAppStateSample() },
        DemoExample("A read-only file") { CodeEditorReadOnlySample() },
        DemoExample("The changes between two versions") { CodeEditorCompareSample() },
        DemoExample("Long lines go on under themselves") { CodeEditorSoftWrapSample() },
        DemoExample("With a syntax, colours and a style of its own") { CodeEditorOwnLookSample() },
        DemoExample("A large document") { CodeEditorLargeSample() }
    ]
}

/// An app's settings, in JSON with comments: what three of the examples open with.
private enum SettingsFile {
    static let text = """
        {
          // What the app opens with.
          "name": "Formatico",
          "version": 3,
          /* The themes it offers,
             the first one by default. */
          "themes": ["light", "dark"],
          "fontSize": 14.5,
          "telemetry": false,
          "lastOpened": null
        }
        """
}

/// Reads JSON with comments, a line at a time: a name before a colon, a string, a number, a word of the language, its
/// signs, and comments of one line and of several.
private struct JsonHighlighter: PantrixCodeHighlighter {
    /// Each kind of run with the expression that finds it, first the comment that is still open at the line's end. Of
    /// two that start at one place the first is taken.
    private static let kinds: [(kind: PantrixCodeTokenKind, pattern: String)] = [
        (.comment, #"/\*(?:(?!\*/).)*$"#),
        (.comment, #"//.*|/\*.*?\*/"#),
        (.property, #""(?:\\.|[^"\\])*"(?=\s*:)"#),
        (.stringLiteral, #""(?:\\.|[^"\\])*"?"#),
        (.number, #"-?\d[\d.eE+-]*"#),
        (.keyword, "[a-z]+"),
        (.punctuation, #"[{}\[\],:]"#)
    ]
    private static let expression = try? NSRegularExpression(
        pattern: kinds.map { "(\($0.pattern))" }.joined(separator: "|")
    )

    /// What a line hands the next: whether it ended inside a comment.
    let initialState = false

    func highlight(_ line: String, from isInComment: Bool) -> PantrixCodeHighlight<Bool> {
        let length = line.utf16.count
        var tokens: [PantrixCodeToken] = []
        if isInComment {
            let close = (line as NSString).range(of: "*/")
            let isOver = close.location != NSNotFound
            tokens.append(PantrixCodeToken(start: 0, end: isOver ? close.upperBound : length, kind: .comment))
            if !isOver { return PantrixCodeHighlight(tokens, state: true) }
        }
        let start = tokens.last?.end ?? 0
        let rest = NSRange(location: start, length: length - start)
        var isOpen = false
        for match in Self.expression?.matches(in: line, range: rest) ?? [] {
            guard let place = Self.kinds.indices.first(where: { match.range(at: $0 + 1).length > 0 }) else { continue }
            let (start, end) = (match.range.lowerBound, match.range.upperBound)
            tokens.append(PantrixCodeToken(start: start, end: end, kind: Self.kinds[place].kind))
            isOpen = place == 0
        }
        return PantrixCodeHighlight(tokens, state: isOpen)
    }
}

/// A JSON document with comments, coloured by the page's own highlighter. The syntax names JSON's brackets, its one
/// quote and its comments: type `{` and `}` follows at once, Return opens an indented line between the two, and with a
/// keyboard attached `⌘/` comments the line out.
///
/// The fourth line is marked with a warning, and the app's name with an error: put the caret on them, and their
/// messages show under them. On an iPad the name's message shows under a pointer too.
///
/// There are two actions under the error's message (`PantrixCodeMark.actions`, `PantrixCodeMarkAction`): "Shorten the
/// name" fixes the name and the error goes, "Show the rule" says the rule. With a keyboard attached and the caret in
/// the error, `⌘.` does the first of them.
private struct CodeEditorJsonSample: View {
    @Environment(\.exampleLog) private var log
    @State private var settings = PantrixCodeEditorState(SettingsFile.text)

    /// What a check finds in the text as it is now: its marks are made again after each change.
    private var faults: [PantrixCodeRangeMark] {
        let name = (settings.text as NSString).range(of: "\"Formatico\"")
        guard name.location != NSNotFound else { return [] }
        let place = name.lowerBound..<name.upperBound
        let mark = PantrixCodeMark(
            .danger,
            message: String(localized: "A name has at most 8 letters."),
            source: String(localized: "schema"),
            actions: [
                PantrixCodeMarkAction(String(localized: "Shorten the name")) {
                    settings.replace(place, with: "\"Formati\"")
                },
                PantrixCodeMarkAction(String(localized: "Show the rule")) {
                    log(String(localized: "Schema: name has 8 letters at most"))
                }
            ]
        )
        return [PantrixCodeRangeMark(place, mark)]
    }

    var body: some View {
        PantrixCodeEditor(
            settings,
            highlighter: JsonHighlighter(),
            syntax: PantrixCodeSyntax(
                quotes: "\"",
                lineComment: "//",
                blockCommentStart: "/*",
                blockCommentEnd: "*/"
            ),
            lineMarks: [
                3: PantrixCodeMark(.warning, message: String(localized: "This version is no longer supported."))
            ],
            rangeMarks: faults,
            tagKey: "settings"
        )
        .frame(height: 320)
    }
}

/// The app opens the find bar too: "Find" with the search field alone, "Replace" with the replace row, `TODO` to look
/// for and `DONE` to put in its place given. While the bar is open, every match is marked in the text and at the
/// editor's side.
///
/// The state does the same without the bar: "Next" selects the next match, "Finish" replaces the selected match and
/// selects the next, and "Finish all" replaces them all in one step to undo. The number under it is `findAll(_:)`'s.
private struct CodeEditorFindSample: View {
    private static let todo = PantrixCodeSearch("TODO", matchCase: true, wholeWord: true)

    @Environment(\.pantrixTheme) private var theme
    @State private var tasks = PantrixCodeEditorState(
        """
        # Before the release
        TODO: write the changelog
        TODO: record the screenshots again
        DONE: raise the version
        TODO: push the tag
        """
    )

    var body: some View {
        FlowRow(spacing: theme.spacing.xs) {
            PantrixButton(String(localized: "Find"), variant: .outline, size: .small, tagKey: "find") {
                tasks.find.open()
            }
            PantrixButton(String(localized: "Replace"), variant: .outline, size: .small, tagKey: "replace") {
                tasks.find.search = Self.todo
                tasks.find.replacement = "DONE"
                tasks.find.open(replacing: true)
            }
            PantrixButton(String(localized: "Close"), variant: .outline, size: .small, tagKey: "close") {
                tasks.find.close()
            }
            .disabled(!tasks.find.isOpen)
            PantrixButton(String(localized: "Next"), variant: .soft, size: .small, tagKey: "next") {
                tasks.findNext(Self.todo)
            }
            PantrixButton(String(localized: "Finish"), variant: .soft, size: .small, tagKey: "done") {
                tasks.replaceNext(Self.todo, with: "DONE")
            }
            PantrixButton(String(localized: "Finish all"), variant: .soft, size: .small, tagKey: "doneAll") {
                tasks.replaceAll(Self.todo, with: "DONE")
            }
        }
        PantrixCodeEditor(tasks, tagKey: "tasks").frame(height: 240)
        PantrixText(
            String(localized: "TODOs left: \(tasks.findAll(Self.todo).count)"),
            color: theme.colors.textSecondary
        )
    }
}

/// A query box of one line: it has no line numbers, and the query runs 300 ms after the typing stops. While the editor
/// has the focus, the query's own keys stand on the keyboard: JSONPath's signs, two arrows and undo.
private struct CodeEditorQuerySample: View {
    private static let path = "$.store.book[*].author"
    /// JSONPath's signs, and after them two arrows and undo.
    private static let keys =
        ["$", ".", "[", "]", "*", "?", "@", "'"].map { PantrixCodeKey.text($0) } + [.left, .right, .undo]

    @Environment(\.pantrixTheme) private var theme
    @State private var query = PantrixCodeEditorState(path)
    @State private var ran = path

    var body: some View {
        PantrixCodeEditor(
            query,
            keyRow: Self.keys,
            lineNumbers: false,
            accessibilityLabel: String(localized: "JSONPath query"),
            tagKey: "query"
        )
        .frame(height: 96)
        .task(id: query.revision) {
            try? await Task.sleep(for: .milliseconds(300))
            if !Task.isCancelled { ran = query.text }
        }
        PantrixText(String(localized: "Query run: \(ran)"), color: theme.colors.textSecondary)
    }
}

/// The state is in the app's hands. "Undo" and "Redo" use the editor's history, and are off while there is nothing to
/// do. "Add debugging" changes two places in one step (`edit(_:)`), "Comment at the top" writes in one place
/// (`replace(_:with:)`), and "Reset" changes the whole text (`setText(_:)`); all three are undone.
///
/// The line under it says the caret's line and column, and the line itself: the state gives them at once, as it knows
/// where each line starts.
private struct CodeEditorAppStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var settings = PantrixCodeEditorState(SettingsFile.text)

    var body: some View {
        FlowRow(spacing: theme.spacing.xs) {
            PantrixButton(String(localized: "Undo"), variant: .outline, size: .small, tagKey: "undo") {
                settings.undo()
            }
            .disabled(!settings.canUndo)
            PantrixButton(String(localized: "Redo"), variant: .outline, size: .small, tagKey: "redo") {
                settings.redo()
            }
            .disabled(!settings.canRedo)
            PantrixButton(
                String(localized: "Add debugging"),
                variant: .soft,
                size: .small,
                tagKey: "debug",
                action: addDebugging
            )
            PantrixButton(String(localized: "Comment at the top"), variant: .soft, size: .small, tagKey: "comment") {
                settings.replace(0..<0, with: "// Formatico's settings.\n")
            }
            PantrixButton(String(localized: "Reset"), variant: .soft, size: .small, tagKey: "reset") {
                settings.setText(SettingsFile.text)
            }
        }
        PantrixCodeEditor(settings, highlighter: JsonHighlighter(), tagKey: "state").frame(height: 280)
        PantrixText(place, color: theme.colors.textSecondary)
    }

    /// Where the caret is, and what stands on its line.
    private var place: String {
        let caret = settings.selection.upperBound
        let line = settings.lineOf(caret)
        let column = caret - settings.lineStart(line) + 1
        let words = settings.line(line).trimmingCharacters(in: .whitespaces)
        return String(localized: "Line \(line + 1) of \(settings.lineCount), column \(column): \(words)")
    }

    private func addDebugging() {
        let last = (settings.text as NSString).range(of: "null", options: .backwards)
        guard last.location != NSNotFound else { return }
        let member = ",\n  \"debug\": true"
        let note = "  // Debugging is on.\n"
        settings.edit { text in
            // Two places, in one step to undo: the later one first, so that the earlier one's place does not move.
            text.replace(last.upperBound..<last.upperBound, with: member)
            text.replace(2..<2, with: note)
            let caret = last.upperBound + member.utf16.count + note.utf16.count
            text.selection = caret..<caret
        }
    }
}

/// A file that is read and copied but not changed: any part of it is selected and copied, and with a keyboard attached
/// `⌘F` searches it. The find bar has no replace row here, there is no row of keys, and Tab leaves the editor.
private struct CodeEditorReadOnlySample: View {
    @State private var settings = PantrixCodeEditorState(SettingsFile.text)

    var body: some View {
        PantrixCodeEditor(settings, highlighter: JsonHighlighter(), readOnly: true, tagKey: "readOnly")
            .frame(height: 240)
    }
}

/// The changes between two versions of an order, in one text, to be read: a changed line in the `.warning` tone, an
/// added one in `.success`, one taken out in `.danger`, each with its sign before its number (`~`, `+`, `−`). The
/// changed value itself stands on a fill inside its line (`PantrixCodeRangeStyle.highlight`). The line of the change
/// shown stays in its own tone, with its bar in the brand's colour (`bar`); the lines of the other changes are on their
/// bands alone (`showBar`).
///
/// "Next change" and "Previous change" show a change: `revealLines(_:)` brings its line onto the screen, without moving
/// the caret or the selection. With the caret on a marked line, the line stays on its own band. The value of the change
/// shown also stands in a frame (`PantrixCodeRangeStyle.current`).
///
/// VoiceOver does not read the sign: what each change is it says after the line's words (`description`), and stands in
/// words under the editor.
private struct CodeEditorCompareSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var order = PantrixCodeEditorState(OrderFile.text)
    @State private var shown = 0

    private var lineMarks: [Int: PantrixCodeMark] {
        var marks: [Int: PantrixCodeMark] = [:]
        for (place, change) in OrderFile.changes.enumerated() {
            // The change shown stays on its own band, with its bar in the brand's colour; the others have no bar.
            marks[change.line] = PantrixCodeMark(
                change.tone,
                bar: .primary,
                gutter: change.sign,
                showBar: place == shown,
                description: change.what
            )
        }
        return marks
    }

    private var values: [PantrixCodeRangeMark] {
        OrderFile.changes.enumerated().compactMap { place, change in
            guard let value = change.value else { return nil }
            let found = (order.line(change.line) as NSString).range(of: value)
            guard found.location != NSNotFound else { return nil }
            let start = order.lineStart(change.line) + found.location
            // The value of the change shown is framed, the others only filled.
            return PantrixCodeRangeMark(
                start..<(start + found.length),
                PantrixCodeMark(change.tone),
                style: place == shown ? .current : .highlight
            )
        }
    }

    var body: some View {
        let changes = OrderFile.changes
        FlowRow(spacing: theme.spacing.xs) {
            PantrixButton(
                String(localized: "Previous change"),
                variant: .outline,
                size: .small,
                tagKey: "previousChange"
            ) {
                shown = (shown + changes.count - 1) % changes.count
            }
            PantrixButton(String(localized: "Next change"), variant: .outline, size: .small, tagKey: "nextChange") {
                shown = (shown + 1) % changes.count
            }
        }
        PantrixCodeEditor(
            order,
            highlighter: JsonHighlighter(),
            lineMarks: lineMarks,
            rangeMarks: values,
            readOnly: true,
            tagKey: "compare"
        )
        .frame(height: 240)
        .onChange(of: shown) {
            let line = changes[shown].line
            order.revealLines(line..<(line + 1))
        }
        PantrixText(
            String(localized: "Change \(shown + 1) of \(changes.count): \(changes[shown].what)"),
            color: theme.colors.textSecondary
        )
    }
}

/// A change: its line, counted from nought, what it is as a tone, as a sign and in words, and the line's new value
/// where that is what changed.
private struct OrderChange {
    let line: Int
    let tone: PantrixCodeTone
    let sign: String
    let what: String
    var value: String?
}

/// Two versions of an order in one text: the newer one, with the line that was taken out of it, and the changes in the
/// order they stand in it.
private enum OrderFile {
    static let text = """
        {
          "id": "ord_8842",
          "status": "delivered",
          "createdAt": "2026-10-28T14:32:00Z",
          "deliveredAt": "2026-11-01T10:05:00Z",
          "customer": {
            "name": "Deniz Kaya",
            "email": "deniz@example.com"
          },
          "shipping": {
            "method": "standard",
            "carrier": "Kargo Ekspres",
            "tracking": "KE-4471-0093",
            "address": {
              "street": "Moda Caddesi 12",
              "district": "Kadıköy",
              "city": "İstanbul",
              "postalCode": "34710",
              "country": "TR"
            }
          },
          "payment": {
            "method": "card",
            "installments": 1,
            "captured": true
          },
          "coupon": "AUTUMN10",
          "items": [
            { "sku": "TS-001", "name": "Tişört", "qty": 2, "price": 34.90 },
            { "sku": "MG-014", "name": "Kupa", "qty": 2, "price": 14.00 },
            { "sku": "ST-220", "name": "Çıkartma", "qty": 5, "price": 1.20 }
          ],
          "subtotal": 103.80,
          "shippingCost": 0.00,
          "total": 103.80,
          "notes": "Kapıya bırakılabilir."
        }
        """

    static var changes: [OrderChange] {
        [
            OrderChange(
                line: 2,
                tone: .warning,
                sign: "~",
                what: String(localized: "the status changed"),
                value: "\"delivered\""
            ),
            OrderChange(line: 4, tone: .success, sign: "+", what: String(localized: "the delivery date was added")),
            OrderChange(line: 12, tone: .success, sign: "+", what: String(localized: "the tracking number was added")),
            OrderChange(line: 26, tone: .danger, sign: "−", what: String(localized: "the coupon was taken out")),
            OrderChange(
                line: 29,
                tone: .warning,
                sign: "~",
                what: String(localized: "the mug's price changed"),
                value: "14.00"
            ),
            OrderChange(line: 30, tone: .success, sign: "+", what: String(localized: "an item was added")),
            OrderChange(
                line: 32,
                tone: .warning,
                sign: "~",
                what: String(localized: "the subtotal changed"),
                value: "103.80"
            ),
            OrderChange(
                line: 34,
                tone: .warning,
                sign: "~",
                what: String(localized: "the total changed"),
                value: "103.80"
            )
        ]
    }
}

/// A file of long lines: a JSON object on one line and a long description. With wrapping off, the code scrolls
/// sideways; with it on (`softWrap`), a long line goes on under itself as wide as the editor, its rest starting where
/// the code starts, with no number beside it.
private struct CodeEditorSoftWrapSample: View {
    @State private var wraps = true
    @State private var file = PantrixCodeEditorState(
        """
        {
          "description": "Formatico reads JSON, YAML, TOML and XML, checks them against their schemas, and converts \
        one into another without losing a comment or the order of the keys.",
          "settings": {"theme": "dark", "fontSize": 14.5, "wrapLongLines": true, "telemetry": false, "lastOpened": \
        ["order.json", "order-v2.json", "settings.toml"]},
          "notes": "A line too long for the window goes on under itself when lines wrap, and the code scrolls \
        sideways when they do not."
        }
        """
    )

    var body: some View {
        PantrixSwitchButton(checked: $wraps, label: String(localized: "Wrap long lines"), tagKey: "wrap")
        PantrixCodeEditor(
            file,
            highlighter: JsonHighlighter(),
            readOnly: true,
            softWrap: wraps,
            tagKey: "softWrap"
        )
        .frame(height: 240)
    }
}

/// An INI file with a syntax of its own: a square bracket opens a section's name and `#` a comment, and its highlighter
/// is in the example itself. The indent is four spaces, and a bracket that is typed is not closed. The row of keys
/// keeps Tab, the arrows, undo and redo, and adds `=`.
///
/// Its colours are its own: the ground is the theme's soft `info` fill, on which all of the code is written in the one
/// colour that reads there, and the caret's line stands out more. Its style has square corners and a thick edge.
private struct CodeEditorOwnLookSample: View {
    /// The usual row without what it types, and `=`.
    private static let keys =
        PantrixCodeKey.standardRow.filter { if case .text = $0 { false } else { true } } + [.text("=")]

    @Environment(\.pantrixTheme) private var theme
    @State private var file = PantrixCodeEditorState(
        """
        # Formatico
        [editor]
        indent = 2
        theme = "dark"

        [files]
        recent = 10
        """
    )

    var body: some View {
        let info = theme.colors.info
        PantrixCodeEditor(
            file,
            highlighter: IniHighlighter(),
            syntax: PantrixCodeSyntax(brackets: "[]", quotes: "\"", lineComment: "#"),
            indent: "    ",
            closesPairs: false,
            keyRow: Self.keys,
            style: PantrixCodeEditorStyle(shape: .fixed(.rectangle), borderWidth: 2),
            colors: PantrixCodeEditorColors(container: info.container, currentLine: info.color.opacity(0.15)),
            tagKey: "ini"
        )
        .frame(height: 220)
    }
}

/// Reads a line of an INI file: a section's name, a comment, or a key and its value. A line hands nothing on to the
/// next.
private struct IniHighlighter: PantrixCodeHighlighter {
    let initialState = 0

    func highlight(_ line: String, from state: Int) -> PantrixCodeHighlight<Int> {
        let end = line.utf16.count
        let start = line.prefix(while: \.isWhitespace).utf16.count
        let words = line.dropFirst(start)
        let tokens: [PantrixCodeToken]
        if words.hasPrefix("#") {
            tokens = [PantrixCodeToken(start: start, end: end, kind: .comment)]
        } else if words.hasPrefix("[") {
            tokens = [PantrixCodeToken(start: start, end: end, kind: .tag)]
        } else if let sign = line.firstIndex(of: "=") {
            let equals = line[..<sign].utf16.count
            tokens = [
                PantrixCodeToken(start: start, end: equals, kind: .property),
                PantrixCodeToken(start: equals + 1, end: end, kind: .stringLiteral)
            ]
        } else {
            tokens = []
        }
        return PantrixCodeHighlight(tokens, state: state)
    }
}

/// A document of fifty thousand lines: it opens, scrolls and is typed in at once. Only the lines on the screen and a
/// few round them are coloured; the highlighter reads the rest a few at a time between two frames, so that nothing
/// waits for it.
private struct CodeEditorLargeSample: View {
    @State private var records = PantrixCodeEditorState(LargeFile.text)

    var body: some View {
        PantrixCodeEditor(records, highlighter: JsonHighlighter(), tagKey: "large").frame(height: 420)
    }
}

/// Fifty thousand records, one to a line, made once.
private enum LargeFile {
    static let text: String = {
        let records = (0..<50_000).map { place in
            "  {\"id\": \(place), \"name\": \"item number \(place)\", \"active\": \(place % 3 == 0), "
                + "\"score\": \(place * 7 % 1000)}"
        }
        return "[\n" + records.joined(separator: ",\n") + "\n]"
    }()
}
