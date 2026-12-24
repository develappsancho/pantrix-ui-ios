import PantrixFoundation
import SwiftUI

/// How far a `PantrixTopBar` with a collapsing title has collapsed, and the scroll that collapses it.
///
/// A bar given a state holds its title in a large type in a band under its row, until the content scrolls the band away
/// and the title stands in the row. The bar stands over the content, one above the other:
///
/// ```swift
/// @State private var bar = PantrixTopBarState()
///
/// VStack(spacing: 0) {
///     PantrixTopBar(String(localized: "Orders"), state: bar)
///     ScrollView { Orders() }.topBarScroll(bar)
/// }
/// ```
@Observable
@MainActor
public final class PantrixTopBarState {
    private var fraction: CGFloat
    /// How tall the band is while the bar is open.
    var collapseRange: CGFloat = 0

    /// - Parameter collapsedFraction: How far the bar is collapsed to begin with: 0, all open, unless told.
    public init(collapsedFraction: CGFloat = 0) { fraction = min(max(collapsedFraction, 0), 1) }

    /// 0 while the bar is all open, 1 once it has collapsed. Set to 0, as a screen that has just gone back to its top
    /// does, it opens the bar.
    public var collapsedFraction: CGFloat {
        get { fraction }
        set {
            let next = min(max(newValue, 0), 1)
            if next != fraction { fraction = next }
        }
    }

    /// How much of the title is seen in the row: it comes in over the second half of the way.
    var rowTitleOpacity: Double { collapseRange == 0 ? 1 : min(max((fraction - 0.5) / 0.5, 0), 1) }

    /// How much of the title is seen in the band: it goes in the middle of the way.
    var bandTitleOpacity: Double { min(max(1 - (fraction - 0.3) / 0.4, 0), 1) }

    /// Whether the band's title is the one a screen reader hears: the one that is seen better, and never both.
    var isBandRead: Bool { bandTitleOpacity > rowTitleOpacity }

    /// Hears how far the content has been scrolled up.
    func scrolled(by distance: CGFloat) {
        if collapseRange > 0 { collapsedFraction = distance / collapseRange }
    }
}

extension View {
    /// Hands the scroll of the content this is on, a `ScrollView` or a `List`, to a top bar's state: the bar over it
    /// collapses as the content scrolls up, and opens again once the content is back at its top. The content leaves the
    /// room of the bar's band above its first line.
    ///
    /// - Parameter state: The state the bar was given.
    public func topBarScroll(_ state: PantrixTopBarState) -> some View { topBarScroll(ifGiven: state) }

    /// The same for a bar that may have no title that collapses: the scroll stays the view it is either way.
    func topBarScroll(ifGiven state: PantrixTopBarState?) -> some View { modifier(TopBarScroll(state: state)) }
}

private struct TopBarScroll: ViewModifier {
    let state: PantrixTopBarState?

    func body(content: Content) -> some View {
        content
            .contentMargins(.top, state?.collapseRange, for: .scrollContent)
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: { _, now in
                state?.scrolled(by: now)
            }
            .scrollTargetBehavior(WholeBand(range: state?.collapseRange ?? 0))
    }
}

/// Has a scroll that ends inside a bar's band go on to one of the band's ends.
private struct WholeBand: ScrollTargetBehavior {
    let range: CGFloat

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let top = target.rect.minY
        guard range > 0, top > 0, top < range, context.contentSize.height > context.containerSize.height + range else {
            return
        }
        target.rect.origin.y = top < range / 2 ? 0 : range
    }
}
