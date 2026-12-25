# Overlays

Dialogs, sheets, menus, popovers, tooltips, snackbars, the command palette and a modal of the app's own: which one a task
takes, and what they share. The pages `dialog`, `modal`, `sheet`, `menu`, `popover`, `tooltip`, `snackbar`,
`command-palette`, `building-blocks` and `adaptive-fold-overlays` have every example.

Contents: Which one · What they share · Each one · Snackbars · An overlay of the app's own · Mistakes

## Which one

| Task | Use |
| :--- | :--- |
| Ask for a decision, or give news that must not go unseen | `.pantrixDialog` |
| A short task of the current screen: sorting, a field or two, the details of what was pressed | `.pantrixSheet` |
| The actions of one element: a "more" button, a row's actions; one choice of a few that takes effect at once | `PantrixMenu` with `PantrixMenuItem`s |
| More about one element than it can show: a status, a few controls | `PantrixPopover` |
| The name of a control that shows only an icon | `PantrixTooltip` |
| News of what the app has just done, with one action at the most: "Conversation archived", "Undo" | `PantrixSnackbarState`'s `show` |
| Every command of the app, found by its name and run from the keyboard | `.pantrixCommandPalette` |
| A layer none of these draws: a search with filters of its own, a picture shown large, an editor that fills a phone | `.pantrixModal` |
| One choice of a list in a form | `PantrixSelect` ([forms.md](forms.md)) |
| A third pane of a list and its detail, comments beside a document | A pane, not an overlay ([layout.md](layout.md)) |

**Two forms.** What covers the window is a modifier of the view it is opened from: `.pantrixDialog`, `.pantrixSheet`,
`.pantrixModal`, `.pantrixCommandPalette`. What stands beside something is a view round its anchor: `PantrixMenu`,
`PantrixPopover` and `PantrixTooltip`.

## What they share

- **A binding shows it,** `visible: $isOpen`. A press on the scrim or outside, Escape, VoiceOver's escape gesture and a
  drag set it to false. A button inside does only what its `action` does: one that ends the overlay sets the binding
  itself. A menu's row is the exception and closes its menu.
- **It stays in the view.** A closed overlay draws nothing, and leaves with the theme's motion. With an `if` round it, or
  on a row that is taken off the list, it goes at once.
- **It is drawn while it leaves.** What it reads must still be there then: set the Boolean to false and leave the item it
  is about as it was until the next one is opened.
- **Modal or not.** A dialog, a sheet, the palette and a modal have a scrim, and nothing behind them takes a press. A
  menu, a popover and a tooltip have none; the first press outside a menu or a popover only closes it.
- **The keyboard.** A field that is typed in under an overlay gives its keyboard up and has it back afterwards. No field
  in an overlay takes the focus by itself, but for the palette's.
- **The environment goes along.** What an overlay holds has the theme, the scope of the tags and the app's own
  environment of the view it was opened from. `\.pantrixWindow` in it is the whole window, also where it was opened in a
  pane.
- **A way out only by its own controls** is `dismissible: false`; a modal has `dismissOnScrimClick` and `dismissOnBack`.
- **On a fold** every overlay keeps to one half, with nothing said ([layout.md](layout.md)).
- **Its `tagKey`** makes `Dialog_<key>`, `Sheet_<key>` with `SheetClose_<key>`, `Menu_<key>.MenuItem_<row>`, `Popover_<key>`,
  `Tooltip_<key>`, `Modal_<key>`, `CommandPalette_<key>.Command_<command>` and `Snackbar_<key>` with
  `SnackbarAction_<key>` and `SnackbarClose_<key>`.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct DraftList: View {
    let drafts: [Draft]
    let onDelete: (Draft) -> Void
    @State private var isAsking = false
    /// The draft that is asked about. It stays after the dialog has closed: the dialog is drawn while it leaves.
    @State private var asked: Draft?

    var body: some View {
        PantrixLazyPageScaffold(String(localized: "Drafts"), tagKey: "drafts") {
            ForEach(drafts) { draft in
                PantrixListItem(draft.title, tagKey: "draft_\(draft.id)") {
                    asked = draft
                    isAsking = true
                }
            }
        }
        // On the page and not on a row: the row goes with the draft.
        .pantrixDialog(
            visible: $isAsking,
            title: String(localized: "Delete “\(asked?.title ?? "")”?"),
            message: String(localized: "It cannot be brought back."),
            tagKey: "delete_draft"
        ) {
            // The safe choice first: VoiceOver reads the buttons in this order.
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel") { isAsking = false }
            PantrixButton(String(localized: "Delete"), variant: .destructive, tagKey: "confirm_delete") {
                isAsking = false
                if let asked { onDelete(asked) }
            }
        }
    }
}
```

## Each one

- **Dialog.** `title`, a short question; `message`; `actions`, buttons at its end; `icon` above the title; `content: { … }`
  for a field or a choice under the message. In a short window the message and the content scroll, and the title and
  the actions stay.
- **Sheet.** It holds a column from edge to edge and scrolls it: what is in it brings its own horizontal padding.

  | `edge` | Where it stands |
  | :--- | :--- |
  | `.bottom`, the default | Along the bottom, as tall as what it holds. A drag down closes it |
  | `.end` | A side sheet as tall as the window, 400 points wide, with a close button |
  | `.start` | The same from the start edge: an app's menu in a narrow window |
  | `.adaptive` | From the bottom and as tall as the window in a narrow one, at the end in a wider one |

  `halfOpen: true` opens a tall sheet to the middle of the window first; `fullScreen: true` makes it as tall as the window
  under the status bar. A `List` or a `LazyVStack` in a `ScrollView` takes `scrollContent: false`.
- **Menu.** The anchor is the button that opens it. A row's `action` runs after the menu was closed. `destructive`,
  `selected` (a check at its end), `supportingText`, `shortcut` and `.disabled(true)` say what a row is, and a
  `PantrixDivider` parts groups. `closes: false` keeps the menu open. In a narrow window the rows come in a sheet:
  `presentation: .popover` keeps the panel. A `shortcut` is only written: `.onShortcut` binds it.
- **Popover.** `title`, and `content: { … }`, 320 points wide at the most unless its style says otherwise. It is a popover
  in every window unless given `presentation: .adaptive`. Side by side, a filter bar's popovers take
  `passesPresses: true`: one press closes one and opens the next.
- **Tooltip.** `PantrixTooltip(name) { PantrixIconButton(…, accessibilityLabel: name, …) }` comes up under a resting
  pointer and after a long press, and is hidden from VoiceOver. It says the words the control already says, and nothing
  new.
- **Command palette.** `PantrixCommand(key:label:group:icon:shortcut:keywords:)` in one list for the palette and for the
  keyboard: `.commandShortcuts(commands, onRun: run)` on the app's root binds them. `onRun` closes the palette itself.
  `query: $query` with `searching:` and commands that are `alwaysListed` show what a server found. `presentation:
  .adaptive` fills a phone's window.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct FileBar: View {
    let name: String
    let onRename: (String) -> Void
    let onDelete: () -> Void
    @Environment(\.pantrixTheme) private var theme
    @State private var isMenuOpen = false
    @State private var isRenaming = false
    @State private var newName = ""

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixText(name).frame(maxWidth: .infinity, alignment: .leading)
            PantrixMenu(visible: $isMenuOpen, alignment: .end, tagKey: "file") {
                PantrixIconButton(
                    .moreHorizontal,
                    accessibilityLabel: String(localized: "Actions for \(name)"),
                    tagKey: "file_actions"
                ) {
                    isMenuOpen = true
                }
            } content: {
                PantrixMenuItem(String(localized: "Rename…"), tagKey: "rename") {
                    newName = name
                    isRenaming = true
                }
                PantrixDivider()
                PantrixMenuItem(String(localized: "Delete"), icon: .delete, destructive: true, tagKey: "delete") {
                    onDelete()
                }
            }
        }
        .pantrixSheet(visible: $isRenaming, title: String(localized: "Rename the file"), tagKey: "rename") {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                PantrixTextField(text: $newName, label: String(localized: "Name"), tagKey: "new_name")
                PantrixButton(String(localized: "Save"), fullWidth: true, tagKey: "save_name") {
                    isRenaming = false
                    onRename(newName)
                }
                .disabled(newName.isEmpty)
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }
}
```

## Snackbars

A snackbar is asked for, not drawn. `PantrixSnackbarState` is the queue, held once by the app's frame:
`PantrixScaffold(snackbars: snackbars)` shows it and gives it to every screen inside as `\.pantrixSnackbars`. An app with
no scaffold puts a `PantrixSnackbarHost(snackbars)` last in a `ZStack` over its screens.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct ArchiveButton: View {
    let onArchive: () -> Void
    let onUndo: () -> Void
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixButton(String(localized: "Archive"), tagKey: "archive") {
            onArchive()
            Task {
                let result = await snackbars?.show(
                    String(localized: "Conversation archived"),
                    actionLabel: String(localized: "Undo"),
                    tagKey: "archived"
                )
                if result == .actionPerformed { onUndo() }
            }
        }
    }
}
```

- **`show` waits.** It returns once the snackbar has left, and says how: `.actionPerformed` or `.dismissed`. Do the work
  before it, and only what follows the answer after it.
- **One at a time,** in the order they were asked for. Without an action one leaves after four seconds (`duration: .short`;
  `.long` is ten); with an action it stays until it is acted on or closed, and has a close button.
- **Tones.** `tone: .success`, `.info`, `.warning`, `.danger`, `.primary`, or `.neutral`, the default: the colour, the icon
  and how it is announced. Only `.danger` interrupts VoiceOver.
- **Its place** is the top, in the middle of the safe area. `PantrixSnackbarStyle(placement: .bottomCenter)`, given to the
  theme, puts it at the foot; `.bottomStart` and `.bottomEnd` are the corners.
- **Its task holds it.** Asked for in `.task`, it goes when the view goes, as it does when the task is cancelled. A
  button's `Task { … }` outlives the screen.
- **An overlay covers it.** What a sheet has done is told once the sheet has closed.

## An overlay of the app's own

`.pantrixModal` has the scrim, Escape, the keyboard, VoiceOver, the motion and the fold. The content is the app's, with
no fill, shape or width given to it:

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct SiteSearch: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isSearching = false

    var body: some View {
        PantrixIconButton(.search, accessibilityLabel: String(localized: "Search"), tagKey: "open_search") {
            isSearching = true
        }
        .pantrixModal(
            visible: $isSearching,
            position: .top,
            paneTitle: String(localized: "Search"),
            tagKey: "search"
        ) {
            PantrixSurface(shape: theme.shapes.lg, elevation: theme.elevation.xl) {
                SearchPanel { isSearching = false }
            }
            .frame(maxWidth: 640)
        }
    }
}
```

- `position: .top` keeps a search's field where it is while the list under it grows. `paneTitle` is what VoiceOver says.
- **A page on a phone** is `margin: EdgeInsets()`, content that fills itself and `scrimColor: theme.colors.background`.
- **A layer the app shows itself,** a `fullScreenCover` for one, puts its content in `PantrixModalLayer { … }`: what is
  under it then draws no focus ring and reads `\.isUnderPantrixModal`. Closing it by Escape is the app's work.
- **A hint that comes up by itself** says so with `.pantrixTransient(isShown) { isShown = false }`: a window shows one such
  thing at a time, and Escape puts it away.
- **Its place at a fold** a layer of the app's own takes from `\.pantrixOverlayWindow`: its `window`, its `folds` and
  `openedFrom()`.

SwiftUI's own `.sheet` and `.alert` go on working beside these, and a Pantrix overlay opened in a `.sheet` stands over it.
They do not take the theme's look or its tags.

## Mistakes

- `if isOpen { … }` round a menu or a popover, or an overlay's modifier put on inside an `if`: it neither comes nor goes
  with its motion.
- An action that forgets the binding: a dialog's button that deletes and leaves the dialog open.
- A dialog or a sheet on each row of a list. One on the page, with the row it is about in the state, is enough for all of
  them. A row's menu does stand on the row.
- A press on a menu's row that closes the menu itself, or waits for it: the menu is closed when `action` runs.
- A dialog for news that asks nothing, "Saved". That is a snackbar.
- A snackbar for an error in a form. The field says it, with its `error` ([forms.md](forms.md)).
- A `PantrixTooltip` with more than the control's name in it: a finger finds it by a long press alone, and VoiceOver does
  not say it. That is a `PantrixPopover`.
