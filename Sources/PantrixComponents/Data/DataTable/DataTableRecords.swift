import PantrixFoundation
import SwiftUI

/// The list a narrow table becomes: what orders and chooses its records, and under that the records.
struct TableRecords<Row>: View {
    let table: TableContent<Row>
    let look: TableLook
    let acts: TableActs
    let options: TableOptions
    let state: PantrixDataTableState

    var body: some View {
        VStack(spacing: 0) {
            head
            if options.loading {
                loading
            } else if table.rows.isEmpty {
                NoRows(look: look, content: options.empty)
            } else {
                RowsScroll(isLong: table.isLong, keys: table.keys, state: state, look: look, columns: nil) {
                    ForEach(table.rows.indices, id: \.self) { index in
                        VStack(spacing: 0) {
                            table.heading(over: index, look, edge: 0)
                            TableRecord(table: table, row: table.at(index, options), look: look, acts: acts)
                        }
                        .id(table.keys[index])
                    }
                }
            }
        }
    }

    /// The box that chooses every record, and the names of the columns they can be ordered by. A column that is not in
    /// the list has no name here: a list is not ordered by what it does not show.
    @ViewBuilder
    private var head: some View {
        let sorting = acts.sort == nil ? [] : table.columns.filter { $0.sorts && $0.showInList }.map { HeaderWords($0) }
        if look.selects == .multiple || !sorting.isEmpty {
            HStack(spacing: 0) {
                if look.selects == .multiple {
                    SelectAllBox(look: look, acts: acts, selected: options.selected?.wrappedValue ?? [])
                }
                if sorting.isEmpty {
                    Spacer(minLength: 0)
                } else {
                    SortNames(headers: sorting, look: look, sort: options.sort?.wrappedValue ?? [], press: acts.sort)
                }
            }
            .frame(minHeight: look.headerMinHeight)
            .background(look.paint.header ?? .clear)
            .overlay(alignment: .bottom) { look.line }
        }
    }

    private var loading: some View {
        DocumentScroll(isLong: false) {
            ForEach(0..<options.loadingRows, id: \.self) { record in
                PantrixSkeletonText(lines: min(3, table.columns.count))
                    .padding(look.cellPadding)
                    .overlay(alignment: .top) { if record > 0 { look.rowLine } }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(look.theme.strings.loading)
        .pantrixTestTag(look.tag("State", "loading"))
        .frame(maxHeight: look.bodyHeight, alignment: .top)
    }
}

/// The names the records can be ordered by, side by side in a strip that scrolls where they do not fit. Towards an end
/// they go on past, the names fade out under a soft shade. The name of a column that comes into the order is brought
/// into view.
private struct SortNames: View {
    let headers: [HeaderWords]
    let look: TableLook
    let sort: [PantrixDataTableSort]
    let press: ((String) -> Void)?
    /// Whether the names go on past the strip's start, and past its end.
    @State private var goesOn = EndsPassed()
    /// The order a name was last brought into view for.
    @State private var answered: [PantrixDataTableSort]?
    @Environment(\.layoutDirection) private var direction

    /// How far from an end of the strip the names fade.
    private static let fading: CGFloat = 24

    private struct EndsPassed: Equatable {
        var start = false
        var end = false
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(headers, id: \.key) { header in
                        HeaderLabel(header: header, look: look, sort: sort, press: press, isInATable: false).id(
                            header.key
                        )
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .onScrollGeometryChange(for: EndsPassed.self) { scroll in
                let gone = scroll.contentOffset.x
                let left = scroll.contentSize.width - scroll.containerSize.width - gone
                return EndsPassed(start: gone > 0.5, end: left > 0.5)
            } action: { _, ends in
                goesOn = ends
            }
            .onChange(of: sort, initial: true) {
                let shown = sort.filter { sorted in headers.contains { $0.key == sorted.columnKey } }
                if let name = shown.nameToShow(before: answered) { reader.scrollTo(name) }
                answered = sort
            }
        }
        .mask {
            HStack(spacing: 0) {
                fade(goesOn.start, from: .leading)
                look.paint.headerInk
                fade(goesOn.end, from: .trailing)
            }
        }
        .overlay {
            HStack(spacing: 0) {
                shade(goesOn.start, from: .leading)
                Spacer(minLength: 0)
                shade(goesOn.end, from: .trailing)
            }
            .allowsHitTesting(false)
        }
    }

    private func fade(_ isOn: Bool, from edge: UnitPoint) -> some View {
        LinearGradient(
            colors: [isOn ? .clear : look.paint.headerInk, look.paint.headerInk],
            startPoint: edge,
            endPoint: edge == .leading ? .trailing : .leading
        )
        .frame(width: Self.fading)
    }

    private func shade(_ isOn: Bool, from edge: UnitPoint) -> some View {
        LinearGradient(
            colors: [look.paint.headerInk.opacity(isOn ? 0.16 : 0), look.paint.headerInk.opacity(0)],
            startPoint: edge,
            endPoint: edge == .leading ? .trailing : .leading
        )
        .frame(width: Self.fading / 2)
    }
}

/// The room between two values of a record.
private let lineGap: CGFloat = 4
/// How wide the frame round the chosen cell is.
let cellFrameWidth: CGFloat = 2

/// One record of the list: the box that chooses it, its values one under another with each column's name before its
/// own, and the button that opens it.
private struct TableRecord<Row>: View {
    let table: TableContent<Row>
    let row: RowAt
    let look: TableLook
    let acts: TableActs

    var body: some View {
        let paint = look.paint(of: row)
        let value = table.rows[row.index]
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                if look.selects != nil { SelectBox(row: row, look: look, select: acts.select) }
                values(value, paint)
                    .environment(\.pantrixContentColor, paint.slots)
                    .opacity(row.isFaint ? 0.5 : 1)
                    .padding(.leading, look.selects == nil ? look.cellPadding : 0)
                    .padding(.trailing, look.opens ? 0 : look.cellPadding)
                    .padding(.vertical, look.style.cellVerticalPadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if look.opens { RowExpander(row: row, look: look, ink: paint.quiet, toggle: acts.toggle) }
            }
            .frame(minHeight: look.rowMinHeight)
            .modifier(AsARow(row: row, look: look, paint: paint, said: said(value), press: press))
            if row.isOpen, let detail = table.detail {
                RowDetail(row: row, look: look, indent: look.selects == nil ? 0 : look.boxWidth) { detail(value) }
            }
        }
        .clipped()
        .animation(look.theme.motion.animation(look.theme.motion.normal), value: row.isOpen)
        .overlay(alignment: .top) { if row.isLined { look.rowLine } }
    }

    private var press: (() -> Void)? { acts.open.map { open in { open(row.index) } } }

    /// The columns the record has a line for: the ones in the list that no cell before them covers.
    private func lines(_ value: Row) -> [PantrixDataTableColumn<Row>] {
        let spans = table.spans(of: value)
        var covered: Set<Int> = []
        for (index, across) in spans { covered.formUnion((index + 1)..<(index + across)) }
        return table.columns.indices.filter { table.columns[$0].showInList && !covered.contains($0) }
            .map { table.columns[$0] }
    }

    @ViewBuilder
    private func values(_ value: Row, _ paint: TableRowPaint) -> some View {
        if let record = table.record {
            record(value).modifier(InAPressedRow(press: row.isEnabled ? press : nil, isWords: false))
        } else {
            VStack(spacing: lineGap) {
                ForEach(lines(value), id: \.key) { column in line(column, value, paint) }
            }
        }
    }

    /// One value of a record: the column's name, quieter and narrower, and what the row shows in that column. It is the
    /// cell of the table, and has its tag.
    private func line(_ column: PantrixDataTableColumn<Row>, _ value: Row, _ paint: TableRowPaint) -> some View {
        let isChosen = row.chosen == column.key
        return SharedWidth(share: 0.38, spacing: look.cellPadding) {
            PantrixText(column.header, style: look.theme.typography.footnote, color: paint.quiet, maxLines: 2)
            column.cell(value)
        }
        .modifier(InAPressedRow(press: row.isEnabled ? press : nil, isWords: column.words != nil))
        .overlay {
            if isChosen {
                // Above and under it is another line: the frame goes no further than the gap between the two.
                Rectangle().strokeBorder(look.paint.cellFrame, lineWidth: cellFrameWidth)
                    .padding(.horizontal, -look.cellPadding / 2)
                    .padding(.vertical, -lineGap)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .accessibilityHidden(press != nil && column.words != nil && !isChosen)
        .pantrixTestTag(look.tag("Cell", "\(row.key)/\(column.key)"))
    }

    /// What a screen reader is told of a record that is one button: each name with its value.
    private func said(_ value: Row) -> String {
        let words = lines(value).filter { $0.key != row.chosen }
            .flatMap { column in column.words.map { [column.header, $0(value)] } ?? [] }
        return words.filter { !$0.isEmpty }.joined(separator: look.theme.strings.listSeparator)
    }
}

/// Two views side by side, the first in a share of the width and the second in the rest.
private struct SharedWidth: Layout {
    let share: CGFloat
    let spacing: CGFloat

    private func widths(_ width: CGFloat) -> [CGFloat] {
        let room = max(0, width - spacing)
        return [room * share, room * (1 - share)]
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320
        let heights = zip(subviews, widths(width)).map {
            $0.sizeThatFits(ProposedViewSize(width: $1, height: nil)).height
        }
        return CGSize(width: width, height: heights.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        for (view, width) in zip(subviews, widths(bounds.width)) {
            view.place(
                at: CGPoint(x: x, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(width: width, height: nil)
            )
            x += width + spacing
        }
    }
}
