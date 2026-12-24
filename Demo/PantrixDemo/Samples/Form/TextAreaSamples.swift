import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Text of several lines: a comment, a message, a note. While it is empty the box is its least lines tall; it grows a
/// line at a time as it is typed in, and at its most lines the text scrolls inside the box. Its label, box and
/// supporting text are `PantrixTextField`'s, and it takes that field's style and colours.
///
/// - **Two forms.** The one that takes a `text` binding keeps the text in its caller. The one that takes a `field`
///   takes its value, its error and its name from the form's field.
/// - **Lines.** `minLines` (3 by default) says how many lines the box is tall at the least, and `maxLines` (8 by
///   default) at the most. The same number for both gives the box a height that stays. With `maxLines: .max` the field
///   stays in the height it is given, `.frame(height:)`, and the text scrolls inside the box.
/// - **The return key is a new line.** It is one on the software keyboard and on an attached one. Sending is
///   `onSubmit`'s: `⌘↩` on an attached keyboard. The software keyboard has no such keys, so the screen gives a send
///   button as well.
/// - **A soft limit.** `maxLength` can be passed (`PantrixTextLimit.allow`, the default): past it the count says how
///   far past in words ("12 over the limit"), and the label, the border and the count turn to the `danger` role's
///   colour. A paste that does not fit is taken whole, and the user cuts it where they choose. A form is not submitted
///   with a bound field's text past the limit. `.block` turns an edit past the limit down whole, as a text field's
///   limit does.
/// - **The count and VoiceOver.** Up to the limit the count writes "120/500". VoiceOver is told it once the typing
///   stops, at the limit and past it: told at every key, it would talk over the keyboard's own echo of each letter.
/// - **Icons and the clear button.** `leadingIcon`, `trailingIcon` and `showClearButton` stand at the first line, not
///   in the middle of the box.
/// - **Putting the keyboard away.** On an iPhone the keyboard of a field of several lines has no key that puts it away.
///   `.clearFocusOnTap()` on the screen's root lets go of the focus on a tap outside the field, and the keyboard goes;
///   this catalogue does so too.
/// - **Style, colours and direction.** `style` (`PantrixTextFieldStyle`) and `colors` (`PantrixTextFieldColors`) are
///   the text field's. In a right-to-left layout the icon and the clear button change places.
enum TextAreaSamples: DemoSamples {
    static let api = ["PantrixTextArea", "PantrixTextLimit", "View.clearFocusOnTap"]

    static let examples = [
        DemoExample("A comment that grows") { TextAreaCommentSample() },
        DemoExample("A field given a height") { TextAreaFixedHeightSample() },
        DemoExample("A soft limit and the count") { TextAreaSoftLimitSample() },
        DemoExample("A limit that blocks") { TextAreaBlockedLimitSample() },
        DemoExample("Sending with ⌘↩") { TextAreaSubmitSample() },
        DemoExample("Bound to a form's field") { TextAreaFormSample() },
        DemoExample("Disabled and read-only") { TextAreaDisabledAndReadOnlySample() },
        DemoExample("Its own colours and style") { TextAreaOwnColorsAndStyleSample() },
        DemoExample("Right to left") { TextAreaRightToLeftSample() },
        DemoExample("A tap outside puts the keyboard away") { TextAreaTapOutsideSample() }
    ]
}

/// A comment field: three lines while it is empty, it grows a line at a time as it is typed in, and at eight lines the
/// text scrolls inside the box. A sentence starts with a capital: the keyboard opens that way.
///
/// `maxLength: 500` writes the count under the box. The line below reads the text as it is typed.
private struct TextAreaCommentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var comment = ""

    var body: some View {
        PantrixTextArea(
            text: $comment,
            label: String(localized: "Comment"),
            placeholder: String(localized: "What did you think of the product?"),
            supportingText: String(localized: "Your comment is public"),
            maxLength: 500,
            tagKey: "comment"
        )
        PantrixText(String(localized: "Lines: \(lines)"), color: theme.colors.textSecondary)
    }

    private var lines: Int {
        comment.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).count
    }
}

/// A height given to the field is the whole field's: `.frame(height: 200)`. With `maxLines: .max` its box has no most
/// lines of its own: it stays in what the label and the count leave of that height, and a text that does not fit
/// scrolls inside the box.
///
/// The second field is given no height, its lines say it: it starts at two, `minLines: 2`, and grows to ten,
/// `maxLines: 10`.
private struct TextAreaFixedHeightSample: View {
    @State private var instructions = DeliveryNote.text
    @State private var note = ""

    var body: some View {
        PantrixTextArea(
            text: $instructions,
            label: String(localized: "Delivery instructions"),
            showClearButton: true,
            maxLines: .max,
            maxLength: 400,
            tagKey: "instructions"
        )
        .frame(height: 200, alignment: .top)
        PantrixTextArea(
            text: $note,
            label: String(localized: "Extra note"),
            supportingText: String(localized: "Starts at two lines and grows to ten"),
            minLines: 2,
            maxLines: 10,
            tagKey: "extra_note"
        )
    }
}

/// A long note left for the courier: it runs past its box.
private enum DeliveryNote {
    static var text: String {
        String(
            localized: """
                Use the back door of the building; the bell on the front door does not work. The lift is serviced on \
                Fridays, take the stairs to the third floor. If I am out, leave the parcel with the porter, Mr Hasan. \
                Thank you!
                """
        )
    }
}

/// The limit is soft: the text may pass 140 characters. Past it the count says how far past in words ("6 over the
/// limit"), the label, the border and the count turn to the `danger` role's colour, and VoiceOver is told what is wrong
/// with the field, "Too long". Paste a long text: it is taken whole, and you can cut it where you choose.
///
/// With VoiceOver on, type past the limit and stop: the count is told once, after the typing stops.
private struct TextAreaSoftLimitSample: View {
    /// Close to its limit: a few words more and it is past it.
    @State private var post = String(
        localized: """
            The new version is out! A dark theme, faster search and an offline mode are here. Tell us what you think; \
            your comments guide us.
            """
    )

    var body: some View {
        PantrixTextArea(
            text: $post,
            label: String(localized: "Post"),
            supportingText: String(localized: "140 characters at the most"),
            minLines: 2,
            maxLength: 140,
            // The default: the text may pass the limit.
            overLimit: .allow,
            tagKey: "post"
        )
    }
}

/// `overLimit: .block` turns down an edit past the limit whole: typing stops at the limit, and a paste that does not
/// fit is not put in at all.
///
/// Such an edit is never written into the binding either: the screen's state holds only what the field took.
private struct TextAreaBlockedLimitSample: View {
    @State private var reason = ""

    var body: some View {
        PantrixTextArea(
            text: $reason,
            label: String(localized: "Reason for the return"),
            placeholder: String(localized: "In a few words"),
            minLines: 2,
            maxLines: 4,
            maxLength: 80,
            overLimit: .block,
            tagKey: "return_reason"
        )
    }
}

/// `onSubmit` is called by `⌘↩` on an attached keyboard; the return key alone starts a new line. The software keyboard
/// has no such keys, so a "Send" button stands under the field as well. Type a message and press `⌘↩` or "Send": the
/// app's snackbar says the message was sent, and the field is emptied.
///
/// `⌘↩` is reported as an event (`submit`); what was typed never is.
private struct TextAreaSubmitSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var message = ""

    var body: some View {
        PantrixTextArea(
            text: $message,
            label: String(localized: "Message"),
            placeholder: String(localized: "Send with ⌘↩"),
            minLines: 2,
            maxLines: 6,
            tagKey: "message",
            onSubmit: send
        )
        PantrixButton(String(localized: "Send"), tagKey: "send_message", action: send)
    }

    private func send() {
        guard !message.allSatisfy(\.isWhitespace) else { return }
        message = ""
        Task { await snackbars?.show(String(localized: "Message sent"), tagKey: "message_sent") }
    }
}

/// The `PantrixTextArea` that takes a `field` takes its value, its error and its name from the form's field: no
/// `tagKey` is given, the field's `id` is the automation key (`TextArea_<id>`). With `form` given, `⌘↩` submits the
/// form as the "Save" button does.
///
/// The limit is soft, but the form is not submitted with a text past it: the field is in error with "Too long", the
/// count says how far past, and the focus goes to the field. Leave the field empty, or go past 160 characters, and
/// press "Save".
private struct TextAreaFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixTextArea(
            field: form.field("bio", "", .notBlank(String(localized: "Tell us about yourself in a few sentences"))),
            form: form,
            label: String(localized: "About me"),
            supportingText: String(localized: "Shown on your profile"),
            maxLength: 160
        )
        PantrixButton(String(localized: "Save"), form: form, tagKey: "save_bio") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Profile saved"), tagKey: "bio_saved")
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the field in the theme's disabled colours: it takes no focus, cannot be
/// typed into, and VoiceOver says that it is dimmed.
///
/// `readOnly: true` only stops changes: the field keeps its colours, its text scrolls, and a long press copies it. No
/// keyboard opens for it.
private struct TextAreaDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixTextArea(
            text: .constant(String(localized: "Your order has shipped; no note can be added.")),
            label: String(localized: "Shipping note"),
            minLines: 2,
            tagKey: "shipping_note"
        )
        .disabled(true)
        PantrixTextArea(
            text: .constant(ReturnPolicy.text),
            readOnly: true,
            label: String(localized: "Return policy"),
            maxLines: 4,
            tagKey: "return_policy"
        )
    }
}

/// The long text of the field that is only read: it scrolls.
private enum ReturnPolicy {
    static var text: String {
        String(
            localized: """
                You can return the product within 14 days of the day you received it. It must be unused, with its \
                labels still on and in its original packaging. We pay for the return shipping. Your money goes back to \
                the card you paid with within 3 working days of the product reaching our warehouse.
                """
        )
    }
}

/// `colors` and `style` are the text field's: `PantrixTextFieldColors` and `PantrixTextFieldStyle`. The colours that
/// are given are used, and the rest stay the theme's roles. The first field's border with the focus, its caret and the
/// cross of its clear button are the app's own purple.
///
/// The second field's style draws the box rounder with `.large` and gives it more padding.
private struct TextAreaOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var note = DeliveryNote.text
    @State private var description = ""

    var body: some View {
        let own = theme.ownColor.color
        PantrixTextArea(
            text: $note,
            label: String(localized: "Note"),
            showClearButton: true,
            maxLines: 4,
            colors: PantrixTextFieldColors(focusedBorder: own, icon: own, cursor: own),
            tagKey: "own_colors"
        )
        PantrixTextArea(
            text: $description,
            label: String(localized: "Description"),
            style: PantrixTextFieldStyle(shape: .large, horizontalPadding: 20, verticalPadding: 16),
            tagKey: "own_style"
        )
    }
}

/// In a right-to-left layout the label, the text and the icon start at the right, and the clear button and the count
/// stand at the left: that is where a line ends.
private struct TextAreaRightToLeftSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var note = "يرجى ترك الطرد عند البواب إذا لم أكن في المنزل. شكراً لكم!"

    var body: some View {
        PantrixTextArea(
            text: $note,
            label: "ملاحظة",
            showClearButton: true,
            maxLines: 3,
            maxLength: 200,
            tagKey: "arabic_note",
            leadingIcon: { PantrixIcon(.person, size: theme.iconSize(.large)) }
        )
        .environment(\.layoutDirection, .rightToLeft)
    }
}

/// On an iPhone the keyboard of a field of several lines has no key that puts it away. `.clearFocusOnTap()` lets go of
/// the focus when an empty part of this column is tapped, and the keyboard goes. A tap on the field or on a button is
/// theirs: the caret moves, the button does its work. A scroll is no tap.
///
/// The app's root does the same: in this catalogue a tap on any empty part of the page puts the keyboard away.
private struct TextAreaTapOutsideSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var feedback = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixTextArea(
                text: $feedback,
                label: String(localized: "Feedback"),
                minLines: 2,
                tagKey: "feedback"
            )
            PantrixText(
                String(localized: "Tap here to put the keyboard away"),
                color: theme.colors.textSecondary
            )
        }
        .clearFocusOnTap()
    }
}
