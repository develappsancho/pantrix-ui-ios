import Foundation
import SwiftUI

/// What a code editor holds: its text, its selection, and the steps the text went through, to be undone and made again.
///
/// ```swift
/// @State private var code = PantrixCodeEditorState(settings)
///
/// PantrixCodeEditor(code, tagKey: "settings").frame(height: 320)
/// ```
///
/// A place in the text counts UTF-16 units from nought, as `NSRange` does. A line ends at a line feed, and every line
/// feed starts a line. A carriage return, alone or before a line feed, is kept as a line feed. `text` is the whole of
/// the text, made when it is asked for: a screen that does something after each change of a long one listens to
/// `revision` and reads it once the typing has paused.
@Observable
@MainActor
public final class PantrixCodeEditorState {
    /// The text as it is now. It is changed in place: `revision` is what is watched.
    @ObservationIgnored let document: CodeDocument
    private var history = CodeHistory()
    private var held: Range<Int>
    /// How many times the text has changed since the state was made. A selection that moves does not count.
    public private(set) var revision = 0
    /// The editor's find bar: whether it is open, what it looks for, and what it puts in place of a match.
    public let find = PantrixCodeFind()
    /// The lines the editor is asked to bring onto its screen, until it has.
    var wanted: Reveal?
    /// The editor that shows the text, which follows each change as it is made.
    @ObservationIgnored weak var editor: (any CodeEditing)?

    struct Reveal: Equatable {
        let lines: Range<Int>
        let time: Int
    }

    /// - Parameters:
    ///   - text: The text the editor starts with.
    ///   - selection: What is selected at first: the caret at the text's start unless given.
    public init(_ text: String = "", selection: Range<Int> = 0..<0) {
        document = CodeDocument(text)
        held = document.within(selection)
    }

    /// The whole text, its lines joined by line feeds.
    public var text: String { reading.text }
    /// How many lines the text has: one at least.
    public var lineCount: Int { reading.lineCount }
    /// How many UTF-16 units the text has, its line feeds among them.
    public var length: Int { reading.length }

    /// The text, read by something that is drawn again when it changes.
    private var reading: CodeDocument {
        _ = revision
        return document
    }

    /// What is selected, or where the caret is: an empty range. A place outside the text is set as its nearest end.
    public var selection: Range<Int> {
        get { held }
        set {
            let wanted = document.within(newValue)
            // What is typed after the caret was moved is a step of its own.
            history.seal()
            guard wanted != held else { return }
            held = wanted
            editor?.follows(selection: wanted)
        }
    }

    /// Whether there is a step of the text to undo.
    public var canUndo: Bool { !history.done.isEmpty }
    /// Whether there is an undone step to make again.
    public var canRedo: Bool { !history.undone.isEmpty }

    /// Scrolls the editor so that some lines are on its screen, as little as that takes, and the first of them at the
    /// top where they are more than it holds. An empty range shows the line at its start. The caret stays where it is.
    ///
    /// - Parameter lines: The lines, counted from nought. Those past the text's end are its last.
    public func revealLines(_ lines: Range<Int>) { wanted = Reveal(lines: lines, time: (wanted?.time ?? 0) + 1) }

    /// A line without the line feed that ends it.
    ///
    /// - Parameter index: The line, counted from nought.
    public func line(_ index: Int) -> String { reading.line(index) }

    /// The place of the first character of a line.
    ///
    /// - Parameter index: The line, counted from nought.
    public func lineStart(_ index: Int) -> Int { reading.starts[index] }

    /// The line, counted from nought, that a place is on. The place before a line feed is on the line it ends.
    ///
    /// - Parameter offset: The place.
    public func lineOf(_ offset: Int) -> Int { reading.line(at: offset) }

    /// Puts a text in place of a part of this one, as one step of the history. The selection moves with the text around
    /// it.
    ///
    /// - Parameters:
    ///   - range: The part that is taken out.
    ///   - text: What is put in.
    public func replace(_ range: Range<Int>, with text: String) { edit { $0.replace(range, with: text) } }

    /// Puts a text in place of the whole of this one, as one step of the history. The caret stays at the place it was
    /// at, or at the new text's end where that is shorter.
    ///
    /// - Parameter text: The new text.
    public func setText(_ text: String) {
        let caret = held.upperBound
        edit {
            $0.replace(0..<$0.length, with: text)
            $0.selection = caret..<caret
        }
    }

    /// Makes some changes as one step of the history: a fix of several places is undone at once.
    ///
    ///     code.edit { text in
    ///         text.replace(at..<(at + 4), with: "true")
    ///         text.replace(end..<end, with: ",")
    ///     }
    ///
    /// - Parameter changes: Makes them. Each place it gives counts the text as the changes before it left it.
    public func edit(_ changes: (inout PantrixCodeEditorBuffer) -> Void) { edit(kind: .other, changes) }

    func edit(kind: CodeHistory.Kind, _ changes: (inout PantrixCodeEditorBuffer) -> Void) {
        var buffer = PantrixCodeEditorBuffer(document: document, selection: held)
        changes(&buffer)
        guard !buffer.changes.isEmpty else {
            if buffer.selection != held { selection = buffer.selection }
            return
        }
        let after = document.within(buffer.selection)
        history.record(CodeHistory.Step(changes: buffer.changes, before: held, after: after, kind: kind))
        changed(buffer.changes, buffer.lines, after)
    }

    /// Takes back the last step of the text, and puts the selection back where it was before it.
    public func undo() {
        guard let step = history.undo() else { return }
        make(step.changes.reversed().map(\.inverse), step.before)
    }

    /// Makes the last step that was undone again.
    public func redo() {
        guard let step = history.redo() else { return }
        make(step.changes, step.after)
    }

    private func make(_ changes: [CodeChange], _ selection: Range<Int>) {
        let lines = changes.map { document.apply($0) }
        changed(changes, lines, selection)
    }

    private func changed(_ changes: [CodeChange], _ lines: [CodeLineChange], _ selection: Range<Int>) {
        held = document.within(selection)
        revision += 1
        editor?.follows(changes, lines, selection: held)
    }

    // MARK: Finding

    /// Selects the first match after the selection, or the last one before it, going on from the other end of the text
    /// where there is none, and gives it. Nothing is selected where there is no match or the search cannot be read.
    ///
    /// - Parameters:
    ///   - search: What is looked for.
    ///   - backwards: Whether the search goes back through the text.
    @discardableResult
    public func findNext(_ search: PantrixCodeSearch, backwards: Bool = false) -> Range<Int>? {
        guard let finder = CodeFinder(search) else { return nil }
        let found =
            backwards
            ? finder.last(in: document, before: held.lowerBound) : finder.first(in: document, after: held.upperBound)
        if let found { selection = found }
        return found
    }

    /// The matches of a search in the text, in their order.
    ///
    /// - Parameters:
    ///   - search: What is looked for.
    ///   - limit: How many are looked for at the most.
    public func findAll(_ search: PantrixCodeSearch, limit: Int = .max) -> [Range<Int>] {
        guard let finder = CodeFinder(search), limit > 0 else { return [] }
        return finder.all(in: reading, limit: limit)
    }

    /// Puts a text in place of the selection where it is a match, and selects the next one; selects the next alone
    /// where the selection is none.
    ///
    /// - Parameters:
    ///   - search: What is looked for.
    ///   - replacement: What is put in. In a regular expression's, `$1` stands for what its first group matched, `$0`
    ///     for the whole match, and `$$` for a dollar sign.
    @discardableResult
    public func replaceNext(_ search: PantrixCodeSearch, with replacement: String) -> Range<Int>? {
        guard let finder = CodeFinder(search) else { return nil }
        let line = document.line(at: held.lowerBound)
        let start = document.starts[line]
        if !held.isEmpty, let match = finder.next(in: document.line(line), from: held.lowerBound - start),
            match.range.lowerBound + start == held.lowerBound, match.range.upperBound + start == held.upperBound
        {
            replace(held, with: match.replaced(by: replacement))
        }
        return findNext(search)
    }

    /// Puts a text in place of every match, as one step of the history, and gives how many there were.
    ///
    /// - Parameters:
    ///   - search: What is looked for.
    ///   - replacement: What is put in, as `replaceNext(_:with:)` takes it.
    @discardableResult
    public func replaceAll(_ search: PantrixCodeSearch, with replacement: String) -> Int {
        guard let finder = CodeFinder(search) else { return 0 }
        var count = 0
        var (lines, first, last) = ([String](), -1, -1)
        for index in 0..<document.lineCount {
            let (text, found) = finder.replaced(in: document.line(index), with: replacement)
            if found > 0 {
                if first < 0 { first = index }
                last = index
            }
            count += found
            if first >= 0 { lines.append(text) }
        }
        guard count > 0 else { return 0 }
        // The lines from the first match to the last are written again at once.
        let range = document.starts[first]..<document.range(ofLine: last).upperBound
        replace(range, with: lines.prefix(last - first + 1).joined(separator: "\n"))
        return count
    }
}

/// How a change changed the lines: the first that did, how many were taken out after it, and how many put in.
typealias CodeLineChange = (line: Int, removed: Int, added: Int)

/// What shows a state's text and follows its changes.
@MainActor
protocol CodeEditing: AnyObject {
    func follows(_ changes: [CodeChange], _ lines: [CodeLineChange], selection: Range<Int>)
    func follows(selection: Range<Int>)
}

/// The text of a `PantrixCodeEditorState` while `edit` changes it: what it holds now, and the calls that change it.
@MainActor
public struct PantrixCodeEditorBuffer {
    let document: CodeDocument
    private(set) var changes: [CodeChange] = []
    private(set) var lines: [CodeLineChange] = []
    /// The selection the state will have after the changes: as it was, moved along by each.
    public var selection: Range<Int>

    init(document: CodeDocument, selection: Range<Int>) {
        self.document = document
        self.selection = selection
    }

    /// How many lines the text has now.
    public var lineCount: Int { document.lineCount }
    /// How many UTF-16 units the text has now.
    public var length: Int { document.length }
    /// A line as the text is now, without its line feed.
    ///
    /// - Parameter index: The line, counted from nought.
    public func line(_ index: Int) -> String { document.line(index) }
    /// The place of the first character of a line, as the text is now.
    ///
    /// - Parameter index: The line, counted from nought.
    public func lineStart(_ index: Int) -> Int { document.starts[index] }
    /// The line a place is on, as the text is now.
    ///
    /// - Parameter offset: The place.
    public func lineOf(_ offset: Int) -> Int { document.line(at: offset) }

    /// Puts a text in place of a part of this one. The selection moves with the text around it: an end inside what is
    /// taken out goes to the end of what is put in.
    ///
    /// - Parameters:
    ///   - range: The part that is taken out.
    ///   - text: What is put in.
    public mutating func replace(_ range: Range<Int>, with text: String) {
        precondition(range.lowerBound >= 0 && range.upperBound <= length, "The range \(range) is outside the text.")
        let put = CodeDocument.normalized(text)
        if range.isEmpty, put.isEmpty { return }
        let change = CodeChange(start: range.lowerBound, removed: document.substring(range), inserted: put)
        lines.append(document.apply(change))
        changes.append(change)
        selection = change.moved(selection)
    }
}

/// The find bar of a code editor: whether it is open, what it looks for, and what it puts in place of a match.
///
/// Command and F opens it, Command, Option and F with its replace row, and Escape closes it. An app opens it from a
/// button of its own, as it must on a phone. While it is open the editor marks every match, and selects the first from
/// the selection on as the search is typed.
@Observable
@MainActor
public final class PantrixCodeFind {
    /// Whether the bar is open.
    public private(set) var isOpen = false
    /// Whether the bar shows its replace row: never in an editor whose text cannot be changed.
    public internal(set) var replacing = false
    /// What the bar looks for: the text of its search field and its three switches.
    public var search = PantrixCodeSearch()
    /// What the bar puts in place of a match: the text of its replace field.
    public var replacement = ""
    /// How many times the bar has been asked for the focus: its search field takes it each time.
    private(set) var asked = 0

    init() {}

    /// Opens the bar and gives its search field the focus.
    ///
    /// - Parameter replacing: Whether it opens with its replace row.
    public func open(replacing: Bool = false) {
        isOpen = true
        self.replacing = replacing
        asked += 1
    }

    /// Closes the bar. The editor stops marking the matches.
    public func close() { isOpen = false }
}
