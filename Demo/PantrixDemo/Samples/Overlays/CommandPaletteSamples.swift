import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Every command of the app in one place, found by its name and run from the keyboard: the panel that `⌘K` opens. In
/// this demo too, with a keyboard attached, `⌘K` opens on every page a palette that lists all the pages.
///
/// - **A modal panel.** As a dialog is: a scrim behind it, the focus inside; Escape and a press on the scrim close it.
///   Whether it is shown is the screen's state (`visible`). Choosing a command does not close the palette by itself:
///   `onRun` is where it is closed before the command does its work.
/// - **It stands at the top.** At the top of the window, in the middle: as you type, the list under it shrinks and
///   grows, and the field stays where it is. On an iPhone it is as wide as the margins leave, and ends above the
///   keyboard.
/// - **Commands.** A `PantrixCommand`'s `key` is the same in every language; `label` gives the name read, `group` the
///   heading it stands under, `icon` the icon before it, `shortcut` the shortcut at its end, `keywords` other words
///   that find it, and `supportingText` the second line under the label.
/// - **Search.** Each word typed is looked for in the label, the group, the keywords or the second line; capitals and
///   small letters are compared as the theme's language has them (in Turkish İ with i, I with ı). The groups keep their
///   order; inside each group, those matched from the start, and from the start of a word, come first; the letters
///   found are set in a heavier weight.
/// - **Keyboard.** The field keeps the focus; the down and up arrows go between the commands that can be run and stop
///   at the ends, and Page Down and Page Up go five at a time. Return, the Go key of the keyboard on the screen and a
///   press on the row run the command. Each time it opens the field is empty and the highlight is on the first command
///   that can be run.
/// - **A row's ends.** `leading` puts a mark of its own in the icon's place, `trailing` a tag or a short value after
///   the label; `monospace` sets the label in the code's type.
/// - **The groups' words.** `groups` (`PantrixCommandGroup`) puts a count at a group's heading's end (`count`),
///   placeholders under it (`loading`) and a note under its commands (`note`). A group that is loading and has no
///   commands yet shows too.
/// - **Footer and empty place.** `footer` puts the app's own parts under the list, and `empty` in the list's place
///   where nothing matches.
/// - **On an iPhone.** `presentation: .fullScreen` spreads the palette over the whole window and puts the theme's
///   "Cancel" button beside its field; `.adaptive` does so in a narrow window.
/// - **Disabled.** A command with `enabled: false` is listed, written faintly; the arrows pass it by and it is not run.
/// - **Shortcuts.** A `PantrixShortcut` holds a key and what is pressed with it: Command, Shift, Option. It is written
///   at the row's end as the system writes it: `⇧⌘K`. `onShortcut` binds one shortcut and `commandShortcuts` every
///   command's in the list; both are heard wherever the focus is, and iOS lists them while Command is held down.
/// - **VoiceOver.** As it opens, the palette is announced by the theme's name for a list of commands. The highlighted
///   row is selected, the groups are headings, the shortcut is read as the row's value; as you type, how many commands
///   are left is said.
/// - **Size.** The panel is at most 400 points wide and 420 tall, and its rows are 44 points tall. `style`
///   (`PantrixCommandPaletteStyle`) changes all three, but no row gets shorter than the 44 points a finger needs.
enum CommandPaletteSamples: DemoSamples {
    static let api = [
        "View.pantrixCommandPalette", "PantrixCommand", "PantrixCommandGroup", "PantrixCommandPalettePresentation",
        "PantrixCommandPaletteStyle", "PantrixCommandPaletteColors", "View.commandShortcuts", "PantrixShortcut",
        "View.onShortcut"
    ]

    static let examples = [
        DemoExample("Groups, shortcuts and keywords") { CommandPaletteCommandsSample() },
        DemoExample("The commands' own shortcuts") { CommandPaletteShortcutsSample() },
        DemoExample("Commands a server finds") { CommandPaletteSearchedSample() },
        DemoExample("Words of its own and colours of its own") { CommandPaletteOwnWordsSample() },
        DemoExample("In its own style") { CommandPaletteOwnStyleSample() },
        DemoExample("A console's palette") { CommandPaletteConsoleSample() }
    ]
}

/// A file editor's commands, with their groups. A button opens it; typing narrows the list, and a press on a row runs
/// its command and closes the palette. With a keyboard attached the arrows walk the list and Return runs the
/// highlighted command. "Delete" cannot be run now: it is listed, but the arrows pass it by. "Appearance settings" is
/// found by "theme" or "dark" too: those are its keywords. Two commands have a second line under their label that says
/// what they do (`supportingText`); the search reads it too: type "address".
private struct CommandPaletteCommandsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var ran: String?

    var body: some View {
        PantrixButton(String(localized: "Open the command palette"), tagKey: "open_editor") { isOpen = true }
            .pantrixCommandPalette(visible: $isOpen, commands: EditorCommands.all, tagKey: "editor") { command in
                isOpen = false
                ran = command.label
            }
        PantrixText(
            ran.map { String(localized: "Last run: \($0)") } ?? String(localized: "Last run: none"),
            color: theme.colors.textSecondary,
            tagKey: "ran_editor"
        )
    }
}

/// The commands of a file editor. Their keys are the same in every language.
private enum EditorCommands {
    static var all: [PantrixCommand] { files + looks + [search] }

    private static var files: [PantrixCommand] {
        let group = String(localized: "File")
        return [
            PantrixCommand(
                key: "new",
                label: String(localized: "New file"),
                group: group,
                icon: .plus,
                shortcut: PantrixShortcut("n", command: true)
            ),
            PantrixCommand(
                key: "open",
                label: String(localized: "Open file"),
                group: group,
                icon: .folder,
                shortcut: PantrixShortcut("o", command: true)
            ),
            PantrixCommand(
                key: "rename",
                label: String(localized: "Rename"),
                group: group,
                shortcut: PantrixShortcut("r", command: true, shift: true)
            ),
            PantrixCommand(key: "delete", label: String(localized: "Delete"), group: group, enabled: false),
            PantrixCommand(
                key: "copy",
                label: String(localized: "Copy the link"),
                group: group,
                icon: .copy,
                keywords: [String(localized: "link"), String(localized: "share")],
                supportingText: String(localized: "An address for those who can see the file")
            )
        ]
    }

    private static var looks: [PantrixCommand] {
        let group = String(localized: "View")
        return [
            PantrixCommand(
                key: "zoom_in",
                label: String(localized: "Zoom in"),
                group: group,
                icon: .zoomIn,
                shortcut: PantrixShortcut("=", command: true)
            ),
            PantrixCommand(
                key: "zoom_out",
                label: String(localized: "Zoom out"),
                group: group,
                icon: .zoomOut,
                shortcut: PantrixShortcut("-", command: true)
            ),
            PantrixCommand(
                key: "appearance",
                label: String(localized: "Appearance settings"),
                group: group,
                icon: .eye,
                keywords: [String(localized: "theme"), String(localized: "dark"), String(localized: "light")],
                supportingText: String(localized: "Theme, text size, line spacing")
            )
        ]
    }

    private static var search: PantrixCommand {
        PantrixCommand(
            key: "search",
            label: String(localized: "Search the files"),
            icon: .search,
            shortcut: PantrixShortcut("f", command: true, shift: true)
        )
    }
}

/// The commands' own shortcuts: one list is what the palette shows and what the keyboard runs. With a keyboard
/// attached, `⌘B` runs "Bold" and `⌘I` "Italic", while you type in the field too; the letter is not typed in the field.
/// They are heard while the view that `commandShortcuts` is written after is on the screen, wherever the focus is: for
/// the whole app they belong on its root.
private struct CommandPaletteShortcutsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var note = ""
    @State private var ran: String?

    var body: some View {
        PantrixTextField(
            text: $note,
            label: String(localized: "Note"),
            placeholder: String(localized: "Type here, then ⌘B"),
            tagKey: "note"
        )
        .commandShortcuts(TextCommands.all, onRun: run)
        PantrixButton(String(localized: "Formatting commands"), variant: .outline, tagKey: "open_text") {
            isOpen = true
        }
        .pantrixCommandPalette(visible: $isOpen, commands: TextCommands.all, tagKey: "text") { command in
            isOpen = false
            run(command)
        }
        PantrixText(
            ran.map { String(localized: "Last run: \($0)") } ?? String(localized: "Last run: none"),
            color: theme.colors.textSecondary,
            tagKey: "ran_text"
        )
    }

    private func run(_ command: PantrixCommand) { ran = command.label }
}

/// What can be done to the text of a note.
private enum TextCommands {
    static var all: [PantrixCommand] {
        let group = String(localized: "Format")
        return [
            PantrixCommand(
                key: "bold",
                label: String(localized: "Bold"),
                group: group,
                shortcut: PantrixShortcut("b", command: true)
            ),
            PantrixCommand(
                key: "italic",
                label: String(localized: "Italic"),
                group: group,
                shortcut: PantrixShortcut("i", command: true)
            ),
            PantrixCommand(
                key: "clear",
                label: String(localized: "Clear the formatting"),
                group: group,
                shortcut: PantrixShortcut("\\", command: true)
            )
        ]
    }
}

/// What the palette cannot find, the app searches for: what is typed is in `query`, which the app reads and asks its
/// server about. The server here is a stand-in that answers in half a second. While the answer is awaited, a spinner
/// stands at the field's end and the empty list says that it is being searched (`searching`). The issues the server
/// finds are `alwaysListed`: the palette does not narrow them by what is typed, and lists them first in their group, in
/// the order they came. Type "4211" or "key"; the pages are narrowed as always.
private struct CommandPaletteSearchedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var query = ""
    @State private var found: [PantrixCommand] = []
    @State private var isSearching = false
    @State private var ran: String?

    var body: some View {
        PantrixButton(String(localized: "Search the issues"), tagKey: "open_issues") { isOpen = true }
            .pantrixCommandPalette(
                visible: $isOpen,
                commands: SitePages.all + found,
                placeholder: String(localized: "An issue's number or a word of it"),
                query: $query,
                searching: isSearching,
                tagKey: "issues"
            ) { command in
                isOpen = false
                ran = command.label
            }
            .task(id: query) { await search() }
        PantrixText(
            ran.map { String(localized: "Last opened: \($0)") } ?? String(localized: "Last opened: none"),
            color: theme.colors.textSecondary,
            tagKey: "ran_issues"
        )
    }

    /// Asks the server for what is typed now. It is cancelled as something else is typed, and asked again.
    private func search() async {
        let typed = query.trimmingCharacters(in: .whitespaces)
        guard !typed.isEmpty else {
            (found, isSearching) = ([], false)
            return
        }
        isSearching = true
        guard let answer = try? await IssueServer.issues(matching: typed, in: theme.locale) else { return }
        (found, isSearching) = (answer, false)
    }
}

/// A server that answers in half a second: the issues whose number starts with what is typed, or whose title has it.
private enum IssueServer {
    static func issues(matching typed: String, in locale: PantrixLocale) async throws -> [PantrixCommand] {
        try await Task.sleep(for: .milliseconds(500))
        let asked = typed.hasPrefix("#") ? String(typed.dropFirst()) : typed
        let titles = [
            "4211": String(localized: "An API key left in the code"),
            "4212": String(localized: "A token written to the log"),
            "4307": String(localized: "A file read on the main thread"),
            "4318": String(localized: "A stream that is never closed")
        ]
        return titles.sorted { $0.key < $1.key }
            .filter { number, title in number.hasPrefix(asked) || locale.contains(title, asked) }
            .map { number, title in
                PantrixCommand(
                    key: "issue_\(number)",
                    label: title,
                    group: String(localized: "Issues"),
                    icon: .warning,
                    supportingText: "#\(number)",
                    alwaysListed: true
                )
            }
    }
}

/// The pages of an app, as commands that go to them.
private enum SitePages {
    static var all: [PantrixCommand] {
        [
            PantrixCommand(key: "home", label: String(localized: "Home"), icon: .home),
            PantrixCommand(key: "profile", label: String(localized: "Profile"), icon: .person),
            PantrixCommand(key: "favourites", label: String(localized: "Favourites"), icon: .star),
            PantrixCommand(key: "calendar", label: String(localized: "Calendar"), icon: .calendar)
        ]
    }
}

/// The palette's own words and colours: the field's placeholder and what is written when nothing matches are the
/// caller's (`placeholder`, `emptyText`), and the highlighted row is in the app's own purple. Type "zzz" to see the
/// words for an empty list.
private struct CommandPaletteOwnWordsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false

    var body: some View {
        let own = theme.ownColor
        PantrixButton(String(localized: "Go somewhere"), variant: .outline, tagKey: "open_go") { isOpen = true }
            .pantrixCommandPalette(
                visible: $isOpen,
                commands: SitePages.all,
                placeholder: String(localized: "Type the name of a page…"),
                emptyText: String(localized: "No page has that name"),
                colors: PantrixCommandPaletteColors(
                    highlightedContainer: own.container,
                    highlightedContent: own.onContainer
                ),
                tagKey: "go"
            ) { _ in isOpen = false }
    }
}

/// In its own style: `PantrixCommandPaletteStyle` changes the palette's width, its corners and its rows. Here the
/// palette is at most 320 points wide, its corners are medium round, its rows 56 points tall, and 20 points stand
/// between an icon and its label; every field not given is the theme's. A row is never shorter than the 44 points a
/// finger needs.
private struct CommandPaletteOwnStyleSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Open the narrow palette"), tagKey: "open_narrow") { isOpen = true }
            .pantrixCommandPalette(
                visible: $isOpen,
                commands: EditorCommands.all,
                style: PantrixCommandPaletteStyle(shape: .medium, maxWidth: 320, itemHeight: 56, iconGap: 20),
                tagKey: "narrow"
            ) { _ in isOpen = false }
    }
}

/// A console's palette. Rows have parts of their own at their end (`trailing`): a funnel's tag, a setting's value; a
/// request's method stands before its label (`leading`), and an id is set in the code's type (`monospace`).
///
/// Groups take words of their own with `PantrixCommandGroup`: while "Crashes" is still searched, placeholders stand
/// under its heading (`loading`), a heading's end says how many match (`count`), and a note with an icon stands under
/// "Actions" (`note`, `noteLeading`), even with no commands while something else is listed. Under the list, what the
/// keys do is written (`footer`). Where nothing matches, the app's own empty place shows, with a button that clears the
/// search (`empty`): type "zzz", and wait a second for the crashes to be searched.
///
/// In a narrow window, as on an iPhone held upright, the palette fills the screen, with the theme's "Cancel" button
/// beside its field (`presentation: .adaptive`).
private struct CommandPaletteConsoleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = false
    @State private var query = ""
    @State private var isSearching = false

    private var groups: [PantrixCommandGroup] {
        [
            PantrixCommandGroup(
                name: String(localized: "Crashes"),
                loading: isSearching,
                count: String(localized: "searching")
            ),
            PantrixCommandGroup(name: String(localized: "Funnels"), count: String(localized: "1 match")),
            PantrixCommandGroup(
                name: String(localized: "Actions"),
                note: String(localized: "Viewers cannot change projects.")
            ) {
                PantrixIcon(.info, size: 14)
            }
        ]
    }

    var body: some View {
        PantrixButton(String(localized: "Search the console"), tagKey: "open_console") { isOpen = true }
            .pantrixCommandPalette(
                visible: $isOpen,
                commands: ConsoleCommands.all,
                query: $query,
                groups: groups,
                presentation: .adaptive,
                tagKey: "console"
            ) { _ in
                isOpen = false
            } footer: {
                PantrixText(String(localized: "↑ ↓ to move · ↵ to open · esc to close"))
            } empty: { typed in
                PantrixText(String(localized: "Nothing for “\(typed)”"), style: theme.typography.label)
                PantrixText(String(localized: "Try another word, or clear the search."), textAlign: .center)
                PantrixButton(String(localized: "Clear search"), variant: .outline, tagKey: "clear_search") {
                    query = ""
                }
            }
            .task(id: query) {
                // The crashes are on a server, which takes a second to find that there are none.
                isSearching = !query.isEmpty
                guard (try? await Task.sleep(for: .seconds(1))) != nil else { return }
                isSearching = false
            }
    }
}

/// What can be found in a console, each kind in a group of its own.
private enum ConsoleCommands {
    static var all: [PantrixCommand] {
        [
            PantrixCommand(
                key: "checkout",
                label: String(localized: "Checkout funnel"),
                group: String(localized: "Funnels"),
                trailing: { PantrixTag(String(localized: "FUNNEL"), size: .small) }
            ),
            PantrixCommand(
                key: "orders",
                label: "/v1/orders",
                group: String(localized: "Requests"),
                monospace: true,
                leading: { PantrixTag("POST", tone: .info, size: .small) }
            ),
            PantrixCommand(key: "user", label: "usr_8f2a91", group: String(localized: "Users"), monospace: true),
            PantrixCommand(
                key: "environment",
                label: String(localized: "Environment"),
                group: String(localized: "Settings"),
                trailing: { PantrixText("Production") }
            ),
            PantrixCommand(
                key: "invite",
                label: String(localized: "Invite a member"),
                group: String(localized: "Actions"),
                enabled: false
            )
        ]
    }
}
