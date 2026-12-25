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

/// How far past their own edges the buttons in a component are pressed, where it lays them out as they are drawn.
struct PressesBeyond: Equatable {
    /// The least a button is pressed in, each way.
    let min: CGFloat
    /// How far beyond its own edges one may be pressed, on each side.
    let beyond: CGSize
}

extension EnvironmentValues {
    /// Has the buttons around be pressed past their edges, or nil for ones that are pressed as they are laid out.
    @Entry var pressesBeyond: PressesBeyond?
}

/// Has a button be pressed past its edges, where the component around it says so.
struct ReachesBeyond: ViewModifier {
    let reach: PressesBeyond?

    func body(content: Content) -> some View {
        if let reach { content.pressReach(min: reach.min, beyond: reach.beyond) } else { content }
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
