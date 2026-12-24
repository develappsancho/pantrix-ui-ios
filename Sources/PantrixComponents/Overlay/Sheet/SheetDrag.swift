import PantrixFoundation
import SwiftUI
import UIKit

/// Where a finger has moved a sheet, and where it comes to rest. Towards the sheet's own edge counts up, whichever
/// edge that is.
@Observable
@MainActor
final class SheetDrag {
    /// A place a sheet rests in.
    enum Stop: Hashable {
        case full
        /// Its top at the middle of the window.
        case half
    }

    /// What a finger that let go of a sheet asks for.
    enum Release: Equatable {
        /// To rest where it is told to: `offset` is there to be moved to.
        case settle
        /// To be closed.
        case dismiss
    }

    /// How far the sheet is from its fully open place.
    private(set) var offset: CGFloat = 0
    private(set) var stop = Stop.full
    /// Whether what the sheet holds is tall enough for it to open half.
    private(set) var hasHalfStop = false

    @ObservationIgnored var isHalfOpen = false
    @ObservationIgnored var isDismissible = true
    @ObservationIgnored var isAlongTheBottom = true
    @ObservationIgnored private var halfPosition: CGFloat = 0
    @ObservationIgnored private var extent: CGFloat = 0
    @ObservationIgnored private var isMeasured = false
    @ObservationIgnored private(set) var isMoving = false

    /// Tells how large the sheet is, and the window along the same way. It opens at its first stop, and stays on the
    /// stop it is on as either changes.
    func measure(extent: CGFloat, window: CGFloat) {
        self.extent = extent
        let halfShown = window / 2
        let hasHalf = isHalfOpen && extent > halfShown
        halfPosition = hasHalf ? extent - halfShown : 0
        if hasHalfStop != hasHalf { hasHalfStop = hasHalf }
        if !hasHalf, stop == .half { stop = .full }
        if !isMeasured {
            isMeasured = true
            stop = hasHalf ? .half : .full
            offset = position(of: stop)
        } else if !isMoving, offset != position(of: stop) {
            offset = position(of: stop)
        }
    }

    /// Has the next opening start at the first stop.
    func reset() {
        offset = 0
        stop = .full
        hasHalfStop = false
        isMeasured = false
        isMoving = false
    }

    /// Moves the sheet, and tells how much of the way it took.
    @discardableResult
    func move(by distance: CGFloat) -> CGFloat {
        let farthest = isDismissible ? extent : position(of: .half)
        let before = offset
        let after = min(max(offset + distance, 0), max(farthest, 0))
        if after != before {
            offset = after
            isMoving = true
        }
        return after - before
    }

    /// Whether the sheet is where it rests.
    var isAtRest: Bool { abs(offset - position(of: stop)) < 0.5 }

    /// Lets go of the sheet at a speed, in points a second.
    func release(at speed: CGFloat) -> Release {
        let from = position(of: stop)
        guard !isAtRest else { return .settle }
        let isAway = offset > from
        let distance = isAlongTheBottom ? 56 : extent / 2
        let fastest: CGFloat = isAlongTheBottom ? 125 : 400
        guard abs(offset - from) > distance || (isAway ? speed : -speed) > fastest else { return .settle }
        if isAway, closesNext { return .dismiss }
        stop = isAway ? .half : .full
        return .settle
    }

    /// Moves to the stop the sheet is on.
    func rest() {
        offset = position(of: stop)
        isMoving = false
    }

    func expand() {
        stop = .full
        rest()
    }

    func collapse() {
        guard hasHalfStop else { return }
        stop = .half
        rest()
    }

    /// Whether the way it was dragged leads out of the window next.
    private var closesNext: Bool { isDismissible && (stop == .half || !hasHalfStop || offset > halfPosition) }

    private func position(of stop: Stop) -> CGFloat { stop == .half && hasHalfStop ? halfPosition : 0 }
}

/// A finger that moves a sheet, along with whatever scrolls in it: up, the sheet rises before the content scrolls;
/// down, it follows once the content is at its top.
struct SheetPan: UIGestureRecognizerRepresentable {
    let drag: SheetDrag
    let edge: PantrixSheetEdge
    let isRightToLeft: Bool
    /// Whether a drag down on content that is at its top goes on to move the sheet.
    let followsContent: Bool
    /// Whether a drag down is no way of its own to move the sheet.
    var isOnlyUp = false
    /// Runs as the finger lets go, with its speed towards the sheet's edge.
    let onRelease: (CGFloat) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        pan.maximumNumberOfTouches = 1
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.isUpright = isAlongTheBottom
    }

    private var isAlongTheBottom: Bool { edge == .bottom }

    /// A movement on the screen, as one towards the sheet's edge.
    private func towardsTheEdge(_ point: CGPoint) -> CGFloat {
        if isAlongTheBottom { return point.y }
        return (edge == .start) == isRightToLeft ? point.x : -point.x
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let coordinator = context.coordinator
        switch pan.state {
        case .began:
            coordinator.last = 0
            coordinator.holdScroll()
        case .changed:
            let now = towardsTheEdge(pan.translation(in: pan.view))
            let step = now - coordinator.last
            coordinator.last = now
            move(by: step, coordinator)
        case .ended, .cancelled, .failed:
            coordinator.letScrollGo()
            if drag.isMoving { onRelease(pan.state == .ended ? towardsTheEdge(pan.velocity(in: pan.view)) : 0) }
        default: break
        }
    }

    private func move(by step: CGFloat, _ coordinator: Coordinator) {
        guard let scroll = coordinator.scroll, isAlongTheBottom else {
            if step < 0 || !isOnlyUp { drag.move(by: step) }
            return
        }
        if step < 0 {
            // The sheet rises first. The content stands still meanwhile.
            if drag.move(by: step) != 0 { coordinator.keepScroll() } else { coordinator.held = scroll.contentOffset }
        } else if followsContent, scroll.contentOffset.y <= -scroll.adjustedContentInset.top {
            drag.move(by: step)
            coordinator.held = scroll.contentOffset
        } else {
            coordinator.held = scroll.contentOffset
        }
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isUpright = true
        /// How far the finger had moved as it was heard last.
        var last: CGFloat = 0
        /// What scrolls under the finger.
        fileprivate weak var scroll: UIScrollView?
        /// Where that stood as the sheet took the finger.
        fileprivate var held = CGPoint.zero
        private var bounced = true

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            return isUpright == (abs(speed.y) > abs(speed.x))
        }

        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            guard isUpright, let view = other.view as? UIScrollView, other === view.panGestureRecognizer else {
                return false
            }
            // One that scrolls sideways is no part of this.
            guard view.contentSize.width <= view.bounds.width + 1 else { return true }
            scroll = view
            return true
        }

        /// A content that pulls past its top does so in place of the sheet: it does not while the finger is down.
        fileprivate func holdScroll() {
            guard let scroll else { return }
            held = scroll.contentOffset
            bounced = scroll.bounces
            scroll.bounces = false
        }

        fileprivate func keepScroll() { scroll?.contentOffset = held }

        fileprivate func letScrollGo() {
            scroll?.bounces = bounced
            scroll = nil
        }
    }
}
