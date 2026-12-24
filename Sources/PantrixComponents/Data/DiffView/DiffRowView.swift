import PantrixFoundation
import SwiftUI

/// One row of a comparison: side by side the line of the text before and the line across from it, crossed where one
/// text alone has a line; in one column one side of it; or unchanged lines folded away.
struct DiffRowView: View {
    let row: DiffRow
    let content: DiffContent
    let look: DiffLook
    /// What the lines are scrolled sideways by, or nil where they go on under themselves.
    let scroll: SidewaysScroll?
    /// Whether the row is of the change shown, which has a bar down its start.
    let isShown: Bool
    let open: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        switch row.kind {
        case .fold(let count): fold(count)
        case .line(let side, _): lines(side)
        }
    }

    @ViewBuilder
    private func lines(_ side: DiffSide) -> some View {
        let before = DiffCell.before(row, content, look, theme.strings)
        let after = DiffCell.after(row, content, look, theme.strings)
        Group {
            if look.isUnified {
                if let cell = side == .before ? before : after {
                    DiffCellView(cell: cell, look: look, scroll: scroll).background(cell.paint?.fill ?? .clear)
                }
            } else {
                HStack(alignment: .top, spacing: look.style.borderWidth ?? 0) {
                    half(before, isHidden: false)
                    // An unchanged line says the same on both sides, and is read once.
                    half(after, isHidden: before != nil && after?.paint == nil)
                }
                .background { fills(before, after) }
            }
        }
        .overlay(alignment: .leading) { if isShown { look.paint.shown.frame(width: look.style.barWidth ?? 0) } }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag("Row", row.name))
    }

    @ViewBuilder
    private func half(_ cell: DiffCell?, isHidden: Bool) -> some View {
        if let cell {
            DiffCellView(cell: cell, look: look, scroll: scroll).accessibilityHidden(isHidden)
        } else {
            Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
        }
    }

    /// Each side's fill where it is a change's, thin lines across the room where it has no line, and the line between
    /// the two columns.
    private func fills(_ before: DiffCell?, _ after: DiffCell?) -> some View {
        let paint = look.paint
        let middle = look.style.borderWidth ?? 0
        return Canvas { canvas, size in
            let first = max(0, (size.width - middle) / 2)
            let sides = [
                (before, CGRect(x: 0, y: 0, width: first, height: size.height)),
                (after, CGRect(x: first + middle, y: 0, width: first, height: size.height))
            ]
            for (cell, room) in sides {
                if let fill = cell?.paint?.fill { canvas.fill(Path(room), with: .color(fill)) }
                guard cell == nil else { continue }
                var crossed = canvas
                crossed.clip(to: Path(room))
                for x in stride(from: room.minX - size.height, to: room.maxX, by: 6) {
                    let line = Path { path in
                        path.move(to: CGPoint(x: x, y: size.height))
                        path.addLine(to: CGPoint(x: x + size.height, y: 0))
                    }
                    crossed.stroke(line, with: .color(paint.gap), lineWidth: hairline)
                }
            }
            let line = CGRect(x: first, y: 0, width: middle, height: size.height)
            canvas.fill(Path(line), with: .color(paint.code.border))
        }
        .allowsHitTesting(false)
    }

    /// Unchanged lines folded away: an icon and how many they are, in the app's words, on a step of fill from the
    /// view's.
    private func fold(_ count: Int) -> some View {
        let (style, paint) = (look.style, look.paint)
        return Button(action: open) {
            HStack(spacing: look.gap) {
                PantrixIcon(.moreHorizontal, size: look.iconSize, tint: paint.foldContent)
                PantrixText(
                    theme.strings.diffUnchangedLines(count),
                    style: theme.typography.footnote,
                    color: paint.foldContent
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, look.side)
            .padding(.vertical, (style.linePadding ?? 0) + 2)
            .frame(minHeight: theme.platform.minTouchTarget)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background(paint.fold)
                    .overlay { PressCover(state: state, ink: paint.foldContent, shape: .rectangle) }
                    .focusRing(
                        state.isFocused,
                        shape: .rectangle,
                        color: paint.code.ring,
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
                    .contentShape(.rect)
            }
        )
        // The row's words are the app's own, and are laid out as they are.
        .environment(\.layoutDirection, look.reading)
        .pantrixTestTag(look.tag("Fold", row.name))
    }
}

/// One column's part of a row: a side of a line, its numbers, its sign, and how it is painted.
struct DiffCell {
    let text: String
    let tokens: [PantrixCodeToken]
    let marks: [Range<Int>]
    /// The numbers the part carries: one side by side, the two texts' in one column, nil where a text has no such line.
    let numbers: [Int?]
    let sign: String
    /// The side of a change it is painted as, or nil for an unchanged line, drawn as code is.
    let paint: DiffSidePaint?
    /// What a screen reader is told of it beside its words.
    let said: String?
    let mark: PantrixCodeMark?
    /// What names the mark among the view's parts.
    let noteName: String

    @MainActor
    static func before(_ row: DiffRow, _ content: DiffContent, _ look: DiffLook, _ strings: PantrixStrings)
        -> DiffCell?
    {
        let line = content.lines[row.at]
        guard let text = line.before else { return nil }
        let isChange = line.kind != .unchanged
        return DiffCell(
            text: text,
            tokens: content.before[row.at],
            marks: line.beforeMarks,
            numbers: look.isUnified ? [line.beforeNumber, nil] : [line.beforeNumber],
            sign: isChange ? "−" : "",
            paint: isChange ? look.paint.removed : nil,
            said: isChange ? strings.diffRemoved(line.beforeNumber ?? 0) : nil,
            mark: line.beforeMark,
            noteName: "\(row.at)_before"
        )
    }

    /// The part the text after has. In one column an unchanged line carries both numbers, and its mark of the text
    /// after, or of the text before where it has no other.
    @MainActor
    static func after(_ row: DiffRow, _ content: DiffContent, _ look: DiffLook, _ strings: PantrixStrings)
        -> DiffCell?
    {
        let line = content.lines[row.at]
        guard let text = line.after else { return nil }
        let isChange = line.kind != .unchanged
        let isMarkedBefore = look.isUnified && !isChange && line.afterMark == nil && line.beforeMark != nil
        return DiffCell(
            text: text,
            tokens: content.after[row.at],
            marks: line.afterMarks,
            numbers: look.isUnified ? [isChange ? nil : line.beforeNumber, line.afterNumber] : [line.afterNumber],
            sign: isChange ? "+" : "",
            paint: isChange ? look.paint.added : nil,
            said: isChange ? strings.diffAdded(line.afterNumber ?? 0) : nil,
            mark: isMarkedBefore ? line.beforeMark : line.afterMark,
            noteName: "\(row.at)_\(isMarkedBefore ? "before" : "after")"
        )
    }

    /// The part's words as they are drawn: an unchanged line's tokens as a code block colours them, and a change's
    /// words in the colour of its side, its changed words on the side's stronger fill.
    func written(in code: CodeBlockPaint, _ type: CodeType) -> AttributedString {
        guard let paint else { return PantrixCodeLine(text, tokens: tokens).written(in: code, type) }
        let letters = text as NSString
        var written = AttributedString()
        var at = 0
        func add(_ end: Int, isMarked: Bool) {
            guard end > at else { return }
            let words = letters.substring(with: NSRange(location: at, length: end - at))
            var run = AttributedString(CodeType.shown(words))
            if isMarked { run.swiftUI.backgroundColor = paint.word }
            written += run
            at = end
        }
        for mark in marks {
            add(min(mark.lowerBound, letters.length), isMarked: false)
            add(min(mark.upperBound, letters.length), isMarked: true)
        }
        add(letters.length, isMarked: false)
        return written
    }
}

/// A column's part of a row as it is drawn. A screen reader reads it as one thing, its words with which side of a
/// change it is and what its mark tells it.
private struct DiffCellView: View {
    let cell: DiffCell
    let look: DiffLook
    let scroll: SidewaysScroll?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let mark = cell.mark
        // An unchanged line is drawn on the mark's band. A change keeps its side's fill.
        let band = cell.paint == nil ? mark?.tone.role(in: theme.colors) : nil
        let code = band.map(look.paint.code.on) ?? look.paint.code
        let quiet = cell.paint?.content ?? code.lineNumber
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                if let digits = look.digits {
                    ForEach(cell.numbers.indices, id: \.self) { place in
                        let number = cell.numbers[place].map { "\($0)" } ?? ""
                        LineSign(sign: number, width: digits, ink: quiet, type: look.type)
                            .padding(.trailing, look.gap)
                    }
                }
                LineSign(sign: cell.sign, width: look.sign, ink: quiet, type: look.type, alignment: .leading)
                    .padding(.trailing, look.gap)
                LineWords(
                    words: cell.written(in: code, look.type),
                    ink: cell.paint?.content ?? code.text,
                    type: look.type,
                    isSelectable: look.isSelectable,
                    scroll: scroll
                )
                .padding(.trailing, scroll == nil ? look.side : 0)
            }
            .padding(.leading, look.side)
            .padding(.vertical, look.style.linePadding ?? 0)
            .accessibilityElement(children: .combine)
            .accessibilityValue(theme.strings.listed(cell.said, mark?.description))
            if let mark, let message = mark.message { note(mark, message) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(MarkBand(mark: mark, barWidth: look.style.barWidth ?? 0, hasBand: band != nil))
    }

    /// In one column the message starts where the code does. Side by side, where a column is half the view, it starts
    /// at the column's side and what said so stands under it.
    private func note(_ mark: PantrixCodeMark, _ message: String) -> some View {
        CodeNote(
            mark: mark,
            message: message,
            place: NotePlace(
                start: look.isUnified ? look.codeStart : look.side,
                end: look.side,
                room: look.style.verticalPadding ?? 0,
                iconSize: look.iconSize,
                isStacked: !look.isUnified
            ),
            reading: look.reading,
            tag: look.tag("Note", cell.noteName)
        ) {
            if !mark.actions.isEmpty {
                NoteActions(actions: mark.actions, role: mark.tone.role(in: theme.colors)) { place in
                    look.tag("NoteAction", "\(cell.noteName)_\(place)")
                }
            }
        }
    }
}
