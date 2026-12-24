import SwiftUI

extension View {
    /// Turns what is drawn clockwise, in every language.
    ///
    /// SwiftUI turns a view the other way round on a screen that is read from the right: an arrow that is to point down
    /// would point up there.
    ///
    /// - Parameter degrees: How far.
    package func turned(by degrees: Double) -> some View { modifier(Turned(degrees: degrees)) }

    /// Turns a mark that points along the row towards the bottom, whichever way the row is read.
    ///
    /// - Parameter isDown: Whether it points down. If not, it points along the row.
    package func turnedDown(_ isDown: Bool) -> some View { modifier(TurnedDown(isDown: isDown)) }
}

private struct Turned: ViewModifier {
    let degrees: Double
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content
            .environment(\.layoutDirection, direction)
            .rotationEffect(.degrees(degrees))
            .environment(\.layoutDirection, .leftToRight)
    }
}

private struct TurnedDown: ViewModifier {
    let isDown: Bool
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content.turned(by: isDown ? (direction == .rightToLeft ? -90 : 90) : 0)
    }
}
