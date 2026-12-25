import PantrixFoundation
import SwiftUI

/// How a `PantrixDiffView` sets the two texts out.
public enum PantrixDiffLayout: CaseIterable, Hashable, Sendable {
    /// Side by side where the view is as wide as the window's medium breakpoint or wider, in one column below it.
    case adaptive
    /// The text before in one column and the text after beside it, each line across from the one standing for it.
    case sideBySide
    /// One column: each change's lines of the text before, and under them its lines of the text after.
    case unified
}

/// Two texts compared a line at a time: what the second took out of the first, what it put in, and what it wrote
/// otherwise, side by side in a wide view and in one column in a narrow one.
///
///     PantrixDiffView(before: saved, after: edited, beforeTitle: "saved.json", afterTitle: "edited.json")
///
/// A line the text after took out is drawn on the danger role's soft fill with a − before it, one it put in on the
/// success role's with a +, and of a line it wrote otherwise the words that differ are laid on a stronger share of
/// each. Unchanged lines further than `context` lines from every change fold into one row, which says how many it holds
/// and opens at a press.
///
/// The state holds the changes and the one shown to the reader. With a keyboard's focus in the view, Option and the
/// down arrow go to the next change, Option and the up arrow to the one before, and the arrows, Page Up, Page Down,
/// Home and End alone scroll the rows. The view is as tall as its rows, and scrolls in the height it is given; more
/// than three hundred rows are no taller than the window in a page that scrolls.
///
/// Two long texts are compared away from the main actor, with a spinner the first time. A screen that has its own
/// comparison, or marks lines of one, gives it as `PantrixDiffLine`s. Code is laid out from the left in every language.
public struct PantrixDiffView: View {
    private enum Given {
        case texts(String, String, ignoreWhitespace: Bool)
        case lines([PantrixDiffLine])
    }

    private let given: Given
    private let highlighter: AnyHighlighter?
    private let options: DiffOptions
    @State private var kept = DiffKept()
    /// The comparison of two long texts, once it is made: the one before stays shown while another is.
    @State private var compared: DiffContent?
    @State private var own = PantrixDiffViewState()

    /// Compares two texts.
    ///
    /// - Parameters:
    ///   - before: The text before, a line to each line feed.
    ///   - after: The text after.
    ///   - layout: How the two texts are set out: by the view's width, or always one way.
    ///   - context: How many unchanged lines stand before and after each change before the rest fold. None folds where
    ///     it is nil.
    ///   - ignoreWhitespace: Whether two lines that differ only in their spaces are the same.
    ///   - softWrap: Whether a line too long for its column goes on under itself. Otherwise the columns scroll sideways
    ///     together.
    ///   - lineNumbers: Whether each line carries its number in its text.
    ///   - selectable: Whether a finger held on a line copies it, by the system's own menu.
    ///   - highlighter: What colours the tokens of the unchanged lines, as a code editor's does.
    ///   - beforeTitle: The name of the text before, over its column. With `afterTitle` it makes a row of titles, with
    ///     how many lines were put in and taken out at its end.
    ///   - afterTitle: The name of the text after, over its column.
    ///   - state: The changes, the one shown, and what brings one into view.
    ///   - style: This view's own changes to the theme's `PantrixDiffViewStyle`.
    ///   - colors: The view's own colours, in place of the theme's.
    ///   - tagKey: The view's automation key: it is `DiffView_<tagKey>`, a row of lines `DiffView_<tagKey>.Row_<line>`
    ///     by its place among the comparison's lines, in one column `Row_<line>_before` and `Row_<line>_after` for a
    ///     change's two sides, a row of folded lines `Fold_<line>`, the titles `Header_titles`, a mark's message
    ///     `Note_<line>_before` or `Note_<line>_after`, and its actions `NoteAction_<line>_<side>_<n>` from one.
    ///     Nothing of the texts is reported.
    public init(
        before: String,
        after: String,
        layout: PantrixDiffLayout = .adaptive,
        context: Int? = 3,
        ignoreWhitespace: Bool = false,
        softWrap: Bool = true,
        lineNumbers: Bool = true,
        selectable: Bool = true,
        highlighter: (any PantrixCodeHighlighter)? = nil,
        beforeTitle: String? = nil,
        afterTitle: String? = nil,
        state: PantrixDiffViewState? = nil,
        style: PantrixDiffViewStyle? = nil,
        colors: PantrixDiffViewColors? = nil,
        tagKey: String? = nil
    ) {
        given = .texts(before, after, ignoreWhitespace: ignoreWhitespace)
        self.highlighter = highlighter.map { AnyHighlighter($0) }
        options = DiffOptions(
            layout: layout,
            context: context,
            softWrap: softWrap,
            lineNumbers: lineNumbers,
            selectable: selectable,
            beforeTitle: beforeTitle,
            afterTitle: afterTitle,
            state: state,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    /// Shows a comparison the caller made: what a document means compared rather than its lines, or the lines
    /// `PantrixDiffLine.lines(from:to:ignoreWhitespace:)` gives, marked by the screen.
    ///
    /// - Parameters:
    ///   - lines: The comparison's lines, in the order the texts have them.
    ///   - layout: How the two texts are set out.
    ///   - context: How many unchanged lines stand before and after each change before the rest fold, or nil for all.
    ///   - softWrap: Whether a line too long for its column goes on under itself.
    ///   - lineNumbers: Whether each line carries its number in its text.
    ///   - selectable: Whether a finger held on a line copies it, by the system's own menu.
    ///   - highlighter: What colours the tokens of the unchanged lines.
    ///   - beforeTitle: The name of the text before, over its column.
    ///   - afterTitle: The name of the text after, over its column.
    ///   - state: The changes, the one shown, and what brings one into view.
    ///   - style: This view's own changes to the theme's `PantrixDiffViewStyle`.
    ///   - colors: The view's own colours, in place of the theme's.
    ///   - tagKey: The view's automation key, as the other initializer has it.
    public init(
        lines: [PantrixDiffLine],
        layout: PantrixDiffLayout = .adaptive,
        context: Int? = 3,
        softWrap: Bool = true,
        lineNumbers: Bool = true,
        selectable: Bool = true,
        highlighter: (any PantrixCodeHighlighter)? = nil,
        beforeTitle: String? = nil,
        afterTitle: String? = nil,
        state: PantrixDiffViewState? = nil,
        style: PantrixDiffViewStyle? = nil,
        colors: PantrixDiffViewColors? = nil,
        tagKey: String? = nil
    ) {
        given = .lines(lines)
        self.highlighter = highlighter.map { AnyHighlighter($0) }
        options = DiffOptions(
            layout: layout,
            context: context,
            softWrap: softWrap,
            lineNumbers: lineNumbers,
            selectable: selectable,
            beforeTitle: beforeTitle,
            afterTitle: afterTitle,
            state: state,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View {
        switch given {
        case .lines(let lines):
            DiffViewBody(content: kept.content(lines, highlighter), options: options, state: options.state ?? own)
        case .texts(let before, let after, let ignoreWhitespace):
            let texts = DiffTexts(
                before: before,
                after: after,
                ignoreWhitespace: ignoreWhitespace,
                highlighter: highlighter
            )
            DiffViewBody(
                content: texts.isShort ? kept.content(texts) : compared,
                options: options,
                state: options.state ?? own
            )
            .task(id: texts) {
                guard !texts.isShort else { return }
                let work = Task.detached(priority: .userInitiated) { DiffHeld(content: texts.compared()) }
                let made = await withTaskCancellationHandler {
                    await work.value
                } onCancel: {
                    work.cancel()
                }
                if !Task.isCancelled { compared = made.content }
            }
        }
    }
}

/// What a view was asked for beside its texts.
struct DiffOptions {
    let layout: PantrixDiffLayout
    let context: Int?
    let softWrap: Bool
    let lineNumbers: Bool
    let selectable: Bool
    let beforeTitle: String?
    let afterTitle: String?
    let state: PantrixDiffViewState?
    let style: PantrixDiffViewStyle?
    let colors: PantrixDiffViewColors?
    let tagKey: String?
}

/// Two texts that are to be compared, and how.
private struct DiffTexts: Equatable, Sendable {
    let before: String
    let after: String
    let ignoreWhitespace: Bool
    let highlighter: AnyHighlighter?

    /// Whether they are compared at once, as the view is drawn.
    var isShort: Bool { before.utf8.count + after.utf8.count <= 64_000 }

    func compared() -> DiffContent {
        DiffContent(LineDiff(before, after, ignoreWhitespace: ignoreWhitespace).lines, highlighter)
    }
}

/// A comparison on its way from the task that made it. What a line can carry beside its words, a mark's action, is on
/// the main actor: a comparison of two texts has none.
private struct DiffHeld: @unchecked Sendable { let content: DiffContent }

/// The comparison a view made of what it was given, kept while that is the same.
@MainActor
private final class DiffKept {
    private var texts: DiffTexts?
    private var highlighter: AnyHighlighter?
    private var content: DiffContent?

    func content(_ texts: DiffTexts) -> DiffContent {
        if let content, self.texts == texts { return content }
        let made = texts.compared()
        self.texts = texts
        content = made
        return made
    }

    func content(_ lines: [PantrixDiffLine], _ highlighter: AnyHighlighter?) -> DiffContent {
        if let content, self.highlighter == highlighter, content.lines.elementsEqual(lines, by: Self.areAlike) {
            // The marks' own actions are new at every pass, and are taken as they come.
            if !lines.contains(where: \.isMarked) { return content }
        }
        self.highlighter = highlighter
        let made = DiffContent(lines, highlighter)
        content = made
        return made
    }

    private static func areAlike(_ one: PantrixDiffLine, _ other: PantrixDiffLine) -> Bool {
        one.kind == other.kind && one.before == other.before && one.after == other.after
            && one.beforeNumber == other.beforeNumber && one.afterNumber == other.afterNumber
            && one.beforeMarks == other.beforeMarks && one.afterMarks == other.afterMarks
            && one.isMarked == other.isMarked
    }
}
