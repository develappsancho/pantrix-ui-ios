import SwiftUI

/// Where a key takes the keyboard's focus among buttons that stand one after another, or nil for a key that does not
/// walk them.
///
/// The arrows stop at the first button and at the last, so that holding one down does not leave the buttons; Home and
/// End go to those two.
///
/// - Parameters:
///   - key: The key.
///   - current: The button that has the focus.
///   - order: The buttons that can be pressed, in the order they stand.
///   - axis: Which way they stand.
///   - isRightToLeft: Whether a row of them runs from the right, where the left arrow goes on and not back.
func walkTarget<Stop: Equatable>(
    _ key: KeyEquivalent,
    from current: Stop,
    among order: [Stop],
    along axis: Axis,
    isRightToLeft: Bool
) -> Stop? {
    guard let place = order.firstIndex(of: current) else { return nil }
    let next: Int
    switch (key, axis) {
    case (.home, _): next = 0
    case (.end, _): next = order.count - 1
    case (.downArrow, .vertical): next = place + 1
    case (.upArrow, .vertical): next = place - 1
    case (.rightArrow, .horizontal): next = place + (isRightToLeft ? -1 : 1)
    case (.leftArrow, .horizontal): next = place + (isRightToLeft ? 1 : -1)
    default: return nil
    }
    return order[min(max(next, 0), order.count - 1)]
}

extension View {
    /// Has a keyboard's arrows, Home and End take the focus from one button in this view to the next, and press none
    /// of them.
    ///
    /// - Parameters:
    ///   - focused: The button that has the focus.
    ///   - order: The buttons that can be pressed, in the order they stand.
    ///   - axis: Which way they stand.
    func walkedByArrows<Stop: Hashable>(
        _ focused: FocusState<Stop?>.Binding,
        among order: [Stop],
        along axis: Axis
    ) -> some View {
        modifier(ArrowWalk(focused: focused, order: order, axis: axis))
    }
}

private struct ArrowWalk<Stop: Hashable>: ViewModifier {
    let focused: FocusState<Stop?>.Binding
    let order: [Stop]
    let axis: Axis
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        let arrows: Set<KeyEquivalent> = axis == .vertical ? [.upArrow, .downArrow] : [.leftArrow, .rightArrow]
        content.onKeyPress(keys: arrows.union([.home, .end]), phases: [.down, .repeat]) { press in
            // An arrow that is held with another key is somebody else's.
            guard press.modifiers.isDisjoint(with: [.command, .option, .control, .shift]),
                let current = focused.wrappedValue,
                let target = walkTarget(
                    press.key,
                    from: current,
                    among: order,
                    along: axis,
                    isRightToLeft: direction == .rightToLeft
                )
            else { return .ignored }
            focused.wrappedValue = target
            return .handled
        }
    }
}
