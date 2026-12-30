import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A table that shows records row by row and their values column by column: orders, users, invoices. Its header orders
/// the rows, its boxes choose them, its rows open, its columns stay in place or scroll sideways; where it is narrow it
/// becomes a list of records.
///
/// The rows are the caller's. The table shows the rows given with `rows` in the order they are given, and changes
/// nothing by itself: a press on a header writes the order that is asked for into the `sort` binding, a press on a box
/// the rows to be chosen into `selected`, a press on a chevron the rows to be open into `expanded`. One table thus
/// shows both the rows a screen holds and orders itself, and the rows a server orders and sends a page at a time.
///
/// - **Columns.** A column is described with a `PantrixDataTableColumn`: its key (`key`), its header (`header`) and
///   what a row shows in that column (`cell`). A column of plain text is written shortly with `.text`: a long text is
///   cut with an ellipsis. A cell can be any view: a badge, a button, an avatar.
/// - **Width.** A column given a `width` is that wide. Those given none share what is left by their `weight`, and are
///   no narrower than `minWidth` or, where that is not given either, the style's `columnMinWidth`. `alignment` sets the
///   header and the values at one side of the column: numbers stand at its end, so that their digits line up.
/// - **Scrolling sideways.** Where the columns do not fit the table even at their least widths, the table scrolls
///   sideways: by a drag of a finger, or of two on a trackpad. A drag up or down is still the page's. While the table
///   moves, a thin bar at its foot shows how far along it is.
/// - **Pinned columns.** `pin: .start` keeps a column at the table's start, `pin: .end` at its end: the others scroll
///   under them. Where more than three fifths of a table that scrolls would stay in place, the pinned columns scroll
///   with the others, and only the boxes and the chevrons stay.
/// - **Sorting.** The header of a column given `sortable: true`, or a `comparator`, is a button. The first press orders
///   smallest first, the second largest first, and the third takes the order away. An arrow that points up means the
///   smallest comes first. `multiSort: true` adds the pressed column to the order: the rows are put in the first
///   column's order, and the next settles the ones it holds equal; a header shows its column's place in the order.
///   Ordering the rows is the caller's work: `sort.comparator(columns)` makes one comparator out of the columns' own. A
///   column of text takes a `textOrder` to be ordered by a language's alphabet: `theme.locale.textOrder` is that of the
///   theme's language.
/// - **Selection.** A table given a `selected` binding has a box in every row; the binding holds the keys of the chosen
///   rows. The box in the header chooses every row that is shown or lets them all go, and leaves what was chosen on
///   other pages alone; it shows a dash while some are chosen. `selection: .single` puts radio buttons in the boxes'
///   place: choosing a row lets the other go.
/// - **Rows that open.** A table given `rowDetail` and an `expanded` binding has a chevron in every row: a press opens
///   the row's detail under it, as wide as the table. The binding holds the keys of the open rows. The chevron stands
///   at the row's end and stays there while the columns scroll; `PantrixDataTableStyle(expander: .start)` puts it at
///   the start. `expansion: .single` keeps one row open at a time.
/// - **Rows that are pressed.** `onRowClick` makes every row a button as wide as the table.
/// - **Closed rows.** `rowEnabled` closes a row: it is drawn fainter, cannot be chosen or pressed, and the box in the
///   header neither chooses it nor lets it go. Its chevron opens it all the same; closing the buttons in its
///   cells is the caller's work.
/// - **Tones.** `rowTone` lays a row on the soft fill of one of the theme's roles and turns its text to the colour
///   paired with that fill; a column's `tone` paints its header. What the colour says should be written in the row in
///   words too.
/// - **Height.** A table given no height is as tall as its rows: that is for a page of rows, in a page that scrolls,
///   and its header scrolls with the page. A table given one with SwiftUI's `frame` keeps its header in place and
///   scrolls the rows it has no room for under it; one of a few rows is still no taller than they are, unless
///   `PantrixDataTableStyle(fillsHeight: true)` has it take all of that height, its footer at the foot. A table of more
///   than a hundred rows is no taller than the window, and builds only the rows in view: it holds thousands.
/// - **State.** How far the columns are scrolled and the widths they were given are kept in a `PantrixDataTableState`.
///   A screen that holds one itself, in a `@State`, reads the widths, keeps them, resets them (`columnWidths`), and
///   brings a column or a row into view (`scrollToColumn`, `scrollToRow`).
/// - **Narrow.** A table of `layout: .auto` is a list of records where its own width is narrower than the style's
///   `compactWidth` (600 points): each row a block, each value with its column's name before it. The boxes, the
///   chevrons and the order stay. `showInList: false` keeps a column out of the list; `listContent` draws a record its
///   own way.
/// - **Loading and empty.** `loading: true` puts skeleton rows in the rows' place, in the table's columns;
///   `loadingRows` says how many. A table without rows shows the theme's words, "No rows", or what is given with
///   `empty`.
/// - **Toolbar and footer.** `toolbar` stands over the header and `footer` under the rows, inside the table's edge: a
///   title and what is done with the chosen rows; a `PantrixPagination`.
/// - **Look.** `variant: .plain` draws a line between the rows, `.bordered` an edge around the table as well, and
///   `.grid` lines between the columns too. `striped: true` lays every other row on a faint fill. The style's `rowDash`
///   draws the lines between the rows dashed, and its `edgePadding` leaves room at the table's sides other than between
///   its cells.
/// - **Quiet rows and spanning cells.** `rowQuiet` draws a row as faint as a closed one, and it is still pressed and
///   opened. A column's `span` spreads its cell in that row over the columns after it: it writes why a row has no
///   figures in their place.
/// - **Columns whose width changes.** The end of the header of a column given `resizable: true` is dragged with a
///   pointer: a mouse or a trackpad on an iPad. With a keyboard attached the arrow keys make the column wider or
///   narrower while that end has the focus, and VoiceOver is told the width as a value it can adjust. There is no
///   handle for a finger to drag.
/// - **Choosing the columns.** Which columns are shown, and in which order, is the `columns` array itself: a screen
///   that hides a column or moves one gives the table another array.
/// - **The headers' type.** `headerTextStyle` is the type the headers are written in. The headers are written as they
///   are given: a table that wants small capitals set apart gives the type and writes its headers in capitals.
/// - **The sort's marks.** The style's `sortMark` puts a mark of both ways on every header that sorts, while the rows
///   are not in its order too; `sortArrowPlace` moves the arrow after the name in the columns that end at their end
///   too. The name of the column the rows are in the order of is written in the `sortedHeaderContent` of
///   `PantrixDataTableColors` and in `sortedHeaderTextStyle`.
/// - **A row's fill and chevron.** `rowFill` lays a row on the app's own colour, and leaves its text the table's. The
///   style's `expanderChevron` points the chevron that opens a row along the row; once the row opens, the chevron turns
///   down.
/// - **The mark at a row's start.** `rowAccent` puts a thin bar in the tone's role colour at the row's start, before
///   the box that chooses it: it marks a state without painting the whole row. Its width, how far it stands from the
///   row's top and foot, and its corners are the style's `accentWidth`, `accentInset` and `accentCorner`.
/// - **Groups of rows.** `rowGroup` says which group a row is in with a `PantrixDataTableGroup`: its key, its name and,
///   if wanted, its count. The group's heading stands over the rows that follow one another in it, across the table. A
///   heading is no row: it is not chosen, ordered or counted, and VoiceOver reads it as a heading. `groupHeader` has
///   the app draw what is in it.
/// - **Columns as wide as what they hold.** A column given `fitsContent: true` is as wide as its header, with its
///   arrow's place, and its widest cell; the rest is left to the columns that share. For this the table measures each
///   row's cell once more, unseen: it is for a page of rows, not thousands.
/// - **Colours.** `PantrixDataTableColors` paints the table's fill, its text, the header's band and its text, the
///   stripe, the fill of a chosen row and the lines one by one; what is not given is the theme's.
/// - **Keyboard.** With Full Keyboard Access, Tab goes through the headers that sort, the boxes, the chevrons, the rows
///   that are pressed and whatever the cells hold; what the focus comes to in a column out of sight is scrolled to. A
///   cell that holds nothing to press is no stop: this is a table to read and to act on, and not a grid to walk cell by
///   cell. While there are more rows or columns than are in view, the rows are a stop of their own: the arrows scroll
///   them, Page Up and Page Down by what is in view, Home and End to the first row and the last.
/// - **VoiceOver.** A header says that it is a header and how the rows are ordered by its column. Where `rowLabel` is
///   given a row's box and its chevron are read by the row's name: "Select Ada Lovelace". A cell is read as one thing
///   and then its column's name, and a row that is pressed as one button that says all its texts.
/// - **Automation.** A table given a `tagKey` is `DataTable_<tagKey>`, and its parts are named inside it:
///   `Header_<column>`, `Row_<row>`, `Cell_<row>/<column>`, `Select_<row>`, `Toggle_<row>`, `Detail_<row>`,
///   `Group_<group>`. Presses are reported as a `DataTable` event: `sort`, `select`, `selectAll`, `expand`, `collapse`,
///   `open`.
enum DataTableSamples: DemoSamples {
    static let api = [
        "PantrixDataTable", "PantrixDataTableColumn", "PantrixDataTableSort", "PantrixDataTablePin",
        "PantrixDataTableVariant", "PantrixDataTableLayout", "PantrixDataTableSelection", "PantrixDataTableExpansion",
        "PantrixDataTableTone", "PantrixDataTableExpander", "PantrixDataTableSortMark",
        "PantrixDataTableSortArrowPlace", "PantrixDataTableChevron", "PantrixDataTableGroup", "PantrixDataTableState",
        "PantrixDataTableStyle",
        "PantrixDataTableColors", "PantrixDataTableCell", "Array.comparator", "PantrixLocale.textOrder"
    ]

    static let examples = [
        DemoExample("Rows and columns") { DataTablePlainSample() },
        DemoExample("The chosen cell") { DataTableSelectedCellSample() },
        DemoExample("Sorting by a press on a header") { DataTableSortedSample() },
        DemoExample("Choosing rows, and a toolbar") { DataTableSelectedSample() },
        DemoExample("Rows that open and rows that are pressed") { DataTableExpandableSample() },
        DemoExample("Pinned columns and scrolling sideways") { DataTablePinnedSample() },
        DemoExample("Page by page, with a skeleton while it loads") { DataTablePagedSample() },
        DemoExample("A table without rows") { DataTableEmptySample() },
        DemoExample("Variants, stripes and colours") { DataTableVariantsSample() },
        DemoExample("A list of records where it is narrow") { DataTableAsListSample() },
        DemoExample("Tones and closed rows") { DataTableTonesSample() },
        DemoExample("Letting the reader choose the columns") { DataTableColumnsChosenSample() },
        DemoExample("Dense rows in its own style") { DataTableOwnStyleSample() },
        DemoExample("Room at the sides, quiet rows and a spanning cell") { DataTableEdgeQuietSpanSample() },
        DemoExample("A report's headers and filled rows") { DataTableReportSample() },
        DemoExample("The mark at a row's start") { DataTableAccentsSample() },
        DemoExample("Groups of rows") { DataTableGroupsSample() },
        DemoExample("A group's heading of your own") { DataTableOwnGroupHeaderSample() },
        DemoExample("Projects: rich cells and closed rows") { DataTableProjectsSample() },
        DemoExample("Crash groups: sorting and a row's detail") { DataTableCrashGroupsSample() },
        DemoExample("Requests: a table or cards") { DataTableRequestsSample() }
    ]
}

// MARK: - The orders

/// An order: a row of the table.
private struct TableOrder {
    let id: String
    let customer: String
    let city: String
    let status: OrderStatus
    let date: String
    let items: Int
    let total: Int

    init(
        _ id: String,
        _ customer: String,
        _ city: String,
        _ status: OrderStatus,
        _ date: String,
        _ items: Int,
        _ total: Int
    ) {
        (self.id, self.customer, self.city, self.status, self.date) = (id, customer, city, status, date)
        (self.items, self.total) = (items, total)
    }

    /// How many items it has, in words.
    var size: String { items == 1 ? String(localized: "1 item") : String(localized: "\(items) items") }
    var price: String { "\(total) ₺" }
    /// Whether it has not come to an end yet: neither delivered nor cancelled.
    var isOpen: Bool { status == .preparing || status == .onItsWay }

    static var all: [TableOrder] {
        [
            TableOrder("1041", "Deniz Arslan", "İzmir", .preparing, String(localized: "3 October"), 3, 1240),
            TableOrder("1042", "Elif Kaya", "Ankara", .onItsWay, String(localized: "3 October"), 1, 320),
            TableOrder("1043", "Mert Yıldız", "İstanbul", .delivered, String(localized: "2 October"), 12, 8750),
            TableOrder("1044", "Zeynep Demir", "Bursa", .cancelled, String(localized: "2 October"), 2, 460),
            TableOrder("1045", "Can Öztürk", "İzmir", .onItsWay, String(localized: "1 October"), 5, 2100),
            TableOrder("1046", "Ayşe Şahin", "Antalya", .delivered, String(localized: "1 October"), 9, 5600),
            TableOrder("1047", "Burak Çelik", "Ankara", .preparing, String(localized: "30 September"), 4, 990),
            TableOrder("1048", "Selin Aydın", "İstanbul", .onItsWay, String(localized: "30 September"), 7, 3480),
            TableOrder("1049", "Emre Koç", "Adana", .delivered, String(localized: "29 September"), 10, 6120),
            TableOrder("1050", "Naz Polat", "Bursa", .preparing, String(localized: "29 September"), 6, 2890),
            TableOrder("1051", "Kerem Aksoy", "İzmir", .delivered, String(localized: "28 September"), 8, 4300),
            TableOrder("1052", "İpek Güneş", "Antalya", .onItsWay, String(localized: "28 September"), 11, 7050)
        ]
    }

    static func first(_ count: Int) -> [TableOrder] { Array(all.prefix(count)) }
}

/// How an order stands.
private enum OrderStatus {
    case preparing, onItsWay, delivered, cancelled

    var name: String {
        switch self {
        case .preparing: String(localized: "Preparing")
        case .onItsWay: String(localized: "On its way")
        case .delivered: String(localized: "Delivered")
        case .cancelled: String(localized: "Cancelled")
        }
    }
}

/// The five columns of a table of orders. The columns of text order the rows by their text, in a language's own order
/// where `textOrder` gives one; the items and the total are numbers and give comparators of their own.
private func orderColumns(
    sortable: Bool = true,
    textOrder: ((String, String) -> ComparisonResult)? = nil,
    totalTone: PantrixDataTableTone? = nil,
    fitsContent: Bool = false
) -> [PantrixDataTableColumn<TableOrder>] {
    [
        .text(
            key: "customer",
            header: String(localized: "Customer"),
            weight: 1.4,
            minWidth: 130,
            sortable: sortable,
            textOrder: textOrder
        ) { $0.customer },
        .text(key: "city", header: String(localized: "City"), sortable: sortable, textOrder: textOrder) { $0.city },
        .text(key: "status", header: String(localized: "Status"), weight: 1.2, minWidth: 120) { $0.status.name },
        .text(
            key: "items",
            header: String(localized: "Items"),
            alignment: .trailing,
            comparator: sortable ? { $0.items < $1.items } : nil,
            fitsContent: fitsContent
        ) { "\($0.items)" },
        .text(
            key: "total",
            header: String(localized: "Total"),
            alignment: .trailing,
            comparator: sortable ? { $0.total < $1.total } : nil,
            tone: totalTone,
            fitsContent: fitsContent
        ) { $0.price }
    ]
}

// MARK: - Examples

/// At its plainest: the rows (`rows`) and the columns (`columns`). All four columns are plain text and are written with
/// `.text`; the items and the total stand at the end of their columns, so that their digits line up.
///
/// The columns are given no width: they share the table's width evenly. Where the table is narrow, on an iPhone held
/// upright, it becomes a list of records by itself: each order is a block, and each value has its column's name before
/// it.
///
/// Under each header, in a smaller type, the kind of the column's values is written: `subtitle`. VoiceOver reads it
/// after the header. The list of records writes the header alone.
private struct DataTablePlainSample: View {
    var body: some View {
        PantrixDataTable(
            rows: TableOrder.first(5),
            columns: [
                .text(key: "customer", header: String(localized: "Customer"), subtitle: String(localized: "text")) {
                    $0.customer
                },
                .text(key: "city", header: String(localized: "City"), subtitle: String(localized: "text")) { $0.city },
                .text(
                    key: "items",
                    header: String(localized: "Items"),
                    alignment: .trailing,
                    subtitle: String(localized: "number")
                ) { "\($0.items)" },
                .text(
                    key: "total",
                    header: String(localized: "Total"),
                    alignment: .trailing,
                    subtitle: String(localized: "money")
                ) { $0.price }
            ],
            tagKey: "plain"
        )
    }
}

/// A chosen cell (`selectedCell`): the value a caret in a document's text points at in the table, `$.orders[2].total`.
/// The cell stands in a frame of the theme's primary colour, as tall as its row, and in a list of records the frame
/// goes round the value and its column's name; VoiceOver is told that it is the chosen one. Press a row: the frame
/// moves to it; the segment above chooses the column. The arrow keys do not walk from cell to cell: the table is for
/// reading, not a grid of cells to walk.
private struct DataTableSelectedCellSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var cell = PantrixDataTableCell(row: "1043", column: "total")

    var body: some View {
        let orders = TableOrder.first(4)
        let place = orders.firstIndex { $0.id == cell.row } ?? 0
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "customer", label: String(localized: "Customer"), tagKey: "customer"),
                PantrixSegmentOption(value: "city", label: String(localized: "City"), tagKey: "city"),
                PantrixSegmentOption(value: "total", label: String(localized: "Total"), tagKey: "total")
            ],
            selected: $cell.column,
            accessibilityLabel: String(localized: "The chosen cell's column"),
            tagKey: "cell_column"
        )
        PantrixDataTable(
            rows: orders,
            columns: [
                .text(key: "customer", header: String(localized: "Customer")) { $0.customer },
                .text(key: "city", header: String(localized: "City")) { $0.city },
                .text(key: "total", header: String(localized: "Total"), alignment: .trailing) { $0.price }
            ],
            rowKey: { $0.id },
            selectedCell: cell,
            tagKey: "cell",
            onRowClick: { cell.row = $0.id }
        )
        PantrixText(
            "$.orders[\(place)].\(cell.column)",
            style: theme.typography.code,
            color: theme.colors.textSecondary
        )
    }
}

/// The header of a column given `sortable: true` is a button. Press a header: the rows are put in that column's order,
/// smallest first, and an arrow that points up appears beside the header. Press again: largest first. A third press
/// takes the order away, and the rows are as they were given.
///
/// The order is the screen's state, which `sort` is bound to; the table only writes the order that is asked for there.
/// Ordering the rows is the screen's work too: `sort.comparator(columns)` makes one comparator out of the columns' own.
/// The columns of text are ordered by their text, without regard to case and in the order of the language's alphabet
/// (`textOrder`, `theme.locale.textOrder`): press Customer, and "İpek Güneş" stands between "Emre Koç" and "Kerem
/// Aksoy". Without it letters are compared by their codes, and a name that starts with "Ç" or "Ş" would fall after the
/// ones that start with "Z". The items and the total are numbers and give comparators of their own: as texts, "10"
/// would come before "9".
///
/// While "Several columns" is on, a column that is pressed is added to the order: take the order away, then press City
/// and Total. The orders are put in the order of their cities, and those of one city in the order of their totals; a
/// header shows its column's place in the order.
private struct DataTableSortedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var sort = [PantrixDataTableSort("total", descending: true)]
    @State private var isBySeveral = false

    var body: some View {
        let columns = orderColumns(textOrder: theme.locale.textOrder)
        PantrixSwitchButton(checked: $isBySeveral, label: String(localized: "Several columns"), tagKey: "several")
        PantrixDataTable(
            rows: TableOrder.all.sorted(by: sort.comparator(columns)),
            columns: columns,
            sort: $sort,
            multiSort: isBySeveral,
            tagKey: "sorted"
        )
        .onChange(of: sort) {
            let order = sort.map { "\($0.columnKey) \($0.descending ? "↓" : "↑")" }
            log(order.isEmpty ? String(localized: "no order") : order.joined(separator: ", "))
        }
    }
}

/// A table given a `selected` binding has a box in every row. The keys of the chosen rows are the screen's state;
/// `rowKey` tells the rows apart. The box in the header chooses every row or lets them all go; it shows a dash while
/// some are chosen.
///
/// The toolbar over the table (`toolbar`) writes how many rows are chosen in the theme's words
/// (`theme.strings.selectedCount`) and has a button that lets them go. `rowLabel` has VoiceOver read the boxes by their
/// rows' names: "Select Deniz Arslan".
///
/// While "One row" is on, radio buttons take the boxes' place (`selection: .single`): choosing a row lets the other go,
/// and no box is left in the header.
private struct DataTableSelectedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set = ["1042"]
    @State private var isSingle = false

    var body: some View {
        PantrixSwitchButton(checked: $isSingle, label: String(localized: "One row"), tagKey: "single")
            .onChange(of: isSingle) { chosen = Set(chosen.sorted().prefix(1)) }
        PantrixDataTable(
            rows: TableOrder.first(6),
            columns: orderColumns(),
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            selected: $chosen,
            selection: isSingle ? .single : .multiple,
            variant: .bordered,
            tagKey: "selected",
            toolbar: {
                HStack(spacing: theme.spacing.sm) {
                    PantrixText(theme.strings.selectedCount(chosen.count), tagKey: "chosen")
                    Spacer(minLength: 0)
                    PantrixButton(
                        String(localized: "Clear selection"),
                        variant: .text,
                        size: .small,
                        tagKey: "clear"
                    ) {
                        chosen = []
                    }
                    .disabled(chosen.isEmpty)
                }
            }
        )
        .onChange(of: chosen) { log(String(localized: "Rows selected: \(chosen.count)")) }
    }
}

/// A table given `rowDetail` and an `expanded` binding has a chevron at the end of every row. Press a chevron: the
/// row's detail opens under it, as wide as the table, and the chevron turns; another press closes it. The keys of the
/// open rows are the screen's state: the screen can open a row itself, as it does the third one here.
///
/// `onRowClick` makes the row itself a button too: a press on a row writes which order was opened on the card's "Last
/// event" line. The chevron and the row are pressed apart.
private struct DataTableExpandableSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var open: Set = ["1043"]

    var body: some View {
        PantrixDataTable(
            rows: TableOrder.first(5),
            columns: orderColumns(),
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            expanded: $open,
            tagKey: "expandable",
            onRowClick: { log(String(localized: "#\($0.id) was opened")) },
            rowDetail: { order in
                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                    PantrixText(String(localized: "Order #\(order.id)"), style: theme.typography.body)
                    PantrixText(
                        String(localized: "\(order.size), to be sent to \(order.city). Status: \(order.status.name)."),
                        color: theme.colors.textSecondary
                    )
                }
            }
        )
    }
}

/// Each of the columns is given a width, and together they are wider than the table: the table scrolls sideways. Drag
/// it with a finger, or with two on a trackpad.
///
/// The customer's column is pinned at the start and the button's at the end (`pin`): the others scroll under them, and
/// a line appears at their edges while something is under them. On an iPhone held upright the pinned columns would take
/// more than three fifths of the table: there they scroll with the others.
///
/// On an iPad the ends of the City and Status headers are dragged with a pointer (`resizable`): the column grows wider
/// or narrower, and the table keeps that width. With a keyboard attached the right and left arrow keys do the same
/// while the header's end has the focus, and VoiceOver adjusts the width as a value.
///
/// The screen holds the table's state (`PantrixDataTableState`). "Scroll to Total" scrolls the columns until that
/// column is in view (`scrollToColumn`); "Reset the widths" lets the dragged widths go (`columnWidths`).
///
/// The example is a table at every width (`layout: .table`): it does not become a list where it is narrow.
private struct DataTablePinnedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var table = PantrixDataTableState()

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(
                String(localized: "Scroll to Total"),
                variant: .outline,
                size: .small,
                tagKey: "to_total"
            ) {
                table.scrollToColumn("total")
            }
            PantrixButton(
                String(localized: "Reset the widths"),
                variant: .text,
                size: .small,
                tagKey: "reset_widths"
            ) {
                table.columnWidths = [:]
            }
            .disabled(table.columnWidths.isEmpty)
        }
        PantrixDataTable(
            rows: TableOrder.first(6),
            columns: columns,
            rowKey: { $0.id },
            variant: .bordered,
            layout: .table,
            state: table,
            tagKey: "pinned"
        )
    }

    private var columns: [PantrixDataTableColumn<TableOrder>] {
        [
            .text(key: "customer", header: String(localized: "Customer"), width: 160, pin: .start) { $0.customer },
            .text(key: "id", header: String(localized: "Order"), width: 110) { "#\($0.id)" },
            .text(key: "city", header: String(localized: "City"), width: 140, resizable: true) { $0.city },
            .text(key: "status", header: String(localized: "Status"), width: 160, resizable: true) { $0.status.name },
            .text(key: "date", header: String(localized: "Date"), width: 130) { $0.date },
            .text(key: "items", header: String(localized: "Items"), width: 100, alignment: .trailing) { "\($0.items)" },
            .text(key: "total", header: String(localized: "Total"), width: 130, alignment: .trailing) { $0.price },
            PantrixDataTableColumn(key: "open", header: "", width: 112, pin: .end, showInList: false) { order in
                PantrixButton(String(localized: "View"), variant: .text, size: .small, tagKey: "open_\(order.id)") {
                    log(String(localized: "#\(order.id) was opened"))
                }
            }
        ]
    }
}

/// A list that comes from a server a page at a time: the table knows only the rows of the page on screen. In its footer
/// (`footer`) stand which orders are shown, in the theme's words (`theme.strings.rowRange`), and a `PantrixPagination`.
///
/// Go to another page: until the rows come the table is loading (`loading`), and skeleton rows stand in the rows'
/// place, in the table's columns; the header and the footer stay. The waiting is imitated here with a delay of half a
/// second; "Keep it loading" holds the skeleton in place to look at.
///
/// The table is given a height (320 points): the rows it has no room for scroll between its header and its footer,
/// which stay in place. The last page has two orders, and `PantrixDataTableStyle(fillsHeight: true)` keeps the table as
/// tall there as on the others: the room is left under the rows, and the footer stays where it is pressed.
private struct DataTablePagedSample: View {
    private static let pageSize = 5

    @Environment(\.pantrixTheme) private var theme
    @State private var page = 1
    @State private var shown = 1
    @State private var isHeld = false

    var body: some View {
        let first = (shown - 1) * Self.pageSize
        let orders = Array(TableOrder.all.dropFirst(first).prefix(Self.pageSize))
        let count = TableOrder.all.count
        PantrixSwitchButton(checked: $isHeld, label: String(localized: "Keep it loading"), tagKey: "hold_loading")
        PantrixDataTable(
            rows: orders,
            columns: orderColumns(sortable: false),
            rowKey: { $0.id },
            loading: page != shown || isHeld,
            loadingRows: Self.pageSize,
            variant: .bordered,
            style: PantrixDataTableStyle(fillsHeight: true),
            tagKey: "paged",
            footer: {
                FlowRow(spacing: theme.spacing.md) {
                    PantrixText(
                        theme.strings.rowRange(first + 1, first + orders.count, count: count),
                        color: theme.colors.textSecondary,
                        tagKey: "range"
                    )
                    PantrixPagination(
                        page: $page,
                        pageCount: (count + Self.pageSize - 1) / Self.pageSize,
                        tagKey: "pages"
                    )
                }
            }
        )
        .frame(height: 320)
        // In place of a server: the page that was asked for comes half a second later.
        .task(id: page) {
            guard page != shown else { return }
            try? await Task.sleep(for: .milliseconds(500))
            if !Task.isCancelled { shown = page }
        }
    }
}

/// A table without rows. The first is given nothing: it writes the theme's words, "No rows". The second gives its own
/// content (`empty`): a text that says what has happened and a button that says what to do. A table's header stays, and
/// both are a few rows tall: a table that a filter has emptied does not fold to nothing.
///
/// The box that chooses every row cannot be pressed, since there is no row to choose.
private struct DataTableEmptySample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixDataTable(
            rows: [TableOrder](),
            columns: orderColumns(sortable: false),
            variant: .bordered,
            tagKey: "empty"
        )
        PantrixDataTable(
            rows: [TableOrder](),
            columns: orderColumns(sortable: false),
            rowKey: { $0.id },
            selected: .constant([]),
            variant: .bordered,
            tagKey: "empty_own",
            empty: {
                VStack(spacing: theme.spacing.sm) {
                    PantrixText(
                        String(localized: "No order matches this filter"),
                        color: theme.colors.textSecondary,
                        textAlign: .center
                    )
                    PantrixButton(
                        String(localized: "Clear the filter"),
                        variant: .outline,
                        size: .small,
                        tagKey: "reset"
                    ) {
                        log(String(localized: "The filter was cleared"))
                    }
                }
            }
        )
    }
}

/// Three variants of one table. `.plain` draws a line between the rows and nothing around them: for a table inside a
/// card. `.bordered` draws an edge around the table, in the style's shape. `.grid` draws a line between the columns as
/// well: for a dense report the eye reads down as much as along. The table is one at every width here
/// (`layout: .table`): a list of records has no columns to draw a line between, and no header.
///
/// "Striped" lays every other row on a faint fill (`striped`): in a wide table the eye does not lose its row. "Header
/// band" puts the theme's neutral fill behind the header (`PantrixDataTableColors(headerContainer:)`); the header's
/// text turns to the colour the theme pairs with that fill.
private struct DataTableVariantsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var variant = PantrixDataTableVariant.grid
    @State private var isStriped = true
    @State private var hasBand = true

    var body: some View {
        PantrixSegmentButton(
            options: PantrixDataTableVariant.allCases.map {
                PantrixSegmentOption(value: $0, label: "\($0)", tagKey: "\($0)")
            },
            selected: $variant,
            tagKey: "variant"
        )
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSwitchButton(checked: $isStriped, label: String(localized: "Striped"), tagKey: "striped")
            PantrixSwitchButton(checked: $hasBand, label: String(localized: "Header band"), tagKey: "band")
        }
        PantrixDataTable(
            rows: TableOrder.first(6),
            columns: orderColumns(sortable: false),
            variant: variant,
            striped: isStriped,
            layout: .table,
            colors: hasBand ? PantrixDataTableColors(headerContainer: theme.colors.neutral.container) : nil,
            tagKey: "variants"
        )
    }
}

/// The same rows, laid out three ways. `.auto` looks at the table's own width: a list where it is narrower than 600
/// points, a table otherwise. `.table` is a table at every width: the columns keep their least widths and the table
/// scrolls sideways. `.list` is a list at every width.
///
/// In the list each order is a block, and each value has its column's name before it. The boxes and the order stay: in
/// the strip over the list stand the box that chooses them all and the names of the columns that sort.
///
/// It is the width left to the table that decides the layout, and not the window: a table in a narrow panel of a wide
/// screen is a list too.
private struct DataTableAsListSample: View {
    @State private var layout = PantrixDataTableLayout.list
    @State private var sort: [PantrixDataTableSort] = []
    @State private var chosen: Set<String> = []

    var body: some View {
        let columns = orderColumns()
        PantrixSegmentButton(
            options: PantrixDataTableLayout.allCases.map {
                PantrixSegmentOption(value: $0, label: "\($0)", tagKey: "\($0)")
            },
            selected: $layout,
            tagKey: "layout"
        )
        PantrixDataTable(
            rows: TableOrder.first(4).sorted(by: sort.comparator(columns)),
            columns: columns,
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            sort: $sort,
            selected: $chosen,
            variant: .bordered,
            layout: layout,
            tagKey: "as_list"
        )
    }
}

/// `rowTone` lays a row on the soft fill of one of the theme's roles: cancelled orders are in the danger tone and the
/// ones being prepared in the warning tone, and the row's text turns to the colour the theme pairs with that fill. The
/// tone is over the stripe; the fill of a chosen row comes over the tone too. What the colour says, the Status column
/// says in words: a colour says nothing to someone who cannot see it.
///
/// A column's `tone` paints its header: in a table the Total header is in the info tone. A list of records has no
/// header to paint.
///
/// Delivered orders are closed (`rowEnabled`): they are drawn fainter, their boxes cannot be pressed, and the box over
/// them all neither chooses them nor lets them go. Press that box: only the open rows are chosen.
private struct DataTableTonesSample: View {
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set<String> = []

    var body: some View {
        PantrixDataTable(
            rows: TableOrder.first(7),
            columns: orderColumns(sortable: false, totalTone: .info),
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            rowEnabled: { $0.status != .delivered },
            rowTone: { order in
                switch order.status {
                case .cancelled: .danger
                case .preparing: .warning
                default: nil
                }
            },
            selected: $chosen,
            variant: .bordered,
            striped: true,
            tagKey: "tones"
        )
        .onChange(of: chosen) { log(String(localized: "Rows selected: \(chosen.count)")) }
    }
}

/// Which columns are shown, and in which order, is the `columns` array itself: hiding a column is taking it out of the
/// array, and moving one is putting the array in another order. The table keeps nothing of its own for it.
///
/// The multi-select over the table chooses the columns to show; the table takes the chosen ones out of all its columns.
/// The choice is the screen's state: where it is kept, the reader finds the table as they left it.
private struct DataTableColumnsChosenSample: View {
    @State private var shown: Set = ["customer", "city", "total"]

    var body: some View {
        let all = orderColumns()
        PantrixMultiSelect(
            options: all.map { PantrixSelectOption(value: $0.key, label: $0.header, tagKey: $0.key) },
            selected: $shown,
            label: String(localized: "Columns"),
            tagKey: "columns"
        )
        .frame(maxWidth: 360)
        PantrixDataTable(
            rows: TableOrder.first(5),
            columns: all.filter { shown.contains($0.key) },
            variant: .bordered,
            tagKey: "chosen"
        )
    }
}

/// A dense table in its own style: `PantrixDataTableStyle` gives the least height of the rows and the header, the
/// cells' padding and the corners of the edge. A row with a box or a chevron in it is no lower than the 44 points a
/// finger needs, whatever the style says. `layout: .table` keeps the three columns a table on an iPhone too: they fit.
private struct DataTableOwnStyleSample: View {
    var body: some View {
        PantrixDataTable(
            rows: TableOrder.first(5),
            columns: [
                .text(key: "customer", header: String(localized: "Customer"), weight: 1.4) { $0.customer },
                .text(key: "city", header: String(localized: "City")) { $0.city },
                .text(key: "total", header: String(localized: "Total"), alignment: .trailing) { $0.price }
            ],
            variant: .bordered,
            layout: .table,
            style: PantrixDataTableStyle(
                shape: .small,
                headerMinHeight: 36,
                rowMinHeight: 32,
                cellPadding: 8,
                cellVerticalPadding: 4
            ),
            tagKey: "dense"
        )
    }
}

/// A table in a card that leaves more room at its sides than between its columns: `edgePadding` is the room at the
/// table's two sides, and `cellPadding` each cell's own. The header's fill and the lines still run to the sides.
/// `rowDash` breaks the lines between the rows into dashes; the header's line stays solid.
///
/// Delivered orders are quiet (`rowQuiet`): they are drawn faint but are not closed, and a press on the row opens them
/// too. A cancelled order's status cell spans the total's column too (`span`): it says why there is no total in its
/// place.
private struct DataTableEdgeQuietSpanSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixCard(contentPadding: EdgeInsets()) {
            PantrixDataTable(
                rows: TableOrder.first(6),
                columns: [
                    .text(key: "customer", header: String(localized: "Customer"), minWidth: 112) { $0.customer },
                    .text(key: "city", header: String(localized: "City"), width: 96) { $0.city },
                    PantrixDataTableColumn(
                        key: "status",
                        header: String(localized: "Status"),
                        width: 120,
                        span: { $0.status == .cancelled ? 2 : 1 }
                    ) { order in
                        PantrixText(
                            order.status == .cancelled
                                ? String(localized: "Cancelled, the total refunded") : order.status.name,
                            maxLines: 1
                        )
                    },
                    .text(key: "total", header: String(localized: "Total"), width: 96, alignment: .trailing) {
                        $0.price
                    }
                ],
                rowKey: { $0.id },
                layout: .table,
                style: PantrixDataTableStyle(cellPadding: 6, edgePadding: 20, rowDash: PantrixDividerDash(3)),
                rowQuiet: { $0.status == .delivered },
                tagKey: "edged",
                onRowClick: { log(String(localized: "\($0.customer) opened")) }
            )
        }
    }
}

/// A report's table. Every header that sorts carries a mark of both ways, while the rows are not in its order too
/// (`sortMark: .always`). The name and the arrow of the column the rows are in the order of are written in the primary
/// colour (`sortedHeaderContent`) and heavier (`sortedHeaderTextStyle`). The arrow stands after the name in Items and
/// Total too, which end at their end (`sortArrowPlace: .afterName`).
///
/// The table stands on the theme's surface, and the cancelled orders lie on the page's ground (`rowFill`): their text
/// stays the table's. The chevron at a row's start points along the row, and turns down once the row is open
/// (`expanderChevron: .along`).
///
/// Items and Total are as wide as what they hold (`fitsContent: true`): their headers, with the arrow's place, and
/// their widest values; the rest is left to Customer, City and Status. The example is a table at every width
/// (`layout: .table`), since a list of records has none of these.
private struct DataTableReportSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var sort = [PantrixDataTableSort("total", descending: true)]
    @State private var open: Set<String> = []

    var body: some View {
        let columns = orderColumns(fitsContent: true)
        PantrixDataTable(
            rows: TableOrder.first(6).sorted(by: sort.comparator(columns)),
            columns: columns,
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            sort: $sort,
            expanded: $open,
            layout: .table,
            style: PantrixDataTableStyle(
                expander: .start,
                sortMark: .always,
                sortArrowPlace: .afterName,
                expanderChevron: .along
            ),
            colors: PantrixDataTableColors(
                container: theme.colors.surface,
                sortedHeaderContent: theme.colors.primary.color
            ),
            rowFill: { $0.status == .cancelled ? theme.colors.background : nil },
            sortedHeaderTextStyle: PantrixTextStyle(weight: .heavy),
            tagKey: "report",
            rowDetail: { PantrixText("\($0.customer): \($0.size), \($0.date)") }
        )
    }
}

/// Each order's status stands at its row's start as a thin bar too (`rowAccent`): a cancelled order's is red, one being
/// prepared amber, a delivered one green; an order on its way has none. The bar stands at the row's edge, before the
/// box that chooses it, and leaves the row's ground as it is: `rowTone` paints the whole row, `rowAccent` marks only
/// its start.
///
/// The bar's width, how far it stands from the row's top and foot and how round its corners away from the edge are come
/// from the style (`accentWidth`, `accentInset`, `accentCorner`); unless given, it is 3 points wide, runs the row's
/// height and has square corners. Where the table is narrow it stands at each record's start in the list of records
/// too, and at the right in languages read from the right. The bar is only drawn: what it means is said by the row's
/// Status cell.
private struct DataTableAccentsSample: View {
    @State private var chosen: Set<String> = []

    var body: some View {
        PantrixDataTable(
            rows: TableOrder.first(6),
            columns: orderColumns(sortable: false),
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            selected: $chosen,
            style: PantrixDataTableStyle(accentWidth: 3, accentInset: 8, accentCorner: 2),
            rowAccent: { order in
                switch order.status {
                case .cancelled: .danger
                case .preparing: .warning
                case .delivered: .success
                case .onItsWay: nil
                }
            },
            tagKey: "accents"
        )
    }
}

/// The orders fall into two groups: those that are open and those that have come to an end. `rowGroup` says each row's
/// group with a `PantrixDataTableGroup`: its key (`key`), its name (`header`) and its count (`count`). The table writes
/// the group's heading over the rows that follow one another by itself. The count is the app's to say: the rows that
/// are shown may be one page.
///
/// Putting the rows in the order of their groups is the app's work. Here the open ones come first, and a press on a
/// header orders each group in itself: press Total. The box in the header chooses the rows, and not the groups'
/// headings. On a narrow screen the same headings stand in the list of records.
private struct DataTableGroupsSample: View {
    @State private var sort: [PantrixDataTableSort] = []
    @State private var chosen: Set<String> = []

    var body: some View {
        let columns = orderColumns()
        let orders = TableOrder.first(7).sorted(by: sort.comparator(columns))
        let open = orders.filter(\.isOpen)
        PantrixDataTable(
            rows: open + orders.filter { !$0.isOpen },
            columns: columns,
            rowKey: { $0.id },
            rowLabel: { $0.customer },
            sort: $sort,
            selected: $chosen,
            rowGroup: { order in
                order.isOpen
                    ? PantrixDataTableGroup(
                        key: "open",
                        header: String(localized: "Open orders"),
                        count: open.count
                    )
                    : PantrixDataTableGroup(
                        key: "closed",
                        header: String(localized: "Come to an end"),
                        count: orders.count - open.count
                    )
            },
            tagKey: "groups"
        )
    }
}

/// The app draws what is in the heading (`groupHeader`): over the orders of a day stand the day's name and what the day
/// came to. The slot is given the group and the rows under the heading; whatever it draws, VoiceOver reads it as a
/// heading.
///
/// A heading is as tall as a row at the least; here the style's `groupMinHeight` makes it lower, and the rows stay as
/// they are. The table is told its height, and so its rows scroll inside it, and the headings go along with them.
private struct DataTableOwnGroupHeaderSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixDataTable(
            rows: TableOrder.all,
            columns: orderColumns(sortable: false),
            rowKey: { $0.id },
            variant: .bordered,
            style: PantrixDataTableStyle(groupMinHeight: 32),
            rowGroup: { PantrixDataTableGroup(key: $0.date, header: $0.date) },
            tagKey: "days",
            groupHeader: { day, orders in
                HStack {
                    PantrixText(day.header, style: theme.typography.label)
                    Spacer()
                    PantrixText("\(orders.map(\.total).reduce(0, +)) ₺", style: theme.typography.code)
                }
            }
        )
        .frame(height: 320)
    }
}

/// A product's projects: every cell is more than plain text. The project column has a tile with a letter, a name and a
/// package name in monospace; the platforms are coloured dots; sampling and retention are a tag each; under the date
/// stands its age. A cell takes any view: the `cell` of a `PantrixDataTableColumn` is a view builder.
///
/// The headers are small capitals set apart: the type is given with `headerTextStyle`, and the headers themselves are
/// written in capitals (the table does not turn a header to capitals by itself: "ı" and "i" do not grow alike in every
/// language). The band behind the header is the `headerContainer` of `PantrixDataTableColors`.
///
/// The two inactive projects are closed (`rowEnabled`): everything the row shows is drawn fainter. A project without an
/// API key has a warning mark beside its count; what the colour says, its name says too.
///
/// Where the table is narrow it becomes a list of records, and each project is drawn with the card given with
/// `listContent`: the name and the status on top, the platforms and the keys under them, the tags and the date at the
/// foot.
private struct DataTableProjectsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixDataTable(
            rows: ShowcaseProject.all,
            columns: columns,
            rowKey: { $0.bundle },
            rowLabel: { $0.name },
            rowEnabled: { $0.isActive },
            variant: .bordered,
            headerTextStyle: theme.smallCapitals,
            colors: PantrixDataTableColors(container: theme.colors.surface, headerContainer: theme.colors.surface),
            tagKey: "projects",
            listContent: { ProjectCard(project: $0) }
        )
    }

    private var columns: [PantrixDataTableColumn<ShowcaseProject>] {
        [
            PantrixDataTableColumn(key: "project", header: String(localized: "PROJECT"), weight: 2.2, minWidth: 230) {
                ProjectName(project: $0)
            },
            PantrixDataTableColumn(key: "platform", header: String(localized: "PLATFORM"), weight: 1.2, minWidth: 160) {
                ProjectPlatforms(platforms: $0.platforms)
            },
            PantrixDataTableColumn(
                key: "keys",
                header: String(localized: "API KEYS"),
                width: 124,
                alignment: .trailing
            ) { ProjectKeys(count: $0.apiKeys) },
            PantrixDataTableColumn(key: "sampling", header: String(localized: "SAMPLING & RETENTION"), width: 208) {
                ProjectLimits(project: $0)
            },
            PantrixDataTableColumn(key: "status", header: String(localized: "STATUS"), width: 116) {
                ProjectState(isActive: $0.isActive)
            },
            PantrixDataTableColumn(
                key: "created",
                header: String(localized: "CREATED"),
                width: 132,
                alignment: .trailing
            ) { project in
                VStack(alignment: .trailing, spacing: 0) {
                    PantrixText(project.created, maxLines: 1)
                    PantrixText(
                        project.age,
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary,
                        maxLines: 1
                    )
                }
            }
        ]
    }
}

/// An app's crash groups: the one seen most on top. The count, users and last seen columns sort; the arrow in the
/// header points down for largest first and up for smallest first. The largest count and the largest number of users
/// are written bold.
///
/// Press the chevron at the row's end: the crash's detail opens under the row, as wide as the table. The chevron stands
/// at the row's end and stays there while the columns scroll sideways; a style says so where it is to stand at the
/// start (`PantrixDataTableStyle(expander: .start)`). In the detail the stack frames are in a monospace block, with the
/// message and the devices the crash is seen on most beside them: side by side where there is room, one under the other
/// where there is not.
///
/// The title over the table and the "how many of how many" note are in the toolbar (`toolbar`). Where the table is
/// narrow each group is a card: the exception's name and place, the severity and status tags under them, and the counts
/// at the foot.
private struct DataTableCrashGroupsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var sort = [PantrixDataTableSort("count", descending: true)]
    @State private var open: Set = ["npe"]

    var body: some View {
        let count = ShowcaseCrash.all.count
        PantrixDataTable(
            rows: ShowcaseCrash.all.sorted(by: sort.comparator(columns)),
            columns: columns,
            rowKey: { $0.id },
            rowLabel: { $0.exception },
            sort: $sort,
            expanded: $open,
            variant: .bordered,
            headerTextStyle: theme.smallCapitals,
            colors: PantrixDataTableColors(container: theme.colors.surface, headerContainer: theme.colors.surface),
            tagKey: "crashes",
            rowDetail: { CrashDetail(crash: $0) },
            toolbar: {
                ShowcaseTitle(
                    title: String(localized: "Crash Groups"),
                    note: String(localized: "Showing \(count) of 312 groups")
                )
            },
            listContent: { CrashCard(crash: $0) }
        )
    }

    private var columns: [PantrixDataTableColumn<ShowcaseCrash>] {
        let mostCrashes = ShowcaseCrash.all.map(\.count).max()
        let mostUsers = ShowcaseCrash.all.map(\.users).max()
        return [
            PantrixDataTableColumn(key: "exception", header: String(localized: "EXCEPTION"), weight: 3, minWidth: 300) {
                CrashName(crash: $0)
            },
            PantrixDataTableColumn(
                key: "count",
                header: String(localized: "COUNT"),
                width: 104,
                alignment: .trailing,
                comparator: { $0.count < $1.count }
            ) { CrashAmount(number: $0.count, isStrong: $0.count == mostCrashes) },
            PantrixDataTableColumn(
                key: "users",
                header: String(localized: "USERS"),
                width: 128,
                alignment: .trailing,
                comparator: { $0.users < $1.users }
            ) { CrashAmount(number: $0.users, isStrong: $0.users == mostUsers) },
            PantrixDataTableColumn(key: "severity", header: String(localized: "SEVERITY"), width: 136) {
                PantrixTag($0.severity.name, tone: $0.severity.tone)
            },
            PantrixDataTableColumn(key: "status", header: String(localized: "STATUS"), width: 148) {
                CrashStatusTag(status: $0.status)
            },
            PantrixDataTableColumn(
                key: "seen",
                header: String(localized: "LAST SEEN"),
                width: 156,
                alignment: .trailing,
                // The one seen last is the largest: fewer minutes ago comes later in the order.
                comparator: { $0.seenMinutes > $1.seenMinutes }
            ) { PantrixText(minutesAgo($0.seenMinutes), color: theme.colors.textSecondary, maxLines: 1) }
        ]
    }
}

/// Captured network requests. The status code stands in its colour, the method in a tag and the address in monospace; a
/// long address shows its start and its end, and is cut in the middle. The duration column has a bar beside the value:
/// a slow request is orange and one that returned an error red, and a slow one has "SLOW" written beside its address.
///
/// The "Table" and "Cards" buttons in the toolbar choose the layout (`layout`): the table is a table at every width and
/// scrolls sideways where it does not fit; the cards are a list of records at every width. In a narrow window the
/// example opens as cards.
///
/// As cards, each request is drawn by `listContent`: on top the status code, the method and the outcome; under them the
/// address; under that the size, the network and the time, with the duration at the end; and at the foot a bar of the
/// duration as wide as the record. The edge around the records, the line between them, the chevron at a record's end
/// and the detail it opens are the table's: both layouts show the same `rowDetail`, and a request that is open in one
/// is open in the other.
///
/// The requests sort by status, duration, size and time: a press on a header puts them in that column's order, another
/// turns the order round, and a third takes it away. As cards they have no header; the names of the columns that sort
/// stand in the strip over the records, and are the same buttons. That is the table's doing: the example gives only the
/// `sort` binding and the columns' `comparator`. Each column compares by the number behind its cell and not by the text
/// in it: as texts, "412 KB" would come before "84 KB". The example opens with the newest request on top.
///
/// In the strip the arrow stands only beside the name of the column the records are ordered by. Where the names do not
/// fit, the strip scrolls sideways, fades towards the end it goes on past, and brings the name of that column into
/// view. The source column sorts too, but in the table alone: the cards do not show the source, and with
/// `showInList: false` its name does not stand in the strip.
///
/// The chevron at the end of a row or of a record opens the request's identifiers and the whole address; the address
/// can be selected and copied. Opening a request closes the one that was open: with `expansion: .single` one row is
/// open at a time. Told nothing, the table keeps every row it opens.
private struct DataTableRequestsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var chosenCards: Bool?
    @State private var sort = [PantrixDataTableSort("time", descending: true)]
    @State private var open: Set = ["req_n18f4c21"]

    var body: some View {
        PantrixDataTable(
            rows: ShowcaseRequest.all.sorted(by: sort.comparator(columns)),
            columns: columns,
            rowKey: { $0.id },
            rowLabel: { $0.url },
            sort: $sort,
            expanded: $open,
            expansion: .single,
            variant: .bordered,
            layout: isInCards ? .list : .table,
            headerTextStyle: theme.smallCapitals,
            colors: PantrixDataTableColors(container: theme.colors.surface, headerContainer: theme.colors.surface),
            tagKey: "requests",
            rowDetail: { RequestDetail(request: $0) },
            toolbar: {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: theme.spacing.md) {
                        title.frame(maxWidth: .infinity, alignment: .leading)
                        layouts
                    }
                    VStack(alignment: .leading, spacing: theme.spacing.sm) {
                        title
                        layouts
                    }
                }
            },
            listContent: { RequestCard(request: $0) }
        )
    }

    private var isInCards: Bool { chosenCards ?? window.isNarrow }

    private var title: some View {
        ShowcaseTitle(
            title: String(localized: "Requests"),
            note: String(localized: "Showing \(ShowcaseRequest.all.count) of 18,402 captured")
        )
    }

    private var layouts: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: false, label: String(localized: "Table"), tagKey: "table"),
                PantrixSegmentOption(value: true, label: String(localized: "Cards"), tagKey: "cards")
            ],
            selected: Binding {
                isInCards
            } set: {
                chosenCards = $0
            },
            fullWidth: false,
            tagKey: "view"
        )
    }

    private var columns: [PantrixDataTableColumn<ShowcaseRequest>] {
        [
            PantrixDataTableColumn(
                key: "status",
                header: String(localized: "STATUS"),
                width: 112,
                comparator: { $0.status < $1.status }
            ) { RequestStatus(status: $0.status) },
            PantrixDataTableColumn(key: "request", header: String(localized: "REQUEST"), weight: 3, minWidth: 280) {
                RequestLine(request: $0)
            },
            .text(key: "source", header: String(localized: "SOURCE"), width: 164, sortable: true, showInList: false) {
                $0.source
            },
            PantrixDataTableColumn(
                key: "duration",
                header: String(localized: "DURATION"),
                width: 168,
                comparator: { $0.millis < $1.millis }
            ) { request in
                HStack(spacing: theme.spacing.sm) {
                    PantrixText(
                        request.duration(in: theme.strings),
                        style: theme.typography.label.merged(with: PantrixTextStyle(weight: .semibold)),
                        textAlign: .trailing,
                        maxLines: 1
                    )
                    .frame(width: 64, alignment: .trailing)
                    DurationBar(request: request)
                }
            },
            .text(
                key: "size",
                header: String(localized: "SIZE"),
                width: 104,
                alignment: .trailing,
                comparator: { $0.bytes < $1.bytes }
            ) { theme.strings.fileSize($0.bytes) },
            PantrixDataTableColumn(
                key: "time",
                header: String(localized: "TIME"),
                width: 112,
                alignment: .trailing,
                // The newer is the larger: the one fewer minutes ago comes later in the order.
                comparator: { $0.minutes > $1.minutes }
            ) { PantrixText(minutesAgo($0.minutes), color: theme.colors.textSecondary, maxLines: 1) }
        ]
    }
}

// MARK: - What the last three tables share

extension PantrixThemeValues {
    /// The type of the headers that are written in capitals: small, set apart, of a medium weight.
    fileprivate var smallCapitals: PantrixTextStyle {
        typography.caption.merged(with: PantrixTextStyle(weight: .medium, letterSpacing: 0.8))
    }
}

/// A toolbar's title and its quiet note: beside the title where there is room, and under it where there is not.
private struct ShowcaseTitle: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let note: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: theme.spacing.md) { words }
            VStack(alignment: .leading, spacing: 0) { words }
        }
        .padding(.vertical, theme.spacing.xs)
    }

    @ViewBuilder
    private var words: some View {
        PantrixText(title, style: theme.typography.title)
        PantrixText(note, style: theme.typography.footnote, color: theme.colors.textSecondary)
    }
}

/// The name of a detail's part, in the headers' type.
private struct SectionLabel: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String

    var body: some View { PantrixText(text, style: theme.smallCapitals, color: theme.colors.textSecondary) }
}

/// How long ago something was: "4 min ago", "2 hr ago".
private func minutesAgo(_ minutes: Int) -> String {
    minutes < 60 ? String(localized: "\(minutes) min ago") : String(localized: "\(minutes / 60) hr ago")
}

// MARK: - Projects

private struct ShowcaseProject {
    let name: String
    let bundle: String
    let platforms: [ShowcasePlatform]
    let apiKeys: Int
    /// The share of the sessions that are kept, out of a hundred.
    let sampling: Int
    let retentionDays: Int
    let isActive: Bool
    let created: String
    let age: String
    /// The role of the theme its tile is painted in.
    let tint: KeyPath<PantrixColors, PantrixColor>

    static var all: [ShowcaseProject] {
        [
            ShowcaseProject(
                name: "Pantrix Shop",
                bundle: "io.pantrix.shop",
                platforms: [.android, .ios],
                apiKeys: 4,
                sampling: 100,
                retentionDays: 90,
                isActive: true,
                created: String(localized: "12 Mar 2024"),
                age: String(localized: "18 months"),
                tint: \.primary
            ),
            ShowcaseProject(
                name: "Pantrix Seller",
                bundle: "io.pantrix.seller",
                platforms: [.android, .ios],
                apiKeys: 3,
                sampling: 100,
                retentionDays: 90,
                isActive: true,
                created: String(localized: "4 Jun 2024"),
                age: String(localized: "15 months"),
                tint: \.success
            ),
            ShowcaseProject(
                name: "Pantrix Courier",
                bundle: "io.pantrix.courier",
                platforms: [.android],
                apiKeys: 2,
                sampling: 10,
                retentionDays: 30,
                isActive: true,
                created: String(localized: "22 Sep 2024"),
                age: String(localized: "11 months"),
                tint: \.warning
            ),
            ShowcaseProject(
                name: "Pantrix Web",
                bundle: "io.pantrix.web",
                platforms: [.web],
                apiKeys: 2,
                sampling: 100,
                retentionDays: 30,
                isActive: true,
                created: String(localized: "8 Jan 2025"),
                age: String(localized: "8 months"),
                tint: \.primary
            ),
            ShowcaseProject(
                name: "Pantrix Pay",
                bundle: "io.pantrix.pay",
                platforms: [.android, .ios, .web],
                apiKeys: 2,
                sampling: 10,
                retentionDays: 90,
                isActive: true,
                created: String(localized: "14 Feb 2025"),
                age: String(localized: "6 months"),
                tint: \.primary
            ),
            ShowcaseProject(
                name: "Pantrix Ops Console",
                bundle: "io.pantrix.ops",
                platforms: [.web],
                apiKeys: 1,
                sampling: 10,
                retentionDays: 30,
                isActive: true,
                created: String(localized: "3 Apr 2025"),
                age: String(localized: "5 months"),
                tint: \.primary
            ),
            ShowcaseProject(
                name: "Pantrix Labs Sandbox",
                bundle: "io.pantrix.labs.sandbox",
                platforms: [.android],
                apiKeys: 0,
                sampling: 10,
                retentionDays: 30,
                isActive: false,
                created: String(localized: "27 May 2025"),
                age: String(localized: "3 months"),
                tint: \.neutral
            ),
            ShowcaseProject(
                name: "Pantrix Kiosk",
                bundle: "io.pantrix.kiosk",
                platforms: [.android],
                apiKeys: 0,
                sampling: 100,
                retentionDays: 30,
                isActive: false,
                created: String(localized: "19 Aug 2025"),
                age: String(localized: "3 weeks"),
                tint: \.neutral
            )
        ]
    }
}

private enum ShowcasePlatform {
    case android, ios, web

    var name: String {
        switch self {
        case .android: "Android"
        case .ios: "iOS"
        case .web: "Web"
        }
    }

    var tint: KeyPath<PantrixColors, PantrixColor> {
        switch self {
        case .android: \.success
        case .ios: \.primary
        case .web: \.warning
        }
    }
}

/// A tile with a letter, the project's name, and under it the package's.
private struct ProjectName: View {
    @Environment(\.pantrixTheme) private var theme
    let project: ShowcaseProject

    var body: some View {
        let role = theme.colors[keyPath: project.tint]
        let letter = project.name.split(separator: " ").last?.prefix(1) ?? ""
        HStack(spacing: theme.spacing.md) {
            PantrixText(
                String(letter),
                style: theme.typography.label.merged(with: PantrixTextStyle(weight: .bold)),
                color: role.onContainer
            )
            .frame(width: 36, height: 36)
            .background(role.container, in: .rect(cornerRadius: 10))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(
                    project.name,
                    style: theme.typography.label.merged(with: PantrixTextStyle(weight: .semibold)),
                    maxLines: 1
                )
                PantrixText(
                    project.bundle,
                    style: theme.typography.code,
                    color: theme.colors.textSecondary,
                    maxLines: 1
                )
            }
        }
    }
}

/// The platforms of a project: up to two, each with its dot and its name, and more of them as their number and their
/// dots. What the dots are, their names say to VoiceOver.
private struct ProjectPlatforms: View {
    @Environment(\.pantrixTheme) private var theme
    let platforms: [ShowcasePlatform]

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            if platforms.count > 2 { PantrixText(theme.strings.number(platforms.count)) }
            ForEach(platforms, id: \.self) { platform in
                HStack(spacing: 6) {
                    Circle().fill(theme.colors[keyPath: platform.tint].color).frame(width: 8, height: 8)
                    if platforms.count <= 2 { PantrixText(platform.name, maxLines: 1) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(platforms.map(\.name).joined(separator: ", "))
    }
}

/// How many API keys a project has, with a warning beside it where it has none.
private struct ProjectKeys: View {
    @Environment(\.pantrixTheme) private var theme
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            PantrixText(
                theme.strings.number(count),
                style: theme.typography.label.merged(with: PantrixTextStyle(weight: .bold))
            )
            if count == 0 {
                PantrixIcon(
                    .warning,
                    accessibilityLabel: String(localized: "No keys"),
                    size: 16,
                    tint: theme.colors.warning.color
                )
            }
        }
    }
}

/// How much of a project's data is kept, and for how long.
private struct ProjectLimits: View {
    @Environment(\.pantrixTheme) private var theme
    let project: ShowcaseProject

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixTag(
                theme.strings.percent(Double(project.sampling) / 100),
                tone: project.sampling == 100 ? .success : .warning
            )
            PantrixTag(
                String(localized: "\(project.retentionDays)d"),
                tone: project.retentionDays >= 90 ? .info : .neutral,
                icon: .inbox
            )
        }
        .fixedSize()
    }
}

/// Whether a project is active.
private struct ProjectState: View {
    let isActive: Bool

    var body: some View {
        PantrixTag(
            isActive ? String(localized: "Active") : String(localized: "Inactive"),
            tone: isActive ? .success : .neutral,
            dot: true
        )
    }
}

/// A project in the list of records: the name and the status on top, the platforms and the keys under them, the tags
/// and the date at the foot.
private struct ProjectCard: View {
    @Environment(\.pantrixTheme) private var theme
    let project: ShowcaseProject

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: theme.spacing.md) {
                ProjectName(project: project).frame(maxWidth: .infinity, alignment: .leading)
                ProjectState(isActive: project.isActive).fixedSize()
            }
            HStack(spacing: theme.spacing.md) {
                ProjectPlatforms(platforms: project.platforms).frame(maxWidth: .infinity, alignment: .leading)
                PantrixText(
                    String(localized: "API keys"),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
                ProjectKeys(count: project.apiKeys)
            }
            FlowRow(spacing: theme.spacing.sm) {
                ProjectLimits(project: project)
                PantrixText(
                    "\(project.created) · \(project.age)",
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
            }
        }
    }
}

// MARK: - Crash groups

private struct ShowcaseCrash {
    let id: String
    let exception: String
    let location: String
    let count: Int
    let users: Int
    let severity: CrashSeverity
    let status: CrashStatus
    let seenMinutes: Int
    let message: String

    static let all = [
        ShowcaseCrash(
            id: "npe",
            exception: "java.lang.NullPointerException",
            location: "com.pantrix.checkout.CartFragment.onBindViewHolder",
            count: 4812,
            users: 1204,
            severity: .fatal,
            status: .open,
            seenMinutes: 4,
            message: """
                Attempt to invoke virtual method 'java.lang.String com.pantrix.model.CartLine.getSku()' on a null \
                object reference
                """
        ),
        ShowcaseCrash(
            id: "ise",
            exception: "java.lang.IllegalStateException",
            location: "com.pantrix.payment.PaymentSheet.commitTransaction",
            count: 2966,
            users: 884,
            severity: .fatal,
            status: .investigating,
            seenMinutes: 12,
            message: "Can not perform this action after onSaveInstanceState"
        ),
        ShowcaseCrash(
            id: "anr_input",
            exception: "ANR: Input dispatching timed out",
            location: "com.pantrix.home.HomeActivity.onCreate",
            count: 2184,
            users: 1912,
            severity: .anr,
            status: .open,
            seenMinutes: 21,
            message: "Input dispatching timed out: waited 5008ms for MotionEvent"
        ),
        ShowcaseCrash(
            id: "sigsegv",
            exception: "EXC_BAD_ACCESS (SIGSEGV)",
            location: "Pantrix.ProductGalleryView.layoutSubviews",
            count: 1740,
            users: 662,
            severity: .fatal,
            status: .open,
            seenMinutes: 38,
            message: "KERN_INVALID_ADDRESS at 0x0000000000000010"
        ),
        ShowcaseCrash(
            id: "cme",
            exception: "java.util.ConcurrentModificationException",
            location: "com.pantrix.sync.OrderSyncWorker.doWork",
            count: 1402,
            users: 517,
            severity: .nonFatal,
            status: .investigating,
            seenMinutes: 52,
            message: "java.util.ArrayList$Itr.checkForComodification"
        ),
        ShowcaseCrash(
            id: "sqlite_full",
            exception: "android.database.sqlite.SQLiteFullException",
            location: "com.pantrix.data.CatalogDao.insertAll",
            count: 1118,
            users: 396,
            severity: .fatal,
            status: .open,
            seenMinutes: 60,
            message: "database or disk is full (code 13 SQLITE_FULL)"
        ),
        ShowcaseCrash(
            id: "oom",
            exception: "java.lang.OutOfMemoryError",
            location: "com.pantrix.media.ImageLoader.decodeBitmap",
            count: 964,
            users: 802,
            severity: .fatal,
            status: .open,
            seenMinutes: 75,
            message: "Failed to allocate a 48771084 byte allocation with 16777216 free bytes"
        ),
        ShowcaseCrash(
            id: "ns_invalid",
            exception: "NSInvalidArgumentException",
            location: "Pantrix.CheckoutCoordinator.presentSheet",
            count: 812,
            users: 254,
            severity: .fatal,
            status: .resolved,
            seenMinutes: 120,
            message: "Application tried to present modally a view controller that is already being presented"
        ),
        ShowcaseCrash(
            id: "http_503",
            exception: "retrofit2.HttpException: HTTP 503",
            location: "com.pantrix.network.ApiClient.execute",
            count: 704,
            users: 611,
            severity: .nonFatal,
            status: .investigating,
            seenMinutes: 135,
            message: "HTTP 503 Service Unavailable"
        ),
        ShowcaseCrash(
            id: "anr_broadcast",
            exception: "ANR: Broadcast of Intent",
            location: "com.pantrix.push.NotificationReceiver.onReceive",
            count: 596,
            users: 428,
            severity: .anr,
            status: .open,
            seenMinutes: 180,
            message: "Broadcast of Intent { act=com.google.android.c2dm.intent.RECEIVE } timed out"
        ),
        ShowcaseCrash(
            id: "security",
            exception: "java.lang.SecurityException",
            location: "com.pantrix.location.StorePickerFragment.requestFix",
            count: 431,
            users: 158,
            severity: .nonFatal,
            status: .ignored,
            seenMinutes: 300,
            message: "Client must have ACCESS_FINE_LOCATION permission to request PRIORITY_HIGH_ACCURACY locations"
        ),
        ShowcaseCrash(
            id: "kotlin_npe",
            exception: "kotlin.KotlinNullPointerException",
            location: "com.pantrix.profile.AddressBookViewModel.select",
            count: 388,
            users: 141,
            severity: .fatal,
            status: .open,
            seenMinutes: 360,
            message: "Required value was null"
        )
    ]
}

private enum CrashSeverity {
    case fatal, anr, nonFatal

    var name: String {
        switch self {
        case .fatal: String(localized: "Fatal")
        case .anr: "ANR"
        case .nonFatal: String(localized: "Non-fatal")
        }
    }

    var tone: PantrixTagTone {
        switch self {
        case .fatal: .danger
        case .anr: .info
        case .nonFatal: .warning
        }
    }
}

private enum CrashStatus {
    case open, investigating, resolved, ignored

    var name: String {
        switch self {
        case .open: String(localized: "Open")
        case .investigating: String(localized: "Investigating")
        case .resolved: String(localized: "Resolved")
        case .ignored: String(localized: "Ignored")
        }
    }

    var tone: PantrixTagTone {
        switch self {
        case .open, .ignored: .neutral
        case .investigating: .primary
        case .resolved: .success
        }
    }
}

/// An exception's name in monospace, and under it where it was thrown.
private struct CrashName: View {
    @Environment(\.pantrixTheme) private var theme
    let crash: ShowcaseCrash

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(crash.exception, style: theme.typography.code, maxLines: 1)
            PantrixText(
                crash.location,
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                maxLines: 1
            )
        }
    }
}

/// A number of a column, bold where it is the column's largest.
private struct CrashAmount: View {
    @Environment(\.pantrixTheme) private var theme
    let number: Int
    let isStrong: Bool

    var body: some View {
        PantrixText(
            theme.strings.decimal(Double(number)),
            style: theme.typography.label.merged(with: PantrixTextStyle(weight: isStrong ? .bold : .medium)),
            maxLines: 1
        )
    }
}

/// How a crash group stands: a quiet, outlined tag in the page's own colours, where the dot alone wears the state's, so
/// that a full table stays calm.
private struct CrashStatusTag: View {
    @Environment(\.pantrixTheme) private var theme
    let status: CrashStatus

    var body: some View {
        PantrixTag(
            status.name,
            tone: status.tone,
            variant: .outline,
            dot: true,
            colors: PantrixTagColors(
                content: theme.colors.textPrimary,
                border: theme.colors.divider,
                dot: status == .ignored ? theme.colors.disabledContent : nil
            )
        )
    }
}

/// A crash's detail: the stack frames and what can be done on one side, the message and the devices on the other. The
/// two stand side by side where both fit, and one under the other where they do not.
private struct CrashDetail: View {
    /// The devices a crash is seen on most, and how many of a hundred crashes each has.
    private static let devices: KeyValuePairs = [
        "Samsung Galaxy A54 · Android 13": 41,
        "Xiaomi Redmi Note 12 · Android 12": 23,
        "Samsung Galaxy S21 · Android 14": 11
    ]

    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    let crash: ShowcaseCrash

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: theme.spacing.xl) {
                frames.frame(minWidth: 300, idealWidth: 300, maxWidth: .infinity, alignment: .leading)
                facts.frame(minWidth: 260, idealWidth: 260, maxWidth: .infinity, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                frames
                facts
            }
        }
    }

    private var frames: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            SectionLabel(text: String(localized: "STACK FRAME"))
            CrashFrames(crash: crash)
            FlowRow(spacing: theme.spacing.sm) {
                PantrixButton(
                    String(localized: "Show details"),
                    variant: .outline,
                    size: .small,
                    tagKey: "details_\(crash.id)"
                ) {
                    log(String(localized: "\(crash.exception): details asked for"))
                }
                PantrixButton(
                    String(localized: "Ignore"),
                    variant: .text,
                    size: .small,
                    tagKey: "ignore_\(crash.id)"
                ) {
                    log(String(localized: "\(crash.exception): ignored"))
                } leadingIcon: {
                    PantrixIcon(.eyeOff)
                }
            }
        }
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            SectionLabel(text: String(localized: "MESSAGE"))
            PantrixText(crash.message)
            SectionLabel(text: String(localized: "DEVICE")).padding(.top, theme.spacing.xs)
            ForEach(Self.devices, id: \.key) { device, share in
                HStack(spacing: theme.spacing.sm) {
                    PantrixText(device, maxLines: 1).frame(maxWidth: .infinity, alignment: .leading)
                    PantrixText(theme.strings.percent(Double(share) / 100), color: theme.colors.textSecondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// The first three stack frames in monospace, on a soft fill of their own.
private struct CrashFrames: View {
    @Environment(\.pantrixTheme) private var theme
    let crash: ShowcaseCrash

    var body: some View {
        let owner = crash.location.split(separator: ".").dropLast().last ?? ""
        let frames = [
            "\(crash.location) (\(owner).kt:184)",
            "androidx.recyclerview.widget.RecyclerView$Adapter.bindViewHolder (RecyclerView.java:7532)",
            "com.pantrix.checkout.CartLineAdapter.submitList (CartLineAdapter.kt:61)"
        ]
        VStack(alignment: .leading, spacing: 6) {
            ForEach(frames, id: \.self) { frame in
                PantrixText(
                    "at \(frame)",
                    style: theme.typography.code,
                    color: theme.colors.neutral.onContainer,
                    maxLines: 1
                )
            }
        }
        .padding(.horizontal, theme.spacing.lg)
        .padding(.vertical, theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.neutral.container, in: .rect(cornerRadius: 12))
    }
}

/// A crash group in the list of records: the name and the place, the tags and when it was last seen, and the counts.
private struct CrashCard: View {
    @Environment(\.pantrixTheme) private var theme
    let crash: ShowcaseCrash

    var body: some View {
        let count = theme.strings.decimal(Double(crash.count))
        let users = theme.strings.decimal(Double(crash.users))
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            CrashName(crash: crash)
            FlowRow(spacing: theme.spacing.sm) {
                PantrixTag(crash.severity.name, tone: crash.severity.tone)
                CrashStatusTag(status: crash.status)
                quiet(minutesAgo(crash.seenMinutes))
            }
            quiet(String(localized: "\(count) crashes · \(users) users"))
        }
    }

    private func quiet(_ text: String) -> some View {
        PantrixText(text, style: theme.typography.footnote, color: theme.colors.textSecondary)
    }
}

// MARK: - Requests

private struct ShowcaseRequest {
    let id: String
    let status: Int
    let method: String
    let url: String
    let source: String
    let millis: Int
    let bytes: Int
    let minutes: Int
    var network = "Wi-Fi"

    var isSlow: Bool { millis >= 2000 }
    var hasFailed: Bool { status >= 400 }

    /// How long it took: in milliseconds under a second, and in seconds over it.
    func duration(in strings: PantrixStrings) -> String {
        guard millis >= 1000 else { return String(localized: "\(millis) ms") }
        let seconds = strings.decimal(Double(millis) / 1000, minFractionDigits: 2)
        return String(localized: "\(seconds) s")
    }

    static let all = [
        ShowcaseRequest(
            id: "req_n18f4c21",
            status: 200,
            method: "GET",
            url: "api.shop.example/v3/catalog/facets?category=grocery&locale=tr-TR&page=2",
            source: "CatalogRepository",
            millis: 284,
            bytes: 38_400,
            minutes: 2
        ),
        ShowcaseRequest(
            id: "req_p27c9d04",
            status: 201,
            method: "POST",
            url: "api.shop.example/v3/cart/lines?cartId=8f21ac&source=product-detail",
            source: "CartRepository",
            millis: 412,
            bytes: 1_200,
            minutes: 2
        ),
        ShowcaseRequest(
            id: "req_q51a77be",
            status: 503,
            method: "GET",
            url: "api.shop.example/v3/checkout/quote?cartId=8f21ac&promo=WELCOME10",
            source: "QuoteRepository",
            millis: 4020,
            bytes: 400,
            minutes: 2
        ),
        ShowcaseRequest(
            id: "req_i90e3f12",
            status: 200,
            method: "GET",
            url: "cdn.shop.example/products/SH-2841/hero-large.webp?v=1842&fit=cover",
            source: "ImageLoader",
            millis: 1180,
            bytes: 412_000,
            minutes: 3,
            network: "5G"
        ),
        ShowcaseRequest(
            id: "req_a44d0c6a",
            status: 401,
            method: "POST",
            url: "api.shop.example/v3/auth/refresh?grant=refresh_token&client=android",
            source: "AuthInterceptor",
            millis: 196,
            bytes: 600,
            minutes: 3
        ),
        ShowcaseRequest(
            id: "req_o73b21d9",
            status: 200,
            method: "GET",
            url: "api.shop.example/v3/orders?status=open&limit=25&cursor=eyJpZCI6MTIzfQ",
            source: "OrdersViewModel",
            millis: 642,
            bytes: 84_100,
            minutes: 4,
            network: "4G"
        ),
        ShowcaseRequest(
            id: "req_d08f5a37",
            status: 204,
            method: "DELETE",
            url: "api.shop.example/v3/cart/lines/SH-2841?cartId=8f21ac&reason=user",
            source: "CartRepository",
            millis: 231,
            bytes: 0,
            minutes: 4
        ),
        ShowcaseRequest(
            id: "req_s62c18f0",
            status: 200,
            method: "GET",
            url: "api.shop.example/v3/search?q=zeytinyagi&facets=brand,price&page=1&sort=relevance",
            source: "SearchViewModel",
            millis: 2280,
            bytes: 56_800,
            minutes: 5,
            network: "5G"
        ),
        ShowcaseRequest(
            id: "req_u15e9b42",
            status: 200,
            method: "GET",
            url: "api.shop.example/v3/users/me/addresses?include=default",
            source: "ProfileRepository",
            millis: 158,
            bytes: 2_900,
            minutes: 6
        ),
        ShowcaseRequest(
            id: "req_t39a6c58",
            status: 500,
            method: "POST",
            url: "api.shop.example/v3/payments/intents?provider=card&installments=3",
            source: "PaymentRepository",
            millis: 936,
            bytes: 900,
            minutes: 7,
            network: "4G"
        )
    ]
}

/// A status code in its colour, with a dot: green for 2xx, orange for 4xx, red for 5xx.
private struct RequestStatus: View {
    @Environment(\.pantrixTheme) private var theme
    let status: Int

    var body: some View {
        let colors = theme.colors
        let role = status >= 500 ? colors.danger : status >= 400 ? colors.warning : colors.success
        HStack(spacing: theme.spacing.sm) {
            Circle().fill(role.color).frame(width: 8, height: 8)
            PantrixText("\(status)", style: theme.typography.code, color: role.color, maxLines: 1)
        }
    }
}

/// A request's method in a tag of its own tone.
private struct RequestMethod: View {
    let method: String

    var body: some View {
        PantrixTag(method, tone: method == "POST" ? .success : method == "DELETE" ? .danger : .info).fixedSize()
    }
}

/// A request in the table: its method, its address, and a tag where it is slow.
private struct RequestLine: View {
    @Environment(\.pantrixTheme) private var theme
    let request: ShowcaseRequest

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            RequestMethod(method: request.method)
            PantrixText(request.url, style: theme.typography.code, maxLines: 1, overflow: .middle)
                .frame(maxWidth: .infinity, alignment: .leading)
            if request.isSlow { PantrixTag(String(localized: "SLOW"), tone: .warning).fixedSize() }
        }
    }
}

/// A bar that is filled by a request's share of the longest one's time: orange for a slow request, red for one that
/// failed.
private struct DurationBar: View {
    @Environment(\.pantrixTheme) private var theme
    let request: ShowcaseRequest
    var height: CGFloat = 4

    var body: some View {
        let colors = theme.colors
        let role = request.isSlow ? colors.warning : request.hasFailed ? colors.danger : colors.primary
        let longest = ShowcaseRequest.all.map(\.millis).max() ?? request.millis
        let share = max(0.06, Double(request.millis) / Double(longest))
        Capsule().fill(colors.neutral.container).frame(height: height)
            .overlay(alignment: .leading) {
                GeometryReader { room in Capsule().fill(role.color).frame(width: room.size.width * share) }
            }
            .accessibilityHidden(true)
    }
}

/// A request's detail: its identifiers in a box, as many side by side as fit, and under it the whole address.
private struct RequestDetail: View {
    @Environment(\.pantrixTheme) private var theme
    let request: ShowcaseRequest

    private var identifiers: KeyValuePairs<String, String> {
        [
            String(localized: "Request"): request.id,
            String(localized: "Trace"): "4bf92f3577b34da6",
            String(localized: "Session"): "ses_a3f21c4d",
            String(localized: "User"): "u_84f21a",
            String(localized: "Device"): "dev_9c14be",
            String(localized: "Build"): "4.2.1 (1842)"
        ]
    }

    var body: some View {
        let neutral = theme.colors.neutral
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            SectionLabel(text: String(localized: "IDENTIFIERS"))
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 200), spacing: theme.spacing.xl)],
                spacing: theme.spacing.sm
            ) {
                ForEach(identifiers, id: \.key) { name, value in
                    HStack(spacing: theme.spacing.sm) {
                        PantrixText(name, color: neutral.onContainer.opacity(0.7))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        PantrixText(value, style: theme.typography.code, color: neutral.onContainer, maxLines: 1)
                            .fixedSize()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, theme.spacing.lg)
            .padding(.vertical, theme.spacing.md)
            .background(neutral.container, in: .rect(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(theme.colors.divider) }
            PantrixText(
                "https://\(request.url)",
                style: theme.typography.code,
                color: theme.colors.textSecondary,
                selectable: true
            )
        }
    }
}

/// A request in the list of records: the status code, the method and the outcome on top, the address under them, then
/// the size, the network, the time and the duration, and at the foot the duration's bar.
private struct RequestCard: View {
    @Environment(\.pantrixTheme) private var theme
    let request: ShowcaseRequest

    var body: some View {
        let size = theme.strings.fileSize(request.bytes)
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: theme.spacing.sm) {
                RequestStatus(status: request.status)
                RequestMethod(method: request.method)
                Spacer(minLength: 0)
                PantrixTag(
                    request.hasFailed ? String(localized: "FAIL") : "OK",
                    tone: request.hasFailed ? .danger : .success
                )
            }
            PantrixText(request.url, style: theme.typography.code, maxLines: 1, overflow: .middle)
            HStack(spacing: theme.spacing.md) {
                PantrixText(
                    "\(size) · \(request.network) · \(minutesAgo(request.minutes))",
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary,
                    maxLines: 1
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                PantrixText(
                    request.duration(in: theme.strings),
                    style: theme.typography.label.merged(with: PantrixTextStyle(weight: .bold)),
                    maxLines: 1
                )
            }
            DurationBar(request: request, height: 6)
        }
    }
}
