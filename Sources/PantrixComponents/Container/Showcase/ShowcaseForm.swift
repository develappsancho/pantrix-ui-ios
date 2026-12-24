import PantrixFoundation
import SwiftUI

/// The side of a showcase scaffold with the form: its bars, and between them what scrolls where it does not fit.
struct ShowcaseForm<TopBar: View, BottomBar: View, Parts: View>: View {
    let style: PantrixShowcaseScaffoldStyle
    let layout: PantrixShowcaseFormLayout
    let hasHeader: Bool
    let hasFooter: Bool
    /// Whether a line parts the bars from the form, which has the window to itself.
    let hasLines: Bool
    /// Whether the side is as tall as the room, or as tall as what it holds.
    let fills: Bool
    @ViewBuilder let topBar: TopBar
    @ViewBuilder let bottomBar: BottomBar
    @ViewBuilder let parts: Parts
    private var topTag: String?
    private var bottomTag: String?
    @State private var room: CGFloat = 0
    @State private var covered: CGFloat = 0

    init(
        style: PantrixShowcaseScaffoldStyle,
        layout: PantrixShowcaseFormLayout,
        hasHeader: Bool,
        hasFooter: Bool,
        hasLines: Bool,
        fills: Bool,
        @ViewBuilder topBar: () -> TopBar,
        @ViewBuilder bottomBar: () -> BottomBar,
        @ViewBuilder parts: () -> Parts
    ) {
        self.style = style
        self.layout = layout
        self.hasHeader = hasHeader
        self.hasFooter = hasFooter
        self.hasLines = hasLines
        self.fills = fills
        self.topBar = topBar()
        self.bottomBar = bottomBar()
        self.parts = parts()
    }

    func barTags(top: String?, bottom: String?) -> Self {
        var form = self
        form.topTag = top
        form.bottomTag = bottom
        return form
    }

    var body: some View {
        let padding = style.formPadding ?? 0
        let frame = fills ? AnyLayout(FillingFrame()) : AnyLayout(HuggingFrame())
        HuggingColumn {
            bar(atTheTop: true) { topBar }.clearOfWindowControls(.leading).accessibilityElement(children: .contain)
                .pantrixTestTag(topTag)
            frame {
                ScrollView(.vertical) {
                    FormColumn(
                        isSpread: layout == .spread,
                        hasHeader: hasHeader,
                        hasFooter: hasFooter,
                        gap: style.sectionGap ?? 0,
                        least: fills ? max(0, room - 2 * padding) : 0
                    ) { parts }
                    .padding(padding)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { room = $0 }
            }
            .layoutPriority(-1)
            // The keyboard comes over the bar at the foot before it takes room from the form.
            CoveredBar(covered: covered) { bar(atTheTop: false) { bottomBar } }
                .accessibilityElement(children: .contain)
                .pantrixTestTag(bottomTag)
        }
        .readingKeyboard($covered)
    }

    private func bar(atTheTop: Bool, @ViewBuilder _ content: () -> some View) -> some View {
        FormBar(isAtTheTop: atTheTop, sides: style.formPadding ?? 0, ends: style.barPadding ?? 0) {
            // One view, whatever is in it.
            ZStack { content() }
            if hasLines { PantrixDivider() }
        }
    }
}

/// As large as the room it is given.
private struct FillingFrame: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: .zero)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}

/// A row with a line on the side the form is on. With nothing in it, it takes no room.
private struct FormBar: Layout {
    let isAtTheTop: Bool
    let sides: CGFloat
    let ends: CGFloat

    private func row(_ subviews: Subviews, in width: CGFloat?) -> CGSize {
        let room = width.map { max(0, $0 - 2 * sides) }
        return subviews.first?.sizeThatFits(ProposedViewSize(width: room, height: nil)) ?? .zero
    }

    private func line(_ subviews: Subviews, in width: CGFloat?) -> CGFloat {
        subviews.count > 1 ? subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height : 0
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let row = row(subviews, in: proposal.width)
        let width = proposal.width ?? row.width + 2 * sides
        guard row.height > 0 else { return CGSize(width: width, height: 0) }
        return CGSize(width: width, height: row.height + 2 * ends + line(subviews, in: width))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let row = row(subviews, in: bounds.width)
        let line = line(subviews, in: bounds.width)
        let isEmpty = row.height == 0
        subviews.first?.place(
            at: CGPoint(x: bounds.midX, y: bounds.minY + ends + (isAtTheTop ? 0 : line)),
            anchor: .top,
            proposal: ProposedViewSize(row)
        )
        if subviews.count > 1 {
            subviews[1].place(
                at: CGPoint(x: bounds.minX, y: isAtTheTop ? bounds.maxY - line : bounds.minY),
                proposal: ProposedViewSize(width: isEmpty ? 0 : bounds.width, height: isEmpty ? 0 : line)
            )
        }
    }
}

/// The header, the form and the footer down the side, each in the middle of its width.
struct FormColumn: Layout {
    let isSpread: Bool
    let hasHeader: Bool
    let hasFooter: Bool
    let gap: CGFloat
    /// The least the column is tall.
    let least: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = sizes(subviews, in: proposal.width)
        return CGSize(
            width: proposal.width ?? sizes.map(\.width).max() ?? 0,
            height: max(least, sizes.map(\.height).reduce(gap * CGFloat(max(0, sizes.count - 1)), +))
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = sizes(subviews, in: bounds.width)
        for (index, top) in tops(sizes.map(\.height), in: bounds.height).enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.midX, y: bounds.minY + top),
                anchor: .top,
                proposal: ProposedViewSize(sizes[index])
            )
        }
    }

    private func sizes(_ subviews: Subviews, in width: CGFloat?) -> [CGSize] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
    }

    /// Where each part begins, in a column as tall as `room`.
    func tops(_ heights: [CGFloat], in room: CGFloat) -> [CGFloat] {
        guard isSpread else {
            var top = max(0, (room - heights.reduce(gap * CGFloat(max(0, heights.count - 1)), +)) / 2)
            return heights.map { height in
                defer { top += height + gap }
                return top
            }
        }
        let form = heights[hasHeader ? 1 : 0]
        let above = hasHeader ? heights[0] + gap : 0
        let below = hasFooter ? room - heights[heights.count - 1] - gap : room
        var tops: [CGFloat] = hasHeader ? [0] : []
        tops.append(max(above, above + (below - above - form) / 2))
        if hasFooter { tops.append(max(above + form + gap, room - heights[heights.count - 1])) }
        return tops
    }
}
