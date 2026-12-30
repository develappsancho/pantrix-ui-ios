import PantrixFoundation
import SwiftUI

/// What every row of a comparison is drawn with.
final class DiffLook {
    let style: PantrixDiffViewStyle
    let paint: DiffViewPaint
    let type: CodeType
    let iconSize: CGFloat
    let tag: String?
    /// How wide the widest line number is, or nil where the lines carry none.
    let digits: CGFloat?
    /// How wide the wider of the two signs is, − and +.
    let sign: CGFloat
    /// Whether the two texts are set out in one column.
    let isUnified: Bool
    let isSelectable: Bool
    /// The direction the app is written in, for the view's own words.
    let reading: LayoutDirection

    init(
        style: PantrixDiffViewStyle,
        paint: DiffViewPaint,
        type: CodeType,
        iconSize: CGFloat,
        tag: String?,
        digits: CGFloat?,
        sign: CGFloat,
        isUnified: Bool,
        isSelectable: Bool,
        reading: LayoutDirection
    ) {
        self.style = style
        self.paint = paint
        self.type = type
        self.iconSize = iconSize
        self.tag = tag
        self.digits = digits
        self.sign = sign
        self.isUnified = isUnified
        self.isSelectable = isSelectable
        self.reading = reading
    }

    var side: CGFloat { style.horizontalPadding ?? 0 }
    var gap: CGFloat { style.gutterGap ?? 0 }
    /// How far from a column's start its words start: past its side's room, the numbers and the sign.
    var codeStart: CGFloat { side + (digits.map { ($0 + gap) * (isUnified ? 2 : 1) } ?? 0) + sign + gap }

    func tag(_ part: String, _ name: String) -> String? { tag.map { "\($0).\(part)_\(name)" } }
}

/// The view itself: its fill and its edge, the row of titles, its rows, and a spinner while the first comparison is
/// made.
struct DiffViewBody: View {
    let content: DiffContent?
    @Kept var options: DiffOptions
    let state: PantrixDiffViewState
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var reading
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.pantrixWindow) private var window
    /// How wide the view was last drawn.
    @State private var width: CGFloat?
    @State private var scroll = SidewaysScroll()
    /// The runs of folded lines a reader opened, by the place of the first line they hold.
    @State private var opened: Set<Int> = []
    /// The row that is on its way into view, and the one that follows it there.
    @State private var brought: [String] = []
    /// How tall the view is while its first comparison is made.
    private static let waiting: CGFloat = 96

    init(content: DiffContent?, options: DiffOptions, state: PantrixDiffViewState) {
        self.content = content
        self.options = options
        self.state = state
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixDiffViewStyle.self, override: options.style)
        let paint = DiffViewPaint(options.colors, around: around.written, in: theme.colors)
        let tag = around.tag("DiffView", options.tagKey)
        let shape = theme.shape(style.shape ?? .large)
        let edge = style.borderWidth ?? 0
        VStack(spacing: 0) {
            if let content {
                let look = look(content, style, paint, tag)
                if options.beforeTitle != nil || options.afterTitle != nil { titles(content, look) }
                rows(content, look)
            } else {
                PantrixSpinner(size: 24, color: paint.code.lineNumber).frame(
                    maxWidth: .infinity,
                    minHeight: Self.waiting
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .padding(edge)
        .background(paint.code.container ?? .clear)
        .clipShape(shape)
        .edge(paint.code.border, width: edge, in: shape)
        // The rows are the stop, and hand on what does not scroll them.
        .onKeyPress(phases: [.down, .repeat]) { press in
            guard pressed(press, tag) else { return .ignored }
            TakenKeys.take()
            return .handled
        }
        .accessibilityElement(children: .contain)
        .checkContrast("DiffView") { paint.pairs }
        .pantrixTestTag(tag)
    }

    /// The view sets its texts out by its own width, at the window's breakpoints: one in a pane of a wide window has
    /// the pane's room.
    private var isUnified: Bool {
        switch options.layout {
        case .sideBySide: false
        case .unified: true
        case .adaptive: window.breakpoints.widthClass(of: width ?? window.size.width) < .medium
        }
    }

    private func look(
        _ content: DiffContent,
        _ style: PantrixDiffViewStyle,
        _ paint: DiffViewPaint,
        _ tag: String?
    ) -> DiffLook {
        let theme = around.theme
        let type = CodeType(theme.typography.code, for: typeSize)
        let digits = String(repeating: "0", count: "\(content.lastNumber)".count)
        return DiffLook(
            style: style,
            paint: paint,
            type: type,
            iconSize: theme.iconSize(style.iconSize ?? .medium),
            tag: tag,
            digits: options.lineNumbers ? type.width(of: digits) : nil,
            sign: max(type.width(of: "−"), type.width(of: "+")),
            isUnified: isUnified,
            isSelectable: options.selectable,
            reading: reading
        )
    }

    private func rows(_ content: DiffContent, _ look: DiffLook) -> some View {
        let rows = content.lines.rows(context: options.context, opened: opened, isUnified: look.isUnified)
        let isLong = rows.count > manyLines
        let widest = options.softWrap ? 0 : widest(content, look)
        return ScrollViewReader { reader in
            DocumentScroll(isLong: isLong) {
                Color.clear.frame(height: look.style.verticalPadding ?? 0)
                ForEach(rows) { row in
                    DiffRowView(
                        row: row,
                        content: content,
                        look: look,
                        scroll: options.softWrap ? nil : scroll,
                        isShown: row.change != nil && row.change == state.shownChange,
                        open: { open(row, look.tag) }
                    )
                    .background { if !isLong, row.id == brought.first { BroughtIntoView { brought.removeFirst() } } }
                }
                Color.clear.frame(height: look.style.verticalPadding ?? 0)
            }
            .modifier(
                ScrolledByKeys(
                    row: look.type.lineHeight,
                    columns: options.softWrap ? nil : scroll,
                    ring: look.paint.code.ring,
                    isStop: !content.changes.isEmpty
                )
            )
            .onChange(of: brought) {
                guard isLong, !brought.isEmpty else { return }
                for row in brought { reader.scrollTo(row) }
                brought = []
            }
        }
        .onChange(of: content.changes, initial: true) { _, changes in
            if state.changes != changes {
                state.changes = changes
                opened = []
            }
            bringWanted(rows)
        }
        .onChange(of: state.wanted) { bringWanted(rows) }
        .onChange(of: options.context) { opened = [] }
        .onChange(of: state.shownChange) { _, shown in say(shown, of: content.changes.count) }
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { limit(widest, look, in: $0) }
        .onChange(of: widest) { limit(widest, look, in: width ?? 0) }
        .modifier(SidewaysWhere(isOn: !options.softWrap, scroll: scroll, bar: look.paint.code.lineNumber))
    }

    private func widest(_ content: DiffContent, _ look: DiffLook) -> CGFloat {
        look.type.widest(of: content.lines.lazy.flatMap { [$0.before, $0.after] }.map { (0, $0 ?? "") })
    }

    /// The code goes as far as brings the end of its widest line the side's room away from its column's right edge.
    private func limit(_ widest: CGFloat, _ look: DiffLook, in width: CGFloat) {
        let column = look.isUnified ? width : (width - (look.style.borderWidth ?? 0)) / 2
        let window = max(0, column - look.codeStart)
        scroll.limit(to: options.softWrap ? 0 : widest + look.side - window, window: window)
    }

    /// The two texts' names over their columns, or both in one with an arrow between them, and at the end how many
    /// lines the changes put in and took out, which a screen reader reads in the theme's words.
    private func titles(_ content: DiffContent, _ look: DiffLook) -> some View {
        let (theme, strings) = (around.theme, around.theme.strings)
        let added = content.changes.reduce(0) { $0 + $1.added }
        let removed = content.changes.reduce(0) { $0 + $1.removed }
        let isNone = content.changes.isEmpty
        let names =
            look.isUnified
            ? [[options.beforeTitle, options.afterTitle].compactMap(\.self).joined(separator: " → ")]
            : [options.beforeTitle ?? "", options.afterTitle ?? ""]
        return HStack(spacing: look.gap) {
            ForEach(names.indices, id: \.self) { place in
                PantrixText(names[place], style: theme.typography.label, color: look.paint.code.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixText(
                isNone ? strings.diffNoChanges : "+\(added) −\(removed)",
                style: theme.typography.footnote,
                color: look.paint.code.lineNumber
            )
            .layoutPriority(1)
            .accessibilityLabel(isNone ? strings.diffNoChanges : strings.diffSummary(added: added, removed: removed))
        }
        .padding(.horizontal, look.side)
        .padding(.vertical, look.style.verticalPadding)
        .overlay(alignment: .bottom) { look.paint.code.border.frame(height: look.style.borderWidth ?? 0) }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag("Header", "titles"))
    }

    // MARK: What happens

    private func open(_ row: DiffRow, _ tag: String?) {
        guard case .fold(let count) = row.kind else { return }
        around.track("DiffView", "expand", tag: tag, props: ["lines": "\(count)"])
        opened.insert(row.at)
    }

    /// Option and the down arrow show the change after the one shown, or the first; Option and the up arrow the one
    /// before, or the last.
    private func pressed(_ press: KeyPress, _ tag: String?) -> Bool {
        let isDown = press.key == .downArrow
        guard press.modifiers.contains(.option), isDown || press.key == .upArrow, let last = content?.changes.count,
            last > 0
        else { return false }
        let now = state.shownChange.flatMap { (0..<last).contains($0) ? $0 : nil }
        let next = now.map { isDown ? min($0 + 1, last - 1) : max($0 - 1, 0) } ?? (isDown ? 0 : last - 1)
        around.track("DiffView", "change", tag: tag, props: ["index": "\(next)"])
        state.scrollToChange(next)
        return true
    }

    /// Shows the change that is asked for once the texts are compared, and brings it into view: its last row first, so
    /// that of a change taller than the view the first is what is seen.
    private func bringWanted(_ rows: [DiffRow]) {
        guard let wanted = state.wanted else { return }
        state.wanted = nil
        let drawn = rows.filter { $0.change == wanted.change }
        guard let first = drawn.first, let last = drawn.last else { return }
        state.shownChange = wanted.change
        brought = first == last ? [first.id] : [last.id, first.id]
    }

    private func say(_ shown: Int?, of count: Int) {
        guard let shown, (0..<count).contains(shown) else { return }
        let strings = around.theme.strings
        announce(
            strings.listed(strings.diffChange, strings.itemPosition(shown + 1, count: count)),
            isUrgent: false
        )
    }
}
