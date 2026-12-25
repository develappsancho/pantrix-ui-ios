import PantrixFoundation
import SwiftUI

/// Code to be written and changed: a text of any length, a line to a line, each run of it in the colour of what it is,
/// its lines numbered, and the line the caret is on marked.
///
///     @State private var code = PantrixCodeEditorState(settings)
///     PantrixCodeEditor(code, tagKey: "settings").frame(height: 320)
///
/// The editor does not know the language it shows. What colours the code is its `highlighter`, and what the editor
/// knows of the language is its `syntax`: the brackets and quotes it closes as they are typed and pairs, and the
/// comments. The text is the state's, with its selection and a history of its own.
///
/// On a keyboard Tab indents by one step and Shift and Tab takes it out, Option and an arrow moves the selection's
/// lines and with Shift copies them, Command, Shift and K takes them out, and Command and / comments them. After
/// Escape, Tab leaves the editor. Command and F opens the find bar over the lines, with every match marked in the text
/// and at its side; the state's `find` opens it from an app's own button. On a phone a row of keys stands on the
/// keyboard: what code is written with and the keyboard keeps a page or two away.
///
/// A line too long for the editor is not broken: the code scrolls sideways, under line numbers that stay where they
/// are. With `softWrap` it goes on under itself. The editor fills the room it is given, and where it is told no height
/// it is as tall as its lines, up to the window's. Code is written from left to right in every language.
public struct PantrixCodeEditor: View {
    private let state: PantrixCodeEditorState
    private let aids: CodeSyntaxAids
    private let lineMarks: [Int: PantrixCodeMark]
    private let rangeMarks: [PantrixCodeRangeMark]
    private let keyRow: [PantrixCodeKey]
    private let lineNumbers: Bool
    private let readOnly: Bool
    private let textStyle: PantrixTextStyle?
    private let style: PantrixCodeEditorStyle?
    private let colors: PantrixCodeEditorColors?
    private let accessibilityLabel: String?
    private let softWrap: Bool
    private let tagKey: String?
    private var around = Surroundings()
    @State private var screen = CodeEditorScreen()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.pantrixWindow) private var window

    /// - Parameters:
    ///   - state: The text, the selection and the history.
    ///   - highlighter: What colours the code. Without one it is written in one colour.
    ///   - syntax: The language's brackets, quotes and comments.
    ///   - lineMarks: What is said about whole lines, by the line counted from nought: a band behind the line, a bar
    ///     down its left edge, the mark's sign before its number. The mark's message shows while the caret is on the
    ///     line.
    ///   - rangeMarks: What is said about stretches of the text: a wavy line under each and a dot before its line, or a
    ///     fill behind it, and its message while the caret is in it or a pointer is over it.
    ///   - indent: One step of indent: spaces, or a tab.
    ///   - closesPairs: Whether a bracket or a quote that is typed is closed at once.
    ///   - keyRow: The keys of the row on the keyboard. None shows no row, and neither does an editor whose text cannot
    ///     be changed.
    ///   - lineNumbers: Whether each line carries its number before the code.
    ///   - readOnly: Whether the text can be selected and copied but not changed.
    ///   - textStyle: What the code is set in: the theme's `code` unless given.
    ///   - style: This editor's own changes to the theme's `PantrixCodeEditorStyle`.
    ///   - colors: The editor's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the editor: "Code editor" in the theme's language unless
    ///     given.
    ///   - softWrap: Whether a line too long for the editor goes on under itself.
    ///   - tagKey: The editor's automation key: its text is `CodeEditor_<tagKey>`, a mark's message
    ///     `CodeEditor_<tagKey>.Note_<number>` with its actions `NoteAction_<place>`, the search's field
    ///     `TextField_find`, and the row's keys `CodeEditor_<tagKey>.IconButton_<name>` and
    ///     `CodeEditor_<tagKey>.Button_text<place>`.
    public init(
        _ state: PantrixCodeEditorState,
        highlighter: (any PantrixCodeHighlighter)? = nil,
        syntax: PantrixCodeSyntax = PantrixCodeSyntax(),
        lineMarks: [Int: PantrixCodeMark] = [:],
        rangeMarks: [PantrixCodeRangeMark] = [],
        indent: String = "  ",
        closesPairs: Bool = true,
        keyRow: [PantrixCodeKey] = PantrixCodeKey.standardRow,
        lineNumbers: Bool = true,
        readOnly: Bool = false,
        textStyle: PantrixTextStyle? = nil,
        style: PantrixCodeEditorStyle? = nil,
        colors: PantrixCodeEditorColors? = nil,
        accessibilityLabel: String? = nil,
        softWrap: Bool = false,
        tagKey: String? = nil
    ) {
        precondition(
            indent == "\t" || !indent.isEmpty && indent.allSatisfy { $0 == " " },
            "A step of indent is spaces or a tab, not \"\(indent)\"."
        )
        self.state = state
        aids = CodeSyntaxAids(
            highlighter: highlighter.map { AnyHighlighter($0) },
            syntax: syntax,
            indent: indent,
            closesPairs: closesPairs
        )
        self.lineMarks = lineMarks
        self.rangeMarks = rangeMarks
        self.keyRow = keyRow
        self.lineNumbers = lineNumbers
        self.readOnly = readOnly
        self.textStyle = textStyle
        self.style = style
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.softWrap = softWrap
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixCodeEditorStyle.self, override: style)
        let isEditable = around.isEnabled && !readOnly
        let paint = CodeEditorPaint(colors, isEnabled: around.isEnabled, around: around.written, in: theme.colors)
        let shape = theme.shape(style.shape ?? .large)
        let edge = style.borderWidth ?? 0
        let marks = EditorMarks(lineMarks, rangeMarks, in: state.document)
        let look = look(style, paint, marks)
        VStack(spacing: 0) {
            if state.find.isOpen {
                CodeFindBar(
                    find: state.find,
                    state: state,
                    screen: screen,
                    isEditable: isEditable,
                    tag: look.tag
                ) {
                    state.find.close()
                    screen.view?.text.becomeFirstResponder()
                }
                paint.border.frame(height: edge)
            }
            CodeEditorHost(
                state: state,
                screen: screen,
                look: look,
                marks: marks,
                aids: aids,
                keyRow: keyRow,
                isEditable: isEditable,
                label: accessibilityLabel ?? theme.strings.codeEditor,
                tallest: (window.isSizeKnown ? window.size.height : 800) - edge * 2,
                revision: state.revision,
                wanted: state.wanted
            )
            .overlay {
                if let note = screen.note {
                    NoteLayout(at: note.at, rowHeight: look.rowHeight, codeStart: look.codeStart) {
                        CodeEditorNote(shown: note.shown, look: look) {
                            screen.view?.holdNote($0)
                        } done: {
                            screen.view?.text.becomeFirstResponder()
                        }
                    }
                }
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .padding(edge)
        .background(paint.code.container ?? .clear)
        .clipShape(shape)
        .edge(
            screen.isFocused ? paint.focusedBorder : paint.border,
            width: screen.isFocused ? style.focusedBorderWidth ?? edge : edge,
            in: shape
        )
        .checkContrast("CodeEditor") { paint.code.pairs }
        .onChange(of: search, initial: true) { _, search in
            screen.view?.look(for: search)
            // The first match from the selection on is selected as the search is typed.
            guard let search, !search.text.isEmpty else { return }
            let from = state.selection.lowerBound
            state.selection = from..<from
            state.findNext(search)
        }
    }

    /// What the find bar looks for, while it is open.
    private var search: PantrixCodeSearch? { state.find.isOpen ? state.find.search : nil }

    private func look(_ style: PantrixCodeEditorStyle, _ paint: CodeEditorPaint, _ marks: EditorMarks) -> EditorLook {
        let theme = around.theme
        let type = CodeType(textStyle ?? theme.typography.code, for: typeSize)
        let digits = String(repeating: "0", count: "\(state.lineCount)".count)
        return EditorLook(
            style: style,
            paint: paint,
            type: type,
            theme: theme.colors,
            iconSize: theme.iconSize(style.iconSize ?? .medium),
            digits: lineNumbers ? type.width(of: digits) : nil,
            signs: Set(marks.lines.values.compactMap(\.gutter)).map(type.width).max(),
            isWrapped: softWrap,
            tag: around.tag("CodeEditor", tagKey)
        )
    }
}

/// What an editor helps with, as its call gives it.
struct CodeSyntaxAids {
    let highlighter: AnyHighlighter?
    let syntax: PantrixCodeSyntax
    let indent: String
    let closesPairs: Bool

    @MainActor
    func made(with highlights: CodeHighlights?, in document: CodeDocument) -> CodeAids {
        CodeAids(
            syntax: syntax,
            indent: indent,
            closesPairs: closesPairs,
            quiet: CodeQuiet(syntax: syntax, highlights: highlights, document: document)
        )
    }
}

/// The lines of an editor in SwiftUI's layout.
private struct CodeEditorHost: UIViewRepresentable {
    let state: PantrixCodeEditorState
    let screen: CodeEditorScreen
    let look: EditorLook
    let marks: EditorMarks
    let aids: CodeSyntaxAids
    let keyRow: [PantrixCodeKey]
    let isEditable: Bool
    let label: String
    let tallest: CGFloat
    /// What the view is made again for: the text changed, or some of its lines are asked for.
    let revision: Int
    let wanted: PantrixCodeEditorState.Reveal?

    func makeUIView(context: Context) -> CodeEditorView {
        CodeEditorView(state: state, screen: screen, look: look, aids: aids, marks: marks)
    }

    func updateUIView(_ view: CodeEditorView, context: Context) {
        view.take(look, marks, aids, isEnabled: context.environment.isEnabled, isEditable: isEditable)
        view.text.accessibilityLabel = label
        view.text.accessibilityIdentifier = look.tag
        view.reveal()
        guard isEditable, !keyRow.isEmpty else {
            if view.text.inputAccessoryView != nil { view.text.inputAccessoryView = nil }
            return
        }
        let row = view.text.inputAccessoryView as? CodeKeyRowView ?? CodeKeyRowView()
        row.show(
            CodeKeyRow(keys: keyRow, look: look, state: state) { [weak view] in view?.run($0) }
                .environment(\.self, context.environment)
        )
        if view.text.inputAccessoryView !== row { view.text.inputAccessoryView = row }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView view: CodeEditorView, context: Context) -> CGSize? {
        let width = proposal.width ?? 320
        if let height = proposal.height, height.isFinite { return CGSize(width: width, height: height) }
        return CGSize(width: width, height: min(tallest, view.height(for: width)))
    }
}
