import SwiftUI

/// A key, and the ones held with it: `PantrixShortcut("k", command: true)` is `⌘K`.
///
/// A mark that stands on another key of each keyboard is a shortcut by the character that is typed, whichever key and
/// modifiers type it: `PantrixShortcut(character: "?")` is Shift and `/` on an English keyboard, and Shift and `*` on a
/// Turkish one.
public struct PantrixShortcut: Hashable, Sendable {
    /// The key. For a shortcut that is a `character` it is the one that has that character by itself.
    public var key: KeyEquivalent
    /// Whether Command is held.
    public var command: Bool
    /// Whether Shift is held.
    public var shift: Bool
    /// Whether Option is held.
    public var alt: Bool
    /// The character that is typed, or nil for a shortcut that is a key.
    public private(set) var character: Character?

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

    /// A shortcut by the character that is typed, by whichever key of the keyboard has it.
    ///
    /// It takes no modifiers: those the keyboard types it with are the keyboard's own. A letter is told from its
    /// capital.
    ///
    /// - Parameter character: The character: one that is written, and no space or line's end. Those are keys, as
    ///   `.space`.
    public init(character: Character) {
        precondition(character.isWritten, "A shortcut's character is written on its cap: \(character.unicodeScalars)")
        self.init(KeyEquivalent(character))
        self.character = character
    }

    /// The keys that are held, as SwiftUI takes them.
    package var modifiers: EventModifiers {
        var modifiers: EventModifiers = []
        if command { modifiers.insert(.command) }
        if shift { modifiers.insert(.shift) }
        if alt { modifiers.insert(.option) }
        return modifiers
    }

    /// Whether a press of a key is this shortcut, and no other key is held with it: or types its character, with
    /// neither Command nor Control held.
    ///
    /// - Parameter press: The press.
    public func isPressed(by press: KeyPress) -> Bool {
        if let character {
            // SwiftUI tells the key and what is held with it, `/` and Shift for `?`, and not what the two type.
            let typed = TypedCharacters.typed ?? press.characters.first
            return typed == character && press.modifiers.isDisjoint(with: [.command, .control])
        }
        let held = press.modifiers.intersection([.command, .shift, .option, .control])
        return press.key.character.lowercased() == key.character.lowercased() && held == modifiers
    }

    /// The marks the shortcut is written in, a key each and in Apple's order: `["⌥", "⇧", "⌘", "K"]`.
    ///
    /// - Parameter strings: The words of the reader's language, `theme.strings`, for the one key a keyboard writes no
    ///   name on: the space bar.
    public func keys(strings: PantrixStrings = .english) -> [String] {
        if let character { return [String(character)] }
        return [alt ? "⌥" : nil, shift ? "⇧" : nil, command ? "⌘" : nil, Self.name(of: key, in: strings)].compactMap {
            $0
        }
    }

    /// The shortcut as the system writes it: `⇧⌘K`.
    ///
    /// - Parameter strings: The words of the reader's language, for the space bar.
    public func written(strings: PantrixStrings = .english) -> String { keys(strings: strings).joined() }

    private static let marks: [KeyEquivalent: String] = [
        .upArrow: "↑", .downArrow: "↓", .leftArrow: "←", .rightArrow: "→", .return: "↩", .escape: "⎋", .tab: "⇥",
        .delete: "⌫", .deleteForward: "⌦", .home: "↖", .end: "↘", .pageUp: "⇞", .pageDown: "⇟"
    ]

    private static func name(of key: KeyEquivalent, in strings: PantrixStrings) -> String {
        if key == .space { return strings.spaceKey }
        if let mark = marks[key] { return mark }
        // The function keys have the characters from F704 on, one after another.
        if let scalar = key.character.unicodeScalars.first?.value, (0xF704...0xF70F).contains(scalar) {
            return "F\(scalar - 0xF704 + 1)"
        }
        return key.character.uppercased()
    }
}

extension Character {
    /// Whether this is something to see by itself: no space, no line's end, and no key that types nothing, which Apple
    /// tells by characters of its own.
    fileprivate var isWritten: Bool {
        !isWhitespace
            && !unicodeScalars.contains {
                $0.properties.generalCategory == .control || $0.properties.generalCategory == .privateUse
            }
    }
}

extension View {
    /// Runs something when a shortcut is pressed while the view is on the screen, wherever the focus is.
    ///
    /// iOS lists it to somebody who holds Command down on a keyboard. Of two views on a screen with the same shortcut
    /// the outer one runs, and the theme's diagnostics report the other.
    ///
    /// A shortcut that is a character, `PantrixShortcut(character: "?")`, runs where nothing takes the key: a field
    /// that has the focus writes it, a list that is walked by what is typed walks, and a view's own `onKeyPress` that
    /// handles it has it alone. Of two with one character the inner one runs, and the system lists neither.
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

    /// A character is heard by the inner one first, and the outer one takes it from nobody.
    private var isShadowed: Bool { shortcut.character == nil && around.contains(shortcut) }

    func body(content: Content) -> some View {
        content
            .environment(\.shortcutsAround, isEnabled ? around + [shortcut] : around)
            .background {
                if isEnabled, let character = shortcut.character {
                    CharacterEar(character: character, depth: around.count, onTyped: onTrigger)
                        .frame(width: 0, height: 0)
                        .accessibilityHidden(true)
                }
            }
            .background {
                // A shortcut belongs to a control in SwiftUI. This one is not seen, not read and not pressed.
                if isEnabled, !isShadowed, shortcut.character == nil {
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
