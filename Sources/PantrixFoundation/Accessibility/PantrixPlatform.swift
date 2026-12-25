import SwiftUI

/// iOS's own conventions that the components follow: how large a target a finger needs, and the ring round what has the
/// focus.
public struct PantrixPlatform: Hashable, Sendable {
    /// The least a control is pressed in, each way: 44 points.
    public var minTouchTarget: CGFloat
    /// Whether the ring is shown only to somebody who uses a keyboard. Where it is not, a press shows it too, on what a
    /// press gives the keys to: a calendar, a tree, a chart. A button takes none from a press.
    public var showFocusRingOnlyForKeyboard: Bool
    /// How thick the ring is: 2 points, and 3 while the system asks for more contrast.
    public var focusRingWidth: CGFloat
    /// The density `minTouchTarget` has grown with already: conventions read from a theme and given to another one do
    /// not grow with it once more.
    private var scale: CGFloat = 1

    /// - Parameters:
    ///   - minTouchTarget: The least a control is pressed in, each way.
    ///   - showFocusRingOnlyForKeyboard: Whether the ring is shown only to somebody who uses a keyboard.
    ///   - focusRingWidth: How thick the ring is.
    public init(minTouchTarget: CGFloat = 44, showFocusRingOnlyForKeyboard: Bool = true, focusRingWidth: CGFloat = 2) {
        self.minTouchTarget = minTouchTarget
        self.showFocusRingOnlyForKeyboard = showFocusRingOnlyForKeyboard
        self.focusRingWidth = focusRingWidth
    }

    /// The conventions as the system is set.
    ///
    /// - Parameter highContrast: Whether the system asks for more contrast.
    public static func of(highContrast: Bool) -> PantrixPlatform {
        PantrixPlatform(focusRingWidth: highContrast ? 3 : 2)
    }

    /// How far the ring reaches past what it goes round: its own width, after a gap as wide.
    public var focusRingReach: CGFloat { focusRingWidth * 2 }

    /// The conventions at a density. A touch target grows with a spacious one, and never shrinks below the system's.
    ///
    /// - Parameter density: The interface density.
    public func scaled(by density: PantrixDensity) -> PantrixPlatform {
        var scaled = self
        scaled.scale = max(1, density.scale)
        scaled.minTouchTarget = minTouchTarget / scale * scaled.scale
        return scaled
    }
}
