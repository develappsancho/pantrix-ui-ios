import SwiftUI

extension View {
    /// Gives the view a share of the width it is offered.
    func shareOfTheWidth(_ share: CGFloat) -> some View { WidthShare(share: share) { self } }
}

private struct WidthShare: Layout {
    let share: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let own = proposal.width.map { $0 * share }
        return subviews.first?.sizeThatFits(ProposedViewSize(width: own, height: proposal.height)) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(
            at: bounds.origin,
            proposal: ProposedViewSize(width: bounds.width, height: proposal.height)
        )
    }
}
