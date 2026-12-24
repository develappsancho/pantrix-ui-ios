import PantrixFoundation
import SwiftUI

/// Cells of one size in as many columns as there is room for, each row as tall as its tallest.
struct DemoGrid: Layout {
    /// The narrowest a cell may be.
    var minCell: CGFloat = 260
    var maxColumns = 3
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: minCell, height: 0)).width
        let rows = rows(subviews, width)
        return CGSize(width: width, height: rows.reduce(0, +) + gap * CGFloat(max(rows.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let columns = columns(bounds.width)
        let cell = cell(bounds.width)
        var top = bounds.minY
        for (row, height) in rows(subviews, bounds.width).enumerated() {
            for place in (row * columns)..<min((row + 1) * columns, subviews.count) {
                let left = bounds.minX + CGFloat(place % columns) * (cell + gap)
                subviews[place].place(
                    at: CGPoint(x: left, y: top),
                    proposal: ProposedViewSize(width: cell, height: height)
                )
            }
            top += height + gap
        }
    }

    private func columns(_ width: CGFloat) -> Int { min(max(Int((width + gap) / (minCell + gap)), 1), maxColumns) }

    private func cell(_ width: CGFloat) -> CGFloat {
        let columns = CGFloat(columns(width))
        return max((width - gap * (columns - 1)) / columns, 0)
    }

    private func rows(_ subviews: Subviews, _ width: CGFloat) -> [CGFloat] {
        let columns = columns(width)
        let cell = cell(width)
        return stride(from: 0, to: subviews.count, by: columns).map { first in
            subviews[first..<min(first + columns, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: cell, height: nil)).height }
                .max() ?? 0
        }
    }
}
