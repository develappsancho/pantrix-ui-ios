import SwiftUI
import UIKit

/// A finger or two that drag a graph, and a mouse, a trackpad and a wheel that move it. A wheel turned while Control or
/// Command is held looks closer instead, or further off, about the pointer.
struct GraphPan: UIGestureRecognizerRepresentable {
    let state: PantrixGraphState
    let panning: PantrixGraphPanning

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Judge { Judge(state, panning: panning) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.allowedScrollTypesMask = .all
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.state = state
        context.coordinator.panning = panning
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began, .changed:
            if pan.state == .began { state.halt() }
            let moved = pan.translation(in: pan.view)
            pan.setTranslation(.zero, in: pan.view)
            if Judge.isZooming(pan) {
                // A wheel's notch is some ten points: turned away from the reader it looks closer. A flick of a
                // trackpad is not a leap: one event counts for three notches at the most.
                state.zoom(by: pow(1.2, min(max(moved.y / 10, -3), 3)), about: context.converter.localLocation)
            } else {
                state.move(by: CGSize(width: moved.x, height: moved.y))
            }
        case .ended where !Judge.isZooming(pan):
            let speed = pan.velocity(in: pan.view)
            state.fling(at: CGSize(width: speed.x, height: speed.y))
        default: state.halt()
        }
    }

    /// Takes a drag that the ground can follow, and leaves any other to the page. Two fingers move the ground as they
    /// look closer.
    @MainActor
    final class Judge: NSObject, UIGestureRecognizerDelegate {
        var state: PantrixGraphState
        var panning: PantrixGraphPanning

        init(_ state: PantrixGraphState, panning: PantrixGraphPanning = .oneFinger) {
            self.state = state
            self.panning = panning
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer, !Self.isZooming(pan) else { return true }
            let speed = pan.velocity(in: pan.view)
            return pan.numberOfTouches > 1 || state.canMove(by: CGSize(width: speed.x, height: speed.y))
        }

        /// Whether a wheel is turned while the key is held that it looks closer with.
        static func isZooming(_ pan: UIPanGestureRecognizer) -> Bool {
            pan.numberOfTouches == 0 && !pan.modifierFlags.isDisjoint(with: [.command, .control])
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            state.halt()
            // A mouse has no second finger: it drags the ground with either.
            let needsTwo = panning == .twoFingers && touch.type != .indirectPointer
            (recognizer as? UIPanGestureRecognizer)?.minimumNumberOfTouches = needsTwo ? 2 : 1
            return true
        }

        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool { other is UIPinchGestureRecognizer || recognizer is UIPinchGestureRecognizer }
    }
}

/// Two fingers, or a trackpad's pinch, that look closer about where they are.
struct GraphPinch: UIGestureRecognizerRepresentable {
    let state: PantrixGraphState

    func makeCoordinator(converter: CoordinateSpaceConverter) -> GraphPan.Judge { GraphPan.Judge(state) }

    func makeUIGestureRecognizer(context: Context) -> UIPinchGestureRecognizer {
        let pinch = UIPinchGestureRecognizer()
        pinch.delegate = context.coordinator
        return pinch
    }

    func handleUIGestureRecognizerAction(_ pinch: UIPinchGestureRecognizer, context: Context) {
        guard pinch.state == .changed || pinch.state == .began else { return }
        state.zoom(by: pinch.scale, about: context.converter.localLocation)
        pinch.scale = 1
    }
}
