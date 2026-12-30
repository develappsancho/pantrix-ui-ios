import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The keys of a keyboard shortcut, each on a cap of its own: as a menu, a list of shortcuts or a hint writes a
/// shortcut. The shortcut is a `PantrixShortcut`; the caps take the signs and the order Apple writes its keys in.
///
/// - **As Apple writes it.** `⌥` `⇧` `⌘` `F`: the held keys by their signs, and the key last. The order and the names
///   are those of `keys()`.
/// - **A character.** `PantrixShortcut(character: "?")` is a character and no key: it is written on its cap itself.
/// - **The space bar.** The names are those on the keys in every language; the space bar, which has none on it, is
///   called what the theme's language calls it: "Space", "Boşluk".
/// - **VoiceOver.** The shortcut is read once, as it is written (`written()`): "⌘K". The caps are not pressed, and Full
///   Keyboard Access does not stop at them.
/// - **Two sizes.** `.medium` for a list of shortcuts, in the `footnote` style; `.small` for the end of a menu's row or
///   a tooltip, in `caption`.
/// - **In a sentence.** The caps' first baseline is their keys': in an `HStack` aligned to `.firstTextBaseline` they
///   stand on the line of the words beside them.
/// - **Colour and style.** A colour given with `PantrixKeycapsColors` is used, one left out stays the theme's: the fill
///   `background`, the edge `border`, the key `textSecondary`. `PantrixKeycapsStyle` changes the corners, the edge, the
///   room between the caps and each size's room.
/// - **Automation.** With a `tagKey` the caps are `Keycaps_<tagKey>`; without one they are not tagged.
enum KeycapsSamples: DemoSamples {
    static let api = [
        "PantrixKeycaps", "PantrixKeycapsSize", "PantrixKeycapsColors", "PantrixKeycapsStyle",
        "PantrixKeycapSizeStyle"
    ]

    static let examples = [
        DemoExample("A command's shortcut") { KeycapsCommandsSample() },
        DemoExample("In a sentence") { KeycapsInASentenceSample() },
        DemoExample("Colours and sizes of its own") { KeycapsOwnLookSample() }
    ]
}

/// A list of commands: the name where the line starts, the shortcut on its caps where it ends. The keys that are held
/// are drawn by their signs and in Apple's order, `⌥` `⇧` `⌘`, however the shortcut was written in the code.
private struct KeycapsCommandsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            CommandRow(
                name: String(localized: "Palette"),
                shortcut: PantrixShortcut("k", command: true),
                tagKey: "palette"
            )
            CommandRow(
                name: String(localized: "Save"),
                shortcut: PantrixShortcut("s", command: true),
                tagKey: "save"
            )
            CommandRow(
                name: String(localized: "Copy"),
                shortcut: PantrixShortcut("c", command: true, shift: true),
                tagKey: "copy"
            )
            CommandRow(
                name: String(localized: "Format"),
                shortcut: PantrixShortcut("f", command: true, shift: true, alt: true),
                tagKey: "format"
            )
            CommandRow(
                name: String(localized: "Send"),
                shortcut: PantrixShortcut(.return, command: true),
                tagKey: "send"
            )
            CommandRow(name: String(localized: "Pause"), shortcut: PantrixShortcut(.space), tagKey: "pause")
            CommandRow(name: String(localized: "Help"), shortcut: PantrixShortcut(character: "?"), tagKey: "help")
        }
    }
}

/// A command: its name, and its shortcut at the end of the line.
private struct CommandRow: View {
    let name: String
    let shortcut: PantrixShortcut
    let tagKey: String

    var body: some View {
        HStack {
            PantrixText(name).frame(maxWidth: .infinity, alignment: .leading)
            PantrixKeycaps(shortcut: shortcut, tagKey: tagKey)
        }
    }
}

/// Small caps in a sentence: all three parts stand on one baseline, in an `HStack` aligned to `.firstTextBaseline`. A
/// long paragraph that breaks does not take the caps along; this is for a short hint.
private struct KeycapsInASentenceSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.xs) {
            PantrixText(String(localized: "Or press"))
            PantrixKeycaps(shortcut: PantrixShortcut("v", command: true), size: .small, tagKey: "paste")
            PantrixText(String(localized: "anywhere on this screen."))
        }
    }
}

/// In colours and sizes of their own: caps on the info fill, without a fill of their own and edged in the words'
/// colour; less room between the caps, and wider caps.
private struct KeycapsOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let info = theme.colors.info
        HStack(spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Format"), color: info.onContainer)
            PantrixKeycaps(
                shortcut: PantrixShortcut("f", command: true, shift: true, alt: true),
                style: PantrixKeycapsStyle(gap: 2, medium: PantrixKeycapSizeStyle(minWidth: 28)),
                colors: PantrixKeycapsColors(container: .clear, border: info.onContainer, content: info.onContainer),
                tagKey: "own"
            )
        }
        .padding(theme.spacing.md)
        .background(info.container, in: theme.shapes.md)
    }
}
