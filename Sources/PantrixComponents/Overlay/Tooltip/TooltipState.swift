import SwiftUI

/// Whether a `PantrixTooltip` is up, and the way to bring it up and put it away.
///
/// A tooltip brings itself up when a pointer rests on what it names and when a press is held on it, and it goes as the
/// pointer leaves, on a press and on Escape. Every one of those throws this one switch. A screen that shows one of its
/// own accord, a hint on the first run, holds the state itself:
///
/// ```swift
/// @State private var hint = PantrixTooltipState()
///
/// PantrixTooltip(String(localized: "Refresh"), state: hint) { RefreshButton() }
///     .onAppear { if isFirstRun { hint.show() } }
/// ```
@Observable
@MainActor
public final class PantrixTooltipState {
    /// Whether the tooltip is up. One that is turned off, or whose control stands under a dialog or another modal, is
    /// put away.
    public private(set) var visible: Bool

    /// - Parameter initiallyVisible: Whether the tooltip is up the first time it is drawn.
    public init(initiallyVisible: Bool = false) { visible = initiallyVisible }

    /// Brings the tooltip up.
    public func show() { if !visible { visible = true } }

    /// Puts the tooltip away.
    public func dismiss() { if visible { visible = false } }

    /// Puts the tooltip away where it is up, and brings it up where it is not.
    public func toggle() { visible.toggle() }
}
