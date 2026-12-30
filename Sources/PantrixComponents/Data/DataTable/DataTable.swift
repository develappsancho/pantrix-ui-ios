import PantrixFoundation
import SwiftUI

/// Rows of records in columns: a header that orders them, boxes that choose them, rows that open, columns that stay in
/// place while the others scroll, and a list of records where there is no room for a table.
///
///     @State private var sort = [PantrixDataTableSort("total", descending: true)]
///     @State private var chosen: Set<String> = []
///
///     PantrixDataTable(
///         rows: orders.sorted(by: sort.comparator(columns)),
///         columns: columns,
///         rowKey: { $0.id },
///         sort: $sort,
///         selected: $chosen,
///         tagKey: "orders"
///     )
///
/// The rows are the caller's: the table shows them in the order they are given and changes nothing by itself. A press
/// on a header asks its `sort` binding for an order, a box its `selected` for a choice, a chevron its `expanded` for a
/// row to be opened. The rows given are the page: the box in the header chooses those, and keeps what was chosen on
/// others.
///
/// Where the columns do not fit at their least widths the table scrolls sideways, and one pinned to an edge stays
/// there. The table is as tall as its rows, and scrolls them in the height it is given, under a header that stays; one
/// of more than a hundred rows is no taller than the window and builds the rows on the screen alone. A style with
/// `fillsHeight` has a table of a few rows take all of the height it is given, its footer at the foot. A table of
/// `PantrixDataTableLayout.auto` narrower than the style's `compactWidth` is a list of records: each row a block, a
/// column's name before each of its values, and the names of the columns that sort in a strip over them.
///
/// Rows that fall into groups, by a state, a day or a level, have a heading over each: `rowGroup` says which
/// `PantrixDataTableGroup` a row is in, and the heading stands over the first of the rows that follow one another in
/// it, across the columns. The rows are the caller's to put in order, their groups together first. A heading is no row:
/// it is not chosen, pressed or counted.
///
/// With a keyboard attached the rows are a stop of their own while there is something to scroll: the arrows scroll them
/// by a row and the columns by a step, Page Up and Page Down by what is in view, and Home and End go to the first row
/// and to the last. A cell the focus comes to out of sight is scrolled to.
public struct PantrixDataTable<Row>: View {
    private let table: TableContent<Row>
    private let options: TableOptions
    private var around = Surroundings()
    @State private var own = PantrixDataTableState()
    /// How wide the table was last drawn.
    @State private var width: CGFloat?
    /// How wide what the columns that fit their content hold is, by their keys.
    @State private var fitted: [String: CGFloat] = [:]
    @Environment(\.pantrixWindow) private var window
    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameters:
    ///   - rows: The rows, in the order they are shown.
    ///   - columns: The columns, in the order they are shown. No two of them have one key.
    ///   - rowKey: What tells a row from the others: what `selected` and `expanded` hold, and the row's automation key.
    ///     Rows that are chosen or opened need one. Without it a row is known by its place.
    ///   - rowLabel: What a screen reader calls a row by: `Select Ada Lovelace`.
    ///   - rowEnabled: Whether a row can be chosen and pressed. One that cannot is drawn fainter.
    ///   - rowTone: What a row means: it lies on the soft fill of the tone's role.
    ///   - sort: The order the rows are in, which a press on a header changes: smallest first, then largest first, then
    ///     none. Nil leaves the headers as names.
    ///   - multiSort: Whether a press adds its column to the order, in place of ordering by that column alone.
    ///   - selected: The keys of the rows that are chosen. Nil leaves the table without boxes.
    ///   - selection: Whether many rows are chosen or one.
    ///   - expanded: The keys of the rows that are open. Nil leaves the rows without chevrons.
    ///   - expansion: Whether many rows are open at a time or one.
    ///   - loading: Whether the rows are still on their way: blocks stand in their place.
    ///   - loadingRows: How many rows of blocks stand there.
    ///   - variant: How much is drawn around the rows.
    ///   - striped: Whether every other row is laid on a faint fill.
    ///   - layout: Whether this is a table, a list, or whichever its width has room for.
    ///   - headerTextStyle: What the columns' names are written in: the theme's `label`, a little heavier, unless
    ///     given.
    ///   - state: How far the columns are scrolled and the widths they were dragged to, and what brings a row into
    ///     view.
    ///   - style: This table's own changes to the theme's `PantrixDataTableStyle`.
    ///   - colors: The table's own colours, in place of the theme's.
    ///   - selectedCell: The one cell that is chosen: it has a frame round it, and a screen reader is told so.
    ///   - rowQuiet: Whether a row is drawn fainter and still chosen and pressed as the others are.
    ///   - rowFill: The fill a row lies on, or nil for the table's own.
    ///   - sortedHeaderTextStyle: What the name of a column the rows are in the order of is written in, over
    ///     `headerTextStyle`.
    ///   - rowAccent: What the mark at a row's start edge means, or nil for a row without one. A screen reader is told
    ///     nothing of it: what it means stands in the row as words too.
    ///   - rowGroup: The group a row is in, or nil for a row in none: each run of rows in one group has the group's
    ///     heading over it. Rows in no group stand under no heading of their own, and go first, or they are read as the
    ///     last group's.
    ///   - tagKey: The table's automation key: it is `DataTable_<tagKey>`, and in it a header is `Header_<column>`, a
    ///     row `Row_<row>`, a cell `Cell_<row>/<column>`, a row's box `Select_<row>`, its chevron `Toggle_<row>`,
    ///     what it opens `Detail_<row>` and a group's heading `Group_<group>`.
    ///   - onRowClick: Runs with a row that was pressed. It makes every row a button.
    ///   - rowDetail: What an open row shows under itself, as wide as the table.
    ///   - empty: What a table without rows shows in their place: the theme's words for it unless given.
    ///   - toolbar: What stands over the header inside the table's edge: a title, a search field.
    ///   - footer: What stands under the rows inside the table's edge: a `PantrixPagination`, a count.
    ///   - listContent: What a record of the list shows, in place of its columns' names and values.
    ///   - groupHeader: What a group's heading shows, in place of its name and count: it is given the group and the
    ///     rows under the heading, and is read as a heading as they are.
    public init<Empty: View, Toolbar: View, Footer: View>(
        rows: [Row],
        columns: [PantrixDataTableColumn<Row>],
        rowKey: ((Row) -> String)? = nil,
        rowLabel: ((Row) -> String)? = nil,
        rowEnabled: ((Row) -> Bool)? = nil,
        rowTone: ((Row) -> PantrixDataTableTone?)? = nil,
        sort: Binding<[PantrixDataTableSort]>? = nil,
        multiSort: Bool = false,
        selected: Binding<Set<String>>? = nil,
        selection: PantrixDataTableSelection = .multiple,
        expanded: Binding<Set<String>>? = nil,
        expansion: PantrixDataTableExpansion = .multiple,
        loading: Bool = false,
        loadingRows: Int = 5,
        variant: PantrixDataTableVariant = .plain,
        striped: Bool = false,
        layout: PantrixDataTableLayout = .auto,
        headerTextStyle: PantrixTextStyle? = nil,
        state: PantrixDataTableState? = nil,
        style: PantrixDataTableStyle? = nil,
        colors: PantrixDataTableColors? = nil,
        selectedCell: PantrixDataTableCell? = nil,
        rowQuiet: ((Row) -> Bool)? = nil,
        rowFill: ((Row) -> Color?)? = nil,
        sortedHeaderTextStyle: PantrixTextStyle? = nil,
        rowAccent: ((Row) -> PantrixDataTableTone?)? = nil,
        rowGroup: ((Row) -> PantrixDataTableGroup?)? = nil,
        tagKey: String? = nil,
        onRowClick: ((Row) -> Void)? = nil,
        @PantrixSlotBuilder rowDetail: @escaping (Row) -> AnyView? = noSlot,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() },
        @ViewBuilder toolbar: @escaping () -> Toolbar = { EmptyView() },
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @PantrixSlotBuilder listContent: @escaping (Row) -> AnyView? = noSlot,
        @PantrixSlotBuilder groupHeader: @escaping (_ group: PantrixDataTableGroup, _ rows: [Row]) -> AnyView? = noSlot
    ) {
        precondition(Set(columns.map(\.key)).count == columns.count, "No two columns of a table have one key.")
        precondition(
            rowKey != nil || selected == nil && expanded == nil,
            "Rows that are chosen or opened are told apart by their keys: give the table a rowKey."
        )
        let groups = GroupRun.runs(of: rows, in: rowGroup)
        table = TableContent(
            rows: rows,
            keys: rowKey.map { rows.map($0) } ?? rows.indices.map(String.init),
            columns: columns,
            label: rowLabel,
            enabled: rowEnabled,
            tone: rowTone,
            quiet: rowQuiet,
            fill: rowFill,
            accent: rowAccent,
            press: onRowClick,
            detail: rows.first.flatMap(rowDetail) == nil ? nil : rowDetail,
            record: rows.first.flatMap(listContent) == nil ? nil : listContent,
            groups: groups,
            groupHeader: groups.values.first.flatMap { groupHeader($0.group, $0.rows) } == nil ? nil : groupHeader
        )
        options = TableOptions(
            sort: sort,
            multiSort: multiSort,
            selected: selected,
            selection: selection,
            expanded: expanded,
            expansion: expansion,
            loading: loading,
            loadingRows: loadingRows,
            variant: variant,
            striped: striped,
            layout: layout,
            headerTextStyle: headerTextStyle,
            sortedHeaderTextStyle: sortedHeaderTextStyle,
            state: state,
            style: style,
            colors: colors,
            selectedCell: selectedCell,
            tagKey: tagKey,
            empty: slot(empty),
            toolbar: slot(toolbar),
            footer: slot(footer)
        )
    }

    public var body: some View {
        let look = look
        let state = options.state ?? own
        let edge = look.isEdged ? look.lineWidth : 0
        let whole = width ?? window.size.width
        let shape = look.isEdged ? look.theme.shape(look.style.shape ?? .large) : .rectangle
        VStack(alignment: .leading, spacing: 0) {
            if let toolbar = options.toolbar { inPlace(toolbar(), "toolbar", look, lineOnTop: false) }
            if isList(whole, look) {
                TableRecords(table: table, look: look, acts: acts(look), options: options, state: state)
            } else {
                TableColumns(
                    table: table,
                    look: look,
                    acts: acts(look),
                    options: options,
                    state: state,
                    geometry: geometry(look, whole - edge * 2, state)
                )
                .background { TableFit(table: table, look: look, fitted: $fitted) }
            }
            if let footer = options.footer { inPlace(footer(), "footer", look, lineOnTop: true) }
        }
        .padding(edge)
        .background(look.paint.container ?? .clear)
        .clipShape(shape)
        .edge(look.isEdged ? look.paint.divider : nil, width: edge, in: shape)
        // As wide as its room and no wider: until that is known the columns are laid out for the window, which is more
        // than the room beside a notch, and a table as wide as they are would never hear of less.
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .accessibilityElement(children: .contain)
        .checkContrast("DataTable") { [isGrouped = !table.groups.isEmpty] in look.paint.pairs(isGrouped: isGrouped) }
        .pantrixTestTag(look.tag)
    }

    private var look: TableLook {
        let theme = around.theme
        var headerType = options.headerTextStyle ?? theme.typography.label
        if options.headerTextStyle == nil { headerType.weight = .semibold }
        return TableLook(
            style: theme.style(PantrixDataTableStyle.self, override: options.style),
            paint: DataTablePaint(options.colors, around: around.written, in: theme.colors),
            theme: theme,
            variant: options.variant,
            isStriped: options.striped,
            selects: options.selected == nil ? nil : options.selection,
            opens: options.expanded != nil && table.detail != nil,
            headerType: headerType,
            sortedHeaderType: headerType.merged(with: options.sortedHeaderTextStyle),
            tag: around.tag("DataTable", options.tagKey)
        )
    }

    private func isList(_ width: CGFloat, _ look: TableLook) -> Bool {
        switch options.layout {
        case .auto: width < look.style.compactWidth ?? 0
        case .table: false
        case .list: true
        }
    }

    private func geometry(_ look: TableLook, _ width: CGFloat, _ state: PantrixDataTableState) -> TableGeometry {
        let asks = table.columns.map { column in
            let fits = column.fitsContent ? max(column.minWidth ?? 0, fits(column, look)) : nil
            return ColumnAsk(
                key: column.key,
                fixed: state.columnWidths[column.key] ?? fits ?? column.width,
                min: column.minWidth ?? look.style.columnMinWidth ?? 0,
                weight: column.weight,
                pin: column.pin
            )
        }
        return TableGeometry(
            asks,
            viewport: max(0, width),
            controls: look.boxWidth * CGFloat(look.startBoxes),
            endControls: look.boxWidth * CGFloat(look.endBoxes),
            edge: look.edge
        )
    }

    /// How wide what a column that fits its content holds is: worked out at once where that is plain text, and measured
    /// where the cells are the caller's own.
    private func fits(_ column: PantrixDataTableColumn<Row>, _ look: TableLook) -> CGFloat {
        var widest = headerWidth(column, look)
        if let words = column.words {
            let type = CodeType(look.theme.typography.label, for: typeSize)
            for row in table.rows where (column.span?(row) ?? 1) <= 1 {
                widest = max(widest, type.width(of: words(row)))
            }
        } else {
            widest = max(widest, fitted[column.key] ?? 0)
        }
        return widest + (look.style.cellPadding ?? 0) * 2
    }

    /// How wide a column's header is, whether the rows are in its order or not: in either of its types, the wider of
    /// which is not the same in every design, with the arrow, and after that the last place in the order where several
    /// columns can make it. So a column keeps its width as the order changes, and its name is never cut.
    private func headerWidth(_ column: PantrixDataTableColumn<Row>, _ look: TableLook) -> CGFloat {
        let types = look.theme.typography
        let names = [look.headerType, look.sortedHeaderType].map {
            CodeType($0, for: typeSize).width(of: column.header)
        }
        let subtitle = column.subtitle.map { CodeType(types.caption, for: typeSize).width(of: $0) } ?? 0
        let name = max(names.max() ?? 0, subtitle)
        guard column.sorts else { return name }
        let isAmongSeveral = options.multiSort || (options.sort?.wrappedValue.count ?? 0) > 1
        let last = look.theme.strings.number(table.columns.count(where: \.sorts))
        let place = isAmongSeveral ? CodeType(types.footnote, for: typeSize).width(of: last) : 0
        return name + arrowGap + look.sortIconSize + place
    }

    /// What stands over the header or under the rows, inside the table's edge, with a cell's room at its sides.
    private func inPlace(_ content: AnyView, _ part: String, _ look: TableLook, lineOnTop: Bool) -> some View {
        content
            .environment(\.pantrixContentColor, look.paint.slots)
            .padding(.horizontal, look.style.cellPadding)
            .padding(.vertical, look.style.cellVerticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: lineOnTop ? .top : .bottom) { look.line }
            .accessibilityElement(children: .contain)
            .pantrixTestTag(look.tag("Slot", part))
    }

    // MARK: What a press does

    /// What each press on the table does: it tells the theme's analytics, under the table's own name and tag, and then
    /// asks the caller. A thing the caller does not ask for has no press.
    private func acts(_ look: TableLook) -> TableActs {
        func report(_ action: String, _ props: [String: String]) {
            around.track("DataTable", action, tag: look.tag, props: props)
        }
        let open = zip(table.keys, table.rows).filter { table.enabled?($0.1) ?? true }.map(\.0)
        var acts = TableActs(openKeys: open)
        if let sort = options.sort {
            acts.sort = { column in
                let next = sort.wrappedValue.pressed(column, isMultiple: options.multiSort)
                let way = next.first { $0.columnKey == column }.map { $0.descending ? "descending" : "ascending" }
                report("sort", ["column": column, "direction": way ?? "none"])
                sort.wrappedValue = next
            }
        }
        if let selected = options.selected {
            acts.select = { row in
                let isIn = selected.wrappedValue.contains(row)
                report("select", ["row": row, "selected": "\(options.selection == .single || !isIn)"])
                if options.selection == .single {
                    selected.wrappedValue = [row]
                } else {
                    selected.wrappedValue.formSymmetricDifference([row])
                }
            }
            acts.selectAll = {
                let isAll = !open.isEmpty && selected.wrappedValue.isSuperset(of: open)
                report("selectAll", ["selected": "\(!isAll)", "rows": "\(open.count)"])
                if isAll { selected.wrappedValue.subtract(open) } else { selected.wrappedValue.formUnion(open) }
            }
        }
        if let expanded = options.expanded {
            acts.toggle = { row in
                let isOpen = expanded.wrappedValue.contains(row)
                report(isOpen ? "collapse" : "expand", ["row": row])
                if isOpen {
                    expanded.wrappedValue.remove(row)
                } else {
                    expanded.wrappedValue = options.expansion == .single ? [row] : expanded.wrappedValue.union([row])
                }
            }
        }
        if let press = table.press {
            acts.open = { index in
                report("open", ["row": table.keys[index]])
                press(table.rows[index])
            }
        }
        return acts
    }
}

/// What a table shows, as the caller gave it.
@MainActor
struct TableContent<Row> {
    let rows: [Row]
    let keys: [String]
    let columns: [PantrixDataTableColumn<Row>]
    let label: ((Row) -> String)?
    let enabled: ((Row) -> Bool)?
    let tone: ((Row) -> PantrixDataTableTone?)?
    let quiet: ((Row) -> Bool)?
    let fill: ((Row) -> Color?)?
    let accent: ((Row) -> PantrixDataTableTone?)?
    let press: ((Row) -> Void)?
    let detail: ((Row) -> AnyView?)?
    let record: ((Row) -> AnyView?)?
    /// The runs of rows in one group, each by the place of its first row: where a heading stands.
    let groups: [Int: GroupRun<Row>]
    let groupHeader: ((PantrixDataTableGroup, [Row]) -> AnyView?)?

    /// Whether there are too many rows to build at once.
    var isLong: Bool { rows.count > 100 }

    /// A row among the others, and how it is now.
    func at(_ index: Int, _ options: TableOptions) -> RowAt {
        let (row, key) = (rows[index], keys[index])
        let isEnabled = enabled?(row) ?? true
        return RowAt(
            index: index,
            key: key,
            label: label?(row),
            isSelected: options.selected?.wrappedValue.contains(key) ?? false,
            isOpen: detail != nil && options.expanded?.wrappedValue.contains(key) == true,
            isEnabled: isEnabled,
            isFaint: !isEnabled || quiet?(row) ?? false,
            tone: tone?(row),
            fill: fill?(row),
            accent: accent?(row),
            chosen: options.selectedCell?.row == key ? options.selectedCell?.column : nil,
            isLined: index > 0 || groups[index] != nil
        )
    }

    /// The columns whose cells in a row stand across more than one, and how many.
    func spans(of row: Row) -> [Int: Int] {
        var spans: [Int: Int] = [:]
        for (index, column) in columns.enumerated() {
            if let span = column.span?(row), span > 1 { spans[index] = span }
        }
        return spans
    }
}

/// What a table was asked for beside its rows.
struct TableOptions {
    let sort: Binding<[PantrixDataTableSort]>?
    let multiSort: Bool
    let selected: Binding<Set<String>>?
    let selection: PantrixDataTableSelection
    let expanded: Binding<Set<String>>?
    let expansion: PantrixDataTableExpansion
    let loading: Bool
    let loadingRows: Int
    let variant: PantrixDataTableVariant
    let striped: Bool
    let layout: PantrixDataTableLayout
    let headerTextStyle: PantrixTextStyle?
    let sortedHeaderTextStyle: PantrixTextStyle?
    let state: PantrixDataTableState?
    let style: PantrixDataTableStyle?
    let colors: PantrixDataTableColors?
    let selectedCell: PantrixDataTableCell?
    let tagKey: String?
    let empty: (() -> AnyView)?
    let toolbar: (() -> AnyView)?
    let footer: (() -> AnyView)?
}

/// What a press on a table asks of the caller. One that is nil is a thing the table does not do.
struct TableActs {
    /// The keys of the rows that can be chosen: what the box in the header chooses and lets go.
    let openKeys: [String]
    var sort: ((_ column: String) -> Void)?
    var select: ((_ row: String) -> Void)?
    var selectAll: (() -> Void)?
    var toggle: ((_ row: String) -> Void)?
    var open: ((_ index: Int) -> Void)?
}

/// A row among the others, and how it is now.
struct RowAt {
    let index: Int
    let key: String
    let label: String?
    let isSelected: Bool
    let isOpen: Bool
    let isEnabled: Bool
    /// Whether what the row shows is drawn fainter.
    let isFaint: Bool
    let tone: PantrixDataTableTone?
    let fill: Color?
    let accent: PantrixDataTableTone?
    /// The key of the column whose cell in the row is the chosen one.
    let chosen: String?
    /// Whether a line parts the row from what stands over it: every row but the first, and the first one too under the
    /// heading of its group.
    let isLined: Bool
}

/// Measures the cells of the columns that fit what the caller draws in them: each is made once more, out of sight.
private struct TableFit<Row>: View {
    let table: TableContent<Row>
    let look: TableLook
    @Binding var fitted: [String: CGFloat]

    var body: some View {
        let columns = table.columns.filter { $0.fitsContent && $0.words == nil }
        if !columns.isEmpty {
            ZStack {
                ForEach(columns, id: \.key) { column in
                    VStack(spacing: 0) {
                        ForEach(table.rows.indices, id: \.self) { index in
                            if (column.span?(table.rows[index]) ?? 1) <= 1 { column.cell(table.rows[index]) }
                        }
                    }
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self, of: \.size.width) { fitted[column.key] = $0.rounded(.up) }
                }
            }
            .frame(width: 0, height: 0)
            .hidden()
            .accessibilityHidden(true)
        }
    }
}
