import PantrixFoundation
import SwiftUI

/// The header of a table: a box that chooses every row where many can be chosen, and each column's name over it.
struct TableHeader<Row>: View {
    let columns: [PantrixDataTableColumn<Row>]
    let frame: TableFrame
    let acts: TableActs
    let options: TableOptions
    let state: PantrixDataTableState

    var body: some View {
        let look = frame.look
        TableRow(frame: frame, minHeight: look.headerMinHeight) { place in
            if place == 0, look.selects == .multiple {
                SelectAllBox(look: look, acts: acts, selected: options.selected?.wrappedValue ?? [])
            } else {
                Color.clear.frame(width: look.boxWidth, height: 0)
            }
        } cell: { placed in
            let column = columns[placed.index]
            HeaderLabel(
                header: HeaderWords(column),
                look: look,
                sort: options.sort?.wrappedValue ?? [],
                press: acts.sort,
                isInATable: true
            )
            .frame(width: placed.width)
            .overlay(alignment: .trailing) {
                if column.resizable {
                    ColumnGrip(
                        header: column.header,
                        width: placed.width,
                        look: look,
                        tag: look.tag("Resize", ofColumn: column.key)
                    ) { by in
                        let least = column.minWidth ?? look.style.columnMinWidth ?? 0
                        let width = state.columnWidths[column.key] ?? placed.width
                        state.columnWidths[column.key] = max(least, width + by)
                    }
                }
            }
        }
        .background(look.paint.header ?? .clear)
        .overlay(alignment: .bottom) { look.line }
    }
}

/// What a column's header says.
@MainActor
struct HeaderWords {
    let key: String
    let name: String
    let subtitle: String?
    let tone: PantrixDataTableTone?
    let alignment: HorizontalAlignment
    let sorts: Bool

    init(_ column: PantrixDataTableColumn<some Any>) {
        key = column.key
        name = column.header
        subtitle = column.subtitle
        tone = column.tone
        alignment = column.alignment
        sorts = column.sorts
    }
}

/// A column's name, and the arrow of the order where the rows are in this column's: it points up where the smallest
/// comes first. A column that sorts is a button, which says how the rows are ordered by it now.
///
/// In a table the arrow's place is kept while there is none in it, so that a name does not move when its column is
/// sorted. Over the list the arrow is there only while the records are in the column's order.
struct HeaderLabel: View {
    let header: HeaderWords
    let look: TableLook
    let sort: [PantrixDataTableSort]
    let press: ((String) -> Void)?
    /// Whether this is a column's header in a table, as wide as the column, or a name in the strip over the list.
    let isInATable: Bool

    var body: some View {
        let place = sort.firstIndex { $0.columnKey == header.key }
        if let press, header.sorts {
            Button {
                press(header.key)
            } label: {
                Color.clear
            }
            .buttonStyle(HeaderPress(header: header, look: look, sort: sort, place: place, isInATable: isInATable))
            .accessibilityLabel(look.theme.strings.listed(header.name, isInATable ? header.subtitle : nil))
            .accessibilityValue(said(place))
            .accessibilityAddTraits(isInATable ? .isHeader : [])
            .pantrixTestTag(look.tag("Header", ofColumn: header.key))
        } else {
            HeaderFace(header: header, look: look, sort: sort, place: place, isInATable: isInATable, isPointedAt: false)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(isInATable ? .isHeader : [])
                .pantrixTestTag(look.tag("Header", ofColumn: header.key))
                // The column of a row's buttons has no name to be read.
                .accessibilityHidden(header.name.isEmpty && header.subtitle == nil)
        }
    }

    private func said(_ place: Int?) -> String {
        let strings = look.theme.strings
        guard let place else { return strings.notSorted }
        let way = sort[place].descending ? strings.sortedDescending : strings.sortedAscending
        return strings.listed(way, sort.count > 1 ? strings.sortOrder(place + 1) : nil)
    }
}

private struct HeaderPress: ButtonStyle {
    let header: HeaderWords
    let look: TableLook
    let sort: [PantrixDataTableSort]
    let place: Int?
    let isInATable: Bool

    func makeBody(configuration: Configuration) -> some View { Face(style: self, isPressed: configuration.isPressed) }

    private struct Face: View {
        let style: HeaderPress
        let isPressed: Bool
        @State private var isHovered = false
        @Environment(\.isFocused) private var isFocused

        var body: some View {
            let look = style.look
            let tone = style.header.tone?.role(in: look.theme.colors)
            let ink = tone?.onContainer ?? look.paint.headerInk
            HeaderFace(
                header: style.header,
                look: look,
                sort: style.sort,
                place: style.place,
                isInATable: style.isInATable,
                isPointedAt: isHovered || isFocused
            )
            .overlay {
                let state = PressState(isPressed: isPressed, isHovered: isHovered, isFocused: isFocused)
                PressCover(state: state, ink: ink, shape: .rectangle)
            }
            .focusRing(
                isFocused,
                shape: .rectangle,
                color: tone?.onContainer ?? look.paint.headerRing,
                width: look.theme.platform.focusRingWidth,
                inset: true
            )
            .contentShape(.rect)
            .onHover { isHovered = $0 }
        }
    }
}

/// The room between a header's name and its arrow.
let arrowGap: CGFloat = 4

/// What a header looks like.
private struct HeaderFace: View {
    let header: HeaderWords
    let look: TableLook
    let sort: [PantrixDataTableSort]
    let place: Int?
    let isInATable: Bool
    let isPointedAt: Bool

    var body: some View {
        let tone = header.tone?.role(in: look.theme.colors)
        let isSorted = place != nil
        let ink = tone?.onContainer ?? (isSorted ? look.paint.sortedHeaderInk : look.paint.headerInk)
        let type = isSorted ? look.sortedHeaderType : look.headerType
        let hasArrow = header.sorts && (isInATable || isSorted)
        let isBefore = isInATable && header.alignment == .trailing && look.style.sortArrowPlace != .afterName
        HStack(spacing: arrowGap) {
            if hasArrow, isBefore { arrow(ink) }
            VStack(alignment: header.alignment, spacing: 0) {
                PantrixText(header.name, style: type, color: ink, textAlign: header.alignment.ofText, maxLines: 1)
                if isInATable, let subtitle = header.subtitle {
                    PantrixText(subtitle, style: look.theme.typography.caption, color: ink, maxLines: 1)
                }
            }
            if hasArrow, !isBefore { arrow(ink) }
        }
        .padding(.horizontal, look.cellPadding)
        .padding(.vertical, look.style.cellVerticalPadding)
        .frame(maxWidth: isInATable ? .infinity : nil, alignment: header.alignment.inACell)
        .frame(minHeight: look.headerMinHeight)
        .background(tone?.container ?? .clear)
    }

    /// The arrow of the order, and after it the column's place in the order where several columns make it. It is a
    /// picture of what the header says in words.
    private func arrow(_ ink: Color) -> some View {
        let sorted = place.map { sort[$0] }
        let size = look.sortIconSize
        return HStack(spacing: 0) {
            if sorted == nil, look.style.sortMark == .always {
                PantrixIcon(.sortBothWays, size: size, tint: ink)
            } else {
                // An arrow that points along the row, stood up the same way whichever way the row is read.
                PantrixIcon(.arrowForward, size: size, tint: ink.opacity(sorted != nil ? 1 : isPointedAt ? 0.4 : 0))
                    .turned(by: sorted?.descending == true ? 90 : -90)
                    .environment(\.layoutDirection, .leftToRight)
                    .animation(look.theme.motion.animation(look.theme.motion.normal), value: sorted?.descending)
            }
            if let place, sort.count > 1 {
                PantrixText(
                    look.theme.strings.number(place + 1),
                    style: look.theme.typography.footnote,
                    color: ink,
                    maxLines: 1
                )
            }
        }
        .layoutPriority(1)
        .accessibilityHidden(true)
    }
}

/// The end of a header, by which its column is made wider or narrower: dragged with a pointer, moved by the arrow keys
/// of a keyboard, and set by a screen reader. A strip this narrow is not a finger's to catch, and shows nothing to one.
private struct ColumnGrip: View {
    let header: String
    let width: CGFloat
    let look: TableLook
    let tag: String?
    let resize: (CGFloat) -> Void
    @State private var isHovered = false
    @State private var dragged: CGFloat?
    @FocusState private var isFocused: Bool
    /// How wide the end of a header is that a pointer catches, and the mark drawn in it.
    private static let `catch`: CGFloat = 8
    private static let mark: CGFloat = 2
    private static let tall: CGFloat = 16
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        let paint = look.paint
        let mark: Color = isFocused ? paint.headerRing : dragged != nil || isHovered ? paint.headerInk : .clear
        let way: CGFloat = direction == .rightToLeft ? -1 : 1
        mark
            .frame(width: Self.mark)
            .frame(maxHeight: isFocused ? .infinity : Self.tall)
            .frame(width: Self.catch)
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .onHover { isHovered = $0 }
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { drag in
                        // A column grows towards the row's end, whichever side that is.
                        resize((drag.translation.width - (dragged ?? 0)) * way)
                        dragged = drag.translation.width
                    }
                    .onEnded { _ in dragged = nil },
                isEnabled: isHovered || dragged != nil
            )
            .focusable(interactions: .edit)
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(keys: [.leftArrow, .rightArrow], phases: [.down, .repeat]) { press in
                resize((press.key == .rightArrow ? 16 : -16) * way)
                return .handled
            }
            .accessibilityElement()
            .accessibilityLabel(look.theme.strings.columnWidth(header))
            .accessibilityValue(look.theme.strings.number(Int(width.rounded())))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: resize(16)
                case .decrement: resize(-16)
                default: break
                }
            }
            .pantrixTestTag(tag)
    }
}
