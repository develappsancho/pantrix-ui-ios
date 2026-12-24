import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A window that stops the app to ask a person for a decision, or to give news that must not go unseen. It stands in
/// the middle of the app's window, over a scrim, and is modal: nothing behind it takes a press, and VoiceOver stays
/// inside it.
///
/// `pantrixDialog` is a modifier of the view the dialog is opened from. The dialog is shown while its `visible` binding
/// is true. A press on the scrim, Escape and VoiceOver's escape gesture set the binding to false; a button in `actions`
/// does only what its own action does, and one that ends the dialog sets `visible` to false there.
///
/// - **Title, message, actions.** `title` is a short question or statement, and `message` the explanation under it.
///   `actions` are buttons at the dialog's end; they go on to another line when they do not fit side by side.
/// - **The safe choice first.** "Cancel" is written before "Delete": VoiceOver reads the actions in the order they are
///   written in.
/// - **Icon.** `icon` stands above the title and centres it. It is decorative: VoiceOver does not read it.
/// - **Its own content.** `content` puts a form field or a list of choices under the message. The focus does not move
///   to a field by itself as the dialog opens: no keyboard comes up unasked.
/// - **Width.** A dialog of a title, a message and actions is as wide as its widest part, between the style's two
///   widths: a short question is narrow, and a long message wraps at the widest. A dialog that holds content is as wide
///   as it may be.
/// - **A long body.** In a short window only the message and the content scroll; the title and the actions stay where
///   they are.
/// - **A dialog that cannot be dismissed.** With `dismissible: false` the scrim and Escape do nothing; the actions are
///   the only way out.
/// - **It stays in the tree as it closes.** A dialog that is closed draws nothing: the view that carries it stays in
///   the tree with `visible` at false, and the dialog leaves with the theme's motion. If that view is taken out of the
///   tree while the dialog is open, the dialog is gone at once, without the motion.
/// - **Colour and style.** `colors` (`PantrixDialogColors`) changes the fill, the title, the message, the icon and the
///   scrim; `style` (`PantrixDialogStyle`) the corners, the widths, the margin to the window, the shadow and the icon's
///   size. The library's own dialog has large corners and no shadow.
/// - **VoiceOver.** VoiceOver moves into the dialog as it opens; the title is its name and the heading of what it
///   holds. In a dialog that can be dismissed the scrim is a single "Close" button, read after the content.
enum DialogSamples: DemoSamples {
    static let api = ["View.pantrixDialog", "PantrixDialogStyle", "PantrixDialogColors"]

    static let examples = [
        DemoExample("Confirmation") { DialogConfirmSample() },
        DemoExample("With an icon") { DialogWithIconSample() },
        DemoExample("Form") { DialogWithFormSample() },
        DemoExample("A required choice") { DialogRequiredChoiceSample() },
        DemoExample("Long content") { DialogLongBodySample() },
        DemoExample("A short question, a long message") { DialogWidthSample() },
        DemoExample("Its own colours") { DialogOwnColorsSample() },
        DemoExample("Its own style") { DialogOwnStyleSample() },
        DemoExample("In a part in another theme") { DialogInTheOtherThemeSample() },
        DemoExample("A dialog that stays in the tree as it closes") { DialogLeavingSample() }
    ]
}

/// The confirmation of something that cannot be undone: a title, a message and two actions. A press on the scrim,
/// Escape and VoiceOver's escape gesture close the dialog by writing false into its binding, which `onDismiss` hears
/// here; an action closes it with its own `isOpen = false`. The card's "Last event" line says which of them happened
/// last.
///
/// The safe choice comes first: "Cancel" is written before the `.destructive` "Delete", and VoiceOver reads it before
/// the other.
private struct DialogConfirmSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Delete file…"), variant: .outline, tagKey: "open_delete") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen.onDismiss { log(String(localized: "Delete dialog closed")) },
                title: String(localized: "Delete this file?"),
                message: String(localized: "Report.pdf will be removed from every device. This cannot be undone."),
                tagKey: "delete_file"
            ) {
                PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel_delete") {
                    isOpen = false
                    log(String(localized: "Deletion cancelled"))
                }
                PantrixButton(String(localized: "Delete"), variant: .destructive, tagKey: "confirm_delete") {
                    isOpen = false
                    log(String(localized: "File deleted"))
                }
            }
    }
}

extension Binding<Bool> {
    /// The same binding, which also runs something as the library closes what it shows: by a press on the scrim, Escape
    /// or VoiceOver's escape gesture.
    fileprivate func onDismiss(_ action: @escaping () -> Void) -> Binding<Bool> {
        Binding {
            wrappedValue
        } set: { isShown in
            wrappedValue = isShown
            if !isShown { action() }
        }
    }
}

/// `icon` stands above the title, and the title is centred. The icon is decorative: the title carries the meaning, and
/// VoiceOver does not read the icon.
///
/// A notice with a single action: news important enough to interrupt. A press on the scrim and Escape close it too.
private struct DialogWithIconSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "End session"), variant: .outline, tagKey: "open_session") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen.onDismiss { log(String(localized: "Session dialog closed")) },
                title: String(localized: "Session expired"),
                message: String(
                    localized: """
                        You were signed out for your security. Sign in again to carry on where you left off.
                        """
                ),
                icon: .info,
                tagKey: "session"
            ) {
                PantrixButton(String(localized: "Sign in again"), tagKey: "sign_in_again") {
                    isOpen = false
                    log(String(localized: "Signed in again"))
                }
            }
    }
}

/// `content` puts the caller's content under the message: here a field that takes the file's new name. A dialog that
/// holds content is as wide as it may be, even with a short title: the field fills that room. "Save" is disabled while
/// the name is empty.
///
/// The focus does not move to the field as the dialog opens: the keyboard does not come up by itself. Once the field is
/// pressed the keyboard comes up, and the dialog stands in the middle of the room that is left.
private struct DialogWithFormSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var name = ""

    var body: some View {
        PantrixButton(String(localized: "Rename…"), variant: .outline, tagKey: "open_rename") {
            name = String(localized: "Report")
            isOpen = true
        }
        .pantrixDialog(
            visible: $isOpen.onDismiss { log(String(localized: "Renaming closed")) },
            title: String(localized: "Rename file"),
            tagKey: "rename_file"
        ) {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel_rename") {
                isOpen = false
                log(String(localized: "Renaming cancelled"))
            }
            PantrixButton(String(localized: "Save"), tagKey: "confirm_rename") {
                isOpen = false
                log(String(localized: "New name: \(name)"))
            }
            .disabled(name.allSatisfy(\.isWhitespace))
        } content: {
            PantrixTextField(text: $name, label: String(localized: "File name"), tagKey: "file_name")
        }
    }
}

/// `dismissible: false`: the scrim and Escape do nothing, and nothing but the actions sets `visible` to false.
/// VoiceOver is not offered the scrim's "Close" button either.
///
/// The person has to choose one of the actions, so there is an action for every way out: someone who does not accept
/// the terms presses "Sign out". Use it only where a choice has to be made.
private struct DialogRequiredChoiceSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Show terms"), variant: .outline, tagKey: "open_terms") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen,
                title: String(localized: "Terms updated"),
                message: String(localized: "To continue, you need to accept the new terms of use."),
                dismissible: false,
                tagKey: "terms"
            ) {
                PantrixButton(String(localized: "Sign out"), variant: .text, tagKey: "decline_terms") {
                    isOpen = false
                    log(String(localized: "Terms declined"))
                }
                PantrixButton(String(localized: "Accept"), tagKey: "accept_terms") {
                    isOpen = false
                    log(String(localized: "Terms accepted"))
                }
            }
    }
}

/// A body that does not fit the window: release notes of forty lines. Only the body scrolls; the title and the action
/// stay where they are, in view. The message scrolls with the content too.
private struct DialogLongBodySample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Release notes"), variant: .outline, tagKey: "open_notes") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen.onDismiss { log(String(localized: "Release notes closed")) },
                title: String(localized: "Release notes"),
                message: String(localized: "The changes in this release."),
                tagKey: "release_notes"
            ) {
                PantrixButton(String(localized: "OK"), tagKey: "close_notes") {
                    isOpen = false
                    log(String(localized: "Release notes read"))
                }
            } content: {
                ForEach(0..<40, id: \.self) { index in
                    let note = ReleaseNote.allCases[index % ReleaseNote.allCases.count]
                    PantrixText("\(theme.strings.number(index + 1)). \(note.text)", tagKey: "note_\(index)")
                }
            }
    }
}

/// The notes of a release, which the example tells ten times over: more lines than fit the window.
private enum ReleaseNote: CaseIterable {
    case moving, sharing, search, offline

    var text: String {
        switch self {
        case .moving: String(localized: "Files can now be dragged into folders.")
        case .sharing: String(localized: "Shared folders now show who changed what.")
        case .search: String(localized: "Search now finds text inside files too.")
        case .offline: String(localized: "Changes made offline sync when the connection is back.")
        }
    }
}

/// A dialog of a title, a message and actions is as wide as its widest part, between the style's two widths. A short
/// question is at its narrowest (`PantrixDialogStyle.minWidth`); a long message wraps at the widest (`maxWidth`), or at
/// the width a narrow window leaves it.
///
/// Open the two in turn: the difference shows best in a wide window. The first is also the dialog with the least to
/// write: a title and actions.
private struct DialogWidthSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isAsking = false
    @State private var isTelling = false

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "A short question"), variant: .outline, tagKey: "open_sign_out") {
                isAsking = true
            }
            PantrixButton(String(localized: "A long message"), variant: .outline, tagKey: "open_sync_paused") {
                isTelling = true
            }
        }
        .pantrixDialog(visible: $isAsking, title: String(localized: "Sign out?"), tagKey: "sign_out") {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "stay") { isAsking = false }
            PantrixButton(String(localized: "Sign out"), tagKey: "sign_out") { isAsking = false }
        }
        .pantrixDialog(
            visible: $isTelling,
            title: String(localized: "Sync paused"),
            message: String(
                localized: """
                    File sync was paused because the device switched to mobile data. Once it connects to Wi-Fi it \
                    picks up where it left off; if you would rather not wait, you can turn on sync over mobile data in \
                    settings.
                    """
            ),
            tagKey: "sync_paused"
        ) {
            PantrixButton(String(localized: "OK"), tagKey: "sync_paused_ok") { isTelling = false }
        }
    }
}

/// The colours given with `colors` change, and one that is not given stays the theme's: here the fill, the title, the
/// message and the icon are in the app's own purple, and the scrim is the theme's.
///
/// This purple is in none of the theme's roles, so the colour that reads on it, for the title and the message, is the
/// caller's to give too. Had the fill been one of the theme's role colours, the title, the message and the icon would
/// have taken the colour paired with that role by themselves.
private struct DialogOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let own = theme.ownColor
        PantrixButton(String(localized: "Upgrade plan"), variant: .outline, tagKey: "open_upgrade") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen.onDismiss { log(String(localized: "Upgrade dialog closed")) },
                title: String(localized: "Upgrade to Pro"),
                message: String(localized: "Unlimited projects, shared folders and priority support."),
                icon: .star,
                colors: PantrixDialogColors(
                    container: own.container,
                    title: own.onContainer,
                    message: own.onContainer,
                    icon: own.color
                ),
                tagKey: "upgrade"
            ) {
                PantrixButton(String(localized: "Not now"), variant: .text, tagKey: "later") {
                    isOpen = false
                    log(String(localized: "Upgrade postponed"))
                }
                PantrixButton(String(localized: "Upgrade"), tagKey: "upgrade") {
                    isOpen = false
                    log(String(localized: "Plan upgraded"))
                }
            }
    }
}

/// `style` changes the geometry of this dialog alone: the corners have the theme's smallest rounding (`.extraSmall`),
/// the widest width is 360 points and the icon 40 points. The fields that are not given, the narrowest width and the
/// margin to the window among them, come from the theme's style.
private struct DialogOwnStyleSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Share folder…"), variant: .outline, tagKey: "open_share_folder") {
            isOpen = true
        }
        .pantrixDialog(
            visible: $isOpen,
            title: String(localized: "Share the folder?"),
            message: String(localized: "Anyone with the link can see the files in the Reports folder."),
            icon: .folder,
            style: PantrixDialogStyle(shape: .extraSmall, maxWidth: 360, iconSize: .fixed(40)),
            tagKey: "share_folder"
        ) {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel_share_folder") {
                isOpen = false
            }
            PantrixButton(String(localized: "Share"), tagKey: "confirm_share_folder") { isOpen = false }
        }
    }
}

/// A part in the opposite colours to the page, and a dialog opened from inside it. The part is a second theme
/// (`PantrixTheme(darkTheme:)`); the view that carries the dialog is inside that theme, so the dialog is in its
/// colours: a dark dialog opens on a light page, and a light one on a dark page.
private struct DialogInTheOtherThemeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixTheme(darkTheme: !theme.isDark) {
            PantrixSurface {
                PantrixButton(String(localized: "Open from this part"), tagKey: "open_in_part") { isOpen = true }
                    .padding(theme.spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .pantrixDialog(
                visible: $isOpen.onDismiss { log(String(localized: "The part's dialog closed")) },
                title: String(localized: "Save changes?"),
                message: String(localized: "If you don't save, what you did in this part will be lost."),
                tagKey: "save_changes"
            ) {
                PantrixButton(String(localized: "Don't save"), variant: .text, tagKey: "discard") {
                    isOpen = false
                    log(String(localized: "Changes discarded"))
                }
                PantrixButton(String(localized: "Save"), tagKey: "save") {
                    isOpen = false
                    log(String(localized: "Changes saved"))
                }
            }
        }
    }
}

/// A dialog that is closed draws nothing; so the view that carries it stays in the tree, `visible` alone changes, and
/// the dialog leaves with the theme's motion as it closes. The first dialog is like this: its button carries it.
///
/// The second is carried by a view inside an `if`: when the dialog closes, that view leaves the tree, and the dialog is
/// gone at once, without the motion. The exit motion is all that is lost. Close the two in turn and watch them leave;
/// where the system asks for less motion both are gone at once.
private struct DialogLeavingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isKeptOpen = false
    @State private var isRemovedOpen = false

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Stays in the tree"), variant: .outline, tagKey: "open_kept") {
                isKeptOpen = true
            }
            .pantrixDialog(
                visible: $isKeptOpen,
                title: String(localized: "Leaves with motion"),
                message: String(
                    localized: """
                        Its button is in the tree while the dialog is closed too: once visible is false, the dialog \
                        leaves with the theme's motion.
                        """
                ),
                tagKey: "kept"
            ) {
                PantrixButton(String(localized: "Close"), tagKey: "close_kept") { isKeptOpen = false }
            }
            PantrixButton(String(localized: "Taken out of the tree"), variant: .outline, tagKey: "open_removed") {
                isRemovedOpen = true
            }
            .background { if isRemovedOpen { removed } }
        }
    }

    /// The view that carries the second dialog, which is in the tree only while the dialog is open.
    private var removed: some View {
        Color.clear.pantrixDialog(
            visible: $isRemovedOpen,
            title: String(localized: "Gone at once"),
            message: String(
                localized: "The view that carries it leaves the tree when it closes: the exit motion does not play."
            ),
            tagKey: "removed"
        ) {
            PantrixButton(String(localized: "Close"), tagKey: "close_removed") { isRemovedOpen = false }
        }
    }
}
