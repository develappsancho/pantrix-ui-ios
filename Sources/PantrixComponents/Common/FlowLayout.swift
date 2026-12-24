import SwiftUI

/// Puts views side by side, as many on a line as its width takes and the rest on the next, each on its line's baseline.
package struct FlowLayout: Layout {
    /// The room between two views on a line.
    private let spacing: CGFloat
    /// The room between two lines.
    private let lineSpacing: CGFloat
    /// Where a line stands that is narrower than the room.
    private let alignment: HorizontalAlignment

    package init(spacing: CGFloat, lineSpacing: CGFloat, alignment: HorizontalAlignment = .leading) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
        self.alignment = alignment
    }

    private struct Line {
        var indices: Range<Int>
        var sizes: [CGSize]
        /// How far under the line's top its baseline is.
        var baseline: CGFloat = 0
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    package func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let lines = lines(of: subviews, in: proposal.width ?? .infinity)
        let gaps = lineSpacing * CGFloat(max(0, lines.count - 1))
        return CGSize(width: lines.map(\.width).max() ?? 0, height: lines.map(\.height).reduce(gaps, +))
    }

    package func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var top = bounds.minY
        for line in lines(of: subviews, in: bounds.width) {
            let rest = bounds.width - line.width
            var start = bounds.minX + (alignment == .trailing ? rest : alignment == .center ? rest / 2 : 0)
            for (index, size) in zip(line.indices, line.sizes) {
                let own = subviews[index].dimensions(in: ProposedViewSize(size))[.firstTextBaseline]
                subviews[index].place(
                    at: CGPoint(x: start, y: top + line.baseline - own),
                    proposal: ProposedViewSize(size)
                )
                start += size.width + spacing
            }
            top += line.height + lineSpacing
        }
    }

    private func lines(of subviews: Subviews, in width: CGFloat) -> [Line] {
        var lines: [Line] = []
        var line = Line(indices: 0..<0, sizes: [])
        for index in subviews.indices {
            let ideal = subviews[index].sizeThatFits(.unspecified)
            // One wider than the whole line wraps in it.
            let size =
                ideal.width > width ? subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil)) : ideal
            if !line.sizes.isEmpty, line.width + spacing + size.width > width + 0.01 {
                lines.append(line)
                line = Line(indices: index..<index, sizes: [])
            }
            line.width += size.width + (line.sizes.isEmpty ? 0 : spacing)
            line.indices = line.indices.lowerBound..<(index + 1)
            line.sizes.append(size)
        }
        if !line.sizes.isEmpty { lines.append(line) }
        return lines.map { line in
            var line = line
            var under: CGFloat = 0
            for (index, size) in zip(line.indices, line.sizes) {
                let own = subviews[index].dimensions(in: ProposedViewSize(size))[.firstTextBaseline]
                line.baseline = max(line.baseline, own)
                under = max(under, size.height - own)
            }
            line.height = line.baseline + under
            return line
        }
    }
}
