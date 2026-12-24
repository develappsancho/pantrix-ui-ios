import PantrixFoundation
import SwiftUI

/// One column of a `PantrixDataTable`: its header, how wide it is, and what a row shows in it.
///
///     PantrixDataTableColumn(key: "state", header: "State", width: 120) { order in PantrixTag(order.state) }
///
/// A column of plain text is written shorter with `text(key:header:…)`. A column given a `width` is that wide. One
/// given none shares what the fixed columns leave, by its `weight`, and is no narrower than `minWidth`. One that
/// `fitsContent` is as wide as what it holds. Where the columns do not fit at their least widths the table scrolls
/// sideways.
@MainActor
public struct PantrixDataTableColumn<Row> {
    /// What tells this column from the others, the same in every language.
    public let key: String
    /// The column's name, written over the rows and before each value in the list a narrow table becomes.
    public let header: String
    /// A fixed width, or nil for a share of what is left.
    public let width: CGFloat?
    /// This column's share of what the fixed columns leave.
    public let weight: CGFloat
    /// The least width of a column that shares, or nil for the style's `columnMinWidth`.
    public let minWidth: CGFloat?
    /// Where the header and what a row shows stand in the column.
    public let alignment: HorizontalAlignment
    /// Whether a press on the header asks for the rows in this column's order.
    public let sortable: Bool
    /// Whether one row comes before another by this column, smallest first.
    public let comparator: ((Row, Row) -> Bool)?
    /// Whether the column stays at an edge while the others scroll sideways.
    public let pin: PantrixDataTablePin
    /// Whether the column's width can be dragged at the end of its header.
    public let resizable: Bool
    /// Whether the column is in the list a narrow table becomes.
    public let showInList: Bool
    /// What the column's header is tinted with.
    public let tone: PantrixDataTableTone?
    /// A second, smaller line under the header in the table.
    public let subtitle: String?
    /// How many columns a row's cell here stands across.
    public let span: ((Row) -> Int)?
    /// Whether the column is as wide as what it holds.
    public let fitsContent: Bool
    /// What a row shows in this column.
    public let cell: (Row) -> AnyView
    /// What a row shows in a column of plain text, or nil for one that draws its cells its own way.
    private(set) var words: ((Row) -> String)?

    /// Whether a press on the header asks for the rows in this column's order.
    var sorts: Bool { sortable || comparator != nil }

    /// - Parameters:
    ///   - key: What tells this column from the others, the same in every language. No two of a table have one key.
    ///   - header: The column's name. It is written as given.
    ///   - width: A fixed width, or nil for a share of what is left.
    ///   - weight: This column's share of what the fixed columns leave.
    ///   - minWidth: The least width of a column that shares: the style's `columnMinWidth` unless given.
    ///   - alignment: Where the header and what a row shows stand in the column. Numbers end at its end.
    ///   - sortable: Whether a press on the header asks for the rows in this column's order. One with a `comparator` is
    ///     sortable without it.
    ///   - comparator: Whether one row comes before another by this column, smallest first, for a screen that orders
    ///     its rows itself.
    ///   - pin: Whether the column stays at an edge while the others scroll sideways.
    ///   - resizable: Whether the column's width can be dragged at the end of its header with a pointer, and set by a
    ///     keyboard and a screen reader.
    ///   - showInList: Whether the column is in the list a narrow table becomes.
    ///   - tone: What the column's header is tinted with.
    ///   - subtitle: A second, smaller line under the header in the table: what kind of values the column holds.
    ///   - span: How many columns a row's cell here stands across: itself and the ones drawn after it. The cells it
    ///     covers are not drawn in that row. A span stays within the columns pinned to the same edge, or within the
    ///     ones that scroll.
    ///   - fitsContent: Whether the column is as wide as its header and the widest of its rows' cells. Each cell is
    ///     made once more to be measured: for a page of rows, not for thousands.
    ///   - cell: What a row shows in this column. A screen reader reads it as one thing.
    public init(
        key: String,
        header: String,
        width: CGFloat? = nil,
        weight: CGFloat = 1,
        minWidth: CGFloat? = nil,
        alignment: HorizontalAlignment = .leading,
        sortable: Bool = false,
        comparator: ((Row, Row) -> Bool)? = nil,
        pin: PantrixDataTablePin = .none,
        resizable: Bool = false,
        showInList: Bool = true,
        tone: PantrixDataTableTone? = nil,
        subtitle: String? = nil,
        span: ((Row) -> Int)? = nil,
        fitsContent: Bool = false,
        @ViewBuilder cell: @escaping (Row) -> some View
    ) {
        precondition(weight > 0, "A column's weight is its share of the table's width, more than nothing.")
        self.key = key
        self.header = header
        self.width = width
        self.weight = weight
        self.minWidth = minWidth
        self.alignment = alignment
        self.sortable = sortable
        self.comparator = comparator
        self.pin = pin
        self.resizable = resizable
        self.showInList = showInList
        self.tone = tone
        self.subtitle = subtitle
        self.span = span
        self.fitsContent = fitsContent
        self.cell = { AnyView(cell($0)) }
    }

    /// A column of plain text, cut where it is too long, that orders the rows by it.
    ///
    ///     .text(key: "customer", header: "Customer", sortable: true) { $0.customer }
    ///
    /// Given `sortable` and no `comparator`, it orders the rows by the text without regard to case. A column of numbers
    /// written as text names its own: as texts, `10` comes before `9`.
    ///
    /// - Parameters:
    ///   - key: What tells this column from the others, the same in every language.
    ///   - header: The column's name.
    ///   - width: A fixed width, or nil for a share of what is left.
    ///   - weight: This column's share of what the fixed columns leave.
    ///   - minWidth: The least width of a column that shares.
    ///   - alignment: Where the header and what a row shows stand in the column.
    ///   - sortable: Whether a press on the header asks for the rows in this column's order.
    ///   - comparator: Whether one row comes before another by this column, smallest first.
    ///   - pin: Whether the column stays at an edge while the others scroll sideways.
    ///   - resizable: Whether the column's width can be dragged at the end of its header.
    ///   - showInList: Whether the column is in the list a narrow table becomes.
    ///   - tone: What the column's header is tinted with.
    ///   - maxLines: How many lines a row's text has at the most.
    ///   - textOrder: How two texts compare: a language's own order, as `PantrixLocale.textOrder` gives it.
    ///   - subtitle: A second, smaller line under the header in the table.
    ///   - fitsContent: Whether the column is as wide as its header and its widest text.
    ///   - text: What a row shows in this column.
    public static func text(
        key: String,
        header: String,
        width: CGFloat? = nil,
        weight: CGFloat = 1,
        minWidth: CGFloat? = nil,
        alignment: HorizontalAlignment = .leading,
        sortable: Bool = false,
        comparator: ((Row, Row) -> Bool)? = nil,
        pin: PantrixDataTablePin = .none,
        resizable: Bool = false,
        showInList: Bool = true,
        tone: PantrixDataTableTone? = nil,
        maxLines: Int = 1,
        textOrder: ((String, String) -> ComparisonResult)? = nil,
        subtitle: String? = nil,
        fitsContent: Bool = false,
        text: @escaping (Row) -> String
    ) -> PantrixDataTableColumn {
        let byText: (Row, Row) -> Bool = { first, second in
            if let textOrder { return textOrder(text(first), text(second)) == .orderedAscending }
            return text(first).lowercased() < text(second).lowercased()
        }
        var column = PantrixDataTableColumn(
            key: key,
            header: header,
            width: width,
            weight: weight,
            minWidth: minWidth,
            alignment: alignment,
            sortable: sortable,
            comparator: comparator ?? (sortable ? byText : nil),
            pin: pin,
            resizable: resizable,
            showInList: showInList,
            tone: tone,
            subtitle: subtitle,
            fitsContent: fitsContent
        ) { row in CellText(text: text(row), alignment: alignment, maxLines: maxLines) }
        column.words = text
        return column
    }
}

/// A row's text in a column of plain text: the control label's type, cut where it is too long.
private struct CellText: View {
    let text: String
    let alignment: HorizontalAlignment
    let maxLines: Int
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(text, style: theme.typography.label, textAlign: alignment.ofText, maxLines: maxLines)
    }
}

extension HorizontalAlignment {
    /// How a text of several lines is set in a column that stands at this side.
    var ofText: TextAlignment { self == .trailing ? .trailing : self == .center ? .center : .leading }

    /// Where what a cell shows stands in it: at the column's side, and half way down the row.
    var inACell: Alignment { Alignment(horizontal: self, vertical: .center) }
}

extension [PantrixDataTableSort] {
    /// The column whose name a strip brings into view when the order becomes this one, or nil where it brings none: the
    /// first of the order at first, and after that the first that came into it or was turned round.
    func nameToShow(before: [PantrixDataTableSort]?) -> String? {
        guard let before else { return first?.columnKey }
        return first { !before.contains($0) }?.columnKey
    }
}
