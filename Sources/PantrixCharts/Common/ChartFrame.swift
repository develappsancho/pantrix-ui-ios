import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a chart is laid out of.
enum ChartSlot: LayoutValueKey {
    case plot
    case legend
    case tools

    static let defaultValue = ChartSlot.plot
}

/// Lays a chart out: the legend at its side, the plot in what is left, and the row of its buttons above the plot at the
/// side lines end at.
///
/// The chart is as large as the room it is given. Where nothing bounds its width it is 320 points wide; where nothing
/// bounds its height, in a page that scrolls, its plot with its axes is as tall as its style says, and the legend above
/// or under it, the buttons and the navigator add their own heights: a chart is not squeezed by the names of its
/// series, nor by what looks closer at it.
struct ChartFrame: Layout {
    let style: PantrixChartStyle
    let legend: PantrixChartLegend?
    /// Whether the plot's box has a navigator under the plot, which makes the chart taller.
    var hasNavigator = false
    /// How tall the chart is where nothing says, for one that is not as tall as its style's `height`.
    var height: ChartHeight?

    private struct Parts {
        var plot = CGRect.zero
        var legend: CGRect?
        var tools: CGRect?
        var size = CGSize.zero
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 320
        return parts(width: width, height: proposal.height.flatMap { $0.isFinite ? $0 : nil }, subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let parts = parts(width: bounds.width, height: bounds.height, subviews)
        for subview in subviews {
            let frame: CGRect? =
                switch subview[ChartSlot.self] {
                case .plot: parts.plot
                case .legend: parts.legend
                case .tools: parts.tools
                }
            guard let frame else { continue }
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    /// Where each part stands, from the side lines start at.
    private func parts(width: CGFloat, height: CGFloat?, _ subviews: Subviews) -> Parts {
        func part(_ slot: ChartSlot) -> LayoutSubview? { subviews.first { $0[ChartSlot.self] == slot } }
        var parts = Parts()
        let gap = style.labelGap ?? 0
        let strip = hasNavigator ? (style.navigatorHeight ?? 0) + gap : 0
        let tools = part(.tools)?.sizeThatFits(.unspecified)
        let above = tools.map { $0.height + gap } ?? 0
        let isBeside = legend?.isBeside ?? false
        let entries = part(.legend).map { entries -> CGSize in
            // Beside the chart it is as wide as it needs, up to two fifths of the chart.
            guard isBeside else { return entries.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
            let ideal = entries.sizeThatFits(.unspecified)
            // What is no taller than the chart keeps its own height, and what can be lower is as low as the chart.
            let room = height ?? style.height ?? ideal.height
            guard ideal.width > width * 0.4 || ideal.height > room else { return ideal }
            return entries.sizeThatFits(
                ProposedViewSize(width: min(ideal.width, width * 0.4), height: min(ideal.height, room))
            )
        }
        let legendGap = style.legendGap ?? 0
        let taken = entries.map { (isBeside ? $0.width : $0.height) + legendGap } ?? 0
        let plotWidth = max(width - (isBeside ? taken : 0), 0)
        let own = self.height?.points(plotWidth) ?? style.height ?? 0
        let tall = height ?? own + (isBeside ? 0 : taken) + above + strip
        parts.size = CGSize(width: width, height: tall)
        let box = CGSize(width: plotWidth, height: max(tall - (isBeside ? 0 : taken), 0))
        let origin = CGPoint(
            x: legend?.position == .start ? taken : 0,
            y: legend?.position == .top ? taken : 0
        )
        parts.plot = CGRect(
            x: origin.x,
            y: origin.y + above,
            width: box.width,
            height: max(box.height - above, 0)
        )
        parts.tools = tools.map {
            CGRect(origin: CGPoint(x: origin.x + max(box.width - $0.width, 0), y: origin.y), size: $0)
        }
        parts.legend = entries.map { entries in
            let along: CGFloat =
                switch legend?.alignment ?? .center {
                case .start: 0
                case .center: max((tall - entries.height) / 2, 0)
                case .end: max(tall - entries.height, 0)
                }
            let corner =
                switch legend?.position ?? .bottom {
                case .top: CGPoint.zero
                case .bottom: CGPoint(x: 0, y: tall - entries.height)
                case .start: CGPoint(x: 0, y: along)
                case .end: CGPoint(x: width - entries.width, y: along)
                }
            return CGRect(origin: corner, size: isBeside ? entries : CGSize(width: width, height: entries.height))
        }
        return parts
    }
}

/// How tall a chart is where nothing says, by how wide it is.
struct ChartHeight: Sendable {
    let points: @Sendable (_ width: CGFloat) -> CGFloat
}

extension View {
    func chartSlot(_ slot: ChartSlot) -> some View { layoutValue(key: ChartSlot.self, value: slot) }
}
