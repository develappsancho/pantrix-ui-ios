import PantrixFoundation
import SwiftUI

/// How a popover, a menu or a list of choices is shown.
public enum PantrixOverlayPresentation: CaseIterable, Hashable, Sendable {
    /// A sheet from the bottom edge in a window as narrow as a phone, and beside what it was opened from in a wider
    /// one. It is chosen as the overlay opens, and stays while it is open.
    case adaptive
    /// Beside what it was opened from, whatever the window.
    case popover
    /// A sheet from the bottom edge, whatever the window.
    case sheet

    @MainActor
    func isSheet(in overlay: PantrixOverlayWindow) -> Bool {
        self == .sheet || (self == .adaptive && overlay.window.isNarrow)
    }
}

/// Keeps what an overlay was as it opened, for as long as it is open and while it leaves.
///
/// It is read and written as the overlay is drawn, and draws nothing again.
@MainActor
final class KeptWhileOpen<Value> {
    private var value: Value?
    private var isOpen = false

    /// What the overlay was as it opened, or what it is now while it is closed.
    func taking(_ now: Value, isOpen: Bool) -> Value {
        if !self.isOpen || value == nil, isOpen || value == nil { value = now }
        self.isOpen = isOpen
        return value ?? now
    }

    /// What the overlay is, or what it was last while it was open.
    func last(_ now: Value, isOpen: Bool) -> Value {
        if isOpen || value == nil { value = now }
        return value ?? now
    }
}
