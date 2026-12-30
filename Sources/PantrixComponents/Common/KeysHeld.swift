import PantrixFoundation
import SwiftUI
import UIKit

/// Whether a part that is walked by keys holds them, and shows where they are.
///
/// A press gives a part the keys as well, and shows no ring: it is drawn from the first key on, unless the theme's
/// `platform` shows it to everybody.
package struct KeysHeld: Equatable {
    package var isShown = false
    /// Whether a press is giving the part the keys.
    package var isByPress = false

    package init(isShown: Bool = false, isByPress: Bool = false) {
        self.isShown = isShown
        self.isByPress = isByPress
    }
}

extension View {
    /// Has a keyboard's keys walk a part of a component, which is one stop for them however much it holds.
    ///
    /// - Parameters:
    ///   - isEnabled: Whether it takes the keys.
    ///   - holds: Whether it has them.
    ///   - keys: Whether their ring is shown.
    ///   - holdsFields: Whether fields may stand in the part. What takes the focus then stands behind it, and a press
    ///     on the part does not give it the keys.
    ///   - walk: Takes a key, and tells whether it is one of the part's.
    package func takesKeys(
        _ isEnabled: Bool,
        holds: FocusState<Bool>.Binding,
        keys: Binding<KeysHeld>,
        holdsFields: Bool = false,
        walk: @escaping (KeyPress) -> Bool
    ) -> some View {
        modifier(TakingKeys(isEnabled: isEnabled, holds: holds, keys: keys, holdsFields: holdsFields, walk: walk))
    }

    /// Shows the ring of a part that has the keys however it came to them, where the theme's `platform` asks for that.
    ///
    /// - Parameters:
    ///   - keys: Whether the ring is shown.
    ///   - isHeld: Whether the part has the keys.
    package func showsKeys(_ keys: Binding<KeysHeld>, while isHeld: Bool) -> some View {
        modifier(KeysForEveryone(isHeld: isHeld, keys: keys))
    }
}

private struct TakingKeys: ViewModifier {
    let isEnabled: Bool
    let holds: FocusState<Bool>.Binding
    @Binding var keys: KeysHeld
    let holdsFields: Bool
    let walk: (KeyPress) -> Bool
    @Environment(\.pantrixWindowRoot) private var root

    func body(content: Content) -> some View {
        stop(content)
            .onKeyPress(phases: [.down, .repeat]) { press in
                // A field that stands in the part, in a row of a tree, has its keys to itself. SwiftUI asks what is
                // around it first.
                guard isEnabled, root?.window?.typedInto == nil, walk(press) else { return .ignored }
                keys.isShown = true
                TakenKeys.take()
                return .handled
            }
            .onChange(of: holds.wrappedValue) { _, isHeld in
                keys = KeysHeld(isShown: isHeld && !keys.isByPress)
            }
            .showsKeys($keys, while: holds.wrappedValue)
    }

    /// On an iPad, Tab does not go from a field to the next one in a view that takes the focus itself.
    @ViewBuilder
    private func stop(_ content: Content) -> some View {
        if holdsFields {
            content.background { takingFocus(Color.clear) }
        } else {
            takingFocus(content)
        }
    }

    private func takingFocus(_ view: some View) -> some View {
        view
            .focusable(isEnabled, interactions: .edit)
            .focused(holds)
            .focusEffectDisabled()
    }
}

private struct KeysForEveryone: ViewModifier {
    let isHeld: Bool
    @Binding var keys: KeysHeld
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let isMissing = isHeld && !keys.isShown && !theme.platform.showFocusRingOnlyForKeyboard
        content.onChange(of: isMissing, initial: true) { if isMissing { keys.isShown = true } }
    }
}

extension UIView {
    /// The view in this one that is typed into, or nil while nothing is.
    var typedInto: UIView? {
        if isFirstResponder { return self is any UITextInput ? self : nil }
        for view in subviews { if let found = view.typedInto { return found } }
        return nil
    }
}
