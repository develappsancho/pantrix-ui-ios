import SwiftUI

/// Puts views one under the other in a column as wide as the widest of them, each where it says it stands across it:
/// SwiftUI's own stack has one alignment for all.
///
/// Where they are taller than the room, the one of the lowest layout priority gives way: the part that scrolls. Where
/// the room is taller, what can grow does.
struct HuggingColumn: Layout {
    /// The least the column is wide.
    var minWidth: CGFloat = 0
    /// The room between two of them.
    var spacing: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = sizes(of: subviews, in: proposal)
        return CGSize(
            width: min(max(sizes.map(\.width).max() ?? 0, minWidth), proposal.width ?? .infinity),
            height: sizes.map(\.height).reduce(gaps(sizes.count), +)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var top = bounds.minY
        let room = ProposedViewSize(bounds.size)
        let sizes = sizes(of: subviews, in: room)
        for index in subviews.indices.sorted(by: { subviews[$0][ColumnOrder.self] < subviews[$1][ColumnOrder.self] }) {
            let (view, size) = (subviews[index], sizes[index])
            let rest = bounds.width - size.width
            let across: CGFloat =
                switch view[ColumnAlignment.self] {
                case .center: rest / 2
                case .trailing: rest
                default: 0
                }
            view.place(at: CGPoint(x: bounds.minX + across, y: top), proposal: ProposedViewSize(size))
            top += size.height + spacing
        }
    }

    private func gaps(_ count: Int) -> CGFloat { spacing * CGFloat(max(0, count - 1)) }

    private func sizes(of subviews: Subviews, in proposal: ProposedViewSize) -> [CGSize] {
        var sizes = subviews.map { $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) }
        guard let height = proposal.height else { return sizes }
        let short = sizes.map(\.height).reduce(gaps(sizes.count), +) - height
        if short < 0, height < .infinity {
            var rest = -short
            for index in subviews.indices where rest > 0 {
                let room = ProposedViewSize(width: proposal.width, height: sizes[index].height + rest)
                let grown = subviews[index].sizeThatFits(room).height
                guard grown > sizes[index].height else { continue }
                rest -= grown - sizes[index].height
                sizes[index].height = grown
            }
            return sizes
        }
        guard short > 0, let least = subviews.map(\.priority).min(),
            let soft = subviews.firstIndex(where: { $0.priority == least })
        else { return sizes }
        let left = max(0, sizes[soft].height - short)
        sizes[soft].height = min(
            left,
            subviews[soft].sizeThatFits(ProposedViewSize(width: proposal.width, height: left)).height
        )
        return sizes
    }
}

private struct ColumnAlignment: LayoutValueKey {
    static let defaultValue = HorizontalAlignment.leading
}

private struct ColumnOrder: LayoutValueKey {
    static let defaultValue = 0
}

extension View {
    /// Which place the view has down the `HuggingColumn` it is in, where that is not the one it is written in: a view
    /// that changes its place stays the view it is.
    func columnOrder(_ order: Int) -> some View { layoutValue(key: ColumnOrder.self, value: order) }

    /// Where the view stands across the `HuggingColumn` it is in.
    func columnAlignment(_ alignment: HorizontalAlignment) -> some View {
        layoutValue(key: ColumnAlignment.self, value: alignment)
    }
}
