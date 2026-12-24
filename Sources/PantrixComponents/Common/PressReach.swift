import PantrixFoundation
import SwiftUI

extension View {
    /// Has a control that keeps to a bar's height be pressed past its edges, up to what a finger needs, without taking
    /// the room.
    ///
    /// - Parameters:
    ///   - min: The least a control is pressed in, each way.
    ///   - beyond: How far beyond its own edges it may be pressed, on each side.
    package func pressReach(min: CGFloat, beyond: CGSize) -> some View {
        contentShape(Reach(min: min, beyond: beyond)).checkTouchTarget(min: min, beyond: beyond)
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
