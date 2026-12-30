import PantrixFoundation
import SwiftUI

/// A table at one width: where each of its columns stands, and how far they are scrolled.
struct TableFrame {
    let look: TableLook
    let geometry: TableGeometry
    let scroll: SidewaysScroll
    let start: [PlacedColumn]
    let middle: [PlacedColumn]
    let end: [PlacedColumn]

    init(_ look: TableLook, _ geometry: TableGeometry, _ scroll: SidewaysScroll, spans: [Int: Int] = [:]) {
        self.look = look
        self.geometry = geometry
        self.scroll = scroll
        start = geometry.columns(in: .start).spanned(spans)
        middle = geometry.columns(in: .middle).spanned(spans)
        end = geometry.columns(in: .end).spanned(spans)
    }
}

/// The table proper: its header, and under it the rows, the blocks of rows on their way, or what stands for none.
struct TableColumns<Row>: View {
    let table: TableContent<Row>
    let look: TableLook
    let acts: TableActs
    let options: TableOptions
    let state: PantrixDataTableState
    let geometry: TableGeometry
    @Environment(\.layoutDirection) private var direction
    /// How tall a block is that stands for a value still to come.
    private static var block: CGFloat { 12 }

    var body: some View {
        let frame = TableFrame(look, geometry, state.scroll)
        VStack(spacing: 0) {
            TableHeader(columns: table.columns, frame: frame, acts: acts, options: options, state: state)
            if options.loading {
                loading(frame)
            } else if table.rows.isEmpty {
                NoRows(look: look, content: options.empty)
            } else {
                RowsScroll(isLong: table.isLong, keys: table.keys, state: state, look: look, columns: state.scroll) {
                    ForEach(table.rows.indices, id: \.self) { index in
                        VStack(spacing: 0) {
                            table.heading(over: index, look, edge: look.edge)
                            TableBodyRow(
                                table: table,
                                row: table.at(index, options),
                                frame: TableFrame(
                                    look,
                                    geometry,
                                    state.scroll,
                                    spans: table.spans(of: table.rows[index])
                                ),
                                acts: acts
                            )
                        }
                        .id(table.keys[index])
                    }
                }
            }
        }
        .scrollsSideways(state.scroll, bar: look.paint.ink, direction: direction)
        .onChange(of: geometry, initial: true) { state.shows(geometry, keys: table.columns.map(\.key)) }
    }

    /// Blocks where the values will be, in the table's columns, so that the page does not jump when they come. They
    /// keep to the height the table is given, as the rows do, and say once, together, that the table is loading.
    private func loading(_ frame: TableFrame) -> some View {
        DocumentScroll(isLong: false) {
            ForEach(0..<options.loadingRows, id: \.self) { row in
                TableRow(frame: frame, minHeight: look.rowMinHeight) { _ in
                    Color.clear.frame(width: look.boxWidth, height: 0)
                } cell: { placed in
                    let share = 0.45 + 0.15 * CGFloat((row + placed.index) % 4)
                    PantrixSkeleton()
                        .frame(width: max(0, placed.width - look.cellPadding * 2) * share, height: Self.block)
                        .padding(.horizontal, look.cellPadding)
                        .frame(width: placed.width, alignment: table.columns[placed.index].alignment.inACell)
                }
                .overlay(alignment: .top) { if row > 0 { look.rowLine } }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(look.theme.strings.loading)
        .pantrixTestTag(look.tag("State", "loading"))
        .frame(maxHeight: look.bodyHeight, alignment: .top)
    }
}

/// One row of a table, or its header: the boxes, the columns that stay at the start, the ones that scroll in a window
/// of their own, the ones that stay at the end, and the box after them.
struct TableRow<Box: View, Cell: View>: View {
    let frame: TableFrame
    let minHeight: CGFloat
    /// The place of the column whose cell in the row is the chosen one.
    var chosen: Int?
    /// What stands in a box, by its place: the ones before the first column first.
    @ViewBuilder let box: (Int) -> Box
    @ViewBuilder let cell: (PlacedColumn) -> Cell
    /// The column, of those that scroll, whose cell has the keyboard's focus in it.
    @FocusState private var held: Int?

    var body: some View {
        let look = frame.look
        HStack(spacing: 0) {
            Color.clear.frame(width: max(0, look.edge), height: 0)
            ForEach(0..<look.startBoxes, id: \.self) { box($0) }
            ForEach(frame.start, id: \.index) { cell($0) }
            SlidingCells(scroll: frame.scroll, width: frame.geometry.middleViewport) {
                HStack(spacing: 0) { ForEach(frame.middle, id: \.index) { cell($0).focused($held, equals: $0.index) } }
            }
            ForEach(frame.end, id: \.index) { cell($0) }
            ForEach(0..<look.endBoxes, id: \.self) { box(look.startBoxes + $0) }
            Color.clear.frame(width: max(0, look.edge), height: 0)
        }
        .frame(width: frame.geometry.viewport, alignment: .leading)
        .frame(minHeight: minHeight)
        .overlay { TableLines(frame: frame, chosen: chosen) }
        .onChange(of: held) {
            // What the focus comes to under a pinned column, or past the window's end, is scrolled to.
            guard let column = frame.middle.first(where: { $0.index == held }) else { return }
            frame.scroll.reveal(column.x...(column.x + column.width), animated: !look.theme.motion.reduceMotion)
        }
    }
}

/// The columns that scroll, seen through a window as wide as what the pinned ones leave.
private struct SlidingCells<Cells: View>: View {
    let scroll: SidewaysScroll
    let width: CGFloat
    @ViewBuilder let cells: Cells
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        // Read here and nowhere else: scrolling places the cells again and builds none.
        let gone = direction == .rightToLeft ? scroll.offset : -scroll.offset
        cells
            .fixedSize(horizontal: true, vertical: false)
            .offset(x: gone)
            .frame(width: width, alignment: .leading)
            .clipped()
    }
}

/// The lines down a row, and the frame round its chosen cell. They are only seen.
private struct TableLines: View {
    let frame: TableFrame
    let chosen: Int?
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        let (look, geometry) = (frame.look, frame.geometry)
        let isGrid = look.variant == .grid
        if chosen != nil || isGrid || geometry.scrollRange > 0 {
            let gone = frame.scroll.offset
            let isFromTheRight = direction == .rightToLeft
            Canvas { canvas, size in
                /// A box of the row as it is read, on the side it stands at.
                func box(_ x: CGFloat, _ width: CGFloat) -> CGRect {
                    let left = isFromTheRight ? size.width - x - width : x
                    return CGRect(x: left, y: 0, width: width, height: size.height)
                }
                let line = look.lineWidth
                var lines = geometry.linesDown(isGrid: isGrid, gone: gone)
                let window = geometry.startWidth...(geometry.viewport - geometry.endWidth)
                if isGrid {
                    // The last column's line is the edge of what stands after it, unless the columns end short of it.
                    let isShort = geometry.middleWidth < geometry.middleViewport
                    for column in isShort ? frame.middle[...] : frame.middle.dropLast() {
                        let x = geometry.startWidth + column.x + column.width - gone
                        if window.contains(x) { lines.append(x) }
                    }
                }
                for x in lines { canvas.fill(Path(box(x - line, line)), with: .color(look.paint.divider)) }
                guard let chosen else { return }
                var room = canvas
                var x: CGFloat?
                var width: CGFloat = 0
                if let column = frame.start.first(where: { $0.index == chosen }) {
                    (x, width) = (column.x, column.width)
                } else if let column = frame.end.first(where: { $0.index == chosen }) {
                    (x, width) = (geometry.viewport - geometry.endWidth + column.x, column.width)
                } else if let column = frame.middle.first(where: { $0.index == chosen }) {
                    (x, width) = (geometry.startWidth + column.x - gone, column.width)
                    room.clip(to: Path(box(window.lowerBound, geometry.middleViewport)))
                }
                if let x {
                    room.stroke(
                        Path(box(x, width).insetBy(dx: 1, dy: 1)),
                        with: .color(look.paint.cellFrame),
                        lineWidth: cellFrameWidth
                    )
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

/// One row of a table and, under it, what the row opens.
private struct TableBodyRow<Row>: View {
    let table: TableContent<Row>
    let row: RowAt
    let frame: TableFrame
    let acts: TableActs

    var body: some View {
        let look = frame.look
        let paint = look.paint(of: row)
        let value = table.rows[row.index]
        VStack(spacing: 0) {
            TableRow(
                frame: frame,
                minHeight: look.rowMinHeight,
                chosen: row.chosen.flatMap { key in table.columns.firstIndex { $0.key == key } }
            ) { place in
                if place == 0, look.selects != nil {
                    SelectBox(row: row, look: look, select: acts.select)
                } else {
                    RowExpander(row: row, look: look, ink: paint.quiet, toggle: acts.toggle)
                }
            } cell: { placed in
                TableCell(column: table.columns[placed.index], value: value, row: row, look: look, press: press)
                    .environment(\.pantrixContentColor, paint.slots)
                    .frame(width: placed.width, alignment: table.columns[placed.index].alignment.inACell)
            }
            .modifier(AsARow(row: row, look: look, paint: paint, said: said(value), press: press))
            if row.isOpen, let detail = table.detail {
                RowDetail(row: row, look: look, indent: look.edge + look.boxWidth * CGFloat(look.startBoxes)) {
                    detail(value)
                }
            }
        }
        .clipped()
        .animation(look.theme.motion.animation(look.theme.motion.normal), value: row.isOpen)
        .overlay(alignment: .top) { if row.isLined { look.rowLine } }
    }

    private var press: (() -> Void)? { acts.open.map { open in { open(row.index) } } }

    /// What a screen reader is told of a row that is one button: its texts, but for the chosen cell's, which is read by
    /// itself.
    private func said(_ value: Row) -> String {
        let words = table.columns.filter { $0.key != row.chosen }.compactMap { $0.words?(value) }
        return words.filter { !$0.isEmpty }.joined(separator: frame.look.theme.strings.listSeparator)
    }
}

/// What a row shows in one column, with the cell's room around it. A screen reader reads it as one thing, unless the
/// row is one button, which reads its texts.
private struct TableCell<Row>: View {
    let column: PantrixDataTableColumn<Row>
    let value: Row
    let row: RowAt
    let look: TableLook
    let press: (() -> Void)?

    var body: some View {
        let isChosen = row.chosen == column.key
        let isReadByTheRow = press != nil && column.words != nil && !isChosen
        column.cell(value)
            .opacity(row.isFaint ? 0.5 : 1)
            .padding(.horizontal, look.cellPadding)
            .padding(.vertical, look.style.cellVerticalPadding)
            .frame(maxWidth: .infinity, alignment: column.alignment.inACell)
            .modifier(InAPressedRow(press: row.isEnabled ? press : nil, isWords: column.words != nil))
            .accessibilityElement(children: .combine)
            // Heard after the cell's own words, "3, Letters": SwiftUI has no way to tell a cell's row and column.
            .accessibilityCustomContent(
                AccessibilityCustomContentKey(
                    Text(column.header),  // lint:allow BareText: It is heard and not drawn.
                    id: "column"
                ),
                column.header.isEmpty ? nil : Text(verbatim: ""),  // lint:allow BareText: The header alone is heard.
                importance: .high
            )
            .accessibilityAddTraits(isChosen ? .isSelected : [])
            .accessibilityHidden(isReadByTheRow)
            .pantrixTestTag(look.tag("Cell", "\(row.key)/\(column.key)"))
    }
}

/// Lets a press on what a row shows through to the row. What the caller draws in a cell keeps its own presses: the rest
/// of the cell presses the row.
struct InAPressedRow: ViewModifier {
    let press: (() -> Void)?
    let isWords: Bool

    func body(content: Content) -> some View {
        if let press {
            if isWords {
                content.allowsHitTesting(false)
            } else {
                content.contentShape(.rect).onTapGesture(perform: press)
            }
        } else {
            content
        }
    }
}
