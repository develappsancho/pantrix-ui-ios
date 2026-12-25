import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Case study: a table of orders. A plain table with columns where the room is wide, a list of cards where it is
/// narrow.
///
/// This is a component and not a screen, so it looks at the room it is given and not at the window. The same table may
/// be put inside a narrow pane of a wide window; had it asked the window, it would draw a table there too and would not
/// fit. The component learns its own room from `PantrixWindowReader`: the reader tells its content the room it is
/// given, as a window is told, and answers for that room everything a screen asks the window.
///
/// The library's own table does this by itself: a `PantrixDataTable` is a list of records where it is narrow (the "Data
/// Table" page). This page shows building it by hand, by asking the room.
///
/// - **Its own room.** `PantrixWindowReader { room in … }` tells its content the room it is given: it is a
///   `GeometryReader` underneath, and what it tells is that reader's size.
/// - **The same helpers.** `room` is a `PantrixWindow`: `room.isNarrow`, `room.byWidth(…)`, `room.widthClass >=
///   .expanded`. Whatever a screen asks the window, a component asks its room.
/// - **The window's breakpoints.** The room is classed by the same breakpoints as the window; a component's own
///   thresholds are given with `breakpoints`.
/// - **It fills the room.** Like a `GeometryReader`, it takes all the room it is offered and has no size of its own. In
///   a page that scrolls there is no end to the height, so there it is given one. Where the height is to be the
///   content's, the reader stands behind the content, in its `background`, and tells the room the content takes:
///   `OrdersTable` does so.
/// - **Drawn again by the class.** The reader's closure runs at every size. A component that keeps the class alone in
///   its state is drawn again when the class changes, and not at every size.
/// - **Height from the window.** In a page that scrolls the height of a room says nothing of the window: a component a
///   few lines tall reads `compact` on every device. Ask the room about the width and the window about the height.
/// - **The room is flat.** A fold is the window's: ask the window about the posture. Where a fold crosses the
///   component, `PantrixFoldsReader` says; the "Two panes" page tells of it.
/// - **The room's measures.** `theme.layout(for: room)` gives the margin and the gutter by the room's class and not the
///   window's.
/// - **As a window for its content.** Inside the reader `@Environment(\.pantrixWindow)` is still the window; where
///   everything is to ask the room, the room is given to the content with `.environment(\.pantrixWindow, room)`.
/// - **The content's place.** `contentAlignment` places content that is smaller than the room, at its top and its start
///   unless given. The content is offered the whole room: a view that grows fills it.
enum AdaptiveTableSamples: DemoSamples {
    static let api = [
        "PantrixWindowReader", "PantrixWindow", "PantrixWindow.isNarrow", "PantrixWindow.isShort",
        "PantrixWindow.byWidth", "EnvironmentValues.pantrixWindow", "PantrixWindowWidthClass",
        "PantrixWindowHeightClass", "PantrixBreakpoints", "PantrixLayout"
    ]

    static let examples = [
        DemoExample("The same component, in two places", windowed: true) { AdaptiveTableOwnRoomSample() },
        DemoExample("A box whose width is picked") { AdaptiveTableBoxWidthsSample() },
        DemoExample("The box's breakpoints") { AdaptiveTableBreakpointsSample() },
        DemoExample("Width from the box, height from the window", windowed: true) { AdaptiveTableHeightSample() },
        DemoExample("The box's measures", windowed: true) { AdaptiveTableLayoutOfTheBoxSample() },
        DemoExample("Handing the box to its content as a window", windowed: true) { AdaptiveTableBoxAsWindowSample() },
        DemoExample("The content's place in the box") { AdaptiveTableContentPlacementSample() }
    ]
}

// MARK: - The table

/// An order: a row in the table, a card in the list.
private struct Order: Identifiable {
    let id: String
    let customer: String
    let date: String
    let status: OrderStatus
    let total: String

    static let all = [
        Order(id: "1042", customer: "Ayşe Yılmaz", date: "02.10.2026", status: .preparing, total: "1.240 TL"),
        Order(id: "1041", customer: "Mehmet Demir", date: "02.10.2026", status: .shipped, total: "380 TL"),
        Order(id: "1040", customer: "Zeynep Kaya", date: "01.10.2026", status: .delivered, total: "2.915 TL"),
        Order(id: "1039", customer: "Can Öztürk", date: "30.09.2026", status: .delivered, total: "640 TL"),
        Order(id: "1038", customer: "Elif Şahin", date: "29.09.2026", status: .cancelled, total: "95 TL")
    ]
}

/// How an order stands.
private enum OrderStatus {
    case preparing, shipped, delivered, cancelled

    var name: String {
        switch self {
        case .preparing: String(localized: "Preparing")
        case .shipped: String(localized: "Shipped")
        case .delivered: String(localized: "Delivered")
        case .cancelled: String(localized: "Cancelled")
        }
    }
}

/// The table of orders: a table with columns where the room it is given is wide, a list of cards where it is narrow.
/// Which order is selected is its caller's, and both views show it.
private struct OrdersTable: View {
    @State private var widthClass = PantrixWindowWidthClass.compact
    let orders: [Order]
    @Binding var selection: String?
    /// The name its rows' tags begin with: a page may have more than one table.
    let tagKey: String

    var body: some View {
        Group {
            if widthClass == .compact {
                OrderList(orders: orders, selection: $selection, tagKey: tagKey)
            } else {
                // Four columns at a medium width; from expanded on, the date is the fifth column.
                OrderGrid(
                    orders: orders,
                    selection: $selection,
                    showsDate: widthClass >= .expanded,
                    tagKey: tagKey
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The component's own room, as a window. The class alone is kept: the table is drawn again when that changes,
        // and not each time the room's size does.
        .onRoomChange { widthClass = $0.widthClass }
    }
}

extension View {
    /// Tells the room the view takes, as a window. The reader has no height of its own; behind the view it has the
    /// view's.
    fileprivate func onRoomChange(_ tell: @escaping (PantrixWindow) -> Void) -> some View {
        background {
            PantrixWindowReader { room in
                Color.clear.onChange(of: room, initial: true) { tell(room) }
            }
        }
    }
}

/// The view of a narrow room: each order is a card, with what it says in two rows.
private struct OrderList: View {
    @Environment(\.pantrixTheme) private var theme
    let orders: [Order]
    @Binding var selection: String?
    let tagKey: String

    var body: some View {
        let room = theme.spacing.md
        VStack(spacing: theme.spacing.sm) {
            ForEach(orders) { order in
                let isSelected = order.id == selection
                PantrixCard(
                    // The selected card's ground is filled: the selection shows in both views.
                    variant: isSelected ? .filled : .outlined,
                    contentPadding: EdgeInsets(top: room, leading: room, bottom: room, trailing: room),
                    tagKey: "\(tagKey)_card_\(order.id)",
                    action: { selection = order.id }
                ) {
                    HStack(spacing: theme.spacing.sm) {
                        PantrixText(order.customer, style: theme.typography.label)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        PantrixText(order.total)
                    }
                    HStack(spacing: theme.spacing.sm) {
                        PantrixText(
                            "#\(order.id) · \(order.date)",
                            style: theme.typography.footnote,
                            color: theme.colors.textSecondary
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        PantrixChip(order.status.name)
                    }
                }
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

/// The view of a wide room: a plain table, a row of headers over the orders. With `showsDate` it has the date column.
private struct OrderGrid: View {
    @Environment(\.pantrixTheme) private var theme
    let orders: [Order]
    @Binding var selection: String?
    let showsDate: Bool
    let tagKey: String

    private var columns: [OrderColumn] { OrderColumn.allCases.filter { showsDate || $0 != .date } }

    var body: some View {
        PantrixSurface(shape: theme.shapes.md, border: theme.colors.border) {
            VStack(spacing: 0) {
                row(style: theme.typography.footnote, color: theme.colors.textSecondary) { $0.header }
                    .pantrixTestTag("\(tagKey)_header")
                ForEach(orders) { order in
                    let isSelected = order.id == selection
                    PantrixHorizontalDivider()
                    Button {
                        selection = order.id
                    } label: {
                        row(color: isSelected ? theme.colors.primary.onContainer : nil) { $0.text(of: order) }
                            .background(isSelected ? theme.colors.primary.container : .clear)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .pantrixTestTag("\(tagKey)_row_\(order.id)")
                }
            }
        }
    }

    /// A row of the table: its cells stand side by side and share the row's width.
    private func row(
        style: PantrixTextStyle? = nil,
        color: Color?,
        text: @escaping (OrderColumn) -> String
    ) -> some View {
        SharedWidth(spacing: theme.spacing.md) {
            ForEach(columns, id: \.self) { column in
                PantrixText(text(column), style: style, color: color, maxLines: 1)
                    .frame(maxWidth: .infinity, alignment: column == .total ? .trailing : .leading)
                    .layoutValue(key: WidthShare.self, value: column.share)
            }
        }
        .padding(.horizontal, theme.spacing.md)
        .frame(minHeight: theme.platform.minTouchTarget)
    }
}

/// A column of the table: its header, what it says of an order, and its share of the row's width.
private enum OrderColumn: CaseIterable {
    case id, customer, date, status, total

    var header: String {
        switch self {
        case .id: String(localized: "Order")
        case .customer: String(localized: "Customer")
        case .date: String(localized: "Date")
        case .status: String(localized: "Status")
        case .total: String(localized: "Total")
        }
    }

    var share: CGFloat {
        switch self {
        case .id: 0.8
        case .customer: 2
        case .date: 1.2
        case .status: 1.4
        case .total: 1
        }
    }

    func text(of order: Order) -> String {
        switch self {
        case .id: "#\(order.id)"
        case .customer: order.customer
        case .date: order.date
        case .status: order.status.name
        case .total: order.total
        }
    }
}

/// Lays views side by side, each with its share of the width past the room between them.
private struct SharedWidth: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let heights = zip(subviews, widths(of: subviews, in: width)).map { subview, width in
            subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
        return CGSize(width: width, height: heights.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var start = bounds.minX
        for (subview, width) in zip(subviews, widths(of: subviews, in: bounds.width)) {
            subview.place(
                at: CGPoint(x: start, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(width: width, height: bounds.height)
            )
            start += width + spacing
        }
    }

    private func widths(of subviews: Subviews, in width: CGFloat) -> [CGFloat] {
        let shares = subviews.map { $0[WidthShare.self] }
        let room = max(0, width - spacing * CGFloat(max(shares.count - 1, 0)))
        return shares.map { room * $0 / shares.reduce(0, +) }
    }
}

/// How much of the width a view takes beside the others: one share unless it is given another.
private nonisolated struct WidthShare: LayoutValueKey {
    static let defaultValue: CGFloat = 1
}

// MARK: - Examples

/// `OrdersTable` stands twice: at the page's width and in a box of 280 points. The component asks its own room rather
/// than the window: it is a list in a room narrower than 600 points and a table from 600 on. The date column appears
/// from 840 points on. The table is as tall as its rows, so the reader stands behind it, in its `background`: there it
/// takes the table's size.
///
/// On a phone held upright both are lists. Turn the phone or widen the window, and the upper one turns into a table
/// once it is left with 600 points; the lower one stays a list. The card's window selector shows the same without
/// touching the window: in "Narrow" both are lists; in "Wide" the upper one is a table and the lower one a list. In
/// "Real" the upper one may be a list even while the window reads `medium`: the navigation at the side and the page's
/// margins take their share of the window's width. Had it asked the window, it would have laid a table out in the
/// narrow room that is left.
///
/// The selected order is kept outside the component, above the two views: kept inside them, it would be lost when the
/// view changes. Press a card in the lower list: the same order is selected in the upper view too.
private struct AdaptiveTableOwnRoomSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var selection: String?

    var body: some View {
        let chosen = selection.map { "#\($0)" } ?? String(localized: "none")
        PantrixText(String(localized: "As wide as the page"), style: theme.typography.label)
        OrdersTable(orders: Order.all, selection: $selection, tagKey: "page")
        PantrixText(String(localized: "The same component, in a box of 280 points"), style: theme.typography.label)
        OrdersTable(orders: Order.all, selection: $selection, tagKey: "box").frame(width: 280)
        PantrixText(String(localized: "Selected order: \(chosen)"), tagKey: "selected_order")
    }
}

/// The component's three states, without touching the window: the box's width is picked. A list at 320 points, a table
/// of four columns at 700, five columns with the date column at 900. Where the box is wider than the screen, it scrolls
/// sideways.
///
/// The window never changed; what changed is the room the component is given. `widthClass == .compact` picks the list,
/// and `widthClass >= .expanded` the date column. Pick a row and change the width: the selection stays.
private struct AdaptiveTableBoxWidthsSample: View {
    @State private var width: CGFloat = 320
    @State private var selection: String?

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 320, label: String(localized: "320 points"), tagKey: "320"),
                PantrixSegmentOption(value: 700, label: String(localized: "700 points"), tagKey: "700"),
                PantrixSegmentOption(value: 900, label: String(localized: "900 points"), tagKey: "900")
            ],
            selected: $width,
            tagKey: "box_width"
        )
        ScrollView(.horizontal) {
            OrdersTable(orders: Order.all, selection: $selection, tagKey: "sized").frame(width: width)
        }
    }
}

/// The box is classed by the same breakpoints as the window: where a product has given the window breakpoints of its
/// own, its components follow them too, with nothing to write. Where a component has thresholds of its own, they are
/// given with `breakpoints`.
///
/// Both boxes are 240 points wide. The first is classed by the window's breakpoints and is `compact`. The second is
/// given breakpoints whose `medium` begins at 200 points: at the same width it reads `medium` and is not narrow. The
/// window's size changes neither of them.
private struct AdaptiveTableBreakpointsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixWindowReader(contentAlignment: .leading) { room in
            let name = "\(room.widthClass)"
            PantrixText(String(localized: "By the window's breakpoints: \(name)"), tagKey: "box_window_breakpoints")
                .padding(.horizontal, theme.spacing.md)
        }
        .frame(width: 240, height: 72)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
        PantrixWindowReader(contentAlignment: .leading, breakpoints: PantrixBreakpoints(medium: 200)) { room in
            let name = "\(room.widthClass)"
            PantrixText(String(localized: "If medium begins at 200 points: \(name)"), tagKey: "box_own_breakpoints")
                .padding(.horizontal, theme.spacing.md)
        }
        .frame(width: 240, height: 72)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
    }
}

/// Inside a page that scrolls the height of a box is its content's, or the one it is given: it says nothing of the
/// window. A box a few lines tall reads `compact`, and is short on the largest iPad too. So a component asks its room
/// about the width and the window about the height.
///
/// The first box is given no height: the reader stands behind the text and tells the room the text takes. The second is
/// given a height of 72 points. Both are short, whatever the window is. The last line is the window's answer: it says
/// yes on a phone on its side or in a window shorter than 480 points. Pick "Short" in the card's window selector: the
/// last line changes, and the answers of the two boxes do not.
private struct AdaptiveTableHeightSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var box = PantrixWindow(size: .zero)

    var body: some View {
        PantrixText(
            String(localized: "A box with no height given: \(name(of: box)), isShort: \(answer(of: box))"),
            tagKey: "box_free_height"
        )
        .padding(theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onRoomChange { box = $0 }
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
        PantrixWindowReader(contentAlignment: .leading) { room in
            PantrixText(
                String(localized: "A box of 72 points: \(name(of: room)), isShort: \(answer(of: room))"),
                tagKey: "box_fixed_height"
            )
            .padding(.horizontal, theme.spacing.md)
        }
        .frame(height: 72)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
        PantrixText(
            String(localized: "The window: \(name(of: window)), isShort: \(answer(of: window))"),
            tagKey: "window_height"
        )
    }

    private func name(of window: PantrixWindow) -> String { "\(window.heightClass)" }

    private func answer(of window: PantrixWindow) -> String {
        window.isShort ? String(localized: "yes") : String(localized: "no")
    }
}

/// `theme.layout(for: window)` gives the measures by the window's class. A component that looks at its own room asks
/// `theme.layout(for: room)` and takes the measures of the room's class: its room is not the window's.
///
/// The box is 240 points wide, and the gap between the two rectangles inside it is its gutter. The lines under them put
/// the two gutters side by side: from 840 points on the window's gutter grows and the box's stays the same. In a window
/// narrower than that the two are equal. Try "Narrow" and "Wide" in the card's window selector: only the window's
/// changes.
private struct AdaptiveTableLayoutOfTheBoxSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var box = PantrixWindow(size: .zero)

    var body: some View {
        let gutter = theme.layout(for: box).gutter
        let windowGutter = theme.layout(for: window).gutter
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: gutter) {
                ForEach(0..<2, id: \.self) { _ in
                    PantrixSurface(color: theme.colors.neutral.container) { Color.clear }
                }
            }
            .frame(height: 48)
            PantrixText(String(localized: "The box's gutter: \(Int(gutter.rounded())) points"), tagKey: "box_gutter")
            PantrixText(
                String(localized: "The window's gutter: \(Int(windowGutter.rounded())) points"),
                tagKey: "window_gutter"
            )
        }
        .frame(width: 240)
        .onRoomChange { box = $0 }
    }
}

/// Inside the reader `@Environment(\.pantrixWindow)` is still the window. Where everything inside is to ask the box
/// instead, as in a pane whose content is a screen of its own, the box is given to the content as its window:
/// `.environment(\.pantrixWindow, room)`.
///
/// The box is 240 points wide and holds the same view twice, a line that asks its window for its width. The first
/// stands there as it is: its answer is the window's. The second is given the box: its answer is the box's, which is
/// narrow. In a narrow window the two lines say the same; to see the difference, pick "Wide" in the card's window
/// selector, turn the phone or make the window at least 600 points wide.
private struct AdaptiveTableBoxAsWindowSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixWindowReader { room in
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                WidthAnswer(tagKey: "asks_window") { String(localized: "Asks the window: \($0)") }
                WidthAnswer(tagKey: "asks_box") { String(localized: "Asks the box: \($0)") }
                    .environment(\.pantrixWindow, room)
            }
        }
        .frame(width: 240, height: 72)
    }
}

/// A line that says whether the window it is in, or the one it is given, is narrow or wide.
private struct WidthAnswer: View {
    @Environment(\.pantrixWindow) private var window
    let tagKey: String
    let words: (String) -> String

    var body: some View {
        let width = window.byWidth(compact: String(localized: "narrow"), medium: String(localized: "wide"))
        PantrixText(words(width), tagKey: tagKey)
    }
}

/// `contentAlignment` places content that is smaller than the box inside the box: in the first box the text is in the
/// middle. Unless it is given, content stands at the top and at the start.
///
/// The reader offers its content the whole box. In the second one the surface holds a text that grows,
/// `.frame(maxWidth: .infinity, maxHeight: .infinity)`, and so it fills the box although it is given no size of its
/// own.
private struct AdaptiveTableContentPlacementSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixWindowReader(contentAlignment: .center) { room in
            let name = "\(room.widthClass)"
            PantrixText(
                String(localized: "Centred content in a box that reads \(name)"),
                textAlign: .center,
                tagKey: "box_centered"
            )
        }
        .frame(height: 72)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
        PantrixWindowReader { room in
            let name = "\(room.widthClass)"
            PantrixSurface(color: theme.colors.primary.container) {
                PantrixText(String(localized: "Content filling a box that reads \(name)"), tagKey: "box_filled")
                    .padding(theme.spacing.md)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .frame(height: 72)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
    }
}
