import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text field whose label is inside its box. The label rests in the text's place while the field is empty and without
/// the focus; it moves up to its own line above the text when the field takes the focus or something is typed. The box
/// is filled and has no outline at rest; it is outlined in the `primary` colour with the focus, and in the `danger`
/// colour in error.
///
/// Underneath it is `PantrixTextField`'s text field, with another decoration around it: the two take `text` or a form's
/// `field`, and the same keyboard, transformations, limit and icons. What stands round the box of the other is not
/// here: `prefix`, `suffix`, `optional` and `required`.
///
/// - **The label inside the box.** At rest `label` is in the text's place and in the text's size; with the focus, or
///   while there is a text, it shrinks and moves up to its own line. In a field with no label the text stands in the
///   middle of the box.
/// - **Placeholder.** `placeholder` shows while the label is out of its place: while the field is empty and has the
///   focus. In a field with no label it shows whenever the field is empty.
/// - **Fill and outline.** At rest the box is filled and has no outline, unless the colours give one. With the focus
///   and in error the fill turns to the surface's colour and the box is outlined; it takes an outline under a pointer
///   too. A disabled field has no fill.
/// - **Supporting text and error.** `supportingText` is written under the box. `error` turns the outline, the
///   supporting text and the caret to the `danger` role, and VoiceOver reads the message with the field's name; the
///   label keeps its own colour.
/// - **Several lines.** With `singleLine: false` the box is as tall as its `minLines`, grows to its `maxLines`, and
///   from there scrolls its text inside it.
/// - **Icons, clear button, count.** `leadingIcon` stands before the label and the text, and `trailingIcon` after them.
///   `showClearButton` shows the button that empties the field; `maxLength` limits the length and writes the count.
/// - **Keyboard and transformations.** `inputTransformation` and `outputTransformation` are the same as the text
///   field's, and so are SwiftUI's own modifiers for the keyboard: `keyboardType`, `textContentType`, `submitLabel` and
///   `onSubmit`.
/// - **Two initializers.** The one that takes `text` writes what is typed into a binding to a `String`. The one that
///   takes a `field` gets its value, its error and its name from its field in the form.
/// - **Style and colours.** `style` (`PantrixFilledTextFieldStyle`) changes the box's shape and dimensions, and
///   `colors` (`PantrixFilledTextFieldColors`) its colours: only the fields that are given. A disabled field has no
///   fill and is in the theme's disabled text colour whatever is given.
/// - **Text size.** What is typed, the resting label and the placeholder are set in the style's `textRole`: the theme's
///   `body`, 16 points, unless another is given. Dynamic Type makes it larger, and the box grows with it.
/// - **Automation.** With `tagKey` the field is named `FilledTextField_<tagKey>`, and its clear button
///   `FilledTextFieldClear_<tagKey>`. The field reports that it took the focus and that it was cleared, and never its
///   text.
enum FilledTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixFilledTextField", "PantrixFilledTextFieldStyle", "PantrixFilledTextFieldColors", "PantrixFormState",
        "PantrixFormState.field", "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { FilledTextFieldPlainSample() },
        DemoExample("Label and placeholder") { FilledTextFieldLabelAndPlaceholderSample() },
        DemoExample("Supporting text and error") { FilledTextFieldSupportingTextAndErrorSample() },
        DemoExample("Icon, clear button and return key") { FilledTextFieldSearchSample() },
        DemoExample("Input and output transformations") { FilledTextFieldTransformationsSample() },
        DemoExample("A money transfer form") { FilledTextFieldTransferFormSample() },
        DemoExample("A field of a fixed height") { FilledTextFieldFixedHeightSample() },
        DemoExample("Disabled and read-only") { FilledTextFieldDisabledAndReadOnlySample() },
        DemoExample("Its own colours") { FilledTextFieldOwnColorsSample() },
        DemoExample("Its own style") { FilledTextFieldOwnStyleSample() }
    ]
}

/// The least it takes: a binding to a `String` and a label. The label is inside the box: it rests in the text's place
/// while the field is empty and without the focus. Press the field: the label moves up to its own line above the text
/// and makes room for the text. If the focus leaves the field while it is empty, the label goes back to its place.
///
/// What is typed is written to `city`: the line below shows it as it is typed.
private struct FilledTextFieldPlainSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var city = ""

    var body: some View {
        PantrixFilledTextField(text: $city, label: String(localized: "City"), tagKey: "city")
        PantrixText(
            city.isEmpty ? String(localized: "No city typed yet") : String(localized: "Typed: \(city)"),
            color: theme.colors.textSecondary
        )
    }
}

/// The first field is empty: the label rests in the text's place and the placeholder is not shown. Press the field: the
/// label moves up, and the placeholder appears where the label was. A placeholder is not a label; it gives an example
/// of what to type.
///
/// The second field holds a text, so its label is always up. The third has no label: the text stands in the middle of
/// the box, the placeholder shows whenever the field is empty, and `accessibilityLabel` tells VoiceOver the field's
/// name.
private struct FilledTextFieldLabelAndPlaceholderSample: View {
    @State private var website = ""
    @State private var district = "Kadıköy"
    @State private var neighbourhood = ""

    var body: some View {
        PantrixFilledTextField(
            text: $website,
            label: String(localized: "Website"),
            placeholder: String(localized: "https://example.com"),
            tagKey: "website"
        )
        .keyboardType(.URL)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        PantrixFilledTextField(text: $district, label: String(localized: "District"), tagKey: "district")
        PantrixFilledTextField(
            text: $neighbourhood,
            placeholder: String(localized: "Search neighbourhoods"),
            accessibilityLabel: String(localized: "Search neighbourhoods"),
            tagKey: "neighbourhood"
        )
    }
}

/// `supportingText` stands under the box. `error: true` outlines the box in the `danger` colour; the supporting text
/// and the caret turn to that colour too, and VoiceOver reads the message with the field's name. The label keeps its
/// own colour: the outline and the message are what show the error. The fill turns to the surface's colour, as it does
/// with the focus.
///
/// The field starts in error. Delete the space: the outline loses the error's colour and the supporting text takes the
/// place of the error message.
private struct FilledTextFieldSupportingTextAndErrorSample: View {
    @State private var username = "ayşe yılmaz"

    var body: some View {
        let hasSpace = username.contains(" ")
        PantrixFilledTextField(
            text: $username,
            label: String(localized: "Username"),
            supportingText: hasSpace
                ? String(localized: "A username cannot contain spaces")
                : String(localized: "Appears in your profile's address"),
            error: hasSpace,
            showClearButton: true,
            tagKey: "username"
        )
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
    }
}

/// `leadingIcon` stands before the label and the text. A slot does not size what is put in it; the icon takes the size
/// in the filled field's style: `theme.style(PantrixFilledTextFieldStyle.self).iconSize`. While the field is not empty,
/// `showClearButton` shows the button that empties it and leaves the caret in the field.
///
/// `submitLabel(.search)` makes the keyboard's return key "Search"; `onSubmit` runs when that key is pressed. Type
/// something and press it: the app's snackbar says what was searched for.
private struct FilledTextFieldSearchSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var branch = ""

    var body: some View {
        PantrixFilledTextField(
            text: $branch,
            label: String(localized: "Search branches"),
            showClearButton: true,
            tagKey: "branch"
        ) {
            PantrixIcon(.search, size: theme.style(PantrixFilledTextFieldStyle.self).iconSize.map(theme.iconSize))
        }
        .submitLabel(.search)
        .onSubmit { Task { await snackbars?.show(String(localized: "Branch searched for: \(branch)")) } }
    }
}

/// `inputTransformation` leaves out whatever is not a digit; `maxLength: 4` applies to what it lets through.
/// `outputTransformation` draws a slash between the month and the year: the slash is not part of the text.
///
/// Type "1228": the box shows "12/28", while `expiry`, which the line below reads, is four digits.
private struct FilledTextFieldTransformationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var expiry = ""

    var body: some View {
        PantrixFilledTextField(
            text: $expiry,
            label: String(localized: "Expiry date"),
            placeholder: String(localized: "MM/YY"),
            maxLength: 4,
            showCharacterCount: false,
            inputTransformation: .digitsOnly,
            outputTransformation: .monthSlashYear,
            tagKey: "expiry"
        )
        .numberKeyboard()
        .textContentType(.creditCardExpiration)
        PantrixText(String(localized: "Text held: \"\(expiry)\""), color: theme.colors.textSecondary)
    }
}

extension PantrixInputTransformation {
    /// Leaves out whatever is not a digit.
    fileprivate static let digitsOnly = PantrixInputTransformation { $0.filter(\.isNumber) }
}

extension PantrixOutputTransformation {
    /// Puts a slash between the month and the year. The slash is only drawn and is not in the text.
    fileprivate static let monthSlashYear = PantrixOutputTransformation { digits in
        digits.count > 2 ? "\(digits.prefix(2))/\(digits.dropFirst(2))" : digits
    }
}

/// A money transfer form, with the two initializers together. The first two fields are bound to the form: each takes
/// its value, its error and its name from its field in the form; if the focus leaves one while it is empty, the rule's
/// message shows under the box and the box is outlined in the error colour. The amount and the note are the screen's
/// own `text`. The amount takes digits alone, seven at most; its count is hidden with `showCharacterCount: false`.
///
/// The note is three lines tall: a text that does not fit scrolls inside the box. It is read when the form is sent: the
/// snackbar says it.
///
/// In the first three fields the keyboard's return key says "Next", and `onSubmit` moves the focus to the next field
/// with a `@FocusState`. Leave the fields empty and press "Send": the form is not sent, and the first field in error
/// takes the focus.
private struct FilledTextFieldTransferFormSample: View {
    /// The fields the return key goes on to.
    private enum Stop: Hashable { case iban, amount, note }

    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()
    @State private var amount = ""
    @State private var note = ""
    @FocusState private var focus: Stop?

    var body: some View {
        PantrixFilledTextField(
            field: form.field("recipient", "", .notBlank(String(localized: "Enter the recipient's name"))),
            label: String(localized: "Recipient's full name")
        )
        .textInputAutocapitalization(.words)
        .submitLabel(.next)
        .onSubmit { focus = .iban }
        PantrixFilledTextField(
            field: form.field("iban", "", .notBlank(String(localized: "Enter the IBAN"))),
            label: "IBAN",
            placeholder: "TR00 0000 0000 0000 0000 0000 00",
            showClearButton: true
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        .submitLabel(.next)
        .onSubmit { focus = .amount }
        .focused($focus, equals: .iban)
        PantrixFilledTextField(
            text: $amount,
            label: String(localized: "Amount"),
            placeholder: "0",
            supportingText: String(localized: "Digits only"),
            maxLength: 7,
            showCharacterCount: false,
            inputTransformation: .digitsOnly,
            tagKey: "amount",
            trailingIcon: { PantrixText("TL") }
        )
        .numberKeyboard(withReturnKey: true)
        .submitLabel(.next)
        .onSubmit { focus = .note }
        .focused($focus, equals: .amount)
        PantrixFilledTextField(
            text: $note,
            label: String(localized: "Note"),
            placeholder: String(localized: "Rent, dues, debt…"),
            maxLength: 140,
            singleLine: false,
            minLines: 3,
            maxLines: 3,
            tagKey: "transfer_note"
        )
        .focused($focus, equals: .note)
        PantrixButton(String(localized: "Send"), form: form, tagKey: "send_transfer") { send() }
    }

    private func send() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            let isBlank = note.allSatisfy(\.isWhitespace)
            await snackbars?.show(
                isBlank ? String(localized: "Money sent") : String(localized: "Money sent: \(note)"),
                tagKey: "transfer_sent"
            )
        }
    }
}

/// With `minLines` and `maxLines` the same, the box keeps its height whatever is in it: here four lines. The label
/// stays inside the box, above the text; a text that does not fit scrolls under it.
private struct FilledTextFieldFixedHeightSample: View {
    @State private var complaint = String(
        localized: """
            The same payment was taken from my card twice.
            The first was on the third of the month, the second on the fourth.
            Both are for the same amount and from the same merchant.
            I have both receipts.
            I would like one of them refunded.
            """
    )

    var body: some View {
        PantrixFilledTextField(
            text: $complaint,
            label: String(localized: "Your complaint"),
            supportingText: String(localized: "The field's height is fixed: the text scrolls inside the box"),
            singleLine: false,
            minLines: 4,
            maxLines: 4,
            tagKey: "complaint"
        )
    }
}

/// `.disabled(true)`, SwiftUI's own, takes the field's fill away: a disabled field is drawn in the theme's disabled
/// text colour on the ground it stands on, takes no focus, and VoiceOver hears that it is disabled. This is so whatever
/// `colors` gives: a disabled field looks the same everywhere in an app.
///
/// With `readOnly: true` the field keeps its fill and its colours, and its text can still be copied: hold the IBAN to
/// copy it. It just cannot be changed.
private struct FilledTextFieldDisabledAndReadOnlySample: View {
    @State private var account = String(localized: "TL current account - 1042")
    @State private var iban = "TR33 0006 1005 1978 6457 8413 26"

    var body: some View {
        PantrixFilledTextField(
            text: $account,
            label: String(localized: "Sending account"),
            supportingText: String(localized: "Cannot be changed in this transaction"),
            tagKey: "account"
        )
        .disabled(true)
        PantrixFilledTextField(
            text: $iban,
            readOnly: true,
            label: String(localized: "Your IBAN"),
            supportingText: String(localized: "Read-only: it can be copied"),
            tagKey: "own_iban"
        )
    }
}

/// The colours given with `colors` are used, and the ones left out stay the theme's roles. The first field takes its
/// colours from the theme's `info` role. At rest the fill is the role's soft tone; the label and the text are in the
/// colour that reads on that tone, and so is the clear button's cross. With the focus and under a pointer the outline
/// is the role's own colour. The fill with the focus, the placeholder, the supporting text and the error colour are not
/// given: they stay as the theme has them.
///
/// The second field does the same with the app's own purple: a colour that is in none of the theme's roles. Press the
/// field: the outline and the caret are purple, and with the focus the fill turns to the theme's surface colour.
private struct FilledTextFieldOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var reference = ""
    @State private var campaign = ""

    var body: some View {
        let info = theme.colors.info
        let own = theme.ownColor
        PantrixFilledTextField(
            text: $reference,
            label: String(localized: "Referral code"),
            placeholder: "PX-0000",
            supportingText: String(localized: "The code of the person who invited you, if any"),
            showClearButton: true,
            colors: PantrixFilledTextFieldColors(
                container: info.container,
                hoveredOutline: info.color,
                focusedOutline: info.color,
                text: info.onContainer,
                label: info.onContainer,
                icon: info.onContainer,
                cursor: info.color
            ),
            tagKey: "reference"
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        PantrixFilledTextField(
            text: $campaign,
            label: String(localized: "Promo code"),
            colors: PantrixFilledTextFieldColors(
                container: own.container,
                hoveredOutline: own.color,
                focusedOutline: own.color,
                text: own.onContainer,
                label: own.onContainer,
                cursor: own.color
            ),
            tagKey: "own_colors"
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
    }
}

/// `style` is this field's own style: only what it sets changes, and the rest comes from the theme's style.
///
/// The first field's box is fully round: `PantrixFilledTextFieldStyle(shape: .full)`. The second has small corners and,
/// with `borderWidth: 2`, a thick outline. The outline shows with the focus, in error and under a pointer; at rest the
/// box has none.
///
/// The third looks the same empty as it does with a text. `keepsLabelRaised` keeps the label small at the box's top,
/// with the placeholder under it, `textWeight` sets what is typed in semibold, and `outline` of
/// `PantrixFilledTextFieldColors` gives the box an outline at rest too.
private struct FilledTextFieldOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var round = ""
    @State private var outlined = ""
    @State private var mail = ""

    var body: some View {
        PantrixFilledTextField(
            text: $round,
            label: String(localized: "Fully round box"),
            style: PantrixFilledTextFieldStyle(shape: .full),
            tagKey: "pill"
        )
        PantrixFilledTextField(
            text: $outlined,
            label: String(localized: "Small corners, thick outline"),
            style: PantrixFilledTextFieldStyle(shape: .small, borderWidth: 2),
            tagKey: "small_corners"
        )
        PantrixFilledTextField(
            text: $mail,
            label: String(localized: "The label stays small"),
            placeholder: "ada@example.com",
            style: PantrixFilledTextFieldStyle(textWeight: .semibold, keepsLabelRaised: true),
            colors: PantrixFilledTextFieldColors(outline: theme.colors.border),
            tagKey: "raised_label"
        )
    }
}
