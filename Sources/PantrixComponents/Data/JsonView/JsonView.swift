import PantrixFoundation
import SwiftUI

/// A JSON text set out to be read: one value to a line, each level set in from the one that holds it, each kind of
/// value in a colour of its own, and every object and array folding away behind its first line.
///
///     PantrixJsonView(response.body, tagKey: "response")
///
/// What an open document shows is the document, as a pretty-printer writes it, a number as the text wrote it to its
/// last digit. An object or an array that is folded is one line, its brackets around an ellipsis and how many things it
/// holds. The view keeps what is open by itself: everything down to `expandedDepth` at first, and from then on what its
/// reader folds and unfolds. A screen that holds that state gives it `expanded`.
///
/// The document is one stop for a keyboard, whose arrows walk the lines a value starts on. A line that folds is a
/// button, and a screen reader hears its name, whether it is open, how many things a folded one holds and how deep it
/// is. Given `onSelect` a press on a line selects it, and one on its chevron folds it.
///
/// A line too long for the view goes on under itself; with `softWrap` off the document scrolls sideways. The view is as
/// tall as its lines, and scrolls in the height it is given. A document of more than three hundred lines is no taller
/// than the window in a page that scrolls, and builds the lines on the screen alone. It is written from left to right
/// in every language, as code is. A text that is not JSON is shown as it is, under a line that says where the reading
/// stopped.
public struct PantrixJsonView: View {
    private enum Openness {
        /// Kept by the view, which starts with so many levels open.
        case own(depth: Int)
        case given(Binding<Set<String>>)
    }

    private let json: String
    private let openness: Openness
    private let options: JsonViewOptions
    @State private var kept = JsonViewKept()
    /// What the reader chose, by path, and not what is open: a line they never pressed goes by the depth and the
    /// search.
    @State private var chosen: [String: Bool] = [:]
    @State private var own = PantrixJsonViewState()
    @Environment(\.pantrixTheme) private var theme

    /// Shows a JSON text whose open values the view keeps by itself.
    ///
    /// - Parameters:
    ///   - json: The text, as RFC 8259 writes it. It is read again only when it changes.
    ///   - expandedDepth: How many levels are open at first: `1` shows the text's own value with everything in it
    ///     folded. Giving another depth starts again from it.
    ///   - search: What is looked for in the names and the values. It is marked wherever it is, the values that hold
    ///     some of it are opened, and the first of it is brought into a view that scrolls.
    ///   - softWrap: Whether a line too long for the view goes on under itself.
    ///   - lineNumbers: Whether each line carries its number in the open document.
    ///   - selectable: Whether a finger held on a line that is not pressed copies it, by the system's own menu.
    ///   - copyable: Whether the view has the button that copies the whole document.
    ///   - style: This view's own changes to the theme's `PantrixJsonViewStyle`.
    ///   - colors: The view's own colours, in place of the theme's.
    ///   - selectedPath: The path of the line that is selected, as `paths(of:depth:)` writes one, or nil for none.
    ///   - state: What brings the line of a value into view.
    ///   - tagKey: The view's automation key: it is `JsonView_<tagKey>`, a line in it `JsonView_<tagKey>.Row_<path>`
    ///     with `Row_root` for the text's own value, the line that closes an open one `JsonView_<tagKey>.End_<path>`,
    ///     the line over a text that is not JSON `JsonView_<tagKey>.Note_fault`, and the button
    ///     `JsonView_<tagKey>.Button_copy`. Nothing of the document is reported.
    ///   - onCopy: Runs after the button was pressed, with whether the document got to the clipboard.
    ///   - onSelect: Runs with the path of the line the reader selected. Without it a press on a line that folds folds
    ///     it, and no other is pressed.
    public init(
        _ json: String,
        expandedDepth: Int = .max,
        search: String = "",
        softWrap: Bool = true,
        lineNumbers: Bool = false,
        selectable: Bool = true,
        copyable: Bool = true,
        style: PantrixJsonViewStyle? = nil,
        colors: PantrixJsonViewColors? = nil,
        selectedPath: String? = nil,
        state: PantrixJsonViewState? = nil,
        tagKey: String? = nil,
        onCopy: ((_ copied: Bool) -> Void)? = nil,
        onSelect: ((_ path: String) -> Void)? = nil
    ) {
        self.json = json
        openness = .own(depth: expandedDepth)
        options = JsonViewOptions(
            search: search,
            softWrap: softWrap,
            lineNumbers: lineNumbers,
            selectable: selectable,
            copyable: copyable,
            style: style,
            colors: colors,
            selectedPath: selectedPath,
            state: state,
            tagKey: tagKey,
            onCopy: onCopy,
            onSelect: onSelect
        )
    }

    /// Shows a JSON text whose open values the caller holds: what lets a screen open everything from a button of its
    /// own, or keep what was open.
    ///
    ///     @State private var open = PantrixJsonView.paths(of: json, depth: 1)
    ///     PantrixJsonView(json, expanded: $open, tagKey: "settings")
    ///
    /// - Parameters:
    ///   - json: The text, as RFC 8259 writes it.
    ///   - expanded: The paths of the objects and arrays that are open, as `paths(of:depth:)` writes them.
    ///   - search: What is looked for in the names and the values. A folded value that holds some of it is marked
    ///     whole; opening it is the caller's to do, with `paths(of:holding:language:)`.
    ///   - softWrap: Whether a line too long for the view goes on under itself.
    ///   - lineNumbers: Whether each line carries its number in the open document.
    ///   - selectable: Whether a finger held on a line that is not pressed copies it, by the system's own menu.
    ///   - copyable: Whether the view has the button that copies the whole document.
    ///   - style: This view's own changes to the theme's `PantrixJsonViewStyle`.
    ///   - colors: The view's own colours, in place of the theme's.
    ///   - selectedPath: The path of the line that is selected, or nil for none.
    ///   - state: What brings the line of a value into view.
    ///   - tagKey: The view's automation key, as the other initializer has it.
    ///   - onCopy: Runs after the button was pressed, with whether the document got to the clipboard.
    ///   - onSelect: Runs with the path of the line the reader selected.
    public init(
        _ json: String,
        expanded: Binding<Set<String>>,
        search: String = "",
        softWrap: Bool = true,
        lineNumbers: Bool = false,
        selectable: Bool = true,
        copyable: Bool = true,
        style: PantrixJsonViewStyle? = nil,
        colors: PantrixJsonViewColors? = nil,
        selectedPath: String? = nil,
        state: PantrixJsonViewState? = nil,
        tagKey: String? = nil,
        onCopy: ((_ copied: Bool) -> Void)? = nil,
        onSelect: ((_ path: String) -> Void)? = nil
    ) {
        self.json = json
        openness = .given(expanded)
        options = JsonViewOptions(
            search: search,
            softWrap: softWrap,
            lineNumbers: lineNumbers,
            selectable: selectable,
            copyable: copyable,
            style: style,
            colors: colors,
            selectedPath: selectedPath,
            state: state,
            tagKey: tagKey,
            onCopy: onCopy,
            onSelect: onSelect
        )
    }

    /// The paths of the objects and arrays of a JSON text that a view can fold: what its `expanded` is given to open
    /// the document so far.
    ///
    /// A path is a JSON Pointer (RFC 6901): the names and the places that lead to a value from the text's own, each
    /// after a slash. The text's own value is the empty string, its member `user` is `/user`, and the first of that
    /// one's `tags` is `/user/tags/0`. A slash in a name is written `~1` and a tilde `~0`. The text is read at each
    /// call.
    ///
    /// - Parameters:
    ///   - json: The text. One that is not JSON has no paths.
    ///   - depth: How many levels are counted: `1` is the text's own value alone.
    public static func paths(of json: String, depth: Int = .max) -> Set<String> {
        Set(JsonDocument(json).root?.foldingPaths(depth: depth) ?? [])
    }

    /// The paths of the objects and arrays of a JSON text that hold something a search looks for, however deep inside
    /// them: what a view's `expanded` is given to show everything that was found. The text is read at each call.
    ///
    /// - Parameters:
    ///   - json: The text. One that is not JSON has no paths.
    ///   - search: What is looked for, in capitals or in small letters.
    ///   - language: The language whose small letters the search compares: in Turkish "i" finds "İstanbul" and not
    ///     "Irmak".
    public static func paths(of json: String, holding search: String, language: String = "") -> Set<String> {
        JsonDocument(json).root?.paths(holding: JsonSearch(search, language: language)) ?? []
    }

    public var body: some View {
        let search = JsonSearch(options.search, language: theme.locale.language)
        let document = kept.document(json)
        let holding = kept.holding(search)
        let lines: [JsonLine]
        switch openness {
        case .own(let depth):
            lines = kept.lines(of: json, depth: depth, given: [], chosen: chosen) { path, level in
                chosen[path] ?? (level < depth || holding.contains(path))
            }
        case .given(let expanded):
            let open = expanded.wrappedValue
            lines = kept.lines(of: json, depth: nil, given: open, chosen: [:]) { path, _ in open.contains(path) }
        }
        return JsonViewBody(
            json: json,
            document: document,
            lines: lines,
            search: search,
            options: options,
            state: options.state ?? own,
            open: set
        )
        .onChange(of: depth) { chosen = [:] }
    }

    private var depth: Int? { if case .own(let depth) = openness { depth } else { nil } }

    /// Opens what is at some paths, or folds it.
    private func set(_ paths: [String], _ isOpen: Bool) {
        switch openness {
        case .own: for path in paths { chosen[path] = isOpen }
        case .given(let expanded):
            let open = expanded.wrappedValue
            let wanted = isOpen ? open.union(paths) : open.subtracting(paths)
            if wanted != open { expanded.wrappedValue = wanted }
        }
    }
}

/// What a view was asked for beside its text and what is open in it.
struct JsonViewOptions {
    let search: String
    let softWrap: Bool
    let lineNumbers: Bool
    let selectable: Bool
    let copyable: Bool
    let style: PantrixJsonViewStyle?
    let colors: PantrixJsonViewColors?
    let selectedPath: String?
    let state: PantrixJsonViewState?
    let tagKey: String?
    let onCopy: ((Bool) -> Void)?
    let onSelect: ((String) -> Void)?
}

/// The document a view read out of its text and the lines it made of it, kept while nothing of them changes: reading a
/// long text and folding it are not done again at every pass.
@MainActor
private final class JsonViewKept {
    private var read: (json: String, document: JsonDocument)?
    private var found: (search: JsonSearch, paths: Set<String>)?
    private var written: (depth: Int?, given: Set<String>, chosen: [String: Bool], lines: [JsonLine])?

    func document(_ json: String) -> JsonDocument {
        if let read, read.json == json { return read.document }
        let document = JsonDocument(json)
        read = (json, document)
        found = nil
        written = nil
        return document
    }

    func holding(_ search: JsonSearch) -> Set<String> {
        if let found, found.search == search { return found.paths }
        let paths = read?.document.root?.paths(holding: search) ?? []
        if paths != found?.paths { written = nil }
        found = (search, paths)
        return paths
    }

    func lines(
        of json: String,
        depth: Int?,
        given: Set<String>,
        chosen: [String: Bool],
        isOpen: (String, Int) -> Bool
    ) -> [JsonLine] {
        if let written, written.depth == depth, written.given == given, written.chosen == chosen {
            return written.lines
        }
        let lines = document(json).lines(of: json, holding: found?.paths ?? [], isOpen: isOpen)
        written = (depth, given, chosen, lines)
        return lines
    }
}
