import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A list and the detail of the item opened in it: side by side where there is room, one in the other's place where
/// there is not. An inbox, settings, contacts, files: the layout of every screen with a list and its detail.
///
/// `PantrixListDetailScaffold` chooses how many panes to show by its own room, not by the window. In a narrow room the
/// list shows first; an item opened, its detail takes the list's place, sliding in from the trailing edge. A swipe from
/// the leading edge and VoiceOver's escape gesture bring the list back. In a wide room the two stand side by side; in a
/// very wide one a third pane can open beside the detail.
///
/// What is open is kept by a `PantrixListDetailState`, which the screen holds in `@State`: it stays as a device is
/// turned and as a window changes its size. The list opens an item with `select(_:)`, and the detail closes with
/// `back()`. An app that opens where it was left keeps the key itself and gives it back as `initialSelectedKey`.
///
/// - **How many panes.** One in a `compact` or `medium` room, two from `expanded` on, three from `large` on where an
///   extra pane is given. Two at any width on a folding iPhone held like a book: the list and the detail meet at the
///   fold. Two as well on one opened flat, where both have their least widths.
/// - **Back in one pane.** While the detail is open, a swipe from its leading edge, Escape and VoiceOver's escape
///   gesture call `back()`. The detail moves with the finger; let go too soon, it goes back to its place. The back
///   button is the detail's own.
/// - **In two panes back is the app's.** With the list beside it the scaffold leaves back alone; the screen's own back
///   runs.
/// - **Empty detail.** In two panes, while no item is open, `emptyDetail` stands in the detail's place.
/// - **What the panes are told.** Each pane is given a `PantrixListDetailScope`: `isSinglePane` chooses whether to show
///   a back button in one pane, `isExtraInSheet` whether to show the extra pane's title; `paneCount` says how many
///   panes there is room for.
/// - **Extra pane.** Where `extra` is given, `showExtra()` opens it: beside the detail where there is room for three
///   panes, elsewhere in a sheet that slides in from the trailing edge over the detail, in the scaffold's own room,
///   titled `extraTitle`. It stays open as the room changes, and is made anew as it goes from one place to the other:
///   what it has to remember is kept with the screen.
/// - **The keyboard goes along.** A field that is typed into lets go of the keyboard as a pane or the sheet comes over
///   it, and has it back as that goes.
/// - **Each pane a window.** What stands in the list, in the detail, in an extra pane beside them or in the sheet reads
///   that pane's size as its window: `\.pantrixWindow` in the environment, its classes and the theme's `layout(for:)`
///   answer for the pane. The posture stays the window's.
/// - **The panes' names.** `listTitle`, `detailTitle` and `extraTitle` are what VoiceOver calls the panes.
/// - **The list's width.** `resizable: true` puts a handle between the panes: it is dragged, moved with the arrow keys
///   while it has the keyboard's focus, and VoiceOver can change its value. The width stays in the state's `listWidth`.
/// - **State is kept.** As the room changes from one pane to two the list and the open detail stay the same views: a
///   scroll, a text typed, are not lost.
/// - **Reduce Motion.** Where the system asks for less motion the detail opens and closes without sliding.
/// - **Reading direction.** In a right-to-left layout the list is on the right, and the detail slides in from the left.
enum AdaptiveListDetailSamples: DemoSamples {
    static let api = [
        "PantrixListDetailScaffold", "PantrixListDetailState", "PantrixListDetailScope",
        "PantrixListDetailScaffoldStyle"
    ]

    static let examples = [
        DemoExample("Inbox", windowed: true, folds: true) { AdaptiveListDetailInboxSample() },
        DemoExample("Settings: the first section open in two panes", windowed: true) {
            AdaptiveListDetailSettingsSample()
        },
        DemoExample("Contacts, with their history beside them", windowed: true) { AdaptiveListDetailContactsSample() },
        DemoExample("Files: the list's width is dragged", windowed: true) { AdaptiveListDetailFilesSample() },
        DemoExample("On a folding iPhone: they meet at the fold", windowed: true, folds: true) {
            AdaptiveListDetailFoldSample()
        }
    ]
}

/// The most common shape: a list of messages and the message opened. The list opens a message with `inbox.select(_:)`;
/// the detail is given the key of the message opened.
///
/// Pick "Narrow" in the card's window selector and press a message: the message takes the list's place. The back button
/// at its top, a swipe from its leading edge and VoiceOver's escape gesture bring the list back. The back button stands
/// only in one pane: the detail shows it by `isSinglePane`. `listTitle` and `detailTitle` are what VoiceOver calls the
/// panes: "Inbox", and the subject of the message opened.
///
/// Pick "Short", "Wide" or "Book": the list and the message stand side by side, and while no message is open
/// `emptyDetail` shows beside the list. Open a message and switch between "Narrow" and "Wide": the message opened and
/// the list's scroll are both kept.
private struct AdaptiveListDetailInboxSample: View {
    @State private var inbox = PantrixListDetailState()

    var body: some View {
        PantrixListDetailScaffold(
            state: inbox,
            listTitle: String(localized: "Inbox"),
            detailTitle: { DemoMail.of($0)?.subject ?? "" },
            tagKey: "inbox"
        ) { _ in
            MailList(opened: inbox.selectedKey) { inbox.select($0) }
        } detail: { id, scaffold in
            if let mail = DemoMail.of(id) {
                // In one pane the message stands in the list's place: the back button stands only then.
                MailDetail(mail: mail, onBack: scaffold.isSinglePane ? { inbox.back() } : nil)
            }
        } emptyDetail: { _ in
            PanePlaceholder(text: String(localized: "Pick a message to read"), icon: .inbox, tagKey: "inbox")
        }
        .frame(height: 460)
    }
}

/// A settings screen: the sections in the list, the settings of the one chosen beside them. In two panes the first
/// section stands open instead of an empty detail; in one pane the list of sections shows first.
///
/// For that `emptyDetail` draws nothing and opens the first section: `Color.clear.onAppear { settings.select(…) }`. The
/// empty detail is shown only in two panes, so in one pane this never runs.
///
/// The settings' values are kept by the example, not by the detail: `values`. Each section is made anew as it opens;
/// values kept in the detail's own `@State` would be lost on going to another section and back. In "Narrow" change a
/// switch, go back, open the section again: the value is where it was.
private struct AdaptiveListDetailSettingsSample: View {
    @State private var settings = PantrixListDetailState()
    @State private var values: [String: Bool] = [:]

    var body: some View {
        PantrixListDetailScaffold(state: settings, tagKey: "settings") { _ in
            SectionList(chosen: settings.selectedKey) { settings.select($0) }
        } detail: { key, scaffold in
            if let section = SettingsSection.of(key) {
                SettingsPane(
                    section: section,
                    values: $values,
                    onBack: scaffold.isSinglePane ? { settings.back() } : nil
                )
            }
        } emptyDetail: { _ in
            // In two panes the first section opens instead of an empty detail. In one pane the empty detail is never
            // shown: the list stays.
            Color.clear.onAppear { settings.select(SettingsSection.all[0].key) }
        }
        .frame(height: 460)
    }
}

/// A third pane beside a contact: their history. The "History" button in the detail opens it with
/// `contacts.showExtra()`.
///
/// Pick "Wide": there is room for three panes, and the history stands beside the detail, at the end, with its title and
/// close button inside it. Pick "Short": there is room for two, and the history shows in a sheet that slides in from
/// the trailing edge over the detail, inside the scaffold. The sheet's title is `extraTitle` and the close button is
/// the sheet's, so the pane leaves its own title out by `isExtraInSheet`. A press on the scrim, the close button,
/// Escape, a swipe from the scaffold's leading edge and a drag towards the sheet's edge close it. In "Narrow" it opens
/// in the sheet too.
///
/// With the sheet open, switch to "Wide": the history moves beside the detail and stays open. The pane is made anew
/// there: whatever it has to remember from one place to the other is kept with the screen, as `contacts` is.
///
/// Going from one contact to another makes the history the other's; going back to the list, `back()`, closes the
/// history too.
private struct AdaptiveListDetailContactsSample: View {
    @State private var contacts = PantrixListDetailState()

    var body: some View {
        PantrixListDetailScaffold(
            state: contacts,
            listTitle: String(localized: "Contacts"),
            detailTitle: { DemoContact.of($0)?.name ?? "" },
            extraTitle: String(localized: "History"),
            tagKey: "contacts"
        ) { _ in
            ContactList(opened: contacts.selectedKey) { contacts.select($0) }
        } detail: { id, scaffold in
            if let contact = DemoContact.of(id) {
                ContactCard(contact: contact, onBack: scaffold.isSinglePane ? { contacts.back() } : nil) {
                    contacts.showExtra()
                }
            }
        } emptyDetail: { _ in
            PanePlaceholder(text: String(localized: "Pick a contact"), icon: .person, tagKey: "contacts")
        } extra: { id, scaffold in
            if let contact = DemoContact.of(id) {
                // In a sheet the title and the close button are the sheet's.
                ContactHistory(contact: contact, onClose: scaffold.isExtraInSheet ? nil : { contacts.hideExtra() })
            }
        }
        .frame(height: 460)
    }
}

/// The list's width is the reader's: `resizable: true` puts a handle between the panes. Drag it with a finger or a
/// pointer; with a keyboard and Full Keyboard Access come to the handle with Tab, and the arrow keys move it in steps
/// of 16 points, Home and End to its narrowest and widest. VoiceOver reads the handle as "List width" and can change
/// its value.
///
/// The width is kept in `files.listWidth`; the line in the detail writes it, and "Back to the default" returns it to
/// the style's with nil. The style here asks for a list of 280 points, and 200 at the least:
/// `PantrixListDetailScaffoldStyle(listWidth: 280, minListWidth: 200)`. The list can grow as wide as leaves the detail
/// 320 points.
///
/// The handle stands only in two panes: pick "Short" or "Wide".
private struct AdaptiveListDetailFilesSample: View {
    @State private var files = PantrixListDetailState(initialSelectedKey: DemoFolder.all[0].key)

    var body: some View {
        PantrixListDetailScaffold(
            state: files,
            resizable: true,
            style: PantrixListDetailScaffoldStyle(listWidth: 280, minListWidth: 200),
            tagKey: "files"
        ) { _ in
            FolderList(opened: files.selectedKey) { files.select($0) }
        } detail: { key, scaffold in
            if let folder = DemoFolder.of(key) {
                FolderContents(
                    folder: folder,
                    listWidth: files.listWidth,
                    onBack: scaffold.isSinglePane ? { files.back() } : nil
                ) {
                    files.listWidth = nil
                }
            }
        }
        .frame(height: 460)
    }
}

/// On a folding iPhone the list and the detail meet at the fold. Each pane writes the size and the class of the window
/// it reads; the line above it shows what it is told. A pane is a window of its own: in "Book" the window is
/// `expanded`, but each of the two 456-point panes reads `compact`.
///
/// Pick "Book": the 951-point window is wide enough for two panes anyway, but the list is not 360 points wide: it
/// reaches the fold. The gap is the strip of 20 points on each side of the fold; nothing falls on the fold. A narrower
/// screen held like a book takes two panes too. There is no handle: the fold places the panes.
///
/// Pick "Table": the fold lies across and does not divide panes side by side. The 669-point window is `medium`: one
/// pane.
private struct AdaptiveListDetailFoldSample: View {
    @State private var notes = PantrixListDetailState(initialSelectedKey: DemoNote.all[0].key)

    var body: some View {
        PantrixListDetailScaffold(state: notes, resizable: true, tagKey: "notes") { scaffold in
            VStack(alignment: .leading, spacing: 0) {
                PaneIsTold(scaffold: scaffold, tagKey: "notes_told_list")
                NoteList(opened: notes.selectedKey) { notes.select($0) }
            }
        } detail: { key, scaffold in
            VStack(alignment: .leading, spacing: 0) {
                PaneIsTold(scaffold: scaffold, tagKey: "notes_told_detail")
                if let note = DemoNote.of(key) {
                    NoteDetail(note: note, onBack: scaffold.isSinglePane ? { notes.back() } : nil)
                }
            }
        }
        .frame(height: 460)
    }
}

/// The messages in the list: who each is from and its subject. The one that is open is filled.
private struct MailList: View {
    let opened: String?
    let onOpen: (String) -> Void

    var body: some View {
        ListPane {
            ForEach(DemoMail.all, id: \.id) { mail in
                PantrixListItem(
                    mail.from,
                    supportingText: mail.subject,
                    selected: mail.id == opened,
                    divider: .full,
                    supportingMaxLines: 1,
                    tagKey: "mail_\(mail.id)"
                ) {
                    onOpen(mail.id)
                }
            }
        }
    }
}

/// The message that is open.
private struct MailDetail: View {
    @Environment(\.pantrixTheme) private var theme
    let mail: DemoMail
    let onBack: (() -> Void)?

    var body: some View {
        DetailPane(title: mail.subject, tagKey: "mail", onBack: onBack) {
            PantrixText(mail.from, style: theme.typography.footnote, color: theme.colors.textSecondary)
            PantrixText(mail.body, tagKey: "mail_body")
        }
    }
}

/// The sections of the settings. The chosen one is filled.
private struct SectionList: View {
    let chosen: String?
    let onChoose: (String) -> Void

    var body: some View {
        ListPane {
            ForEach(SettingsSection.all, id: \.key) { section in
                PantrixListItem(
                    section.title,
                    supportingText: String(localized: "\(section.options.count) settings"),
                    selected: section.key == chosen,
                    tagKey: "section_\(section.key)"
                ) {
                    onChoose(section.key)
                }
            }
        }
    }
}

/// A section's settings, a switch each. Their values are the screen's.
private struct SettingsPane: View {
    let section: SettingsSection
    @Binding var values: [String: Bool]
    let onBack: (() -> Void)?

    var body: some View {
        DetailPane(title: section.title, tagKey: "settings", onBack: onBack) {
            ForEach(Array(section.options.enumerated()), id: \.offset) { index, option in
                PantrixSwitchButton(
                    checked: isOn("\(section.key)_\(index)"),
                    label: option,
                    tagKey: "option_\(section.key)_\(index)"
                )
            }
        }
    }

    private func isOn(_ key: String) -> Binding<Bool> {
        Binding {
            values[key] ?? false
        } set: {
            values[key] = $0
        }
    }
}

/// The contacts: their initials, their names and what they do.
private struct ContactList: View {
    let opened: String?
    let onOpen: (String) -> Void

    var body: some View {
        ListPane {
            ForEach(DemoContact.all, id: \.id) { contact in
                PantrixListItem(
                    contact.name,
                    supportingText: contact.role,
                    selected: contact.id == opened,
                    tagKey: "contact_\(contact.id)"
                ) {
                    onOpen(contact.id)
                } leading: {
                    PantrixAvatar(accessibilityLabel: nil, initials: contact.initials)
                }
            }
        }
    }
}

/// A contact's card, with the button that opens their history.
private struct ContactCard: View {
    @Environment(\.pantrixTheme) private var theme
    let contact: DemoContact
    let onBack: (() -> Void)?
    let onHistory: () -> Void

    var body: some View {
        DetailPane(title: contact.name, tagKey: "contact", onBack: onBack) {
            PantrixAvatar(accessibilityLabel: nil, initials: contact.initials, size: 64)
            PantrixText(contact.role, color: theme.colors.textSecondary)
            PantrixText(contact.email)
            PantrixButton(String(localized: "History"), variant: .outline, tagKey: "history", action: onHistory) {
                PantrixIcon(.clock)
            }
        }
    }
}

/// What was last done with a contact. Beside the detail it stands in a pane with its title and a close button; in a
/// sheet both are the sheet's.
private struct ContactHistory: View {
    @Environment(\.pantrixTheme) private var theme
    let contact: DemoContact
    let onClose: (() -> Void)?

    var body: some View {
        if let onClose {
            PaneSurface {
                VStack(alignment: .leading, spacing: 0) {
                    PantrixTopBar(
                        String(localized: "History"),
                        tagKey: "history",
                        actions: {
                            PantrixIconButton(
                                .close,
                                accessibilityLabel: String(localized: "Close the history"),
                                tagKey: "history_close",
                                action: onClose
                            )
                        }
                    )
                    lines
                }
            }
        } else {
            lines
        }
    }

    private var lines: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                ForEach(Array(contact.history.enumerated()), id: \.offset) { index, line in
                    PantrixText(line, tagKey: "history_line_\(index)")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.spacing.lg)
        }
    }
}

/// The folders: their names and how many files each holds.
private struct FolderList: View {
    let opened: String?
    let onOpen: (String) -> Void

    var body: some View {
        ListPane {
            ForEach(DemoFolder.all, id: \.key) { folder in
                PantrixListItem(
                    folder.name,
                    supportingText: String(localized: "\(folder.files.count) files"),
                    selected: folder.key == opened,
                    tagKey: "folder_\(folder.key)"
                ) {
                    onOpen(folder.key)
                } leading: {
                    PantrixIcon(.folder)
                }
            }
        }
    }
}

/// A folder's files, under the list's width and the button that gives it back to the style.
private struct FolderContents: View {
    @Environment(\.pantrixTheme) private var theme
    let folder: DemoFolder
    let listWidth: CGFloat?
    let onBack: (() -> Void)?
    let onResetWidth: () -> Void

    private var written: String {
        guard let listWidth else { return String(localized: "List width: the style's") }
        return String(localized: "List width: \(Int(listWidth.rounded())) points")
    }

    var body: some View {
        DetailPane(title: folder.name, tagKey: "folder", onBack: onBack) {
            PantrixText(
                written,
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "list_width"
            )
            PantrixButton(
                String(localized: "Back to the default"),
                variant: .text,
                tagKey: "reset_width",
                action: onResetWidth
            )
            .disabled(listWidth == nil)
            ForEach(folder.files, id: \.self) { file in
                HStack(spacing: theme.spacing.sm) {
                    PantrixIcon(.file)
                    PantrixText(file)
                }
            }
        }
    }
}

/// What a pane is told: how many panes there is room for, and whether it is the only one.
private struct PaneIsTold: View {
    @Environment(\.pantrixTheme) private var theme
    let scaffold: PantrixListDetailScope
    let tagKey: String

    var body: some View {
        let answer = scaffold.isSinglePane ? String(localized: "yes") : String(localized: "no")
        PantrixText(
            "paneCount: \(scaffold.paneCount) · isSinglePane: \(answer)",
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: tagKey
        )
        .padding(theme.spacing.md)
    }
}

/// The notes, and under them the size of the pane they are in.
private struct NoteList: View {
    let opened: String?
    let onOpen: (String) -> Void

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(DemoNote.all, id: \.key) { note in
                    PantrixListItem(note.title, selected: note.key == opened, tagKey: "note_\(note.key)") {
                        onOpen(note.key)
                    }
                }
                Spacer(minLength: 0)
                PaneSize(name: String(localized: "List"), tagKey: "notes_list_size")
            }
        }
    }
}

/// The note that is open, and the size of the pane it is in.
private struct NoteDetail: View {
    let note: DemoNote
    let onBack: (() -> Void)?

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                PaneBar(title: note.title, tagKey: "note", onBack: onBack)
                Spacer(minLength: 0)
                PaneSize(name: String(localized: "Detail"), tagKey: "notes_detail_size")
            }
        }
    }
}

/// The size of the window a pane reads, and its class. A pane is a window of its own: they are the pane's.
private struct PaneSize: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    let name: String
    let tagKey: String

    var body: some View {
        let (width, height) = (Int(window.size.width.rounded()), Int(window.size.height.rounded()))
        let widthClass = "\(window.widthClass)"
        PantrixText(
            String(localized: "\(name): \(width) × \(height) points · \(widthClass)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: tagKey
        )
        .padding(theme.spacing.md)
    }
}

/// A pane of rows that scroll.
private struct ListPane<Rows: View>: View {
    @ViewBuilder let rows: Rows

    var body: some View {
        PaneSurface {
            ScrollView {
                VStack(spacing: 0) { rows }
            }
        }
    }
}

/// A pane of what is open: a bar with its title over what scrolls.
private struct DetailPane<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let tagKey: String
    let onBack: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                PaneBar(title: title, tagKey: tagKey, onBack: onBack)
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.md) { content }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(theme.spacing.lg)
                }
            }
        }
    }
}

/// A pane's bar, with a back button where there is a way back.
private struct PaneBar: View {
    let title: String
    let tagKey: String
    let onBack: (() -> Void)?

    var body: some View {
        if let onBack {
            PantrixTopBar(title, tagKey: tagKey) { PantrixBackButton(tagKey: "\(tagKey)_back", action: onBack) }
        } else {
            PantrixTopBar(title, tagKey: tagKey)
        }
    }
}

/// A pane's ground: a surface with a border, as large as the pane.
private struct PaneSurface<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

/// What stands in the detail's place while nothing is open: an icon and a line.
private struct PanePlaceholder: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    let icon: PantrixVector
    let tagKey: String

    var body: some View {
        PaneSurface {
            VStack(spacing: theme.spacing.sm) {
                PantrixIcon(icon, size: 40, tint: theme.colors.textSecondary)
                PantrixText(
                    text,
                    color: theme.colors.textSecondary,
                    textAlign: .center,
                    tagKey: "\(tagKey)_placeholder"
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// A message.
private struct DemoMail {
    let id: String
    let from: String
    let subject: String
    let body: String

    static func of(_ id: String) -> DemoMail? { all.first { $0.id == id } }

    static var all: [DemoMail] {
        [
            DemoMail(
                id: "1",
                from: "Elif Kaya",
                subject: String(localized: "Tomorrow's meeting"),
                body: String(localized: "I moved the meeting to 10. Could you share the slides a day before?")
            ),
            DemoMail(
                id: "2",
                from: "Can Demir",
                subject: String(localized: "Release notes"),
                body: String(localized: "I added the notes for release 1.4. Write if you see anything missing.")
            ),
            DemoMail(
                id: "3",
                from: "Ayşe Yılmaz",
                subject: String(localized: "Design review"),
                body: String(localized: "The drafts of the new settings screen are ready; shall we look on Thursday?")
            ),
            DemoMail(
                id: "4",
                from: "Mert Şahin",
                subject: String(localized: "Invoice"),
                body: String(localized: "The October invoice is attached. It can be paid until the 30th.")
            ),
            DemoMail(
                id: "5",
                from: "Zeynep Arslan",
                subject: String(localized: "Test results"),
                body: String(localized: "The nightly tests all passed; there is one warning on the tablet.")
            ),
            DemoMail(
                id: "6",
                from: "Deniz Aydın",
                subject: String(localized: "Lunch"),
                body: String(localized: "Shall the team eat out on Friday? Whoever has a place in mind, write.")
            ),
            DemoMail(
                id: "7",
                from: "Burak Çelik",
                subject: String(localized: "Accessibility"),
                body: String(localized: "I went through the whole flow with VoiceOver; two buttons have no name.")
            ),
            DemoMail(
                id: "8",
                from: "Selin Koç",
                subject: String(localized: "New joiner"),
                body: String(localized: "Someone joins the team on Monday; let's plan the first week.")
            )
        ]
    }
}

/// A section of the settings: its key, its title and the names of its settings.
private struct SettingsSection {
    let key: String
    let title: String
    let options: [String]

    static func of(_ key: String) -> SettingsSection? { all.first { $0.key == key } }

    static var all: [SettingsSection] {
        [
            SettingsSection(
                key: "general",
                title: String(localized: "General"),
                options: [
                    String(localized: "Show the last page on start"), String(localized: "Install updates by itself")
                ]
            ),
            SettingsSection(
                key: "notifications",
                title: String(localized: "Notifications"),
                options: [
                    String(localized: "New messages"), String(localized: "Calendar reminders"),
                    String(localized: "Sound alert")
                ]
            ),
            SettingsSection(
                key: "privacy",
                title: String(localized: "Privacy"),
                options: [String(localized: "Send usage data"), String(localized: "Share location")]
            ),
            SettingsSection(
                key: "display",
                title: String(localized: "Appearance"),
                options: [
                    String(localized: "Dark theme"), String(localized: "Less motion"), String(localized: "Large text")
                ]
            )
        ]
    }
}

/// A contact, and what was last done with them.
private struct DemoContact {
    let id: String
    let name: String
    let initials: String
    let role: String
    let email: String
    let history: [String]

    static func of(_ id: String) -> DemoContact? { all.first { $0.id == id } }

    static var all: [DemoContact] {
        [
            DemoContact(
                id: "elif",
                name: "Elif Kaya",
                initials: "EK",
                role: String(localized: "Product manager"),
                email: "elif@example.com",
                history: [
                    String(localized: "Yesterday: road map meeting"), String(localized: "Monday: release plan sent"),
                    String(localized: "Last week: user interview")
                ]
            ),
            DemoContact(
                id: "can",
                name: "Can Demir",
                initials: "CD",
                role: String(localized: "Developer"),
                email: "can@example.com",
                history: [String(localized: "Today: code review"), String(localized: "Yesterday: bug report closed")]
            ),
            DemoContact(
                id: "ayse",
                name: "Ayşe Yılmaz",
                initials: "AY",
                role: String(localized: "Designer"),
                email: "ayse@example.com",
                history: [
                    String(localized: "Today: draft of the settings screen"),
                    String(localized: "Tuesday: colour palette approved"),
                    String(localized: "Last month: design system")
                ]
            ),
            DemoContact(
                id: "mert",
                name: "Mert Şahin",
                initials: "MŞ",
                role: String(localized: "Accounting"),
                email: "mert@example.com",
                history: [
                    String(localized: "This month: the October invoice"),
                    String(localized: "Last month: budget report")
                ]
            )
        ]
    }
}

/// A folder and the names of its files.
private struct DemoFolder {
    let key: String
    let name: String
    let files: [String]

    static func of(_ key: String) -> DemoFolder? { all.first { $0.key == key } }

    static var all: [DemoFolder] {
        [
            DemoFolder(
                key: "0",
                name: String(localized: "Documents"),
                files: [
                    String(localized: "Contract.pdf"), String(localized: "Meeting notes.txt"),
                    String(localized: "Budget 2026.xlsx")
                ]
            ),
            DemoFolder(
                key: "1",
                name: String(localized: "Photos"),
                files: [
                    String(localized: "Holiday 01.jpg"), String(localized: "Holiday 02.jpg"),
                    String(localized: "Team photo.png"), "Logo.svg"
                ]
            ),
            DemoFolder(
                key: "2",
                name: String(localized: "Music"),
                files: [String(localized: "Playlist.m3u"), String(localized: "Podcast episode.mp3")]
            ),
            DemoFolder(
                key: "3",
                name: String(localized: "Downloads"),
                files: [String(localized: "Installer.dmg"), String(localized: "Report draft.docx")]
            )
        ]
    }
}

/// A note: its key and its title.
private struct DemoNote {
    let key: String
    let title: String

    static func of(_ key: String) -> DemoNote? { all.first { $0.key == key } }

    static var all: [DemoNote] {
        [
            DemoNote(key: "0", title: String(localized: "Shopping list")),
            DemoNote(key: "1", title: String(localized: "Book suggestions")),
            DemoNote(key: "2", title: String(localized: "Holiday plan")),
            DemoNote(key: "3", title: String(localized: "Meeting notes"))
        ]
    }
}
