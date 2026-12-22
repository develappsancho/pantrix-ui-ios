import SwiftUI

/// What comes up by itself over a window, a tooltip or a hint, one at a time.
@Observable
@MainActor
final class Transients {
    @MainActor
    final class Transient {
        var dismiss: () -> Void = {}
    }

    private(set) var shown: Transient?

    /// Shows one, and takes away the one before it.
    func show(_ transient: Transient) {
        guard shown !== transient else { return }
        let before = shown
        shown = transient
        before?.dismiss()
    }

    func hide(_ transient: Transient) {
        if shown === transient { shown = nil }
    }
}

extension View {
    /// Makes the view one of those that come up by themselves, a tooltip or a hint: when another comes up in the window
    /// this one goes, and so it does on Escape.
    ///
    /// - Parameters:
    ///   - isShown: Whether the view is up.
    ///   - onDismiss: Takes it away.
    public func pantrixTransient(_ isShown: Bool, onDismiss: @escaping () -> Void) -> some View {
        modifier(TransientModifier(isShown: isShown, onDismiss: onDismiss))
    }
}

private struct TransientModifier: ViewModifier {
    let isShown: Bool
    let onDismiss: () -> Void
    @Environment(\.pantrixWindowRoot) private var root
    @State private var transient = Transients.Transient()

    func body(content: Content) -> some View {
        // The newest way to take it away. Nothing is drawn again for it.
        transient.dismiss = onDismiss
        return
            content
            .onChange(of: isShown, initial: true) {
                if isShown { root?.transients.show(transient) } else { root?.transients.hide(transient) }
            }
            .onDisappear { root?.transients.hide(transient) }
            .onShortcut(PantrixShortcut(.escape), enabled: isShown && root?.transients.shown === transient) {
                onDismiss()
            }
    }
}
