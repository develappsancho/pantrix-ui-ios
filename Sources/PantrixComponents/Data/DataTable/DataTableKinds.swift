import PantrixFoundation
import SwiftUI

/// How much is drawn around the rows of a `PantrixDataTable`.
public enum PantrixDataTableVariant: CaseIterable, Hashable, Sendable {
    /// A line between one row and the next, and nothing around the table: for one inside a card or on a page.
    case plain
    /// One edge around the whole table, with a line between the rows inside it.
    case bordered
    /// That edge, and a line between the columns as well: for a dense report.
    case grid
}

/// Whether a `PantrixDataTable` is drawn as a table or as a list of records.
public enum PantrixDataTableLayout: CaseIterable, Hashable, Sendable {
    /// A table where there is room for one, and a list where the table is narrower than the style's `compactWidth`.
    case auto
    /// Always a table: its columns keep their least widths and scroll sideways.
    case table
    /// Always a list: each record a block of its own, a column's header before each of its values.
    case list
}

/// How many rows of a `PantrixDataTable` can be chosen at a time.
public enum PantrixDataTableSelection: CaseIterable, Hashable, Sendable {
    /// Any number, each by a checkbox of its own, and all of them at once by the one in the header.
    case multiple
    /// One, by a radio button: choosing another lets the first go.
    case single
}

/// How many rows of a `PantrixDataTable` can be open at a time.
public enum PantrixDataTableExpansion: CaseIterable, Hashable, Sendable {
    /// Any number: a row stays open until its own chevron closes it.
    case multiple
    /// One: opening another closes the one that was open.
    case single
}

/// Where the button that opens a row of a `PantrixDataTable` stands.
public enum PantrixDataTableExpander: CaseIterable, Hashable, Sendable {
    /// Before the first column, after the box that chooses the row.
    case start
    /// After the last column, where it stays while the columns scroll.
    case end
}

/// What the header of a column that sorts shows while the rows are not in its order.
public enum PantrixDataTableSortMark: CaseIterable, Hashable, Sendable {
    /// Nothing until a pointer or the focus is on it, when the arrow shows faintly which way a press would order.
    case onHover
    /// A mark of both ways, on every header that sorts.
    case always
}

/// Where the arrow of a column's order stands by its name.
public enum PantrixDataTableSortArrowPlace: CaseIterable, Hashable, Sendable {
    /// On the side of the name away from the column's edge, so that the name stands over the column's values.
    case inner
    /// After the name in every column.
    case afterName
}

/// Which way the chevron that opens a row points.
public enum PantrixDataTableChevron: CaseIterable, Hashable, Sendable {
    /// Down while the row is closed, and up once it is open.
    case down
    /// Along the row, towards its end, while it is closed, and down once it is open, as a tree's branch points.
    case along
}

/// What a row of a `PantrixDataTable` means, or the header of a column: drawn as the soft fill of one of the theme's
/// roles, written in the colour the theme pairs with it. What it means stands in the row as words too.
public enum PantrixDataTableTone: CaseIterable, Hashable, Sendable {
    /// Something worth knowing that is neither good nor bad.
    case info
    /// Something that worked or is well.
    case success
    /// Something to look at before it becomes a problem.
    case warning
    /// Something that failed, or is overdue.
    case danger
    /// Set apart without a judgement in it: a row of totals.
    case neutral

    /// The role of the theme the tone is drawn in.
    func role(in theme: PantrixColors) -> PantrixColor {
        switch self {
        case .info: theme.info
        case .success: theme.success
        case .warning: theme.warning
        case .danger: theme.danger
        case .neutral: theme.neutral
        }
    }
}

/// Where a column of a `PantrixDataTable` stands while the others scroll sideways.
public enum PantrixDataTablePin: CaseIterable, Hashable, Sendable {
    /// With the others.
    case none
    /// At the table's start, before every column that scrolls: the column that names a row.
    case start
    /// At the table's end, after every column that scrolls: a row's actions.
    case end
}

/// One cell of a `PantrixDataTable`: the value of one row in one column.
public struct PantrixDataTableCell: Hashable, Sendable {
    /// The key of the row, as the table's `rowKey` gives it.
    public var row: String
    /// The key of the column.
    public var column: String

    /// - Parameters:
    ///   - row: The key of the row, as the table's `rowKey` gives it.
    ///   - column: The key of the column.
    public init(row: String, column: String) {
        self.row = row
        self.column = column
    }
}

/// Which column the rows of a `PantrixDataTable` are in the order of, and which way round.
public struct PantrixDataTableSort: Hashable, Sendable {
    /// The key of the column.
    public var columnKey: String
    /// Whether the largest comes first.
    public var descending: Bool

    /// - Parameters:
    ///   - columnKey: The key of the column.
    ///   - descending: Whether the largest comes first.
    public init(_ columnKey: String, descending: Bool = false) {
        self.columnKey = columnKey
        self.descending = descending
    }
}

extension [PantrixDataTableSort] {
    /// Whether one row comes before another in this order, for `sorted(by:)`: by the first column named, and where that
    /// says they are equal by the next. A column that names no `comparator` says nothing.
    ///
    ///     PantrixDataTable(rows: orders.sorted(by: sort.comparator(columns)), columns: columns, sort: $sort)
    ///
    /// - Parameter columns: The table's columns.
    @MainActor
    public func comparator<Row>(_ columns: [PantrixDataTableColumn<Row>]) -> (Row, Row) -> Bool {
        let each = compactMap { sort -> ((Row, Row) -> Bool)? in
            guard let comes = columns.first(where: { $0.key == sort.columnKey })?.comparator else { return nil }
            return sort.descending ? { comes($1, $0) } : comes
        }
        return { first, second in
            for comes in each {
                if comes(first, second) { return true }
                if comes(second, first) { return false }
            }
            return false
        }
    }

    /// The order a press on a header asks for: smallest first, then largest first, then none. With several columns the
    /// others stay as they are, and one that comes in is the last to say.
    func pressed(_ column: String, isMultiple: Bool) -> [PantrixDataTableSort] {
        let now = first { $0.columnKey == column }
        let next: PantrixDataTableSort? =
            switch now?.descending {
            case nil: PantrixDataTableSort(column)
            case false?: PantrixDataTableSort(column, descending: true)
            default: nil
            }
        guard isMultiple else { return [next].compactMap(\.self) }
        if now == nil { return self + [next].compactMap(\.self) }
        return compactMap { $0.columnKey == column ? next : $0 }
    }
}
