import PantrixFoundation
import SwiftUI

/// A group of rows of a `PantrixDataTable`, as its `rowGroup` names it for each of them: what the heading over them
/// says.
///
/// ```swift
/// PantrixDataTable(
///     rows: alerts.filter(\.isOpen) + alerts.filter { !$0.isOpen },
///     columns: columns,
///     rowGroup: {
///         $0.isOpen
///             ? .init(key: "open", header: String(localized: "Open now"), count: 3)
///             : .init(key: "earlier", header: String(localized: "Earlier"))
///     }
/// )
/// ```
public struct PantrixDataTableGroup: Hashable, Sendable {
    /// What tells the group from the others, the same in every language: rows that follow one another with one key
    /// stand under one heading, and the heading's automation key is `Group_<key>`.
    public var key: String
    /// The group's name, as the heading writes it.
    public var header: String
    /// How many there are in the group, written after its name in the theme's digits, or nil for none. It is the
    /// caller's to say: the rows a table is given may be one page of them.
    public var count: Int?

    /// - Parameters:
    ///   - key: What tells the group from the others, the same in every language.
    ///   - header: The group's name, as the heading writes it.
    ///   - count: How many there are in the group, or nil to write none.
    public init(key: String, header: String, count: Int? = nil) {
        self.key = key
        self.header = header
        self.count = count
    }
}

/// Rows of a table that follow one another in one group.
struct GroupRun<Row> {
    /// The group, as the first of the rows names it.
    let group: PantrixDataTableGroup
    let rows: [Row]

    /// The runs of some rows that stand under a heading, each by the place of its first row. A group whose rows are not
    /// together has a heading for each part of it, and rows that are in no group have none.
    static func runs(of rows: [Row], in group: ((Row) -> PantrixDataTableGroup?)?) -> [Int: GroupRun] {
        guard let group else { return [:] }
        let groups = rows.map(group)
        let starts = groups.indices.filter { $0 == 0 || groups[$0]?.key != groups[$0 - 1]?.key }
        var runs: [Int: GroupRun] = [:]
        for (start, end) in zip(starts, starts.dropFirst() + [rows.count]) {
            if let first = groups[start] { runs[start] = GroupRun(group: first, rows: Array(rows[start..<end])) }
        }
        return runs
    }
}

/// The heading over the rows of a group, as wide as the table and not scrolled with its columns: the group's name and
/// how many it holds, or what the caller draws there, on the table's stripe, so that it is not taken for a row.
///
/// It is no row: it is not chosen, pressed or counted, and the keys pass over it.
struct GroupHeading<Row>: View {
    let run: GroupRun<Row>
    let look: TableLook
    /// Whether rows stand over it: a line then parts it from them.
    let isBelow: Bool
    /// The room at the table's sides besides a cell's own.
    let edge: CGFloat
    let content: ((PantrixDataTableGroup, [Row]) -> AnyView?)?

    var body: some View {
        let theme = look.theme
        HStack(spacing: theme.spacing.sm) {
            if let content {
                content(run.group, run.rows).environment(\.pantrixContentColor, look.paint.slots)
            } else {
                PantrixText(
                    run.group.header,
                    style: theme.typography.label.merged(with: PantrixTextStyle(weight: .semibold)),
                    color: look.paint.ink,
                    maxLines: 1
                )
                if let count = run.group.count {
                    PantrixText(
                        theme.strings.number(count),
                        style: theme.typography.label,
                        color: look.paint.quiet,
                        maxLines: 1
                    )
                    // The name gives way.
                    .layoutPriority(1)
                }
            }
        }
        .padding(.horizontal, look.cellPadding + edge)
        .padding(.vertical, look.style.cellVerticalPadding)
        .frame(maxWidth: .infinity, minHeight: look.groupMinHeight, alignment: .leading)
        .background(look.paint.stripe)
        .overlay(alignment: .top) { if isBelow { look.rowLine } }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .pantrixTestTag(look.tag("Group", run.group.key))
    }
}

extension TableContent {
    /// The heading over the row at a place, and nothing where no group starts there. It stands with the row, and is no
    /// item of its own: what scrolls to a row brings its group's heading along.
    @ViewBuilder
    func heading(over index: Int, _ look: TableLook, edge: CGFloat) -> some View {
        if let run = groups[index] {
            GroupHeading(run: run, look: look, isBelow: index > 0, edge: edge, content: groupHeader)
        }
    }
}
