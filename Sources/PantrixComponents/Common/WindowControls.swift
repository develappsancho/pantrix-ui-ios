import SwiftUI

extension View {
    /// Keeps what stands in a window's upper corner clear of the buttons iPadOS closes and resizes the window with.
    ///
    /// They lie over the app in the corner at the start, where a bar has its way back. A view that does not reach into
    /// that corner, and a window as large as the screen, keep all their room.
    ///
    /// - Parameter edge: The side that gives way: `leading` for a row, and `top` for a column no wider than they are.
    func clearOfWindowControls(_ edge: Edge) -> some View { modifier(ClearOfWindowControls(edge: edge)) }
}

private struct ClearOfWindowControls: ViewModifier {
    let edge: Edge
    @State private var controls = CGSize.zero

    func body(content: Content) -> some View {
        content
            .padding(edge == .leading ? .leading : .top, edge == .leading ? controls.width : controls.height)
            // Read outside the room it gives way by, which does not change where the view stands.
            .onGeometryChange(for: CGSize.self) {
                windowControls(in: $0)
            } action: {
                controls = $0
            }
    }
}

/// The room the window's buttons take of a view's upper corner at the start, or none where there are none.
private func windowControls(in view: GeometryProxy) -> CGSize {
    guard #available(iOS 26, *) else { return .zero }
    return controlsRoom(at: view.containerCornerInsets.topLeading)
}

/// The room of a corner where it is the buttons', and none where it is the corner's rounding, which a view's own
/// padding keeps clear of: that is as wide as it is tall, and the buttons, side by side, are wider.
///
/// - Parameter corner: The room iPadOS tells of the corner. The one across from it says nothing of this one: a rail
///   does not reach it.
func controlsRoom(at corner: CGSize) -> CGSize {
    corner.width > corner.height + 4 ? corner : .zero
}
