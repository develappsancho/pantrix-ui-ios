import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A message about what the user is doing, beside the thing it is about: the form that was just sent, the row about to
/// be deleted, the field that needs a second look.
///
/// The alert stands in the content, is as wide as what holds it, and stays until the screen takes it away. What the app
/// has just done, said for a few seconds over the whole screen, is a snackbar.
///
/// - **Six tones.** `tone` chooses the alert's colour, its icon and how it is announced. The four semantic tones,
///   `.info`, `.success`, `.warning` and `.danger`, say how something went by more than a colour: a colour alone fails
///   whoever cannot see it. `.primary` and `.neutral` say nothing of that, and have no icon of their own.
/// - **Three variants.** `variant`: `.soft` is the tone's pale fill, `.outline` an edge with no fill, and `.accent` the
///   fill with a bar down its leading edge: on the left in a left-to-right layout, on the right in a right-to-left one.
/// - **A message with a link.** The message can be an `AttributedString` too: a link in it is underlined, in the
///   alert's text colour.
/// - **Title and icon.** `title` is a line above the message, in a heavier type. `icon` puts another icon in place of
///   the tone's own, and `showIcon: false` takes the icon away.
/// - **Action.** `action` puts one or two small buttons under the message, at its end. `actionPlacement: .end` takes
///   them beside the text, to the alert's end: in a wide window the alert stays as tall as its text.
/// - **Dismissal.** With `onDismiss` the alert has a close button. An alert does not go away by itself: it stays until
///   the caller stops showing it.
/// - **Screen reader.** VoiceOver says the title and the message together when the alert appears, and again when the
///   message changes: as something urgent for `.danger`. `announce: false` turns this off. Read by hand, the action and
///   the close button come after the text.
/// - **First line.** The icon and the close button stand on the text's first line, however large the type is set. An
///   alert with an icon and one without are as tall as each other.
/// - **Measures.** The corners are the theme's `.medium`, the padding is 12 points and the bar 4 points wide
///   (`PantrixAlertStyle`).
/// - **Text.** `textStyle` changes the type of the message, and of the title in its bold; the icon and the close button
///   stand on that type's first line.
/// - **Its own colours.** `PantrixAlertColors` gives the fill, the colour of the text and of what marks the tone, and
///   `border` the colour of an edge apart from the icon's; the tone still decides the icon and the way the alert is
///   announced.
/// - **Automation.** With `tagKey` the alert is `Alert_<tagKey>` and its close button `AlertClose_<tagKey>`. A
///   dismissal is reported with its tone and its variant, and never with its message.
enum AlertSamples: DemoSamples {
    static let api = [
        "PantrixAlert", "PantrixAlertTone", "PantrixAlertVariant", "PantrixAlertActionPlacement",
        "PantrixAlertStyle", "PantrixAlertColors"
    ]

    static let examples = [
        DemoExample("Message and title") { AlertPlainSample() },
        DemoExample("Six tones") { AlertTonesSample() },
        DemoExample("Three variants") { AlertVariantsSample() },
        DemoExample("Changing and removing the icon") { AlertIconsSample() },
        DemoExample("Action and dismissal") { AlertActionAndDismissSample() },
        DemoExample("The action at the end") { AlertActionAtTheEndSample() },
        DemoExample("Form error") { AlertFormErrorSample() },
        DemoExample("A message with a link") { AlertWithALinkSample() },
        DemoExample("In its own colours") { AlertOwnColorsSample() },
        DemoExample("In its own style") { AlertOwnStyleSample() }
    ]
}

/// The least it takes is the message alone: the tone is then `.info` and the variant `.soft`, and the icon comes from
/// the tone. The alert fills the width it is given.
///
/// `title` puts a line in a heavier type above the message: it says in a few words what the alert is about. VoiceOver
/// announces the title and the message together.
private struct AlertPlainSample: View {
    var body: some View {
        PantrixAlert(String(localized: "Your profile photo has been updated"), tagKey: "plain")
        PantrixAlert(
            String(localized: "We have sent a verification link to your new address"),
            title: String(localized: "Verify your email"),
            tagKey: "titled"
        )
    }
}

/// `tone` is one of the theme's colour roles; it chooses the alert's colour, its icon and how VoiceOver announces it,
/// all at once. `.danger` is the one tone announced as urgent: nothing that is said after it cuts it short.
///
/// `.primary` and `.neutral` do not say how something went, and have no icon. An alert in one of them is a note set
/// apart from the text around it: a feature to try, something to know that does not ask for the eye.
private struct AlertTonesSample: View {
    var body: some View {
        PantrixAlert(String(localized: "A new version is ready to install"), tagKey: "info")
        PantrixAlert(String(localized: "Your changes have been saved"), tone: .success, tagKey: "success")
        PantrixAlert(String(localized: "Your storage is almost full"), tone: .warning, tagKey: "warning")
        PantrixAlert(String(localized: "The message could not be sent"), tone: .danger, tagKey: "danger")
        PantrixAlert(String(localized: "Try the new editor"), tone: .primary, tagKey: "primary")
        PantrixAlert(String(localized: "Last opened: yesterday"), tone: .neutral, tagKey: "neutral")
    }
}

/// `variant` chooses how the alert is drawn: a pale fill, an edge alone, or the fill with a bar down its leading edge.
/// `.soft` is the default, and what a page wants. `.accent` tells alerts one under another apart at a glance.
///
/// `.outline` is for a card or a dialog: a pale fill would be lost on their own fill. The one here is inside a filled
/// card: it has no fill of its own, so the card's fill shows, and its text is written in the colour that reads on the
/// card. This alert's `announce` is false as well: a note that was there before the user came is not announced when it
/// appears.
private struct AlertVariantsSample: View {
    var body: some View {
        PantrixAlert(
            String(localized: "A pale fill: this is how it looks on a page"),
            title: ".soft",
            tagKey: "soft"
        )
        PantrixCard(variant: .filled) {
            // It was already here when the user came: VoiceOver gets to it in its own time.
            PantrixAlert(
                String(localized: "Archived records cannot be changed"),
                variant: .outline,
                title: String(localized: ".outline: read-only"),
                announce: false,
                tagKey: "outline"
            )
        }
        PantrixAlert(
            String(localized: "Alerts one under another are told apart at a glance"),
            tone: .success,
            variant: .accent,
            title: ".accent",
            tagKey: "accent"
        )
    }
}

/// `icon` is the mark before the text: the tone's own unless one is given. `showIcon: false` leaves it out. The
/// `.primary` and `.neutral` tones have no icon of their own; here each of them was given one. The icon is never read
/// out: the message says what it stands for.
///
/// An alert with an icon and one without are as tall as each other: the text's first line takes the room of an icon,
/// with one beside it or without.
private struct AlertIconsSample: View {
    var body: some View {
        PantrixAlert(String(localized: "An info note with its icon removed"), showIcon: false, tagKey: "no_icon")
        PantrixAlert(
            String(localized: "Added to your favourites"),
            tone: .primary,
            icon: .star,
            tagKey: "star_icon"
        )
        PantrixAlert(
            String(localized: "The meeting is at 10:00 tomorrow"),
            tone: .neutral,
            icon: .calendar,
            tagKey: "calendar_icon"
        )
    }
}

/// A warning with two actions and a close button. `action` puts the buttons under the message, at the trailing edge. A
/// text button's own colour is the brand's; `buttonColors(.text)`, taken from the tone's role, draws it in the tone's
/// colour, which reads on the tone's fill.
///
/// There is a close button because `onDismiss` is given. Press the cross or "Later": it is the screen's state that
/// takes the alert away, not the alert; the button that brings it back takes its place.
private struct AlertActionAndDismissSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var isShown = true

    var body: some View {
        // A text button's own colour is the brand's; on the alert's fill it is the tone's own colour that reads.
        let inTheTone = theme.colors.warning.buttonColors(.text)
        if isShown {
            PantrixAlert(
                String(localized: "New photos may not be backed up"),
                tone: .warning,
                variant: .accent,
                title: String(localized: "Your storage is almost full"),
                tagKey: "storage"
            ) {
                PantrixButton(
                    String(localized: "Later"),
                    variant: .text,
                    size: .small,
                    colors: inTheTone,
                    tagKey: "storage_later"
                ) {
                    isShown = false
                }
                PantrixButton(
                    String(localized: "Manage"),
                    variant: .text,
                    size: .small,
                    colors: inTheTone,
                    tagKey: "storage_manage"
                ) {
                    Task { await snackbars?.show(String(localized: "Storage opened"), tagKey: "storage") }
                }
            } onDismiss: {
                isShown = false
            }
        } else {
            PantrixButton(String(localized: "Show the warning again"), variant: .outline, tagKey: "storage_again") {
                isShown = true
            }
        }
    }
}

/// `actionPlacement: .end` puts the action not under the message but at the alert's end, beside the text; the button
/// stands in the middle of the alert's height, before the close button. The text breaks its lines in the room the
/// button leaves. An alert of a line or two in a wide window stays as tall as its text this way; in a narrow window the
/// action is better under it, so a screen chooses its place by the window.
private struct AlertActionAtTheEndSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixAlert(
            String(
                localized: """
                    The answer was cut short because it was long. You can ask for the rest in a question of its own.
                    """
            ),
            tone: .warning,
            title: String(localized: "The answer was cut"),
            actionPlacement: .end,
            tagKey: "cut"
        ) {
            PantrixButton(
                String(localized: "Ask for the rest"),
                variant: .outline,
                size: .small,
                colors: theme.colors.warning.buttonColors(.outline),
                tagKey: "cut_rest"
            ) {
                Task { await snackbars?.show(String(localized: "The rest was asked for"), tagKey: "cut") }
            }
        }
    }
}

/// A form that fails when it is sent. Press "Send": the error alert appears above the button at once. Because its tone
/// is `.danger`, VoiceOver says it straight away, breaking off what it is saying, and to its end. The cross takes it
/// away.
private struct AlertFormErrorSample: View {
    @State private var hasFailed = false

    var body: some View {
        if hasFailed {
            PantrixAlert(
                String(localized: "Check the address and try again in a few minutes"),
                tone: .danger,
                title: String(localized: "Sending failed"),
                tagKey: "form_error",
                onDismiss: { hasFailed = false }
            )
        }
        PantrixButton(String(localized: "Send"), tagKey: "form_send") { hasFailed = true }
    }
}

/// The message can be an `AttributedString` too: to set a word in bold, or to put a link in it. A link is a part of the
/// text that was given a `link`; the alert draws it in its text's colour, underlined.
///
/// What a press does is up to SwiftUI's `openURL`: the link's address is opened, unless the screen answers it itself,
/// as here.
private struct AlertWithALinkSample: View {
    @Environment(\.exampleLog) private var log

    private var message: AttributedString {
        var link = AttributedString(String(localized: "the new guide"))
        link.link = URL(string: "https://example.com/guide")
        return AttributedString(String(localized: "This page goes away in the next release. Read ")) + link
            + AttributedString(String(localized: " instead."))
    }

    var body: some View {
        PantrixAlert(message, tone: .warning, title: String(localized: "Old page"), tagKey: "with_link")
            .environment(
                \.openURL,
                OpenURLAction { _ in
                    log(String(localized: "New guide opened"))
                    return .handled
                }
            )
    }
}

/// An alert whose fill, text and marks are in colours the caller gives: in `PantrixAlertColors`, the fill
/// (`container`), the text (`content`) and what marks the tone (`accent`), which is the icon, the edge of `.outline`
/// and the bar of `.accent`. A colour that is left out stays the tone's. The tone still gives the alert its icon and
/// the way it is announced: only what it is painted in changes.
private struct AlertOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixAlert(
            String(localized: "The colours of its fill, its text and its marks were given by the caller"),
            variant: .accent,
            colors: PantrixAlertColors(container: own.container, content: own.onContainer, accent: own.color),
            tagKey: "own"
        )
        PantrixText(
            String(localized: "Colours are given with PantrixAlertColors; one that is left out stays the tone's."),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// `style` changes the alert's geometry: its corners, its padding, the room between its parts, and how thick the edge
/// of `.outline` and the bar of `.accent` are. Only the fields that are set change; the rest comes from the theme's
/// style.
///
/// The third is a note: its fill and its icon are the tone's, its edge a colour apart from them
/// (`PantrixAlertColors(border:)`), its padding one across and another up and down (`horizontalPadding`,
/// `verticalPadding`), and its text the theme's `label` (`textStyle`): the icon and the close button stand on that
/// text's first line, and its colour is still the alert's.
///
/// The fourth is an alert in a small type: `iconSize` brings the icon and the text's first line down to a step of the
/// icon scale, so that the icon does not stand large beside the small type.
private struct AlertOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixAlert(
            String(localized: "Square corners, a bar of 8 points"),
            tone: .success,
            variant: .accent,
            style: PantrixAlertStyle(shape: .fixed(.rectangle), accentWidth: 8),
            tagKey: "own_style_accent"
        )
        PantrixAlert(
            String(localized: "Padding of 20 points, an edge of 2"),
            tone: .warning,
            variant: .outline,
            style: PantrixAlertStyle(padding: 20, borderWidth: 2),
            tagKey: "own_style_outline"
        )
        PantrixAlert(
            String(
                localized: """
                    An edge in a colour apart from the fill and the icon; padding of 14 points across and 10 up and \
                    down; text the size of a label
                    """
            ),
            tone: .warning,
            style: PantrixAlertStyle(horizontalPadding: 14, verticalPadding: 10),
            colors: PantrixAlertColors(border: theme.colors.warning.color.opacity(0.45)),
            textStyle: theme.typography.label,
            tagKey: "own_style_note"
        )
        PantrixAlert(
            String(localized: "In a small type the icon is small too: the scale's middle step"),
            style: PantrixAlertStyle(iconSize: .medium),
            textStyle: theme.typography.footnote,
            tagKey: "own_style_small"
        )
    }
}
