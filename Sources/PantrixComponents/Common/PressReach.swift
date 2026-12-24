import PantrixFoundation
import SwiftUI

extension View {
    /// Has a control that keeps to a bar's height be pressed past its edges, up to what a finger needs, without taking
    /// the room.
    ///
    /// - Parameters:
    ///   - min: The least a control is pressed in, each way.
    ///   - beyond: How far beyond its own edges it may be pressed, on each side.
    ///   - isChecked: Whether the theme's diagnostics report less than a finger needs: not where the app can do nothing
    ///     about it.
    package func pressReach(min: CGFloat, beyond: CGSize, isChecked: Bool = true) -> some View {
        contentShape(Reach(min: min, beyond: beyond)).checkTouchTarget(min: isChecked ? min : 0, beyond: beyond)
    }
}

private struct Reach: Shape {
    let min: CGFloat
    let beyond: CGSize

    func path(in rect: CGRect) -> Path {
        func past(_ size: CGFloat, _ most: CGFloat) -> CGFloat { Swift.min(most, Swift.max(0, min - size) / 2) }
        return Path(rect.insetBy(dx: -past(rect.width, beyond.width), dy: -past(rect.height, beyond.height)))
    }
}
