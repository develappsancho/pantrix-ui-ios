import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Text of several lines in a filled box: a comment, a message, a note. The label is inside the box: it rests in the
/// first line's place while the field is empty and without the focus, and rises above the text when the field takes the
/// focus or holds text. While it is empty the box is its least lines tall; it grows a line at a time as it is typed in,
/// and at its most lines the text scrolls inside the box. Its box and supporting text are `PantrixFilledTextField`'s,
/// and it takes that field's style and colours.
///
/// - **Two forms.** The one that takes a `text` binding keeps the text in its caller. The one that takes a `field`
///   takes its value, its error and its name from the form's field.
/// - **Lines.** `minLines` (3 by default) says how many lines the box is tall at the least, and `maxLines` (8 by
///   default) at the most. The same number for both gives the box a height that stays. With `maxLines: .max` the field
///   stays in the height it is given, `.frame(height:)`, and the text scrolls inside the box.
/// - **The return key is a new line.** It is one on the software keyboard and on an attached one. Sending is
///   `onSubmit`'s: `⌘↩` on an attached keyboard.
/// - **A soft limit.** `maxLength` can be passed (`PantrixTextLimit.allow`, the default): past it the count says how
///   far past in words ("12 over the limit"), and the outline, the supporting text and the count turn to the `danger`
///   role's colour. A form is not submitted with a bound field's text past the limit. `.block` turns an edit past the
///   limit down whole. VoiceOver is told the count once the typing stops, at the limit and past it.
/// - **Icons and the clear button.** `leadingIcon`, `trailingIcon` and `showClearButton` stand at the first line.
/// - **Style, colours and direction.** `style` (`PantrixFilledTextFieldStyle`) and `colors`
///   (`PantrixFilledTextFieldColors`) are the filled text field's. In a right-to-left layout the icon and the clear
///   button change places.
enum FilledTextAreaSamples: DemoSamples {
    static let api = ["PantrixFilledTextArea", "PantrixTextLimit"]

    static let examples = [
        DemoExample("A comment that grows") { FilledTextAreaCommentSample() },
        DemoExample("A field given a height") { FilledTextAreaFixedHeightSample() },
        DemoExample("A soft limit and the count") { FilledTextAreaSoftLimitSample() },
        DemoExample("A limit that blocks") { FilledTextAreaBlockedLimitSample() },
        DemoExample("Sending with ⌘↩") { FilledTextAreaSubmitSample() },
        DemoExample("Bound to a form's field") { FilledTextAreaFormSample() },
        DemoExample("Disabled and read-only") { FilledTextAreaDisabledAndReadOnlySample() },
        DemoExample("Its own colours and style") { FilledTextAreaOwnColorsAndStyleSample() },
        DemoExample("Right to left") { FilledTextAreaRightToLeftSample() }
    ]
}

/// A comment field: three lines while it is empty, with its label resting in the first line's place; a press on the
/// field raises the label above the text, and the placeholder shows. As it is typed in the box grows a line at a time,
/// and at eight lines the text scrolls inside the box. A sentence starts with a capital: the keyboard opens that way.
///
/// `maxLength: 500` writes the count under the box. The line below reads the text as it is typed.
private struct FilledTextAreaCommentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var comment = ""

    var body: some View {
        PantrixFilledTextArea(
            text: $comment,
            label: String(localized: "Comment"),
            placeholder: String(localized: "What did you think of the product?"),
            supportingText: String(localized: "Your comment is public"),
            maxLength: 500,
            tagKey: "filled_comment"
        )
        PantrixText(String(localized: "Lines: \(lines)"), color: theme.colors.textSecondary)
    }

    private var lines: Int {
        comment.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).count
    }
}

/// A height given to the field is the whole field's: `.frame(height: 200)`. With `maxLines: .max` its box has no most
/// lines of its own: it stays in what the count leaves of that height, and a text that does not fit scrolls inside the
/// box.
///
/// The second field is given no height, its lines say it: it starts at two, `minLines: 2`, and grows to ten,
/// `maxLines: 10`.
private struct FilledTextAreaFixedHeightSample: View {
    @State private var instructions = DeliveryNote.text
    @State private var note = ""

    var body: some View {
        PantrixFilledTextArea(
            text: $instructions,
            label: String(localized: "Delivery instructions"),
            showClearButton: true,
            maxLines: .max,
            maxLength: 400,
            tagKey: "filled_instructions"
        )
        .frame(height: 200, alignment: .top)
        PantrixFilledTextArea(
            text: $note,
            label: String(localized: "Extra note"),
            supportingText: String(localized: "Starts at two lines and grows to ten"),
            minLines: 2,
            maxLines: 10,
            tagKey: "filled_extra_note"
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
/// limit"), the outline, the supporting text and the count turn to the `danger` role's colour, and VoiceOver is told
/// what is wrong with the field, "Too long". Paste a long text: it is taken whole, and you can cut it where you choose.
///
/// With VoiceOver on, type past the limit and stop: the count is told once, after the typing stops.
private struct FilledTextAreaSoftLimitSample: View {
    /// Close to its limit: a few words more and it is past it.
    @State private var post = String(
        localized: """
            The new version is out! A dark theme, faster search and an offline mode are here. Tell us what you think; \
            your comments guide us.
            """
    )

    var body: some View {
        PantrixFilledTextArea(
            text: $post,
            label: String(localized: "Post"),
            supportingText: String(localized: "140 characters at the most"),
            minLines: 2,
            maxLength: 140,
            // The default: the text may pass the limit.
            overLimit: .allow,
            tagKey: "filled_post"
        )
    }
}

/// `overLimit: .block` turns down an edit past the limit whole: typing stops at the limit, and a paste that does not
/// fit is not put in at all.
///
/// Such an edit is never written into the binding either: the screen's state holds only what the field took.
private struct FilledTextAreaBlockedLimitSample: View {
    @State private var reason = ""

    var body: some View {
        PantrixFilledTextArea(
            text: $reason,
            label: String(localized: "Reason for the return"),
            placeholder: String(localized: "In a few words"),
            minLines: 2,
            maxLines: 4,
            maxLength: 80,
            overLimit: .block,
            tagKey: "filled_return_reason"
        )
    }
}

/// `onSubmit` is called by `⌘↩` on an attached keyboard; the return key alone starts a new line. The software keyboard
/// has no such keys, so a "Send" button stands under the field as well. Type a message and press `⌘↩` or "Send": the
/// app's snackbar says the message was sent, and the field is emptied.
///
/// `⌘↩` is reported as an event (`submit`); what was typed never is.
private struct FilledTextAreaSubmitSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var message = ""

    var body: some View {
        PantrixFilledTextArea(
            text: $message,
            label: String(localized: "Message"),
            placeholder: String(localized: "Send with ⌘↩"),
            minLines: 2,
            maxLines: 6,
            tagKey: "filled_message",
            onSubmit: send
        )
        PantrixButton(String(localized: "Send"), tagKey: "filled_send_message", action: send)
    }

    private func send() {
        guard !message.allSatisfy(\.isWhitespace) else { return }
        message = ""
        Task { await snackbars?.show(String(localized: "Message sent"), tagKey: "filled_message_sent") }
    }
}

/// The `PantrixFilledTextArea` that takes a `field` takes its value, its error and its name from the form's field: no
/// `tagKey` is given, the field's `id` is the automation key (`FilledTextArea_<id>`). With `form` given, `⌘↩` submits
/// the form as the "Save" button does.
///
/// The limit is soft, but the form is not submitted with a text past it: the field is in error with "Too long", the
/// count says how far past, and the focus goes to the field. Leave the field empty, or go past 160 characters, and
/// press "Save".
private struct FilledTextAreaFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixFilledTextArea(
            field: form.field(
                "filled_bio",
                "",
                .notBlank(String(localized: "Tell us about yourself in a few sentences"))
            ),
            form: form,
            label: String(localized: "About me"),
            supportingText: String(localized: "Shown on your profile"),
            maxLength: 160
        )
        PantrixButton(String(localized: "Save"), form: form, tagKey: "filled_save_bio") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Profile saved"), tagKey: "filled_bio_saved")
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the field in the theme's disabled colours: it takes no focus, cannot be
/// typed into, and VoiceOver says that it is dimmed.
///
/// `readOnly: true` only stops changes: the field keeps its colours, its text scrolls, and a long press copies it. No
/// keyboard opens for it.
private struct FilledTextAreaDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixFilledTextArea(
            text: .constant(String(localized: "Your order has shipped; no note can be added.")),
            label: String(localized: "Shipping note"),
            minLines: 2,
            tagKey: "filled_shipping_note"
        )
        .disabled(true)
        PantrixFilledTextArea(
            text: .constant(ReturnPolicy.text),
            readOnly: true,
            label: String(localized: "Return policy"),
            maxLines: 4,
            tagKey: "filled_return_policy"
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

/// `colors` and `style` are the filled text field's: `PantrixFilledTextFieldColors` and `PantrixFilledTextFieldStyle`.
/// The colours that are given are used, and the rest stay the theme's roles. The first field's outline with the focus,
/// its caret and the cross of its clear button are the app's own purple.
///
/// The second field's style draws the box rounder with `.extraLarge` and gives it more padding.
private struct FilledTextAreaOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var note = DeliveryNote.text
    @State private var description = ""

    var body: some View {
        let own = theme.ownColor.color
        PantrixFilledTextArea(
            text: $note,
            label: String(localized: "Note"),
            showClearButton: true,
            maxLines: 4,
            colors: PantrixFilledTextFieldColors(focusedOutline: own, icon: own, cursor: own),
            tagKey: "filled_own_colors"
        )
        PantrixFilledTextArea(
            text: $description,
            label: String(localized: "Description"),
            style: PantrixFilledTextFieldStyle(shape: .extraLarge, horizontalPadding: 20, verticalPadding: 16),
            tagKey: "filled_own_style"
        )
    }
}

/// In a right-to-left layout the label, the text and the icon start at the right, and the clear button and the count
/// stand at the left: that is where a line ends.
private struct FilledTextAreaRightToLeftSample: View {
    @State private var note = "يرجى ترك الطرد عند البواب إذا لم أكن في المنزل. شكراً لكم!"

    var body: some View {
        PantrixFilledTextArea(
            text: $note,
            label: "ملاحظة",
            showClearButton: true,
            maxLines: 3,
            maxLength: 200,
            tagKey: "filled_arabic_note",
            leadingIcon: { PantrixIcon(.person) }
        )
        .environment(\.layoutDirection, .rightToLeft)
    }
}
