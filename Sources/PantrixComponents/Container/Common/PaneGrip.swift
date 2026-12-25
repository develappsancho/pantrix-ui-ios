import SwiftUI
import UIKit

/// Where the handle between two panes is taken hold of, and what has hold of it.
///
/// The handle stands in the gap between the panes, which is narrower than a finger needs. A finger takes hold of it
/// past the gap as well, over the edges of the panes, and there by a drag along the handle's way alone: a press and a
/// scroll are the pane's.
@Observable
@MainActor
final class PaneGrip {
    /// Whether something has hold of the handle.
    fileprivate(set) var isHeld = false
    /// Where a finger takes hold of it, in the window.
    @ObservationIgnored var strip = CGRect.null
    /// How wide the gap is it stands in. A pointer needs no more.
    @ObservationIgnored var gap: CGFloat = 0
    /// Whether the panes stand one above the other.
    @ObservationIgnored var isStacked = false
    /// Told that the handle is taken hold of, and how far it has been moved since.
    @ObservationIgnored var onHold: () -> Void = {}
    @ObservationIgnored var onMove: (CGFloat) -> Void = { _ in }

    /// Whether something that comes down at a place may take hold of the handle.
    func isReached(at point: CGPoint, byPointer: Bool) -> Bool {
        guard byPointer else { return strip.contains(point) }
        let past = isStacked ? strip.height - gap : strip.width - gap
        return strip.insetBy(dx: isStacked ? 0 : max(0, past / 2), dy: isStacked ? max(0, past / 2) : 0)
            .contains(point)
    }

    /// Whether a movement is the handle's: one along its way, and not one that scrolls a pane.
    func isMoved(by speed: CGPoint) -> Bool {
        isStacked ? abs(speed.y) > abs(speed.x) : abs(speed.x) > abs(speed.y)
    }
}

extension View {
    /// Has the handle between the panes in this view be taken hold of over their edges.
    func gripped(by grip: PaneGrip) -> some View { gesture(GripPan(grip: grip)) }
}

/// A finger or a pointer that moves the handle. It hears of nothing that comes down beside the handle.
private struct GripPan: UIGestureRecognizerRepresentable {
    let grip: PaneGrip

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Judge { Judge(grip: grip) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) { context.coordinator.grip = grip }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard pan.state == .began || pan.state == .changed else {
            grip.isHeld = false
            return
        }
        if pan.state == .began {
            grip.isHeld = true
            grip.onHold()
        }
        // From where it came down, and not from where it was taken for a drag: the handle stays under the finger.
        let (place, start) = (pan.location(in: nil), context.coordinator.start)
        grip.onMove(grip.isStacked ? place.y - start.y : place.x - start.x)
    }

    @MainActor
    final class Judge: NSObject, UIGestureRecognizerDelegate {
        var grip: PaneGrip
        /// Where the finger came down, in the window.
        private(set) var start = CGPoint.zero

        init(grip: PaneGrip) { self.grip = grip }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            start = touch.location(in: nil)
            return grip.isReached(at: start, byPointer: touch.type == .indirectPointer)
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            return grip.isMoved(by: pan.velocity(in: pan.view))
        }

        /// What scrolls in a pane waits until it is known that the finger goes another way than the handle.
        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy other: UIGestureRecognizer
        ) -> Bool {
            (other.view as? UIScrollView)?.panGestureRecognizer === other
        }
    }
}
