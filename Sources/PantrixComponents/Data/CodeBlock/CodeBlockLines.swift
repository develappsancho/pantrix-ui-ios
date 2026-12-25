import PantrixFoundation
import SwiftUI

/// What every line of a code block is drawn with.
final class CodeLook {
    let style: PantrixCodeBlockStyle
    let paint: CodeBlockPaint
    let type: CodeType
    let iconSize: CGFloat
    let tag: String?
    /// The number of the first line.
    let first: Int
    /// How wide the widest line number is, or nil where the lines carry none.
    let digits: CGFloat?
    /// How wide the widest sign a mark puts before a number is, or nil where no mark has one.
    let signs: CGFloat?

    init(
        style: PantrixCodeBlockStyle,
        paint: CodeBlockPaint,
        type: CodeType,
        iconSize: CGFloat,
        tag: String?,
        first: Int,
        digits: CGFloat?,
        signs: CGFloat?
    ) {
        self.style = style
        self.paint = paint
        self.type = type
        self.iconSize = iconSize
        self.tag = tag
        self.first = first
        self.digits = digits
        self.signs = signs
    }

    init(
        _ lines: [PantrixCodeLine],
        numberedFrom number: Int?,
        first: Int,
        style: PantrixCodeBlockStyle,
        paint: CodeBlockPaint,
        type: CodeType,
        iconSize: CGFloat,
        tag: String?
    ) {
        self.style = style
        self.paint = paint
        self.type = type
        self.iconSize = iconSize
        self.tag = tag
        self.first = first
        digits = number.map { type.width(of: String(repeating: "0", count: "\($0 + lines.count - 1)".count)) }
        signs = Set(lines.compactMap(\.mark?.gutter)).map(type.width).max()
    }

    private var gap: CGFloat { style.gutterGap ?? 0 }
    var side: CGFloat { style.horizontalPadding ?? 0 }
    /// How far from the block's left side the code starts: past the side's room, the signs and the line numbers.
    var codeStart: CGFloat { side + (signs.map { $0 + gap } ?? 0) + (digits.map { $0 + gap } ?? 0) }

    /// What stands before a line's code: a mark's sign, and the line's number.
    @ViewBuilder
    func gutter(_ number: Int, _ mark: PantrixCodeMark?, _ ink: Color) -> some View {
        if let signs {
            LineSign(sign: mark?.gutter ?? "", width: signs, ink: ink, type: type, alignment: .leading)
                .padding(.trailing, gap)
        }
        if let digits {
            LineSign(sign: "\(number)", width: digits, ink: ink, type: type).padding(.trailing, gap)
        }
    }
}

/// The lines of a code block one under another, each with the message of its mark under it, laid out from the left as
/// code is written in every language.
struct CodeLines: View {
    let lines: [PantrixCodeLine]
    let look: CodeLook
    let isSelectable: Bool
    let softWrap: Bool
    /// The room over the first line.
    let over: CGFloat
    @State private var scroll = SidewaysScroll()
    @Environment(\.layoutDirection) private var reading

    var body: some View {
        let widest = softWrap ? 0 : look.type.widest(of: lines.lazy.map { (0, $0.text) })
        DocumentScroll(isLong: lines.count > manyLines) {
            Color.clear.frame(height: over)
            ForEach(lines.indices, id: \.self) { index in
                CodeRow(
                    line: lines[index],
                    number: look.first + index,
                    look: look,
                    isSelectable: isSelectable,
                    scroll: softWrap ? nil : scroll,
                    reading: reading
                )
            }
            Color.clear.frame(height: look.style.verticalPadding ?? 0)
        }
        .modifier(
            ScrolledByKeys(row: look.type.lineHeight, columns: softWrap ? nil : scroll, ring: look.paint.ring)
        )
        .frame(idealWidth: look.codeStart + widest + look.side, maxWidth: .infinity)
        .environment(\.layoutDirection, .leftToRight)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width in
            limit(widest, in: width)
        }
        .onChange(of: widest) { limit(widest, in: scroll.window + look.codeStart) }
        .scrollsSideways(scroll, bar: look.paint.lineNumber)
    }

    /// The code goes as far as brings the end of its widest line the side's room away from the block's right edge.
    private func limit(_ widest: CGFloat, in width: CGFloat) {
        let window = max(0, width - look.codeStart)
        scroll.limit(to: softWrap ? 0 : widest + look.side - window, window: window)
    }
}

/// One line of the code: its number, where the lines are numbered, and its words, which pass under the numbers when the
/// code is scrolled sideways. A line with a mark is drawn on the mark's band, with the mark's message under it.
private struct CodeRow: View {
    let line: PantrixCodeLine
    let number: Int
    let look: CodeLook
    let isSelectable: Bool
    /// What the lines are scrolled by, or nil where they go on under themselves.
    let scroll: SidewaysScroll?
    let reading: LayoutDirection
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let mark = line.mark
        let paint = mark.map { look.paint.on($0.tone.role(in: theme.colors)) } ?? look.paint
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                look.gutter(number, mark, paint.lineNumber)
                LineWords(
                    words: line.written(in: paint, look.type),
                    ink: paint.text,
                    type: look.type,
                    isSelectable: isSelectable,
                    scroll: scroll
                )
                .padding(.trailing, scroll == nil ? look.side : 0)
            }
            .padding(.leading, look.side)
            .padding(.vertical, look.style.linePadding ?? 0)
            .accessibilityElement(children: .combine)
            // What the mark says of the line where nothing on the screen says it, read with its words.
            .accessibilityValue(mark?.description ?? "")
            .pantrixTestTag(look.tag.map { "\($0).Line_\(number)" })
            if let mark, let message = mark.message {
                CodeNote(
                    mark: mark,
                    message: message,
                    place: NotePlace(
                        start: look.codeStart,
                        end: look.side,
                        room: look.style.verticalPadding ?? 0,
                        iconSize: look.iconSize
                    ),
                    reading: reading,
                    tag: look.tag.map { "\($0).Note_\(number)" }
                )
            }
        }
        .modifier(MarkBand(mark: mark, barWidth: look.style.barWidth ?? 0))
    }
}
