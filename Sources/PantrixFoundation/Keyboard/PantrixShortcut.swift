import SwiftUI

/// A key, and the ones held with it: `PantrixShortcut("k", command: true)` is `⌘K`.
public struct PantrixShortcut: Hashable, Sendable {
    /// The key.
    public var key: KeyEquivalent
    /// Whether Command is held.
    public var command: Bool
    /// Whether Shift is held.
    public var shift: Bool
    /// Whether Option is held.
    public var alt: Bool

    /// - Parameters:
    ///   - key: The key: `"k"`, `.return`, `.upArrow`.
    ///   - command: Whether Command is held.
    ///   - shift: Whether Shift is held.
    ///   - alt: Whether Option is held.
    public init(_ key: KeyEquivalent, command: Bool = false, shift: Bool = false, alt: Bool = false) {
        self.key = key
        self.command = command
        self.shift = shift
        self.alt = alt
    }

    /// The keys that are held, as SwiftUI takes them.
    package var modifiers: EventModifiers {
        var modifiers: EventModifiers = []
        if command { modifiers.insert(.command) }
        if shift { modifiers.insert(.shift) }
        if alt { modifiers.insert(.option) }
        return modifiers
    }

    /// Whether a press of a key is this shortcut, and no other key is held with it.
    ///
    /// - Parameter press: The press.
    public func isPressed(by press: KeyPress) -> Bool {
        let held = press.modifiers.intersection([.command, .shift, .option, .control])
        return press.key.character.lowercased() == key.character.lowercased() && held == modifiers
    }

    /// The marks the shortcut is written in, a key each and in Apple's order: `["⌥", "⇧", "⌘", "K"]`.
    public func keys() -> [String] {
        [alt ? "⌥" : nil, shift ? "⇧" : nil, command ? "⌘" : nil, Self.name(of: key)].compactMap { $0 }
    }

    /// The shortcut as the system writes it: `⇧⌘K`.
    public func written() -> String { keys().joined() }

    private static let marks: [KeyEquivalent: String] = [
        .upArrow: "↑", .downArrow: "↓", .leftArrow: "←", .rightArrow: "→", .return: "↩", .escape: "⎋", .tab: "⇥",
        .space: "Space", .delete: "⌫", .deleteForward: "⌦", .home: "↖", .end: "↘", .pageUp: "⇞", .pageDown: "⇟"
    ]

    private static func name(of key: KeyEquivalent) -> String {
        if let mark = marks[key] { return mark }
        // The function keys have the characters from F704 on, one after another.
        if let scalar = key.character.unicodeScalars.first?.value, (0xF704...0xF70F).contains(scalar) {
            return "F\(scalar - 0xF704 + 1)"
        }
        return key.character.uppercased()
    }
}

extension View {
    /// Runs something when a shortcut is pressed while the view is on the screen, wherever the focus is.
    ///
    /// iOS lists it to somebody who holds Command down on a keyboard. Of two views on a screen with the same shortcut
    /// the outer one runs, and the theme's diagnostics report the other.
    ///
    /// - Parameters:
    ///   - shortcut: The key, and the ones held with it.
    ///   - title: What the shortcut does, as the system lists it, in the app's language.
    ///   - enabled: Whether it runs.
    ///   - onTrigger: What is run.
    public func onShortcut(
        _ shortcut: PantrixShortcut,
        title: String = "",
        enabled: Bool = true,
        onTrigger: @escaping () -> Void
    ) -> some View {
        modifier(ShortcutModifier(shortcut: shortcut, title: title, isEnabled: enabled, onTrigger: onTrigger))
    }
}

private struct ShortcutModifier: ViewModifier {
    let shortcut: PantrixShortcut
    let title: String
    let isEnabled: Bool
    let onTrigger: () -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.shortcutsAround) private var around
    @Environment(\.pantrixTestTag) private var tag
    @Environment(\.pantrixTestScope) private var screen

    private var isShadowed: Bool { around.contains(shortcut) }

    func body(content: Content) -> some View {
        content
            .environment(\.shortcutsAround, isEnabled ? around + [shortcut] : around)
            .background {
                // A shortcut belongs to a control in SwiftUI. This one is not seen, not read and not pressed.
                if isEnabled, !isShadowed {
                    Button(action: onTrigger) { Text(verbatim: title) }
                        .keyboardShortcut(shortcut.key, modifiers: shortcut.modifiers)
                        .opacity(0)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .suspecting(theme.diagnostics.isOn && isEnabled && isShadowed ? [suspicion] : [])
    }

    private var suspicion: Suspicion {
        let written = shortcut.written()
        return Suspicion(
            key: "shadowedShortcut \(written) \(tag ?? "")",
            lasting: .zero,
            finding: PantrixFinding(
                check: .shadowedShortcut,
                component: tag.flatMap(componentOf),
                testTag: tag,
                screen: screen,
                message:
                    "The shortcut \(written) belongs to a view around this one too, and never runs here. Give one of "
                    + "the two another shortcut, or turn the outer one off where this one is to run.",
                values: ["shortcut": written]
            )
        )
    }
}

extension View {
    /// Forgets the shortcuts of the views around, where the keys do not go to those any more: in a layer over the page
    /// that has taken the keyboard, the page's own are not heard.
    ///
    /// - Parameter isForgotten: Whether they are forgotten.
    func withoutShortcutsAround(_ isForgotten: Bool) -> some View {
        transformEnvironment(\.shortcutsAround) { if isForgotten { $0 = [] } }
    }
}

extension EnvironmentValues {
    /// The shortcuts the views around have, the outermost first.
    @Entry fileprivate var shortcutsAround: [PantrixShortcut] = []
}
