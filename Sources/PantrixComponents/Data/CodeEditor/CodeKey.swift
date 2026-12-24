/// A key of the row a code editor shows on the keyboard while it has the focus: what code is written with and a phone's
/// keyboard keeps a page or two away.
public enum PantrixCodeKey: Hashable, Sendable {
    /// A key that types a text in place of the selection, as the keyboard would, with the editor's help.
    case text(String)
    /// Indents by one step, the lines of a selection all at once.
    case tab
    /// Takes the last change back.
    case undo
    /// Makes a change taken back again.
    case redo
    /// Moves the caret a character to the left, or to the start of the selection.
    case left
    /// Moves the caret a character to the right, or to the end of the selection.
    case right
    /// Moves the caret a line up, in the column it was in.
    case up
    /// Moves the caret a line down, in the column it was in.
    case down

    /// The row of an editor whose call gives none of its own: Tab; the brackets, the quote and the signs JSON, XML and
    /// most code are written with; undo and redo; and the arrows.
    public static let standardRow: [PantrixCodeKey] =
        [.tab] + ["{", "}", "[", "]", "\"", ":", ",", "<", ">", "/"].map(PantrixCodeKey.text) + [.undo, .redo] + arrows
    // lint:allow FixedSide: Code is written from left to right in every language.
    private static let arrows: [PantrixCodeKey] = [.left, .up, .down, .right]
}
