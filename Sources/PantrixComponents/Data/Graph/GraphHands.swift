import SwiftUI
import UIKit

/// A finger or two that drag a graph, and a mouse, a trackpad and a wheel that move it.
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
            state.move(by: CGSize(width: moved.x, height: moved.y))
            pan.setTranslation(.zero, in: pan.view)
        case .ended:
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
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            return pan.numberOfTouches > 1 || state.canMove(by: CGSize(width: speed.x, height: speed.y))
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
