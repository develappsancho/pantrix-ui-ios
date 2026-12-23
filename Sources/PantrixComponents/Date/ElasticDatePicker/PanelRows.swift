import SwiftUI

/// Controls side by side, each a share of the row's width by its weight, in the middle of the row's height.
struct WeightedRow: Layout {
    let gap: CGFloat
    let weights: [CGFloat]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? subviews.map { $0.sizeThatFits(.unspecified).width }.reduce(0, +)
        return row(subviews, widths(in: width), gap: gap).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        row(subviews, widths(in: bounds.width), gap: gap).place(in: bounds)
    }

    private func widths(in width: CGFloat) -> [CGFloat] {
        let room = max(0, width - gap * CGFloat(weights.count - 1))
        return weights.map { room * $0 / max(1, weights.reduce(0, +)) }
    }
}

/// The quick select's direction, amount, unit and Apply, in one row. Apply is as wide as its word, and the other three
/// share what it leaves in the measure of what each needs: the selects what their longest option takes, and the amount
/// two digits' room.
///
/// It is the room that decides. Where the four do not have what they need Apply is its tick alone, and the selects have
/// less than they need: each keeps what the words it shows take in its box, the unit's first, and where the room is
/// less than that the direction's words are cut.
struct QuickSelectRow: Layout {
    let gap: CGFloat
    /// How wide the direction's and the unit's boxes are for the words they show.
    let shown: (direction: CGFloat, unit: CGFloat)

    /// What an amount needs.
    static let amount: CGFloat = 40

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let own = wants(subviews).reduce(subviews[3].sizeThatFits(.unspecified).width + gap * 3, +)
        return row(subviews, widths(in: proposal.width ?? own, subviews), gap: gap).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        row(subviews, widths(in: bounds.width, subviews), gap: gap).place(in: bounds)
    }

    private func wants(_ subviews: Subviews) -> [CGFloat] {
        [subviews[0].sizeThatFits(.unspecified).width, Self.amount, subviews[2].sizeThatFits(.unspecified).width]
    }

    private func widths(in width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let wants = wants(subviews)
        let word = subviews[3].sizeThatFits(.unspecified).width
        let isInWords = wants.reduce(word + gap * 3, +) <= width
        let apply = isInWords ? word : subviews[3].sizeThatFits(.zero).width
        let room = max(0, width - apply - gap * 3)
        return Self.shares(of: room, wants: wants, shown: shown) + [apply]
    }

    /// The widths of the direction, the amount and the unit in a room.
    ///
    /// - Parameters:
    ///   - room: The room.
    ///   - wants: What each of the three needs.
    ///   - shown: What the words that are shown take.
    static func shares(
        of room: CGFloat,
        wants: [CGFloat],
        shown: (direction: CGFloat, unit: CGFloat)
    ) -> [CGFloat] {
        let wanted = wants.reduce(0, +)
        if room >= wanted { return wants.map { room * $0 / max(1, wanted) } }
        let amount = min(wants[1], room)
        let rest = room - amount
        let direction = min(shown.direction, wants[0])
        let unit = min(shown.unit, wants[2])
        guard rest >= direction + unit else { return [rest - min(unit, rest), amount, min(unit, rest)] }
        // The two share what is left over in the measure of what each wants past what it shows.
        let over = (wants[0] - direction) + (wants[2] - unit)
        let first = direction + (rest - direction - unit) * (wants[0] - direction) / max(1, over)
        return [first, amount, rest - first]
    }
}

/// The switch, the amount and the unit of a refresh by itself: in one row where all three have what they need, and
/// where not the switch on a line of its own and the two under it.
struct AutoRefreshRow: Layout {
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let own = subviews[0].sizeThatFits(.unspecified).width + QuickSelectRow.amount + gap * 2
        let width = proposal.width ?? own + subviews[2].sizeThatFits(.unspecified).width
        let rows = rows(in: width, subviews)
        return CGSize(width: width, height: rows.map(\.size.height).reduce(gap * CGFloat(rows.count - 1), +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var top = bounds.minY
        for row in rows(in: bounds.width, subviews) {
            row.place(in: CGRect(x: bounds.minX, y: top, width: bounds.width, height: row.size.height))
            top += row.size.height + gap
        }
    }

    private func rows(in width: CGFloat, _ subviews: Subviews) -> [ControlRow] {
        let switched = subviews[0].sizeThatFits(.unspecified).width
        let wants = [QuickSelectRow.amount, subviews[2].sizeThatFits(.unspecified).width]
        let wanted = wants.reduce(0, +)
        let isOneRow = switched + wanted + gap * 2 <= width
        let room = max(0, isOneRow ? width - switched - gap * 2 : width - gap)
        let shares = wants.map { room * $0 / max(1, wanted) }
        return isOneRow
            ? [row(subviews, [switched] + shares, gap: gap)]
            : [row([subviews[0]], [min(switched, width)], gap: gap), row(subviews.dropFirst(), shares, gap: gap)]
    }
}

/// Views side by side in widths of their own, in the middle of the tallest one's height.
struct ControlRow {
    fileprivate let parts: [(view: LayoutSubview, size: CGSize)]
    fileprivate let gap: CGFloat

    var size: CGSize {
        CGSize(
            width: parts.map(\.size.width).reduce(gap * CGFloat(max(0, parts.count - 1)), +),
            height: parts.map(\.size.height).max() ?? 0
        )
    }

    func place(in bounds: CGRect) {
        var left = bounds.minX
        for part in parts {
            part.view.place(
                at: CGPoint(x: left, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(part.size)
            )
            left += part.size.width + gap
        }
    }
}

private func row(_ views: some Sequence<LayoutSubview>, _ widths: [CGFloat], gap: CGFloat) -> ControlRow {
    ControlRow(
        parts: zip(views, widths).map { view, width in
            let height = view.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            return (view, CGSize(width: width, height: height))
        },
        gap: gap
    )
}
