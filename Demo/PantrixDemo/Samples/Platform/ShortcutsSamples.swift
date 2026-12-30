import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Keyboard shortcuts: a key and what is held with it, as in `⌘S`. They are pressed on an iPad's keyboard, or on one
/// that is attached to an iPhone.
///
/// - **Shortcut.** `PantrixShortcut("s", command: true)` says the key and what is held; `written()` gives it as iOS
///   writes it (`⌥⇧⌘K`), `keys()` key by key.
/// - **Listening.** `View.onShortcut(_:title:enabled:onTrigger:)` listens for the shortcut while the view is on the
///   screen, wherever the focus is: a screen's shortcuts are heard without a field being pressed. Of two views on a
///   screen with the same shortcut the outer one runs, and the theme's diagnostics report the other.
/// - **A character.** `PantrixShortcut(character: "?")` hears the character that is typed and not a key: "?" is Shift
///   and / on an English keyboard, and Shift and * on a Turkish one. It runs where nothing types: a "?" typed into a
///   field is the field's.
/// - **In the system's list.** iOS lists the shortcuts to somebody who holds Command down; `title` is what a shortcut
///   is called there.
/// - **In one view alone.** A key that only the view with the focus is to answer is heard with SwiftUI's `onKeyPress`:
///   `isPressed(by:)` says whether a press is the shortcut, with no other key held.
enum ShortcutsSamples: DemoSamples {
    static let api = ["PantrixShortcut", "View.onShortcut"]

    static let examples = [DemoExample("A screen's shortcut") { ShortcutsOnAScreenSample() }]
}

/// Two shortcuts: the box listens for the save shortcut and for a typed "?" with `onShortcut`. Press one of them: the
/// count goes up, or the help opens and closes, and nothing has to be pressed first. While the field is typed into,
/// saving is still heard, and "?" is written in the field. On an iPhone they work with a keyboard attached. Hold
/// Command down: iOS lists the first as "Save the note", the `title` it was given.
private struct ShortcutsOnAScreenSample: View {
    private static let save = PantrixShortcut("s", command: true)
    private static let help = PantrixShortcut(character: "?")

    @Environment(\.pantrixTheme) private var theme
    @State private var note = ""
    @State private var saved = 0
    @State private var hasHelp = false

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
                PantrixText(String(localized: "Save"))
                PantrixKeycaps(shortcut: Self.save, tagKey: "save")
                PantrixText(String(localized: "Help"))
                PantrixKeycaps(shortcut: Self.help, tagKey: "help")
            }
            PantrixTextField(text: $note, label: String(localized: "Note"), tagKey: "shortcut_note")
            PantrixText(
                saved == 1 ? String(localized: "Saved: 1 time") : String(localized: "Saved: \(saved) times"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "saved_count"
            )
            PantrixText(
                hasHelp ? String(localized: "The help is open") : String(localized: "The help is closed"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "help_state"
            )
        }
        .padding(theme.spacing.md)
        .overlay { theme.shapes.md.strokeBorder(theme.colors.divider) }
        .frame(maxWidth: 400)
        .onShortcut(Self.save, title: String(localized: "Save the note")) { saved += 1 }
        .onShortcut(Self.help) { hasHelp.toggle() }
    }
}
