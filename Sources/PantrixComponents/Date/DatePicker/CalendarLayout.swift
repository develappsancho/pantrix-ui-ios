import SwiftUI

/// Gives a calendar its width: as wide as seven days' rooms by itself, narrower where it is given less, and where it
/// fills its place as wide as that, up to a most.
struct CalendarWidth: Layout {
    let own: CGFloat
    let widest: CGFloat
    /// Whether it takes more width than its own where it is given it.
    let fills: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let given = proposal.width ?? own
        let width = max(0, min(given, fills ? widest : own))
        let height = subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}

/// Puts views in columns of one width, a row after another. A row is as tall as a day's column is wide and no taller
/// than a day's room, or a share of that: a calendar that is wider has wider columns and rows of the same height.
struct CalendarRows: Layout {
    var columns = 1
    /// How many of the calendar's seven columns the layout is wide.
    var days: CGFloat = 7
    /// How tall a day's room is at the most.
    let cell: CGFloat
    /// How much of a day's room a row is tall.
    var share: CGFloat = 1

    private func rowHeight(in width: CGFloat) -> CGFloat { max(0, min(width / days, cell) * share) }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.flatMap { $0 == .infinity ? nil : $0 } ?? cell * days
        let rows = (subviews.count + columns - 1) / columns
        return CGSize(width: width, height: rowHeight(in: width) * CGFloat(rows))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let size = CGSize(width: bounds.width / CGFloat(columns), height: rowHeight(in: bounds.width))
        for (index, subview) in subviews.enumerated() {
            let (row, column) = index.quotientAndRemainder(dividingBy: columns)
            subview.place(
                at: CGPoint(
                    x: bounds.minX + (CGFloat(column) + 0.5) * size.width,
                    y: bounds.minY + (CGFloat(row) + 0.5) * size.height
                ),
                anchor: .center,
                proposal: ProposedViewSize(size)
            )
        }
    }
}

/// Draws a mark in the middle of its room: as wide as it is tall for a day, or a share of the room's width for a pill.
struct MarkInItsRoom: Layout {
    /// How much of the room's height the mark has.
    let height: CGFloat
    /// How much of its width, and the most it is wide, or nil for a round mark.
    var width: (share: CGFloat, most: CGFloat)?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tall = min(bounds.width, bounds.height) * height
        let size = CGSize(width: width.map { min(bounds.width * $0.share, $0.most) } ?? tall, height: tall)
        for subview in subviews {
            subview.place(
                at: CGPoint(x: bounds.midX, y: bounds.midY),
                anchor: .center,
                proposal: ProposedViewSize(size)
            )
        }
    }
}

/// The band of a stretch under a day's room: round where it ends at the day, and running on to the room's edge where
/// it goes on in the same row.
struct StretchBand: Shape {
    let marks: DayMarks
    /// How much of the room's height the band has.
    let share: CGFloat
    /// Whether the day before is to the right.
    let isRightToLeft: Bool

    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        let height = min(rect.width, rect.height) * share
        let runsLeft = isRightToLeft ? marks.runsAfter : marks.runsBefore
        let runsRight = isRightToLeft ? marks.runsBefore : marks.runsAfter
        let left = runsLeft ? rect.minX : rect.midX - height / 2
        let right = runsRight ? rect.maxX : rect.midX + height / 2
        let (atLeft, atRight) = (runsLeft ? 0 : height / 2, runsRight ? 0 : height / 2)
        return Path(
            roundedRect: CGRect(x: left, y: rect.midY - height / 2, width: right - left, height: height),
            cornerRadii: RectangleCornerRadii(
                topLeading: atLeft,
                bottomLeading: atLeft,
                bottomTrailing: atRight,
                topTrailing: atRight
            )
        )
    }
}
