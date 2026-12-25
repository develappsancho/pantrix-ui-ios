import PantrixFoundation
import SwiftUI

/// The view itself: its fill and its edge, its lines walked by a keyboard's keys as one stop, and the button that
/// copies the document.
struct JsonViewBody: View {
    let json: String
    let document: JsonDocument
    let lines: [JsonLine]
    let search: JsonSearch
    @Kept var options: JsonViewOptions
    let state: PantrixJsonViewState
    /// Opens what is at some paths, or folds it.
    let open: ([String], Bool) -> Void
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var reading
    @Environment(\.dynamicTypeSize) private var typeSize
    /// How wide the view was last drawn.
    @State private var width: CGFloat?
    @State private var scroll = SidewaysScroll()
    /// The number of the line the keys are on, or were last.
    @State private var walked: Int?
    @State private var keys = KeysHeld()
    /// The number of the line that is on its way into view.
    @State private var brought: Int?
    @FocusState private var holdsTheKeys: Bool

    init(
        json: String,
        document: JsonDocument,
        lines: [JsonLine],
        search: JsonSearch,
        options: JsonViewOptions,
        state: PantrixJsonViewState,
        open: @escaping ([String], Bool) -> Void
    ) {
        self.json = json
        self.document = document
        self.lines = lines
        self.search = search
        self.options = options
        self.state = state
        self.open = open
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixJsonViewStyle.self, override: options.style)
        let paint = JsonViewPaint(options.colors, around: around.written, in: theme.colors)
        let tag = around.tag("JsonView", options.tagKey)
        let shape = theme.shape(style.shape ?? .large)
        let edge = style.borderWidth ?? 0
        let look = look(style, paint, tag)
        ZStack(alignment: .topTrailing) {
            rows(look)
            if options.copyable {
                CopyButton(
                    "JsonView",
                    tag: tag,
                    inks: CopyInks(
                        container: paint.container,
                        ink: paint.key,
                        mark: paint.punctuation,
                        ring: paint.ring
                    ),
                    iconSize: look.chevron,
                    onCopy: options.onCopy
                ) { [document, json] in document.root?.text ?? json }
                .padding(CopyButton.inset)
            }
        }
        // A document is written from left to right in every language, as code is.
        .environment(\.layoutDirection, .leftToRight)
        .padding(edge)
        .background(paint.container ?? .clear)
        .clipShape(shape)
        .edge(paint.border, width: edge, in: shape)
        .takesKeys(lines.contains(where: \.isWalked), holds: $holdsTheKeys, keys: $keys) { pressed($0.key, look) }
        .accessibilityElement(children: .contain)
        .checkContrast("JsonView") { paint.pairs }
        .pantrixTestTag(tag)
    }

    private func look(_ style: PantrixJsonViewStyle, _ paint: JsonViewPaint, _ tag: String?) -> JsonViewLook {
        let theme = around.theme
        let type = CodeType(theme.typography.code, for: typeSize)
        let count = document.root?.lineCount ?? lines.count
        return JsonViewLook(
            style: style,
            paint: paint,
            type: type,
            chevron: theme.iconSize(style.chevronSize ?? .medium),
            digits: options.lineNumbers ? type.width(of: String(repeating: "0", count: "\(count)".count)) : nil,
            width: options.softWrap ? width : nil,
            tag: tag
        )
    }

    private func rows(_ look: JsonViewLook) -> some View {
        let isLong = (document.root?.lineCount ?? lines.count) > manyLines
        // What stands under the button in the view's corner ends before it.
        let endRoom = options.copyable ? max(0, CopyButton.room + CopyButton.inset - look.side) : 0
        let widest = options.softWrap ? 0 : widest(look, endRoom)
        let selected = options.selectedPath.flatMap { path in lines.first { $0.isWalked && $0.path == path }?.number }
        let stop = keys.isShown ? lines.stop(after: walked ?? selected).map { lines[$0].number } : nil
        return ScrollViewReader { reader in
            DocumentScroll(isLong: isLong) {
                Color.clear.frame(height: look.style.verticalPadding ?? 0)
                if let fault = document.fault { faultNote(fault, look, endRoom) }
                ForEach(lines) { line in
                    let isSelected = line.number == selected
                    JsonRow(
                        line: line,
                        words: line.written(in: isSelected ? look.paint.forTheSelected : look.paint, search),
                        look: look,
                        isSelected: isSelected,
                        isWalked: line.number == stop,
                        isSelectable: options.selectable,
                        endRoom: line.number == 1 && document.fault == nil ? endRoom : 0,
                        scroll: options.softWrap ? nil : scroll,
                        widest: widest,
                        toggle: { toggle(line, look.tag) },
                        select: options.onSelect == nil ? nil : { select(line, look.tag) }
                    )
                    .background { if line.number == brought, !isLong { BroughtIntoView { brought = nil } } }
                }
                Color.clear.frame(height: look.style.verticalPadding ?? 0)
            }
            .onChange(of: brought) { if isLong, let brought { arrive(at: brought, reader) } }
            .onChange(of: search, initial: true) {
                guard !search.isEmpty, let first = lines.first(where: { $0.matches(search) }) else { return }
                reader.scrollTo(first.number)
            }
        }
        .onChange(of: state.wanted, initial: true) { bringWanted() }
        .onChange(of: lines) { bringWanted() }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width in
            self.width = width
            scroll.limit(to: widest - width, window: width)
        }
        .onChange(of: widest) { scroll.limit(to: widest - scroll.window, window: scroll.window) }
        .modifier(SidewaysWhere(isOn: !options.softWrap, scroll: scroll, bar: look.paint.punctuation))
    }

    /// How wide the lines are that do not go on under themselves: the widest of them.
    private func widest(_ look: JsonViewLook, _ endRoom: CGFloat) -> CGFloat {
        let sides = look.side * 2
        return look.type.widest(
            of: lines.lazy.map { line in
                let words = [line.name.map { "\($0): " } ?? "", line.value, line.comma ? "," : "", line.counted]
                let end = line.number == 1 ? endRoom : 0
                return (sides + look.start(of: line) + look.wordsRoom + end, words.joined())
            }
        )
    }

    /// The line over a text that is not JSON: where the reading stopped, in the theme's words and read in the app's own
    /// direction, with a mark before it in the chevron's place.
    private func faultNote(_ fault: JsonFault, _ look: JsonViewLook, _ room: CGFloat) -> some View {
        HStack(spacing: look.style.chevronGap) {
            PantrixIcon(.error, size: look.chevron, tint: look.paint.fault)
            PantrixText(
                around.theme.strings.jsonUnreadable(line: fault.line, column: fault.column),
                style: around.theme.typography.label,
                color: look.paint.fault
            )
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .environment(\.layoutDirection, reading)
        // The corner the note keeps clear is the document's, at the right in every language.
        .padding(.trailing, room)
        .padding(.horizontal, look.side)
        .padding(.vertical, look.style.linePadding ?? 0)
        .accessibilityElement(children: .combine)
        .pantrixTestTag(look.tag.map { "\($0).Note_fault" })
    }

    // MARK: What happens

    /// Reports carry the line's level and nothing else of it: a path is made of the document's own words.
    private func report(_ action: String, _ line: JsonLine, _ tag: String?) {
        around.track("JsonView", action, tag: tag, props: ["level": "\(line.level)"])
    }

    private func toggle(_ line: JsonLine, _ tag: String?) {
        guard line.folds else { return }
        walked(to: line)
        report(line.kind == .open ? "collapse" : "expand", line, tag)
        open([line.path], line.kind == .folded)
    }

    private func select(_ line: JsonLine, _ tag: String?) {
        walked(to: line)
        report("select", line, tag)
        options.onSelect?(line.path)
    }

    /// The keys go on from the line that was pressed.
    private func walked(to line: JsonLine) {
        if !holdsTheKeys { keys = KeysHeld(isByPress: true) }
        walked = line.number
        holdsTheKeys = true
    }

    private func pressed(_ key: KeyEquivalent, _ look: JsonViewLook) -> Bool {
        let selected = options.selectedPath.flatMap { path in lines.first { $0.path == path }?.number }
        guard let index = lines.stop(after: walked ?? selected) else { return false }
        let line = lines[index]
        walked = line.number
        let step: JsonStep
        switch key {
        case .return where options.onSelect != nil:
            select(line, look.tag)
            return true
        case .return, .space:
            toggle(line, look.tag)
            return true
        case .rightArrow where line.kind == .folded, .leftArrow where line.kind == .open:
            toggle(line, look.tag)
            return true
        case .downArrow: step = .down
        case .upArrow: step = .up
        case .home: step = .first
        case .end: step = .last
        case .rightArrow: step = .inside
        case .leftArrow: step = .outside
        default: return false
        }
        if let to = lines.walk(step, from: index) {
            walked = lines[to].number
            brought = walked
        }
        // At the end of its way a key is the document's all the same: the focus does not leave it for what lies beside.
        return true
    }

    /// Brings the line the state asks for into view, once the way to it is open.
    private func bringWanted() {
        guard let wanted = state.wanted, let way = document.root?.way(to: wanted.path) else { return }
        guard let line = lines.first(where: { $0.isWalked && $0.path == wanted.path }) else { return open(way, true) }
        state.wanted = nil
        brought = line.number
    }

    private func arrive(at line: Int, _ reader: ScrollViewProxy) {
        reader.scrollTo(line)
        brought = nil
    }
}

/// What every line of a JSON view is drawn with.
final class JsonViewLook {
    let style: PantrixJsonViewStyle
    let paint: JsonViewPaint
    let type: CodeType
    let chevron: CGFloat
    /// How wide the widest line number is, or nil where the lines carry none.
    let digits: CGFloat?
    /// How wide the view is, where its lines go on under themselves.
    let width: CGFloat?
    let tag: String?

    init(
        style: PantrixJsonViewStyle,
        paint: JsonViewPaint,
        type: CodeType,
        chevron: CGFloat,
        digits: CGFloat?,
        width: CGFloat?,
        tag: String?
    ) {
        self.style = style
        self.paint = paint
        self.type = type
        self.chevron = chevron
        self.digits = digits
        self.width = width
        self.tag = tag
    }

    var side: CGFloat { style.horizontalPadding ?? 0 }
    var indent: CGFloat { style.indent ?? 0 }
    /// The room the line numbers take before a line: the numbers, and a level's indent after them.
    var gutter: CGFloat { digits.map { $0 + indent } ?? 0 }
    /// The chevron's room before a line's words, which every line leaves.
    var wordsRoom: CGFloat { chevron + (style.chevronGap ?? 0) }

    /// However deep a line is, it is set in by no more than half the width it has: a document that nests further than
    /// the screen is wide keeps half of it for its words.
    var furthest: CGFloat { width.map { max(0, $0 - side * 2 - gutter) / 2 } ?? .infinity }

    /// How far in from the view's side room a line starts, with its chevron.
    func start(of line: JsonLine) -> CGFloat { gutter + min(CGFloat(line.level) * indent, furthest) }
}
