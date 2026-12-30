import PantrixFoundation
import SwiftUI

/// `PantrixDataTable`'s geometry: the height of its header and rows, the room in its cells, the lines and the edge.
public struct PantrixDataTableStyle: PantrixStyleKey {
    /// The corners of the edge around the table in `bordered` and `grid`.
    public var shape: PantrixShapeSpec?
    /// The least height of the header.
    public var headerMinHeight: CGFloat?
    /// The least height of a row. One that holds a control is no lower than the least a finger presses.
    public var rowMinHeight: CGFloat?
    /// The room between a cell's sides and what it shows.
    public var cellPadding: CGFloat?
    /// The room over and under what a cell shows, where that needs more than the least height.
    public var cellVerticalPadding: CGFloat?
    /// The least width of a column that shares the table's width and names no least of its own.
    public var columnMinWidth: CGFloat?
    /// How large the arrow beside the header of the column the rows are in the order of is.
    public var sortIconSize: PantrixIconSizeSpec?
    /// How wide the lines between the rows and the columns are, and the edge. Zero draws none.
    public var borderWidth: CGFloat?
    /// Narrower than this, a table of `PantrixDataTableLayout.auto` is drawn as a list of records.
    public var compactWidth: CGFloat?
    /// Where the button that opens a row stands.
    public var expander: PantrixDataTableExpander?
    /// How far what a row shows stands from the table's sides: the `cellPadding` unless set. The header's fill and the
    /// lines still run to the sides.
    public var edgePadding: CGFloat?
    /// How the lines between the rows are broken into dashes, or nil for solid lines.
    public var rowDash: PantrixDividerDash?
    /// What the header of a column that sorts shows while the rows are not in its order.
    public var sortMark: PantrixDataTableSortMark?
    /// Where the arrow of a column's order stands by its name.
    public var sortArrowPlace: PantrixDataTableSortArrowPlace?
    /// Which way the chevron that opens a row points.
    public var expanderChevron: PantrixDataTableChevron?
    /// How wide the mark at a row's start edge is, where the table's `rowAccent` gives the row one.
    public var accentWidth: CGFloat?
    /// How far that mark stands from the row's top and from its foot.
    public var accentInset: CGFloat?
    /// How round the mark's two corners away from the edge are.
    public var accentCorner: CGFloat?
    /// The least height of a group's heading, where the table's `rowGroup` gives its rows one: the `rowMinHeight`
    /// unless set. A table whose rows are tall gives a lower one, so that a heading does not weigh as much as a row.
    public var groupMinHeight: CGFloat?
    /// Whether the table takes all of the height it is given where its rows need less of it: the room is left under the
    /// last row, and the footer stands at the table's foot. Unless set, the table is as tall as its rows.
    public var fillsHeight: Bool?

    /// A style that sets what it is given of `shape`, `headerMinHeight`, `rowMinHeight`, `cellPadding`,
    /// `cellVerticalPadding`, `columnMinWidth`, `sortIconSize`, `borderWidth`, `compactWidth`, `expander`,
    /// `edgePadding`, `rowDash`, `sortMark`, `sortArrowPlace`, `expanderChevron`, `accentWidth`, `accentInset`,
    /// `accentCorner`, `groupMinHeight` and `fillsHeight`.
    public init(
        shape: PantrixShapeSpec? = nil,
        headerMinHeight: CGFloat? = nil,
        rowMinHeight: CGFloat? = nil,
        cellPadding: CGFloat? = nil,
        cellVerticalPadding: CGFloat? = nil,
        columnMinWidth: CGFloat? = nil,
        sortIconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        compactWidth: CGFloat? = nil,
        expander: PantrixDataTableExpander? = nil,
        edgePadding: CGFloat? = nil,
        rowDash: PantrixDividerDash? = nil,
        sortMark: PantrixDataTableSortMark? = nil,
        sortArrowPlace: PantrixDataTableSortArrowPlace? = nil,
        expanderChevron: PantrixDataTableChevron? = nil,
        accentWidth: CGFloat? = nil,
        accentInset: CGFloat? = nil,
        accentCorner: CGFloat? = nil,
        groupMinHeight: CGFloat? = nil,
        fillsHeight: Bool? = nil
    ) {
        self.shape = shape
        self.headerMinHeight = headerMinHeight
        self.rowMinHeight = rowMinHeight
        self.cellPadding = cellPadding
        self.cellVerticalPadding = cellVerticalPadding
        self.columnMinWidth = columnMinWidth
        self.sortIconSize = sortIconSize
        self.borderWidth = borderWidth
        self.compactWidth = compactWidth
        self.expander = expander
        self.edgePadding = edgePadding
        self.rowDash = rowDash
        self.sortMark = sortMark
        self.sortArrowPlace = sortArrowPlace
        self.expanderChevron = expanderChevron
        self.accentWidth = accentWidth
        self.accentInset = accentInset
        self.accentCorner = accentCorner
        self.groupMinHeight = groupMinHeight
        self.fillsHeight = fillsHeight
    }

    public static let name = "dataTable"

    public static let preset = PantrixDataTableStyle(
        shape: .large,
        headerMinHeight: 44,
        rowMinHeight: 44,
        cellPadding: 16,
        cellVerticalPadding: 8,
        columnMinWidth: 96,
        sortIconSize: .medium,
        borderWidth: 1,
        compactWidth: 600,
        expander: .end,
        sortMark: .onHover,
        sortArrowPlace: .inner,
        expanderChevron: .down,
        accentWidth: 3,
        accentInset: 0,
        accentCorner: 0,
        fillsHeight: false
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixDataTableStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixDataTableStyle(
            shape: overrides.shape("dataTable.shape"),
            headerMinHeight: overrides.dimension("dataTable.headerMinHeight"),
            rowMinHeight: overrides.dimension("dataTable.rowMinHeight"),
            cellPadding: overrides.dimension("dataTable.cellPadding"),
            cellVerticalPadding: overrides.dimension("dataTable.cellVerticalPadding"),
            columnMinWidth: overrides.dimension("dataTable.columnMinWidth"),
            sortIconSize: overrides.iconSize("dataTable.sortIconSize"),
            borderWidth: overrides.dimension("dataTable.borderWidth"),
            compactWidth: overrides.dimension("dataTable.compactWidth"),
            edgePadding: overrides.dimension("dataTable.edgePadding"),
            accentWidth: overrides.dimension("dataTable.accentWidth"),
            accentInset: overrides.dimension("dataTable.accentInset"),
            accentCorner: overrides.dimension("dataTable.accentCorner"),
            groupMinHeight: overrides.dimension("dataTable.groupMinHeight"),
            fillsHeight: overrides.flag("dataTable.fillsHeight")
        )
    }

    public func merged(with other: PantrixDataTableStyle?) -> PantrixDataTableStyle {
        PantrixDataTableStyle(
            shape: other?.shape ?? shape,
            headerMinHeight: other?.headerMinHeight ?? headerMinHeight,
            rowMinHeight: other?.rowMinHeight ?? rowMinHeight,
            cellPadding: other?.cellPadding ?? cellPadding,
            cellVerticalPadding: other?.cellVerticalPadding ?? cellVerticalPadding,
            columnMinWidth: other?.columnMinWidth ?? columnMinWidth,
            sortIconSize: other?.sortIconSize ?? sortIconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            compactWidth: other?.compactWidth ?? compactWidth,
            expander: other?.expander ?? expander,
            edgePadding: other?.edgePadding ?? edgePadding,
            rowDash: other?.rowDash ?? rowDash,
            sortMark: other?.sortMark ?? sortMark,
            sortArrowPlace: other?.sortArrowPlace ?? sortArrowPlace,
            expanderChevron: other?.expanderChevron ?? expanderChevron,
            accentWidth: other?.accentWidth ?? accentWidth,
            accentInset: other?.accentInset ?? accentInset,
            accentCorner: other?.accentCorner ?? accentCorner,
            groupMinHeight: other?.groupMinHeight ?? groupMinHeight,
            fillsHeight: other?.fillsHeight ?? fillsHeight
        )
    }

    /// The rooms, the heights of the rows and the least width of a column follow the density. The arrow, the lines, the
    /// mark and the width a list begins at do not.
    public func scaled(by scale: CGFloat) -> PantrixDataTableStyle {
        var style = self
        style.headerMinHeight = headerMinHeight.scaled(by: scale)
        style.rowMinHeight = rowMinHeight.scaled(by: scale)
        style.cellPadding = cellPadding.scaled(by: scale)
        style.cellVerticalPadding = cellVerticalPadding.scaled(by: scale)
        style.columnMinWidth = columnMinWidth.scaled(by: scale)
        style.edgePadding = edgePadding.scaled(by: scale)
        style.groupMinHeight = groupMinHeight.scaled(by: scale)
        return style
    }
}

/// What a `PantrixDataTable` is painted with, for a table that does not take the theme's colours: a colour that is set
/// is used, and one that is left out stays the theme's.
public struct PantrixDataTableColors: Hashable, Sendable {
    /// The fill behind the whole table: none unless set, so that it stands on what is behind it.
    public var container: Color?
    /// What a cell is given for what it shows, and what a row's own marks are drawn in: the theme's `textPrimary`, or
    /// what is written on the fill the table stands on.
    public var content: Color?
    /// The fill behind the header: none unless set.
    public var headerContainer: Color?
    /// The headers' names and the sort arrow: the theme's `textSecondary`, or the colour paired with `headerContainer`.
    public var headerContent: Color?
    /// The fill behind every other row of a striped table: a faint share of `content`.
    public var stripe: Color?
    /// The fill behind a chosen row: a faint share of the theme's primary role, and of `content` on a fill.
    public var selected: Color?
    /// The lines between the rows and the columns, and the edge: the theme's `divider`, and on a fill a share of what
    /// is written there.
    public var divider: Color?
    /// The name and the arrow of the column the rows are in the order of: `headerContent` unless set.
    public var sortedHeaderContent: Color?

    /// Colours that set what they are given of `container`, `content`, `headerContainer`, `headerContent`, `stripe`,
    /// `selected`, `divider` and `sortedHeaderContent`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        headerContainer: Color? = nil,
        headerContent: Color? = nil,
        stripe: Color? = nil,
        selected: Color? = nil,
        divider: Color? = nil,
        sortedHeaderContent: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.headerContainer = headerContainer
        self.headerContent = headerContent
        self.stripe = stripe
        self.selected = selected
        self.divider = divider
        self.sortedHeaderContent = sortedHeaderContent
    }
}

/// What a table is drawn in, each colour settled.
struct DataTablePaint: Hashable {
    /// The fill, or nil where the table has none of its own.
    let container: Color?
    /// What a row's own marks are drawn in.
    let ink: Color
    /// A record's labels in the list, and the word a table without rows says.
    let quiet: Color
    /// What the cells, the toolbar and the foot are given for what they hold: nil on the theme's grounds, where a text
    /// and an icon have their own colours.
    let slots: Color?
    let header: Color?
    let headerInk: Color
    let sortedHeaderInk: Color
    let stripe: Color
    let selected: Color
    let divider: Color
    let ring: Color
    let headerRing: Color
    /// The frame round the chosen cell.
    let cellFrame: Color

    /// - Parameter around: What is written on the fill the table stands on, or nil on the theme's own grounds.
    init(_ own: PantrixDataTableColors?, around: Color?, in theme: PantrixColors) {
        let isOnAGround = own?.container.map(theme.isGround) ?? (around == nil)
        let content =
            own?.content
            ?? own?.container.map { theme.contentColor(for: $0) ?? theme.textPrimary } ?? around ?? theme.textPrimary
        let isTheThemes = isOnAGround && own?.content == nil
        let quiet = isTheThemes ? theme.textSecondary : content
        self.quiet = quiet
        // The header stands on the table's ground unless it has a band of its own.
        let onBand = own?.headerContainer.map { band in
            theme.isGround(band) ? theme.textSecondary : theme.contentColor(for: band) ?? quiet
        }
        headerInk = own?.headerContent ?? onBand ?? quiet
        container = own?.container
        ink = content
        slots = isTheThemes ? nil : content
        header = own?.headerContainer
        sortedHeaderInk = own?.sortedHeaderContent ?? headerInk
        stripe = own?.stripe ?? content.opacity(0.04)
        selected = own?.selected ?? (isOnAGround ? theme.primary.color : content).opacity(0.1)
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        ring = isOnAGround ? theme.focusRing : content
        headerRing = own?.headerContainer.map(theme.isGround) ?? isOnAGround ? theme.focusRing : headerInk
        cellFrame = isOnAGround ? theme.primary.color : content
    }

    /// - Parameter isGrouped: Whether the table has the headings of groups, which are written on the stripe.
    func pairs(isGrouped: Bool) -> [PantrixContrastPair] {
        let ground = container ?? .clear
        // A stripe is a tint, which is measured over what the theme is drawn on.
        let headings =
            isGrouped && container == nil
            ? [PantrixContrastPair("quiet text on stripe", quiet, on: stripe, need: .text)] : []
        return headings + [
            .init("content on container", ink, on: ground, need: .text),
            .init("quiet text on container", quiet, on: ground, need: .text),
            .init("headerContent on headerContainer", headerInk, on: header ?? ground, need: .text),
            .init("sortedHeaderContent on headerContainer", sortedHeaderInk, on: header ?? ground, need: .text)
        ]
    }
}
