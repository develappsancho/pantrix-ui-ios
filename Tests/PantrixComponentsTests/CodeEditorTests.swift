import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing
import UIKit

@testable import PantrixComponents

struct CodeEditorTests {
    // MARK: The state

    @Test func `a text is changed in steps that are undone and made again`() {
        let code = PantrixCodeEditorState("one\r\ntwo")
        #expect(code.text == "one\ntwo")
        #expect(code.lineCount == 2)
        code.selection = 7..<7
        code.replace(0..<3, with: "1\n")
        #expect(code.text == "1\n\ntwo")
        #expect(code.lineCount == 3)
        #expect(code.lineStart(2) == 3)
        #expect(code.lineOf(2) == 1)
        #expect(code.selection == 6..<6, "the caret moves with the text round it")
        code.edit {
            $0.replace(0..<1, with: "a")
            $0.replace($0.length..<$0.length, with: "!")
        }
        #expect(code.text == "a\n\ntwo!")
        #expect(code.revision == 2)
        code.undo()
        #expect(code.text == "1\n\ntwo")
        code.undo()
        #expect(code.text == "one\ntwo")
        #expect(code.selection == 7..<7)
        #expect(!code.canUndo && code.canRedo)
        code.redo()
        code.redo()
        #expect(code.text == "a\n\ntwo!")
        code.setText("b")
        #expect(code.selection == 1..<1)
        code.selection = 4..<99
        #expect(code.selection == 1..<1, "a place outside the text is its nearest end")
    }

    @Test func `typing is undone a word at a time`() {
        let code = PantrixCodeEditorState("")
        for letter in "let x = 1" {
            let caret = code.selection
            code.edit(kind: .typing) { $0.replace(caret, with: String(letter)) }
        }
        code.undo()
        #expect(code.text == "let x = ")
        code.undo()
        #expect(code.text == "let x ")
        code.undo()
        code.undo()
        #expect(code.text.isEmpty)
    }

    @Test func `lines are indented, moved, copied, commented and taken out`() {
        let code = PantrixCodeEditorState("a\nb\n\nc")
        code.selection = 0..<4
        code.indent(by: "  ")
        #expect(code.text == "  a\n  b\n\nc")
        code.outdent(by: "  ")
        #expect(code.text == "a\nb\n\nc")
        code.selection = 1..<1
        code.indent(by: "  ")
        #expect(code.text == "a \nb\n\nc", "as far as the next step")
        code.undo()
        code.moveLines(down: true)
        #expect(code.text == "b\na\n\nc")
        #expect(code.selection == 3..<3)
        code.moveLines(down: false)
        #expect(code.text == "a\nb\n\nc")
        code.moveLines(down: false)
        #expect(code.text == "a\nb\n\nc", "the first goes no further")
        code.duplicateLines(down: true)
        #expect(code.text == "a\na\nb\n\nc")
        code.deleteLines()
        #expect(code.text == "a\nb\n\nc")
        code.selection = 0..<code.length
        code.deleteLines()
        #expect(code.text.isEmpty)
    }

    @Test func `lines are commented out and in again`() {
        let code = PantrixCodeEditorState("  a\n    b\n\nc")
        code.selection = 0..<9
        let swift = PantrixCodeSyntax(lineComment: "//")
        code.toggleComment(swift)
        #expect(code.text == "  // a\n  //   b\n\nc")
        code.toggleComment(swift)
        #expect(code.text == "  a\n    b\n\nc")
        let xml = PantrixCodeSyntax(brackets: "", blockCommentStart: "<!--", blockCommentEnd: "-->")
        code.toggleComment(xml)
        #expect(code.text == "  <!-- a\n    b -->\n\nc")
        code.toggleComment(xml)
        #expect(code.text == "  a\n    b\n\nc")
        #expect(PantrixCodeSyntax().hasComments == false)
    }

    // MARK: Finding

    @Test func `a search finds, goes round, and replaces`() {
        let code = PantrixCodeEditorState("Cat cat\nconcat\ncat")
        let search = PantrixCodeSearch("cat")
        #expect(code.findAll(search) == [0..<3, 4..<7, 11..<14, 15..<18])
        #expect(code.findAll(search, limit: 2).count == 2)
        #expect(code.findNext(search) == 0..<3)
        #expect(code.findNext(search) == 4..<7)
        #expect(code.findNext(search, backwards: true) == 0..<3)
        #expect(code.findNext(search, backwards: true) == 15..<18, "from the other end")
        #expect(code.findAll(PantrixCodeSearch("cat", matchCase: true, wholeWord: true)) == [4..<7, 15..<18])
        #expect(code.findAll(PantrixCodeSearch("(", regex: true)).isEmpty)
        #expect(!PantrixCodeSearch("(", regex: true).isValid)
        code.selection = 0..<3
        #expect(code.replaceNext(search, with: "dog") == 4..<7)
        #expect(code.text == "dog cat\nconcat\ncat")
        #expect(code.replaceAll(search, with: "") == 3)
        #expect(code.text == "dog \ncon\n")
        code.undo()
        #expect(code.text == "dog cat\nconcat\ncat")
    }

    @Test func `a replacement takes what the groups matched`() {
        let code = PantrixCodeEditorState("a1 b2")
        let search = PantrixCodeSearch(#"(\w)(\d)"#, regex: true)
        #expect(code.replaceAll(search, with: "$2$1$$$0$9") == 2)
        #expect(code.text == "1a$a1$9 2b$b2$9")
        #expect(code.replaceAll(PantrixCodeSearch("$9"), with: "$1") == 2)
        #expect(code.text == "1a$a1$1 2b$b2$1", "a text is put in as it is")
    }

    // MARK: The help with typing

    private func aids(_ code: PantrixCodeEditorState, _ highlighter: AnyHighlighter? = nil) -> CodeAids {
        let highlights = highlighter.map { CodeHighlights($0, of: code.document) }
        return CodeSyntaxAids(highlighter: highlighter, syntax: PantrixCodeSyntax(), indent: "  ", closesPairs: true)
            .made(with: highlights, in: code.document)
    }

    /// What a text is after something is typed at a place, with a bar where the caret is.
    private func typed(_ typed: String, into text: String, _ highlighter: AnyHighlighter? = nil) -> String {
        let at = text.utf16.firstIndex(of: UInt16(UInt8(ascii: "|"))).map { $0.utf16Offset(in: text) } ?? 0
        let code = PantrixCodeEditorState(text.replacing("|", with: ""), selection: at..<at)
        let range = typed.isEmpty ? (at - 1)..<at : at..<at
        guard
            let aid = aids(code, highlighter).aid(for: typed, in: range, selection: at..<at, isTypedOver: { _ in true })
        else { return "as typed" }
        code.edit {
            $0.replace(aid.range, with: aid.text)
            $0.selection = aid.selection
        }
        var letters = code.text
        letters.insert("|", at: String.Index(utf16Offset: code.selection.lowerBound, in: letters))
        return letters
    }

    @Test(arguments: [
        ("{", "|", "{|}"), ("(", "f|", "f(|)"), ("(", "|x", "as typed"), ("\"", "a|", "as typed"),
        ("\"", " |", " \"|\""),
        ("}", "{|}", "{}|"), ("", "{|}", "|"), ("", "a|", "as typed"), ("\n", "  a|", "  a\n  |"),
        ("\n", "{|}", "{\n  |\n}"), ("\n", "  f(|", "  f(\n    |"), ("\n", "a|", "as typed"), ("x", "|", "as typed")
    ]) func `brackets are closed, stepped over and indented`(_ letter: String, _ text: String, _ after: String) {
        #expect(typed(letter, into: text) == after)
    }

    @Test func `nothing is closed in a comment`() {
        #expect(typed("(", into: "/* a | */", AnyHighlighter(Comments())) == "as typed")
        #expect(typed("(", into: "a |", AnyHighlighter(Comments())) == "a (|)")
    }

    @Test func `a bracket finds the one it pairs with`() throws {
        let code = PantrixCodeEditorState("f(a, [b\n], (c))")
        #expect(try #require(aids(code).match(at: 2)).far == 14)
        #expect(try #require(aids(code).match(at: 15)).far == 1)
        #expect(try #require(aids(code).match(at: 5)).far == 8)
        #expect(aids(code).match(at: 0) == nil)
        #expect(aids(PantrixCodeEditorState("((")).match(at: 1) == nil)
    }

    @Test func `after an edit a highlighter reads on until a line ends as it did`() {
        let code = PantrixCodeEditorState(
            (["/*", "a", "*/"] + Array(repeating: "b", count: 200)).joined(separator: "\n")
        )
        let highlights = CodeHighlights(AnyHighlighter(Comments()), of: code.document)
        while !highlights.isDone { _ = highlights.readOn() }
        #expect(highlights.tokens(of: 1).first?.kind == .comment)
        #expect(highlights.tokens(of: 3).isEmpty)
        highlights.change(code.document.apply(CodeChange(start: 2, removed: "", inserted: "\nx")))
        #expect(highlights.readOn() == 0..<3, "the lines after it are as they were")
        #expect(highlights.isDone)
        #expect(highlights.tokens(of: 2).first?.kind == .comment)
        highlights.change(code.document.apply(CodeChange(start: 0, removed: "/*", inserted: "")))
        while !highlights.isDone { _ = highlights.readOn() }
        #expect(highlights.tokens(of: 2).isEmpty)
    }

    // MARK: On a screen

    private func editor(_ stage: Stage) throws -> UITextView {
        try #require(stage.view.inputs.compactMap { $0 as? UITextView }.first)
    }

    @Test func `what is typed becomes the state's text, with the editor's help`() async throws {
        let code = PantrixCodeEditorState("a", selection: 1..<1)
        let stage = try await Stage {
            PantrixCodeEditor(code, highlighter: Comments(), tagKey: "code").frame(height: 200)
        }
        let text = try editor(stage)
        #expect(text.accessibilityIdentifier == "CodeEditor_code")
        #expect(text.accessibilityLabel == "Code editor")
        #expect(text.becomeFirstResponder())
        text.insertText("b")
        text.insertText(" ")
        text.insertText("(")
        #expect(code.text == "ab ()")
        #expect(text.text == "ab ()")
        text.insertText("c")
        text.insertText(")")
        #expect(code.text == "ab (c)", "the closing one is typed over")
        #expect(code.selection == 6..<6)
        text.deleteBackward()
        #expect(code.text == "ab (c")
        code.undo()
        #expect(text.text == "ab (c)")
        text.undoManager?.undo()
        #expect(text.text == code.text)
        code.setText("new\ntext")
        #expect(text.text == "new\ntext")
        code.selection = 2..<5
        #expect(text.selectedRange == NSRange(location: 2, length: 3))
        text.selectedRange = NSRange(location: 1, length: 0)
        #expect(code.selection == 1..<1)
    }

    @Test func `the editor's keys do what they say`() async throws {
        let code = PantrixCodeEditorState("{\n  a\n}", selection: 5..<5)
        let stage = try await Stage {
            PantrixCodeEditor(code, syntax: PantrixCodeSyntax(lineComment: "#")).frame(height: 200)
        }
        let view = try #require((try editor(stage) as? CodeTextView)?.owner)
        for (command, text) in [
            (CodeCommand.indent, "{\n  a \n}"), (.undo, "{\n  a\n}"), (.redo, "{\n  a \n}"), (.undo, "{\n  a\n}"),
            (.comment, "{\n  # a\n}"), (.comment, "{\n  a\n}"), (.moveLines(down: true), "{\n}\n  a"),
            (.moveLines(down: false), "{\n  a\n}"), (.copyLines(down: true), "{\n  a\n  a\n}"),
            (.deleteLines, "{\n  a\n}"),
            (.type("("), "{\n()  a\n}")
        ] {
            if command == .type("(") { code.selection = 2..<2 }
            #expect(view.run(command), "\(command)")
            #expect(code.text == text, "\(command)")
        }
        code.setText("ab\nc\ndef")
        code.selection = 2..<2
        for (command, caret) in [
            (CodeCommand.down, 4), (.down, 7), (.up, 4), (.stepOn, 5), (.stepBack, 4), (.up, 1), (.up, 0)
        ] {
            view.run(command)
            #expect(code.selection == caret..<caret, "\(command)")
        }
        code.setText("(a)")
        code.selection = 0..<0
        view.run(.goToBracket)
        #expect(code.selection == 3..<3)
        #expect(!view.run(.act), "no message is shown")
    }

    @Test func `the find bar looks for what is typed in it`() async throws {
        let code = PantrixCodeEditorState("one two one")
        let stage = try await Stage { PantrixCodeEditor(code, tagKey: "code").frame(height: 300) }
        let view = try #require((try editor(stage) as? CodeTextView)?.owner)
        #expect(!stage.has("CodeEditor_code.TextField_find"))
        code.selection = 8..<11
        view.run(.replace)
        #expect(code.find.isOpen && code.find.replacing)
        #expect(code.find.search.text == "one")
        try await stage.view.settle { stage.said.contains("2 of 2") }
        #expect(stage.has("CodeEditor_code.TextField_replacement"))
        try await stage.activate("CodeEditor_code.IconButton_next")
        #expect(code.selection == 0..<3)
        try await stage.activate("CodeEditor_code.IconButton_wholeword")
        #expect(code.find.search.wholeWord)
        code.find.replacement = "1"
        try await stage.activate("CodeEditor_code.Button_replaceall")
        #expect(code.text == "1 two 1")
        try await stage.view.settle { stage.said.contains("No matches") }
        code.find.search = PantrixCodeSearch("(", regex: true)
        try await stage.view.settle { stage.said.contains { $0.contains("regular expression") } }
        try await stage.activate("CodeEditor_code.IconButton_close")
        #expect(!code.find.isOpen)
    }

    @Test func `lines are brought onto the screen, and the caret stays`() async throws {
        let code = PantrixCodeEditorState((1...200).map(String.init).joined(separator: "\n"))
        let stage = try await Stage { PantrixCodeEditor(code).frame(height: 200) }
        let text = try editor(stage)
        code.revealLines(100..<102)
        try await stage.view.settle { text.contentOffset.y > 1500 }
        #expect(code.selection == 0..<0)
        code.revealLines(0..<0)
        try await stage.view.settle { text.contentOffset.y == 0 }
    }

    @Test func `a mark's message shows while the caret is on its line`() async throws {
        let code = PantrixCodeEditorState("a\nb\nc")
        let fixed = Box(false)
        let mark = PantrixCodeMark(
            .danger,
            message: "Not here.",
            source: "lint",
            gutter: "!",
            actions: [PantrixCodeMarkAction("Fix") { fixed.value = true }]
        )
        let stage = try await Stage {
            PantrixCodeEditor(
                code,
                lineMarks: [1: mark, 9: mark],
                rangeMarks: [
                    PantrixCodeRangeMark(4..<5, PantrixCodeMark(.info, message: "Here.")),
                    PantrixCodeRangeMark(4..<5, PantrixCodeMark(.neutral), style: .current),
                    PantrixCodeRangeMark(0..<1, PantrixCodeMark(.success), style: .highlight)
                ],
                tagKey: "code"
            )
            .frame(height: 240)
        }
        #expect(try editor(stage).becomeFirstResponder())
        code.selection = 2..<2
        try await stage.view.settle { stage.has("CodeEditor_code.Note_2") }
        #expect(stage.said.contains { $0.contains("Not here.") })
        try await stage.activate("CodeEditor_code.NoteAction_1")
        #expect(fixed.value)
        code.selection = 4..<4
        try await stage.view.settle { stage.has("CodeEditor_code.Note_3") }
    }

    @Test func `a message stays while a pointer is on it`() async throws {
        let marks = [
            PantrixCodeRangeMark(0..<3, PantrixCodeMark(.info, message: "One.")),
            PantrixCodeRangeMark(4..<7, PantrixCodeMark(.info, message: "Two."))
        ]
        let stage = try await Stage {
            PantrixCodeEditor(PantrixCodeEditorState("one\ntwo\nthree"), rangeMarks: marks, tagKey: "code").frame(
                height: 240
            )
        }
        let view = try #require((try editor(stage) as? CodeTextView)?.owner)
        let (one, two) = ("CodeEditor_code.Note_1", "CodeEditor_code.Note_2")
        view.point(at: 1)
        try await stage.view.settle { stage.has(one) }
        view.point(at: 5)
        try await stage.view.settle { stage.has(two) && !stage.has(one) }
        view.point(at: nil)
        await stage.view.settle()
        #expect(stage.has(two), "the pointer is on its way to it")
        view.holdNote(true)
        view.point(at: 1)
        try await Task.sleep(for: .milliseconds(400))
        #expect(stage.has(two), "it is over the message")
        view.holdNote(false)
        await stage.view.settle()
        #expect(stage.has(two), "it has slipped off it")
        view.holdNote(true)
        try await Task.sleep(for: .milliseconds(400))
        #expect(stage.has(two), "it has come back")
        view.holdNote(false)
        try await stage.view.settle { !stage.has(two) }
        view.point(at: 1)
        try await stage.view.settle { stage.has(one) }
        view.point(at: 9)
        try await stage.view.settle { !stage.has(one) }
    }

    @Test func `a screen reader is told what a mark says of its words`() async throws {
        let code = PantrixCodeEditorState("one\ntwo\nthree")
        let marks: [PantrixCodeRangeMark] = [
            PantrixCodeRangeMark(4..<5, PantrixCodeMark(.info, description: "Renamed")),
            PantrixCodeRangeMark(4..<6, PantrixCodeMark(.danger, description: "Misspelt"))
        ]
        let lines = [1: PantrixCodeMark(.warning, description: "Changed")]
        let stage = try await Stage {
            PantrixCodeEditor(code, lineMarks: lines, rangeMarks: marks, tagKey: "code").frame(height: 240)
        }
        let text = try editor(stage)
        func told(_ place: Int) -> [String]? {
            text.textStorage.attribute(.accessibilityTextCustom, at: place, effectiveRange: nil) as? [String]
        }
        #expect(told(0) == nil && told(9) == nil)
        #expect(told(6) == ["Changed"])
        #expect(told(4) == ["Changed", "Renamed", "Misspelt"] && told(5) == ["Changed", "Misspelt"])
        #expect(text.text == "one\ntwo\nthree", "the text is left as it is")
        // The marks still are those of the longer text as its lines are drawn again.
        code.replace(5..<13, with: "")
        await stage.view.settle()
        #expect(text.text == "one\nt" && told(4)?.contains("Changed") == true)
    }

    @Test func `an editor that cannot be changed is not`() async throws {
        let code = PantrixCodeEditorState("a")
        let stage = try await Stage {
            PantrixCodeEditor(code, readOnly: true, softWrap: true).frame(height: 100)
            ScrollView { PantrixCodeEditor(PantrixCodeEditorState("b"), lineNumbers: false).disabled(true) }
        }
        let texts = stage.view.inputs.compactMap { $0 as? UITextView }
        #expect(texts.map(\.isEditable) == [false, false])
        #expect(texts.map(\.isSelectable) == [true, false])
        #expect(texts[0].inputAccessoryView == nil)
        let view = try #require((texts[0] as? CodeTextView)?.owner)
        #expect(!view.run(.type("x")))
        #expect(!view.run(.replace))
        #expect(code.text == "a")
        // Told no height it is as tall as its lines.
        #expect(abs(texts[1].frame.height - (view.look.rowHeight + view.look.over * 2)) < 1)
    }

    @Test func `the row of keys types and steps`() async throws {
        let code = PantrixCodeEditorState("ab", selection: 1..<1)
        let look = try #require(try await lookOfAnEditor())
        let heard = Heard<CodeCommand>()
        let stage = try await Stage {
            CodeKeyRow(keys: PantrixCodeKey.standardRow, look: look, state: code) { heard.append($0) }.frame(height: 45)
        }
        try await stage.activate("CodeEditor_row.IconButton_tab")
        try await stage.activate("CodeEditor_row.Button_text1")
        #expect(heard.all == [.indent, .type("{")])
        #expect(try stage.element("CodeEditor_row.IconButton_undo").isEnabled == false)
        #expect(stage.said.contains("Move up"))
    }

    private func lookOfAnEditor() async throws -> EditorLook? {
        let stage = try await Stage { PantrixCodeEditor(PantrixCodeEditorState(), tagKey: "row").frame(height: 60) }
        return (try editor(stage) as? CodeTextView)?.owner?.look
    }
}
