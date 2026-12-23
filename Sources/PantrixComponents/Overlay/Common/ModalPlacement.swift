import PantrixFoundation
import SwiftUI

/// Where a modal stands in the window.
enum ModalPlacement: Hashable {
    case center
    case top
    case bottom
    /// Along the bottom edge, and as far up as the status bar.
    case bottomUnderStatusBar
    case trailing
    case leading

    var alignment: Alignment {
        switch self {
        case .center: .center
        case .top: .top
        case .bottom, .bottomUnderStatusBar: .bottom
        case .trailing: .trailing
        case .leading: .leading
        }
    }

    /// The edges a modal keeps clear of the bars at. Along the others it reaches the window's edge, and keeps what it
    /// holds clear of them itself.
    var clearEdges: Edge.Set {
        switch self {
        case .center, .top: .all
        case .bottom: [.top, .horizontal]
        case .bottomUnderStatusBar: .horizontal
        case .trailing: .leading
        case .leading: .trailing
        }
    }

    /// Whether it stands free of every edge.
    var isFloating: Bool { self == .center || self == .top }

    var isAlongASide: Bool { self == .trailing || self == .leading }

    /// The part of a room a modal stands in: the whole of it, or one half where a fold parts it.
    func part(of room: CGRect, halves: FoldHalves?, openedFrom: CGPoint?, direction: LayoutDirection) -> CGRect {
        guard let halves else { return room }
        let from = openedFrom.flatMap(halves.holding)
        switch self {
        case .trailing where halves.isUpright: return halves.trailing(direction)
        case .leading where halves.isUpright: return halves.leading(direction)
        case _ where halves.isUpright: return from ?? halves.leading(direction)
        case .top: return halves.first
        case .center: return from ?? halves.second
        default: return halves.second
        }
    }
}

/// How a modal comes and goes.
struct ModalMotion {
    let placement: ModalPlacement
    let motion: PantrixMotion

    /// How long it takes to leave.
    var leaving: TimeInterval { motion.duration(placement.isFloating ? motion.fast : motion.normal) }

    func scrim(isInPlace: Bool) -> Animation? {
        let seconds = placement.isFloating ? (motion.normal, motion.fast) : (motion.slow, motion.normal)
        return motion.animation(isInPlace ? seconds.0 : seconds.1)
    }

    func content(isInPlace: Bool) -> Animation? {
        guard !placement.isFloating else { return scrim(isInPlace: isInPlace) }
        return isInPlace ? motion.animation(motion.slow, motion.emphasizedEasing) : motion.animation(motion.normal)
    }
}

/// Moves a modal to its place and away from it: one along an edge comes in from there, one that floats fades.
struct ModalEntrance: ViewModifier {
    let placement: ModalPlacement
    let isInPlace: Bool
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        moved(content).animation(
            ModalMotion(placement: placement, motion: theme.motion).content(isInPlace: isInPlace),
            value: isInPlace
        )
    }

    @ViewBuilder
    private func moved(_ content: Content) -> some View {
        if placement.isFloating {
            content.opacity(isInPlace ? 1 : 0).modifier(Growth(isInPlace: isInPlace))
        } else {
            let (x, y) = away
            content.visualEffect { [isInPlace] content, place in
                content.offset(
                    x: isInPlace ? 0 : place.size.width * x,
                    y: isInPlace ? 0 : place.size.height * y
                )
            }
        }
    }

    /// Which way the modal's place is left: the share of its own size it is moved by, on the screen's own axes.
    private var away: (CGFloat, CGFloat) {
        let end: CGFloat = direction == .rightToLeft ? -1 : 1
        return switch placement {
        case .trailing: (end, 0)
        case .leading: (-end, 0)
        default: (0, 1)
        }
    }
}

/// Lets an overlay grow a little as it comes, and leave at the size it has.
struct Growth: ViewModifier {
    let isInPlace: Bool
    @State private var wasInPlace = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isInPlace || wasInPlace ? 1 : 0.96)
            .onChange(of: isInPlace) { if isInPlace { wasInPlace = true } }
    }
}
