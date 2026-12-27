import SwiftUI

/// The window an overlay opened here is shown over, as an overlay that keeps off a fold places itself by: where that
/// window is, its folds, and where the overlay was opened from.
///
/// It is the window the app is in, or the `PantrixWindowFrame` the content is drawn in. An overlay opened inside a
/// frame takes the frame for its window, as a dialog opened in a preview of a foldable opens in that preview: its scrim
/// covers the frame, a sheet comes in from the frame's edges and a fold is the frame's. The room a scaffold tells one
/// of its panes as its window is not such a window: a dialog opened in a pane is shown over the window the pane is in.
///
/// Pantrix's own overlays place themselves by it, and an overlay of an app's own can as well:
///
/// ```swift
/// @Environment(\.pantrixOverlayWindow) private var overlay
///
/// let fold = overlay.folds.first(where: \.isSeparating)
/// let isOnTheLeft = fold.map { (overlay.openedFrom()?.x ?? 0) < $0.bounds.midX } ?? false
/// ```
///
/// Its places are in the coordinates of the window the app is in, which is SwiftUI's `global` space.
@MainActor
public struct PantrixOverlayWindow {
    private let place: FramePlace?
    private let root: PantrixWindowRoot?

    /// The window the overlay is shown over, as what the overlay shows is to be told of it: the frame's, and otherwise
    /// the one the outermost `PantrixTheme` stands for. Not the room of a pane the overlay was opened in.
    public let window: PantrixWindow

    init(place: FramePlace?, root: PantrixWindowRoot?, window: PantrixWindow) {
        self.place = place
        self.root = root
        self.window = window
    }

    /// Where the frame is seen, in the window the app is in, cut to what of it is in view: a frame partly scrolled out
    /// of its page is the part still seen, and an overlay over it covers no more. Nil over the window the app is in,
    /// which an overlay covers whole, and until the frame has been placed.
    public var frame: CGRect? {
        guard let place, !place.bounds.isEmpty else { return nil }
        return place.seen.isEmpty ? place.bounds : place.seen
    }

    /// How large the frame is drawn: the share of its own size it is drawn at, less than 1 under a scale effect that
    /// draws it smaller. An overlay over it is drawn as much smaller, as what the frame holds is. It is 1 over the
    /// window the app is in.
    public var scale: CGFloat {
        guard let place, place.width > 0, place.bounds.width > 0 else { return 1 }
        return place.bounds.width / place.width
    }

    /// The window's folds, where they are in the window the app is in, drawn as much smaller as a frame drawn smaller
    /// is. A frame that has not been placed has none yet.
    public var folds: [PantrixWindowFold] {
        let folds = window.posture.folds
        guard let place, !folds.isEmpty else { return folds }
        guard !place.bounds.isEmpty else { return [] }
        // From the frame's own corner, which a frame partly scrolled out of view has out of view.
        return folds.map { fold in
            var drawn = fold
            drawn.bounds = fold.bounds.drawn(from: place.bounds.origin, at: scale)
            drawn.clearance = fold.clearance.drawn(from: place.bounds.origin, at: scale)
            return drawn
        }
    }

    /// Where an overlay opened now is opened from, in the window the app is in: where the last press in the window
    /// landed. Nil before anything has been pressed.
    ///
    /// It is asked once, as the overlay opens: a press inside the overlay is where the next one is opened from.
    public func openedFrom() -> CGPoint? { root?.presses.last }
}

extension EnvironmentValues {
    /// The window an overlay opened here is shown over: the `PantrixWindowFrame` the content is drawn in, or the window
    /// the app is in.
    @MainActor
    public var pantrixOverlayWindow: PantrixOverlayWindow {
        PantrixOverlayWindow(place: framePlace, root: pantrixWindowRoot, window: windowAround ?? pantrixWindow)
    }

    /// The window the outermost theme or the nearest frame stands for, whatever room a pane inside it tells.
    @Entry var windowAround: PantrixWindow?

    /// Where the nearest frame that stands in for a window is drawn, or nil outside one.
    @Entry var framePlace: FramePlace?
}

/// Where a frame that stands in for a window is drawn, in the window the app is in.
@Observable
@MainActor
final class FramePlace {
    /// The whole frame, as large as it is drawn.
    fileprivate(set) var bounds = CGRect.zero
    /// The part of it that is in view.
    fileprivate(set) var seen = CGRect.zero
    /// How wide the frame is by itself, before anything draws it smaller.
    fileprivate(set) var width: CGFloat = 0

    /// What is drawn at a place of the window the app is in, in the frame's own points and from its corner, or nil
    /// until the frame has been placed.
    func own(_ drawn: CGRect) -> CGRect? {
        guard width > 0, bounds.width > 0 else { return nil }
        let scale = bounds.width / width
        return CGRect(
            x: (drawn.minX - bounds.minX) / scale,
            y: (drawn.minY - bounds.minY) / scale,
            width: drawn.width / scale,
            height: drawn.height / scale
        )
    }
}

/// Tells where a frame is drawn.
struct FramePlaced: ViewModifier {
    let place: FramePlace

    private struct Reading: Equatable {
        var bounds: CGRect
        var seen: CGRect
        var width: CGFloat
    }

    func body(content: Content) -> some View {
        content.onGeometryChange(for: Reading.self) { proxy in
            let bounds = proxy.frame(in: .global)
            let scale = proxy.size.width > 0 ? bounds.width / proxy.size.width : 1
            let shown = proxy.bounds(of: .scrollView).map { $0.drawn(from: bounds.origin, at: scale) } ?? bounds
            return Reading(bounds: bounds, seen: bounds.intersection(shown), width: proxy.size.width)
        } action: {
            place.bounds = $0.bounds
            place.seen = $0.seen
            place.width = $0.width
        }
    }
}

extension CGRect {
    /// This rectangle, in a frame's own points, where it is drawn: from the frame's corner, at its scale.
    func drawn(from origin: CGPoint, at scale: CGFloat) -> CGRect {
        CGRect(x: origin.x + minX * scale, y: origin.y + minY * scale, width: width * scale, height: height * scale)
    }
}
