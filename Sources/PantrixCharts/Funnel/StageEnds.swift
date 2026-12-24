import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Which stage's end a part of a funnel's layout is, or nil for the plot.
private struct StageEnd: LayoutValueKey, Equatable {
    static let defaultValue: StageEnd? = nil

    let index: Int
    let isHead: Bool
}

/// Lays a funnel's plot out between what the caller has of its stages at their two ends: over and under its column
/// where the stages stand side by side, and before and after its row where they go down. The plot gives them the room
/// they ask for.
struct StageEnds: View {
    let stages: [PantrixFunnelStage]
    let isTurned: Bool
    /// Between two stages, and between a stage and what stands at its end.
    let gap: CGFloat
    let labelGap: CGFloat
    let head: ((PantrixFunnelStage) -> AnyView)?
    let foot: ((PantrixFunnelStage) -> AnyView)?
    let ink: Color
    let plot: AnyView
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        EndsLayout(count: stages.count, isTurned: isTurned, gap: gap, labelGap: labelGap) {
            if let head { ends(head, isHead: true) }
            plot
            if let foot { ends(foot, isHead: false) }
        }
    }

    private func ends(_ slot: @escaping (PantrixFunnelStage) -> AnyView, isHead: Bool) -> some View {
        ForEach(stages.indices, id: \.self) { index in
            slot(stages[index])
                .pantrixTextStyle(theme.typography.caption)
                .environment(\.pantrixContentColor, ink)
                .layoutValue(key: StageEnd.self, value: StageEnd(index: index, isHead: isHead))
        }
    }
}

private struct EndsLayout: Layout {
    let count: Int
    let isTurned: Bool
    let gap: CGFloat
    let labelGap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: .zero)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let along = isTurned ? bounds.width : bounds.height
        let long = max((along - gap * CGFloat(count - 1)) / CGFloat(max(count, 1)), 0)
        // An end is as wide as its column, or no wider than a third of the chart.
        let room = ProposedViewSize(width: isTurned ? long : bounds.width / 3, height: nil)
        func reach(_ isHead: Bool) -> CGFloat {
            let sizes = subviews.filter { $0[StageEnd.self]?.isHead == isHead }.map { $0.sizeThatFits(room) }
            return (sizes.map { isTurned ? $0.height : $0.width }.max()).map { $0 + labelGap } ?? 0
        }
        let (before, after) = (reach(true), reach(false))
        let plot =
            isTurned
            ? CGRect(
                x: bounds.minX,
                y: bounds.minY + before,
                width: bounds.width,
                height: max(bounds.height - before - after, 0)
            )
            : CGRect(
                x: bounds.minX + before,
                y: bounds.minY,
                width: max(bounds.width - before - after, 0),
                height: bounds.height
            )
        for subview in subviews {
            guard let end = subview[StageEnd.self] else {
                subview.place(at: plot.origin, proposal: ProposedViewSize(plot.size))
                continue
            }
            let middle = (isTurned ? bounds.minX : bounds.minY) + CGFloat(end.index) * (long + gap) + long / 2
            if isTurned {
                let y = end.isHead ? plot.minY - labelGap : plot.maxY + labelGap
                subview.place(at: CGPoint(x: middle, y: y), anchor: end.isHead ? .bottom : .top, proposal: room)
            } else {
                let x = end.isHead ? plot.minX - labelGap : plot.maxX + labelGap
                subview.place(at: CGPoint(x: x, y: middle), anchor: end.isHead ? .trailing : .leading, proposal: room)
            }
        }
    }
}
