import SwiftUI

extension View {
    /// What an app puts in place of an icon: as large as it is, and no larger than the icon would be.
    func inPlaceOfAnIcon(_ size: CGFloat) -> some View {
        HuggingFrame(maxWidth: size, maxHeight: size, fillsHeight: true) { self }
    }
}

/// A frame that is as large as what it holds, within its bounds: SwiftUI's own is as large as it may be.
///
/// Its content is measured as tall as it likes to be first. Where that is more than there is room for it is told the
/// room, and what scrolls in it gives way.
struct HuggingFrame: Layout {
    var minWidth: CGFloat = 0
    var maxWidth: CGFloat = .infinity
    var minHeight: CGFloat = 0
    var maxHeight: CGFloat = .infinity
    /// Whether it is only as wide as its content asks to be, for content that fills whatever it is given: rows that
    /// are all as wide as the widest.
    var takesIdealWidth = false
    /// Whether content that fills whatever it is given fills the height as well, up to `maxHeight`.
    var fillsHeight = false

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let content = subviews.first else { return .zero }
        var widest = min(proposal.width ?? .infinity, maxWidth)
        if takesIdealWidth { widest = min(widest, max(minWidth, content.sizeThatFits(.unspecified).width)) }
        let tallest = min(proposal.height ?? .infinity, maxHeight)
        let width = widest == .infinity ? nil : widest
        let height = fillsHeight && tallest < .infinity ? tallest : nil
        var size = content.sizeThatFits(ProposedViewSize(width: width, height: height))
        if size.width < minWidth {
            size = content.sizeThatFits(ProposedViewSize(width: min(minWidth, widest), height: nil))
        }
        if size.height > tallest {
            size.height = content.sizeThatFits(ProposedViewSize(width: width, height: tallest)).height
        }
        return CGSize(
            width: min(max(size.width, minWidth), max(minWidth, widest)),
            height: min(max(size.height, minHeight), max(minHeight, tallest))
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let content = subviews.first else { return }
        // Content that has the height it asked for is not told one, which its stacks would share out among them.
        let asked = ProposedViewSize(width: bounds.width, height: nil)
        let isAsAsked = abs(content.sizeThatFits(asked).height - bounds.height) < 0.01
        content.place(at: bounds.origin, proposal: isAsAsked ? asked : ProposedViewSize(bounds.size))
    }
}

/// A part that scrolls up and down, and is no taller than what it holds.
struct HuggingScroll<Content: View>: View {
    /// How far the scroll reaches past what it holds, which stands where it would without: a scroll cuts what is drawn
    /// past its edges, and the focus ring of a control that stands at one is.
    var reach = EdgeInsets()
    @ViewBuilder let content: Content

    var body: some View {
        HuggingFrame {
            ScrollView(.vertical) { content.padding(reach) }.scrollBounceBehavior(.basedOnSize)
        }
        .padding(
            EdgeInsets(top: -reach.top, leading: -reach.leading, bottom: -reach.bottom, trailing: -reach.trailing)
        )
    }
}

extension EdgeInsets {
    /// As much on every side.
    init(all length: CGFloat) { self.init(top: length, leading: length, bottom: length, trailing: length) }
}
