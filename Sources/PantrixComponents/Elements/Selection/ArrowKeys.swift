import SwiftUI

/// The part an arrow key goes to from another, or nil for a key that is none: the next one that can be chosen, and from
/// the last one round to the first.
///
/// - Parameters:
///   - key: The key.
///   - index: The part it is pressed on.
///   - count: How many parts there are.
///   - isRightToLeft: Whether the parts run from the right, where the left arrow goes on and not back.
///   - isEnabled: Whether a part can be chosen.
func arrowTarget(
    _ key: KeyEquivalent,
    from index: Int,
    count: Int,
    isRightToLeft: Bool,
    isEnabled: (Int) -> Bool
) -> Int? {
    let step: Int
    switch key {
    case .downArrow: step = 1
    case .upArrow: step = -1
    case .rightArrow: step = isRightToLeft ? -1 : 1
    case .leftArrow: step = isRightToLeft ? 1 : -1
    default: return nil
    }
    guard count > 1 else { return index }
    let others = (1..<count).map { ((index + $0 * step) % count + count) % count }
    return others.first(where: isEnabled) ?? index
}

extension View {
    /// Moves a choice among a control's parts with the arrow keys of a keyboard, and the focus with it.
    ///
    /// - Parameters:
    ///   - focused: The part that has the focus.
    ///   - count: How many parts there are.
    ///   - isEnabled: Whether a part can be chosen.
    ///   - select: Chooses a part.
    func arrowKeys(
        among focused: FocusState<Int?>.Binding,
        count: Int,
        isEnabled: @escaping (Int) -> Bool,
        select: @escaping (Int) -> Void
    ) -> some View {
        modifier(ArrowKeys(focused: focused, count: count, isEnabled: isEnabled, select: select))
    }
}

private struct ArrowKeys: ViewModifier {
    let focused: FocusState<Int?>.Binding
    let count: Int
    let isEnabled: (Int) -> Bool
    let select: (Int) -> Void
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content.onKeyPress(keys: [.upArrow, .downArrow, .leftArrow, .rightArrow], phases: [.down, .repeat]) { press in
            guard let index = focused.wrappedValue else { return .ignored }
            let target = arrowTarget(
                press.key,
                from: index,
                count: count,
                isRightToLeft: direction == .rightToLeft,
                isEnabled: isEnabled
            )
            guard let target else { return .ignored }
            if target != index {
                focused.wrappedValue = target
                select(target)
            }
            return .handled
        }
    }
}
