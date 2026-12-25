import SwiftUI
import UIKit

extension View {
    /// Has a field's keyboard write numbers.
    ///
    /// iOS's number pads have no return key: a field that does something with one, such as a search or a form's next
    /// field, gets the keyboard that has both.
    ///
    /// - Parameters:
    ///   - decimal: Whether the number may have a fraction.
    ///   - withReturnKey: Whether the field needs its return key.
    public func numberKeyboard(decimal: Bool = false, withReturnKey: Bool = false) -> some View {
        keyboardType(withReturnKey ? .numbersAndPunctuation : decimal ? .decimalPad : .numberPad)
            .autocorrectionDisabled()
    }

    /// Puts the keyboard away when the view is tapped beside its controls: for a screen's background. It works inside a
    /// theme, and what opens over the screen, a dialog or a sheet, needs its own.
    public func clearFocusOnTap() -> some View { modifier(ClearFocusOnTap()) }

    /// Runs something with the text that is pasted by a keyboard's `⌘V` while the view or something in it has the
    /// focus. A text field that has the focus takes the text itself.
    ///
    /// - Parameters:
    ///   - enabled: Whether a paste is heard.
    ///   - perform: Takes the text.
    public func onPaste(enabled: Bool = true, perform: @escaping (String) -> Void) -> some View {
        modifier(PasteModifier(isEnabled: enabled, perform: perform))
    }
}

private struct ClearFocusOnTap: ViewModifier {
    @Environment(\.pantrixWindowRoot) private var root

    func body(content: Content) -> some View {
        // The shape stands behind the content and is not the content's own: that would end at the view's edge, and take
        // the presses from a control that is drawn past it, such as a bar that runs out of the safe area.
        content
            .background { Color.clear.contentShape(.rect).accessibilityHidden(true) }
            .onTapGesture { root?.window?.endEditing(true) }
    }
}

private struct PasteModifier: ViewModifier {
    let isEnabled: Bool
    let perform: (String) -> Void
    @Environment(\.pantrixClipboard) private var clipboard

    func body(content: Content) -> some View {
        content.onKeyPress(keys: ["v"], phases: .down) { press in
            guard isEnabled, PantrixShortcut("v", command: true).isPressed(by: press) else { return .ignored }
            Task { if let text = await clipboard.readText() { perform(text) } }
            return .handled
        }
    }
}
