import SwiftUI

extension View {
    /// Draws the ring round the view while it has the keyboard's focus, past a gap as wide as the ring.
    ///
    /// Nothing is drawn under a modal: what stands there cannot be reached.
    ///
    /// - Parameters:
    ///   - isFocused: Whether the view has the focus, as SwiftUI's `isFocused` or a `@FocusState` tells it.
    ///   - shape: The view's own shape, which the ring follows.
    ///   - color: The ring's colour, `theme.colors.focusRing`.
    ///   - width: How thick the ring is, `theme.platform.focusRingWidth`. Nought draws none.
    ///   - inset: Whether the ring stands inside the view's edge, for a view that is clipped where it ends, such as a
    ///     row.
    public func focusRing(
        _ isFocused: Bool,
        shape: PantrixShape,
        color: Color,
        width: CGFloat,
        inset: Bool = false
    ) -> some View {
        modifier(FocusRing(isFocused: isFocused, shape: shape, color: color, width: width, isInset: inset))
    }
}

private struct FocusRing: ViewModifier {
    let isFocused: Bool
    let shape: PantrixShape
    let color: Color
    let width: CGFloat
    let isInset: Bool
    @Environment(\.isUnderPantrixModal) private var isUnderModal

    func body(content: Content) -> some View {
        content.overlay {
            if isFocused, !isUnderModal, width > 0 {
                shape.inset(by: isInset ? width / 2 : -width * 1.5)
                    .stroke(color, lineWidth: width)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}
