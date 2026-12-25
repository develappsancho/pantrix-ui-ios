import SwiftUI

/// What a `PantrixDataTable` tells a screen, and how the screen moves it: how far the columns are scrolled sideways,
/// the widths they were given by a drag, and the row or the column that is to be brought into view.
///
/// ```swift
/// @State private var table = PantrixDataTableState()
///
/// PantrixDataTable(rows: orders, columns: columns, state: table)
/// PantrixButton("Total") { table.scrollToColumn("total") }
/// PantrixButton("Reset") { table.columnWidths = [:] }
/// ```
///
/// One state is one table's.
@Observable
@MainActor
public final class PantrixDataTableState {
    struct Wanted: Equatable {
        let row: String
        let time: Int
    }

    /// The widths columns were given after the table laid them out, by their keys: by a drag at the end of a resizable
    /// column's header, by a keyboard or a screen reader there, or by the screen, which may write them. Set to no
    /// widths, every column goes back to the width the table makes it.
    public var columnWidths: [String: CGFloat] = [:]
    /// How far the columns are scrolled, which the header and every row are placed by.
    let scroll = SidewaysScroll()
    /// The row that is to be brought into view, until it is.
    var wanted: Wanted?
    /// The table as it was last laid out.
    @ObservationIgnored private var shown: (geometry: TableGeometry, keys: [String])?
    @ObservationIgnored private var times = 0

    /// Makes the state of a table whose columns are as wide as it makes them.
    public init() {}

    /// How far the columns are scrolled from their start: nought at rest. Their start is at the right where the table
    /// is read from there.
    public var columnScroll: CGFloat { scroll.offset }
    /// How far the columns can be scrolled: nought while every column fits the table.
    public var columnScrollRange: CGFloat { scroll.range }

    /// Scrolls the columns further from their start, or back towards it by a negative distance, no further than their
    /// two ends.
    ///
    /// - Parameters:
    ///   - points: How far.
    ///   - animated: Whether they glide there.
    public func scrollColumns(by points: CGFloat, animated: Bool = true) {
        if animated { _ = scroll.step(by: points) } else { scroll.move(by: points) }
    }

    /// Brings a column into view by the shorter way, and no further than it has to go. Nothing happens for one that is
    /// in view, one that is pinned, or one the table does not have.
    ///
    /// - Parameters:
    ///   - columnKey: The column's key.
    ///   - animated: Whether the columns glide there.
    public func scrollToColumn(_ columnKey: String, animated: Bool = true) {
        guard let shown, let index = shown.keys.firstIndex(of: columnKey),
            let column = shown.geometry.columns.first(where: { $0.index == index && $0.zone == .middle })
        else { return }
        let (left, right) = (column.x, column.x + column.width)
        if left < scroll.offset {
            scrollColumns(by: left - scroll.offset, animated: animated)
        } else if right > scroll.offset + scroll.window {
            scrollColumns(by: min(right - scroll.window, left) - scroll.offset, animated: animated)
        }
    }

    /// Brings a row into view, no further than it has to go.
    ///
    /// - Parameter rowKey: The row's key, as the table's `rowKey` gives it.
    public func scrollToRow(_ rowKey: String) {
        times += 1
        wanted = Wanted(row: rowKey, time: times)
    }

    func shows(_ geometry: TableGeometry, keys: [String]) {
        shown = (geometry, keys)
        scroll.limit(to: geometry.scrollRange, window: geometry.middleViewport)
    }
}
