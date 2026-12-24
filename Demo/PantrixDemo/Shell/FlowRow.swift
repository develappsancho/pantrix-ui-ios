import SwiftUI

/// What stands side by side, and goes on in another row where there is no more room.
struct FlowRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let rows = rows(subviews, proposal.width ?? .infinity)
        return CGSize(
            width: rows.map(\.width).max() ?? 0,
            height: rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        var top = bounds.minY
        for row in rows(subviews, bounds.width) {
            var left = bounds.minX
            for (place, size) in zip(row.places, row.sizes) {
                subviews[place].place(
                    at: CGPoint(x: left, y: top + (row.height - size.height) / 2),
                    proposal: ProposedViewSize(size)
                )
                left += size.width + spacing
            }
            top += row.height + spacing
        }
    }

    private struct Row {
        var places: Range<Int>
        var sizes: [CGSize] = []
        var width: CGFloat = 0
        var height: CGFloat { sizes.map(\.height).max() ?? 0 }
    }

    private func rows(_ subviews: Subviews, _ width: CGFloat) -> [Row] {
        var rows: [Row] = []
        for (place, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(ProposedViewSize(width: width.isFinite ? width : nil, height: nil))
            if let last = rows.last, last.width + spacing + size.width <= width {
                rows[rows.count - 1].width += spacing
            } else {
                rows.append(Row(places: place..<place))
            }
            rows[rows.count - 1].places = rows[rows.count - 1].places.lowerBound..<place + 1
            rows[rows.count - 1].sizes.append(size)
            rows[rows.count - 1].width += min(size.width, width)
        }
        return rows
    }
}
