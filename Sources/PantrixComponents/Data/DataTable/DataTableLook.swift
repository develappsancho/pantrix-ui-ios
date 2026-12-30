import PantrixFoundation
import SwiftUI

/// What every part of a table is drawn with, and which boxes a row has before its first column and after its last.
final class TableLook {
    let style: PantrixDataTableStyle
    let paint: DataTablePaint
    let theme: PantrixThemeValues
    let variant: PantrixDataTableVariant
    let isStriped: Bool
    /// How the rows are chosen, or nil for a table whose rows are not.
    let selects: PantrixDataTableSelection?
    /// Whether a row has a button that opens what belongs to it.
    let opens: Bool
    let headerType: PantrixTextStyle
    let sortedHeaderType: PantrixTextStyle
    let tag: String?

    init(
        style: PantrixDataTableStyle,
        paint: DataTablePaint,
        theme: PantrixThemeValues,
        variant: PantrixDataTableVariant,
        isStriped: Bool,
        selects: PantrixDataTableSelection?,
        opens: Bool,
        headerType: PantrixTextStyle,
        sortedHeaderType: PantrixTextStyle,
        tag: String?
    ) {
        self.style = style
        self.paint = paint
        self.theme = theme
        self.variant = variant
        self.isStriped = isStriped
        self.selects = selects
        self.opens = opens
        self.headerType = headerType
        self.sortedHeaderType = sortedHeaderType
        self.tag = tag
    }

    var isEdged: Bool { variant != .plain }
    /// How tall what stands between the header and the footer may be: all of what they leave, or nil for as tall as it
    /// is.
    var bodyHeight: CGFloat? { style.fillsHeight == true ? .infinity : nil }
    var lineWidth: CGFloat { style.borderWidth ?? 0 }
    var cellPadding: CGFloat { style.cellPadding ?? 0 }
    /// How wide the box that chooses a row is, and the one that opens it: room for a finger.
    var boxWidth: CGFloat { max(theme.platform.minTouchTarget, 40) }
    /// The room at each of the table's sides besides the cells' own.
    var edge: CGFloat { (style.edgePadding ?? cellPadding) - cellPadding }
    var sortIconSize: CGFloat { theme.iconSize(style.sortIconSize ?? .medium) }
    /// Whether the button that opens a row stands after the last column.
    var opensAtEnd: Bool { opens && style.expander != .start }
    var startBoxes: Int { (selects == nil ? 0 : 1) + (opens && !opensAtEnd ? 1 : 0) }
    var endBoxes: Int { opensAtEnd ? 1 : 0 }
    /// The least height of a row: the style's, and what a finger needs where a row holds a box.
    var rowMinHeight: CGFloat {
        max(style.rowMinHeight ?? 0, selects != nil || opens ? theme.platform.minTouchTarget : 0)
    }
    /// The least height of the heading over a group's rows: the style's own, or as much as a row's.
    var groupMinHeight: CGFloat { style.groupMinHeight ?? style.rowMinHeight ?? 0 }
    var headerMinHeight: CGFloat {
        max(style.headerMinHeight ?? 0, selects == .multiple ? theme.platform.minTouchTarget : 0)
    }

    /// The tag of a part named by the data's own key, which is kept as it is written: a row.
    func tag(_ part: String, _ name: String) -> String? { tag.map { "\($0).\(part)_\(name)" } }

    /// The tag of a part named by a developer's key: a column's header.
    func tag(_ part: String, ofColumn key: String) -> String? {
        tag.map { "\($0).\(pantrixTestTagOf(part, tagKey: key))" }
    }

    /// A line across the table.
    @MainActor
    var line: some View { paint.divider.frame(height: lineWidth) }

    /// The line between one row and the next, broken into the style's dashes where it has them.
    @MainActor
    @ViewBuilder
    var rowLine: some View {
        if let dash = style.rowDash {
            PantrixHorizontalDivider(color: paint.divider, thickness: lineWidth, dash: dash)
        } else {
            line
        }
    }

    /// What a row is drawn in. One with a tone lies on the soft fill of the tone's role, over the stripe, and all of it
    /// is written in the colour the theme pairs with that.
    func paint(of row: RowAt) -> TableRowPaint {
        let accent = row.accent?.role(in: theme.colors).color
        if let tone = row.tone?.role(in: theme.colors) {
            let ink = tone.onContainer
            return TableRowPaint(fill: tone.container, ink: ink, quiet: ink, slots: ink, ring: ink, accent: accent)
        }
        return TableRowPaint(
            fill: row.fill ?? (isStriped && !row.index.isMultiple(of: 2) ? paint.stripe : .clear),
            ink: paint.ink,
            quiet: paint.quiet,
            slots: paint.slots,
            ring: paint.ring,
            accent: accent
        )
    }
}

/// What one row is drawn in: the table's own colours, or the pair of the row's tone.
struct TableRowPaint {
    let fill: Color
    let ink: Color
    /// Its chevron, and a record's labels in the list.
    let quiet: Color
    /// What the row's cells are given for what they show.
    let slots: Color?
    let ring: Color
    /// The mark at the row's start edge, or nil for a row without one.
    let accent: Color?
}

/// What a row of the table and a record of the list are alike in: its fill, the tint of a chosen one over that, the
/// mark at its start edge, and the button over the whole of it where it is pressed.
struct AsARow: ViewModifier {
    let row: RowAt
    let look: TableLook
    let paint: TableRowPaint
    /// What a screen reader is told of a row that is one button.
    let said: String
    let press: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .modifier(TableRowButton(row: row, look: look, paint: paint, said: said, press: press))
            .background(row.isSelected ? look.paint.selected : .clear)
            .background(paint.fill)
            .overlay(alignment: .leading) {
                if let accent = paint.accent {
                    let corner = look.style.accentCorner ?? 0
                    UnevenRoundedRectangle(bottomTrailingRadius: corner, topTrailingRadius: corner)
                        .fill(accent)
                        .frame(width: look.style.accentWidth ?? 0)
                        .padding(.vertical, look.style.accentInset)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
    }
}

private struct TableRowButton: ViewModifier {
    let row: RowAt
    let look: TableLook
    let paint: TableRowPaint
    let said: String
    let press: (() -> Void)?
    @Environment(\.isEnabled) private var isTableEnabled

    func body(content: Content) -> some View {
        if let press {
            // A closed row is not pressed, and what stands in it still is: the chevron that opens it, a button in a
            // cell.
            content.environment(\.isEnabled, isTableEnabled).modifier(
                RowPress(
                    paint: RowPaint(fill: nil, ink: paint.ink, ring: paint.ring),
                    label: said,
                    isSelected: row.isSelected,
                    tag: look.tag("Row", row.key),
                    action: press
                )
            )
            .disabled(!row.isEnabled)
        } else {
            content.accessibilityElement(children: .contain).pantrixTestTag(look.tag("Row", row.key))
        }
    }
}

/// The box that chooses a row: a checkbox, or a radio button where one row is chosen at a time, named by the row.
struct SelectBox: View {
    let row: RowAt
    let look: TableLook
    let select: ((String) -> Void)?

    var body: some View {
        let name = look.theme.strings.selectRow(row.label)
        Group {
            if look.selects == .single {
                PantrixRadioButton(selected: row.isSelected, accessibilityLabel: name) { select?(row.key) }
            } else {
                PantrixTriStateCheckbox(state: row.isSelected ? .on : .off, accessibilityLabel: name) {
                    select?(row.key)
                }
            }
        }
        .unreported()
        .pantrixTestTag(look.tag("Select", row.key))
        .disabled(!row.isEnabled)
        .frame(width: look.boxWidth)
    }
}

/// The box in the header that chooses every row the table shows, or lets them all go.
struct SelectAllBox: View {
    let look: TableLook
    let acts: TableActs
    let selected: Set<String>

    var body: some View {
        let chosen = acts.openKeys.count { selected.contains($0) }
        PantrixTriStateCheckbox(
            state: chosen == 0 ? .off : chosen == acts.openKeys.count ? .on : .indeterminate,
            accessibilityLabel: look.theme.strings.selectAllRows
        ) { acts.selectAll?() }
        .unreported()
        .pantrixTestTag(look.tag("SelectAll", "rows"))
        .disabled(acts.openKeys.isEmpty)
        .frame(width: look.boxWidth)
    }
}

/// The button that opens what belongs to a row: a chevron that turns as the row opens. It opens a row that cannot be
/// chosen too: reading what a row holds changes nothing of it.
struct RowExpander: View {
    let row: RowAt
    let look: TableLook
    let ink: Color
    let toggle: ((String) -> Void)?

    var body: some View {
        let (theme, strings) = (look.theme, look.theme.strings)
        let isAlong = look.style.expanderChevron == .along
        Button {
            toggle?(row.key)
        } label: {
            PantrixIcon(isAlong ? .chevronForward : .chevronDown, size: 18, tint: ink)
                .turnedDown(isAlong && row.isOpen)
                .turned(by: !isAlong && row.isOpen ? 180 : 0)
                .animation(theme.motion.animation(theme.motion.normal), value: row.isOpen)
                .frame(width: look.boxWidth, height: theme.platform.minTouchTarget)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .overlay { PressCover(state: state, ink: ink, shape: .capsule) }
                    .focusRing(
                        state.isFocused,
                        shape: .capsule,
                        color: ink,
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
                    .contentShape(.rect)
            }
        )
        .accessibilityLabel(strings.rowDetails(row.label))
        .accessibilityValue(row.isOpen ? strings.expanded : strings.collapsed)
        .pantrixTestTag(look.tag("Toggle", row.key))
    }
}

/// What an open row shows under itself, as wide as the table and not scrolled with the columns, on the table's stripe
/// so that it reads as the row's own.
struct RowDetail: View {
    let row: RowAt
    let look: TableLook
    /// How far in it starts, past the cell's own room.
    let indent: CGFloat
    let content: () -> AnyView?

    var body: some View {
        content()
            .environment(\.pantrixContentColor, look.paint.slots)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, look.cellPadding + indent)
            .padding(.trailing, look.cellPadding)
            .padding(.top, look.style.cellVerticalPadding)
            .padding(.bottom, look.cellPadding)
            .background(look.paint.stripe)
            .accessibilityElement(children: .contain)
            .pantrixTestTag(look.tag("Detail", row.key))
            .transition(.opacity)
    }
}

/// What a table without rows shows in their place, as tall as a few rows, so that one that a filter emptied does not
/// fold to its header.
struct NoRows: View {
    let look: TableLook
    let content: (() -> AnyView)?

    var body: some View {
        Group {
            if let content {
                content()
            } else {
                PantrixText(look.theme.strings.noRows, style: look.theme.typography.body, color: look.paint.quiet)
            }
        }
        .environment(\.pantrixContentColor, look.paint.slots)
        .padding(look.cellPadding)
        .frame(maxWidth: .infinity, minHeight: look.rowMinHeight * 3, maxHeight: look.bodyHeight)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag("State", "empty"))
    }
}

/// The rows of a table one under another, in the height it is given.
struct RowsScroll<Rows: View>: View {
    let isLong: Bool
    let keys: [String]
    let state: PantrixDataTableState
    let look: TableLook
    /// What the rows' columns are scrolled by, or nil for a list, which has none.
    let columns: SidewaysScroll?
    @ViewBuilder let rows: Rows

    var body: some View {
        ScrollViewReader { reader in
            DocumentScroll(isLong: isLong) { rows }
                .modifier(ScrolledByKeys(row: look.rowMinHeight, columns: columns, ring: look.paint.ring))
                .onChange(of: state.wanted, initial: true) { _, wanted in
                    guard let wanted, keys.contains(wanted.row) else { return }
                    reader.scrollTo(wanted.row)
                    state.wanted = nil
                }
        }
        .frame(maxHeight: look.bodyHeight, alignment: .top)
    }
}
