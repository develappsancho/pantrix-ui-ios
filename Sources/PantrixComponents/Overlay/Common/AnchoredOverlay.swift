import PantrixFoundation
import SwiftUI

/// What an overlay beside what it was opened from is told.
struct AnchoredTraits {
    var placement: AnchoredPlacement
    /// Whether a press beside it, the Escape key and scrolling its anchor out of view close it.
    var isDismissible = true
    /// Whether it is a label that only says something: it takes no keyboard, and a press beside it is the app's.
    var isLabel = false
    /// Whether a press beside it reaches what is there.
    var passesPresses = false
    /// Whether it takes the keyboard from what is under it.
    var takesKeyboard = true
    /// Whether it is as wide as its anchor.
    var matchesAnchorWidth = false
    /// The least it is wide where it is as wide as its anchor.
    var leastWidth: CGFloat = 0
    /// The least room it needs beside its anchor, for one that scrolls in the room there, or nil for one that is laid
    /// over its anchor where neither side has the room for it.
    var least: RoomBeside.Least?
    /// What a screen reader calls it, or nil.
    var paneTitle: String?
    var tag: String?
}

extension View {
    /// Shows an overlay beside this view.
    ///
    /// - Parameters:
    ///   - isShown: Whether it is open.
    ///   - traits: What it is, and where it goes.
    ///   - place: Where the part of the view stands that the overlay goes beside, or nil for the view itself. That part
    ///     tells it with `tellingItsPlace(to:)`.
    ///   - onDismiss: Asks for it to be closed.
    ///   - content: What it holds, by whether it stands under the view or over it.
    func anchoredOverlay(
        isShown: Bool,
        traits: AnchoredTraits,
        place: AnchorPlace? = nil,
        onDismiss: @escaping () -> Void,
        @ViewBuilder content: @escaping (_ isAbove: Bool) -> some View
    ) -> some View {
        modifier(
            AnchoredOverlay(isShown: isShown, traits: traits, place: place, onDismiss: onDismiss, overlay: content)
        )
    }

    /// Tells where the view stands in the window to what is opened beside it.
    func tellingItsPlace(to anchor: AnchorPlace?) -> some View {
        onGeometryChange(for: AnchorReading.self) { place in
            let own = CGRect(origin: .zero, size: place.size)
            let seen = place.bounds(of: .scrollView).map { !$0.intersection(own).isEmpty } ?? true
            return AnchorReading(bounds: place.frame(in: .global), isInView: seen || own.isEmpty)
        } action: {
            anchor?.bounds = $0.bounds
            anchor?.isInView = $0.isInView
        }
    }
}

/// Where an anchor stands in the window.
@Observable
@MainActor
final class AnchorPlace {
    fileprivate(set) var bounds = CGRect.zero
    /// Whether any of it is to be seen in what it scrolls in. One of no size is taken to be.
    fileprivate(set) var isInView = true
    /// A view of UIKit's in the anchor, for what it scrolls in.
    @ObservationIgnored fileprivate weak var mark: UIView?

    /// Scrolls what the anchor stands in, so that the anchor goes up, and tells how far it went.
    fileprivate func scroll(up distance: CGFloat) -> CGFloat {
        var around = mark?.superview
        while let next = around, !(next is UIScrollView) { around = next.superview }
        guard let scroll = around as? UIScrollView else { return 0 }
        let before = scroll.contentOffset.y
        let last = scroll.contentSize.height + scroll.adjustedContentInset.bottom - scroll.bounds.height
        scroll.contentOffset.y = max(before, min(before + distance, last))
        return scroll.contentOffset.y - before
    }
}

/// Stands in an anchor for what the anchor scrolls in.
private struct AnchorMark: UIViewRepresentable {
    let anchor: AnchorPlace

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        anchor.mark = view
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}

private struct AnchorReading: Equatable {
    let bounds: CGRect
    let isInView: Bool
}

private struct AnchoredOverlay<Overlay: View>: ViewModifier {
    let isShown: Bool
    let traits: AnchoredTraits
    let place: AnchorPlace?
    let onDismiss: () -> Void
    @ViewBuilder let overlay: (Bool) -> Overlay
    @State private var own = AnchorPlace()
    @Environment(\.pantrixTheme) private var theme

    private var anchor: AnchorPlace { place ?? own }

    func body(content: Content) -> some View {
        content
            .background {
                // Only while it may be asked to scroll: `ImageRenderer` draws a sign in the place of a view of UIKit's.
                if isShown, traits.least != nil {
                    AnchorMark(anchor: anchor).frame(width: 0).accessibilityHidden(true).allowsHitTesting(false)
                }
            }
            .tellingItsPlace(to: place == nil ? own : nil)
            .overlayLayer(
                isShown: isShown,
                leaving: theme.motion.duration(theme.motion.fast),
                behaviour: OverlayBehaviour(
                    presses: .onContent(
                        passesOutside: traits.passesPresses || traits.isLabel,
                        onOutside: traits.isDismissible ? onDismiss : nil
                    ),
                    isModal: !traits.isLabel,
                    takesKeyboard: traits.takesKeyboard && !traits.isLabel,
                    onEscape: traits.isDismissible && !traits.isLabel ? onDismiss : nil
                )
            ) { isInPlace in
                AnchoredStage(isInPlace: isInPlace, traits: traits, anchor: anchor, overlay: overlay)
            }
            .onChange(of: isShown && traits.isDismissible && !anchor.isInView) { _, isLost in
                if isLost { onDismiss() }
            }
    }
}

/// The overlay in its place in the window.
private struct AnchoredStage<Overlay: View>: View {
    let isInPlace: Bool
    let traits: AnchoredTraits
    let anchor: AnchorPlace
    @ViewBuilder let overlay: (Bool) -> Overlay
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixOverlayWindow) private var window
    @Environment(\.overlayRoom) private var roomAround
    @Environment(\.layoutDirection) private var direction
    /// The side the overlay was on as it was last drawn.
    @State private var kept = KeptSide()

    private final class KeptSide {
        var beside: RoomBeside?
        /// How tall the overlay is.
        var height: CGFloat = 0
        /// Whether what the anchor stands in scrolls no further.
        var isScrolledOut = false
    }

    var body: some View {
        GeometryReader { place in
            let safe = place.frame(in: .global)
            // The room of the overlay this one is opened in where there is one: that is kept off a fold already.
            let room = roomAround ?? kept(safe)
            let beside = roomBeside(in: room)
            let isAbove = beside?.isUnder == false
            AnchoredLayout(
                placement: placement(beside: beside),
                anchor: anchor.bounds,
                room: room,
                height: beside?.height,
                width: traits.matchesAnchorWidth ? max(anchor.bounds.width, traits.leastWidth) : nil,
                scale: window.scale,
                corner: safe.origin,
                direction: direction
            ) {
                content(isAbove: isAbove)
                    .environment(\.overlayRoom, room)
                    .environment(\.pantrixWindow, window.window)
                    .environment(\.layoutDirection, direction)
            }
            .environment(\.layoutDirection, .leftToRight)
            .onChange(of: missing(in: room)) { _, missing in
                // The keyboard came up under the anchor: the page gives the overlay its room back, as a finger that
                // moved up by as much would.
                if missing > 0, anchor.scroll(up: missing) < missing - 0.5 { kept.isScrolledOut = true }
            }
        }
    }

    /// How much further up the anchor has to stand for the overlay to keep its height under it, as far as it can go.
    private func missing(in room: CGRect) -> CGFloat {
        guard traits.least != nil, kept.beside?.isUnder == true, !kept.isScrolledOut else { return 0 }
        let clear = traits.placement.gap + traits.placement.margin
        let short = kept.height - (room.maxY - anchor.bounds.maxY - clear)
        return max(0, min(short, anchor.bounds.minY - room.minY - clear))
    }

    private func content(isAbove: Bool) -> some View {
        let motion = theme.motion
        return overlay(isAbove)
            .accessibilityElement(children: .contain)
            .modifier(PaneTitle(title: traits.paneTitle))
            .pantrixTestTag(traits.tag)
            .takingPresses()
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { kept.height = $0 * window.scale }
            .modifier(Growth(isInPlace: isInPlace))
            .opacity(isInPlace ? 1 : 0)
            .animation(motion.animation(isInPlace ? motion.normal : motion.fast), value: isInPlace)
            .scaleEffect(window.scale, anchor: .topLeading)
    }

    private func placement(beside: RoomBeside?) -> AnchoredPlacement {
        var placement = traits.placement
        placement.keepsItsSide = traits.least != nil
        if beside?.isUnder == false { placement.side = .top }
        return placement
    }

    private func roomBeside(in room: CGRect) -> RoomBeside? {
        guard let least = traits.least else { return nil }
        if missing(in: room) > 0 { return kept.beside }
        let beside = RoomBeside(
            anchor: anchor.bounds,
            room: room,
            clear: traits.placement.gap + traits.placement.margin,
            least: least,
            wasUnder: kept.beside?.isUnder
        )
        kept.beside = beside
        return beside
    }

    /// The part of the room the overlay keeps to: the frame that stands in for the window, and the half of a fold its
    /// anchor is in.
    private func kept(_ safe: CGRect) -> CGRect {
        let framed = window.frame.map { $0.intersection(safe) }.flatMap { $0.isEmpty ? nil : $0 } ?? safe
        return FoldHalves(of: framed, folds: window.folds)?.holdingMost(of: anchor.bounds) ?? framed
    }
}

extension EnvironmentValues {
    /// The room an anchored overlay around may stand in, which one that is opened in it keeps to as well.
    @Entry fileprivate var overlayRoom: CGRect?
}

/// Puts an overlay beside its anchor, in one pass: where it goes depends on how large it is.
private struct AnchoredLayout: Layout {
    let placement: AnchoredPlacement
    let anchor: CGRect
    let room: CGRect
    /// The most the overlay is tall, for one that is kept beside its anchor.
    let height: CGFloat?
    /// How wide it is, for one that is as wide as its anchor.
    let width: CGFloat?
    /// How large what it holds is drawn.
    let scale: CGFloat
    /// Where the layout's own corner stands in the window.
    let corner: CGPoint
    let direction: LayoutDirection

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let overlay = subviews.first else { return }
        let widest = max(0, room.width - 2 * placement.margin)
        let tallest = max(0, room.height - 2 * placement.margin)
        let most = ProposedViewSize(
            width: min(widest, width ?? .infinity) / scale,
            height: min(tallest, height ?? .infinity) / scale
        )
        let own = overlay.sizeThatFits(most)
        let size = CGSize(width: own.width * scale, height: own.height * scale)
        let origin = placement.origin(of: size, beside: anchor, in: room, direction: direction)
        overlay.place(
            at: CGPoint(x: bounds.minX + origin.x - corner.x, y: bounds.minY + origin.y - corner.y),
            proposal: ProposedViewSize(width: own.width, height: own.height)
        )
    }
}
