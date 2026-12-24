import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Text the user types: a name, an email address, a note of a few lines. Its label sits above the box and stays there:
/// it does not cover the placeholder, and can be read while typing too. The box may have supporting text or an error's
/// message under it, icons at its two ends, a button at its end that empties the field, and a character count below.
///
/// It is the system's own field: the keyboard, the caret, the selection and the corrections are iOS's. What the
/// keyboard is and what its return key does is said by SwiftUI's own modifiers, written after the field:
/// `keyboardType`, `textContentType`, `submitLabel` and `onSubmit`.
///
/// - **Two initializers.** The one that takes `text` writes what is typed into a binding to a `String`; its `selection`
///   says what is selected and where the caret stands, for a screen that moves it. The one that takes a `field` gets
///   its value, its error and its name from its field in the form.
/// - **Label and placeholder.** `label` is written above the box and is the field's name for VoiceOver; a press on the
///   label puts the caret in the box too. `placeholder` shows while the field is empty. A field with no label gets its
///   name from `accessibilityLabel`.
/// - **Optional field.** `optional` writes "Optional" in the theme's language at the label's end, and `required` writes
///   "Required"; VoiceOver hears the word after the label. The style's `labelRole` and `labelWeight` give the label's
///   type, and `labelGap` the room between the label and the box.
/// - **Supporting text and error.** `supportingText` is written under the box. `error` turns the border, the label, the
///   supporting text and the caret to the `danger` role; the supporting text is then the message that says what to put
///   right, and VoiceOver reads it with the field's name.
/// - **Icons and the clear button.** `leadingIcon` stands before the text and `trailingIcon` after it. While the field
///   is not empty, `showClearButton` shows a button that empties it and leaves the caret in the field.
/// - **Prefix and suffix.** `prefix` and `suffix` are words that stand in the box before the text and after it: the
///   start of an address, a number's unit. They are written in the placeholder's colour and are not part of the text;
///   VoiceOver hears them with the field's name. Only a field of one line shows them.
/// - **Length limit.** With `maxLength` an edit that would pass the limit is turned down whole, and the count is
///   written under the box ("12/120"); `showCharacterCount: false` hides the count.
/// - **Several lines.** With `singleLine: false` the return key starts a new line, and the box grows with its text from
///   `minLines` to `maxLines`. A longer text scrolls inside the box.
/// - **Keyboard and transformations.** `keyboardType` picks the keyboard, `submitLabel` names its return key, and
///   `onSubmit` runs when that key is pressed. A field a number is typed in that does something with the return key
///   asks for its keyboard with `numberKeyboard(withReturnKey: true)`: an iPhone's number pad has no return key.
///   `inputTransformation` changes what is typed before it enters the field; `outputTransformation` says how the text
///   is shown, without changing it. `textContentType` tells iOS what the field holds, so that iOS can fill it in.
/// - **Focus, disabled and read-only.** The box's border is what shows the focus: in the `primary` colour and thicker,
///   and no ring is drawn as well. A field under a dialog or a sheet is drawn at rest and without its caret. A field
///   with `.disabled(true)` takes no focus; the text of a `readOnly` one can be read and copied, and not changed.
/// - **Style and colours.** `style` (`PantrixTextFieldStyle`) changes the box's shape, its dimensions and its border,
///   and `colors` (`PantrixTextFieldColors`) its colours: only the fields that are given. A disabled field is in the
///   theme's disabled colours whatever is given.
/// - **Text size.** What is typed and the placeholder are set in the style's `textRole`: the theme's `body`, 16 points,
///   unless another is given. Dynamic Type makes it larger, and the box grows with it. The page jump's field is set in
///   it as well.
/// - **Reading direction.** The text starts where the layout does, whichever way it is written itself: an email address
///   in an Arabic form stands on its label's side. Before iOS 26 it stands on the side its own letters start from.
enum TextFieldSamples: DemoSamples {
    static let api = [
        "PantrixTextField", "PantrixTextFieldStyle", "PantrixFieldCountPlacement", "PantrixFieldLabelPlacement",
        "PantrixTextFieldColors", "PantrixInputTransformation", "PantrixOutputTransformation", "View.numberKeyboard",
        "PantrixFormState", "PantrixFormState.field", "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { TextFieldPlainSample() },
        DemoExample("A search field without a label") { TextFieldSearchSample() },
        DemoExample("Leading and trailing icons") { TextFieldIconsSample() },
        DemoExample("Prefix and suffix") { TextFieldPrefixAndSuffixSample() },
        DemoExample("Supporting text and error") { TextFieldSupportingTextAndErrorSample() },
        DemoExample("An optional field and its label's type") { TextFieldOptionalSample() },
        DemoExample("A field with a binding of its own") { TextFieldHeldAsStringSample() },
        DemoExample("The least and the most lines, and the return key") { TextFieldValueLinesAndActionSample() },
        DemoExample("Several lines and a character count") { TextFieldSeveralLinesSample() },
        DemoExample("A field of a fixed height") { TextFieldFixedHeightSample() },
        DemoExample("Input and output transformations") { TextFieldTransformationsSample() },
        DemoExample("A field of numbers and the return key") { TextFieldNumberAndActionSample() },
        DemoExample("Fields bound to a form") { TextFieldProfileFormSample() },
        DemoExample("Disabled and read-only") { TextFieldDisabledAndReadOnlySample() },
        DemoExample("Its own colours") { TextFieldOwnColorsSample() },
        DemoExample("Its own style") { TextFieldOwnStyleSample() },
        DemoExample("Watching the focus and the pointer from outside") { TextFieldInteractionsSample() },
        DemoExample("Where the count and the label stand") { TextFieldPlacementsSample() }
    ]
}

/// The least there is to write: a binding to a `String` and a label. What is typed is written to `name`, and the line
/// below shows it as it is typed.
///
/// The label sits above the box and stays there; a press on the label puts the caret in the box too. The box's border
/// is what shows the focus. `tagKey` sets the field's test tag: `TextField_<tagKey>`.
private struct TextFieldPlainSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var name = ""

    var body: some View {
        PantrixTextField(text: $name, label: String(localized: "Name"), tagKey: "name")
        PantrixText(
            name.isEmpty ? String(localized: "Nothing typed yet") : String(localized: "Typed: \(name)"),
            color: theme.colors.textSecondary
        )
    }
}

/// A search field that has no label: `accessibilityLabel` tells VoiceOver its name. The placeholder says the same, so
/// VoiceOver does not hear it as well: the field is not named twice while it is empty.
///
/// `leadingIcon` stands before the text. A slot does not size what is put in it; the icon takes the size in the field's
/// style: `theme.style(PantrixTextFieldStyle.self).iconSize`. While the field is not empty, `showClearButton` shows the
/// button that empties it; the button leaves the caret in the field.
///
/// `submitLabel(.search)` makes the keyboard's return key "Search", and `onSubmit` runs when that key is pressed. Type
/// something and press it: the app's snackbar says what was searched for.
private struct TextFieldSearchSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var query = ""

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search orders"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search orders"),
            tagKey: "search"
        ) {
            FieldIcon(icon: .search)
        }
        .submitLabel(.search)
        .onSubmit {
            Task { await snackbars?.show(String(localized: "Searched for: \(query)"), tagKey: "searched") }
        }
    }
}

/// An icon in the size a text field's style asks for in its slots.
private struct FieldIcon: View {
    @Environment(\.pantrixTheme) private var theme
    let icon: PantrixVector

    var body: some View {
        PantrixIcon(icon, size: theme.style(PantrixTextFieldStyle.self).iconSize.map(theme.iconSize))
    }
}

/// `leadingIcon` stands before the text and `trailingIcon` after it: in a right-to-left layout they change places. Both
/// take the secondary text colour; a text put in a slot, like the "kg" in the second field, is drawn in that colour
/// too.
///
/// The clear button stands before `trailingIcon`. It is a button of its own for VoiceOver, which calls it "Clear".
private struct TextFieldIconsSample: View {
    @State private var username = ""
    @State private var weight = "72"

    var body: some View {
        PantrixTextField(text: $username, label: String(localized: "Username"), tagKey: "username") {
            FieldIcon(icon: .person)
        }
        PantrixTextField(
            text: $weight,
            label: String(localized: "Weight"),
            showClearButton: true,
            tagKey: "weight",
            trailingIcon: { PantrixText("kg") }
        )
        .numberKeyboard()
    }
}

/// `prefix` and `suffix` are words that stand in the box before the text and after it: in the first field the start of
/// an address, in the second a number's unit. They are drawn in the placeholder's type and colour and are not part of
/// the text: the user neither types them nor deletes them; the field's text is only what was typed, and the line below
/// puts it after the address. VoiceOver hears them with the field's name. A field of several lines does not show them.
private struct TextFieldPrefixAndSuffixSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var handle = "acme"
    @State private var events = "5000"

    var body: some View {
        PantrixTextField(
            text: $handle,
            label: String(localized: "Workspace address"),
            prefix: "pantrix.app/w/",
            tagKey: "address"
        )
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        PantrixTextField(
            text: $events,
            label: String(localized: "At most on the device"),
            suffix: String(localized: "events"),
            tagKey: "events"
        )
        .numberKeyboard()
        PantrixText(String(localized: "Address: pantrix.app/w/\(handle)"), color: theme.colors.textSecondary)
    }
}

/// `supportingText` stands under the box, in a small type. With `error: true` the border, the label, the supporting
/// text and the caret turn to the `danger` role; the supporting text is then the message that says what to put right,
/// and VoiceOver reads it with the field's name. Type a few letters: as long as the username is shorter than four
/// characters the field is in error, and says how many characters are missing.
///
/// The field checks nothing by itself: it writes what is typed to `username`, and the screen works out from it whether
/// the text is wrong and what to say. In a form, the form's rules do this.
private struct TextFieldSupportingTextAndErrorSample: View {
    @State private var username = ""

    var body: some View {
        let missing = 4 - username.count
        let isTooShort = !username.isEmpty && missing > 0
        PantrixTextField(
            text: $username,
            label: String(localized: "Username"),
            supportingText: isTooShort
                ? String(localized: "Characters missing: \(missing)") : String(localized: "At least 4 characters"),
            error: isTooShort,
            showClearButton: true,
            tagKey: "login"
        )
        .textContentType(.username)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
    }
}

/// A field that may stay empty: `optional` writes "Optional" in the theme's language at the label's end, and VoiceOver
/// hears it after the label. The second field's label is set by its style: `labelRole` at the footnote's size,
/// `labelWeight` in bold, and `labelGap` 8 points above the box. The same `optional` is on `PantrixTextArea` and
/// `PantrixSecureTextField`.
private struct TextFieldOptionalSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var website = ""
    @State private var about = ""

    var body: some View {
        VStack(spacing: theme.spacing.lg) {
            PantrixTextField(
                text: $website,
                label: String(localized: "Website"),
                placeholder: "https://",
                optional: true,
                tagKey: "website"
            )
            .keyboardType(.URL)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            PantrixTextField(
                text: $about,
                label: String(localized: "Description"),
                style: PantrixTextFieldStyle(
                    labelRole: .footnote,
                    labelWeight: .bold,
                    labelGap: theme.spacing.sm
                ),
                optional: true,
                tagKey: "about"
            )
        }
    }
}

/// `text` is a binding, and the binding has the last word: the field shows what it gives, and hands it every change the
/// user makes. A change it does not keep is not shown. Mostly it is an `@State` as it is; one made with
/// `Binding(get:set:)` can show the text in another way than it is held.
///
/// The text held here is an address of two lines, as if pasted from somewhere else, and the field has one: the binding
/// gives the line break as a space, and the second line is not cut off. The text that is held stays as it is until the
/// user changes it.
private struct TextFieldHeldAsStringSample: View {
    @State private var address = "Bağdat Cad. No: 12\nKat 3, Daire 8"

    var body: some View {
        PantrixTextField(
            text: onOneLine,
            label: String(localized: "Address (one line)"),
            supportingText: String(localized: "The line break in the text shows as a space"),
            showClearButton: true,
            tagKey: "address_line"
        )
    }

    private var onOneLine: Binding<String> {
        Binding {
            address.replacing("\n", with: " ")
        } set: {
            address = $0
        }
    }
}

/// With `singleLine: false` a field takes its lines through `minLines` and `maxLines`. The first field is two lines
/// tall and grows to four; past that, the text scrolls inside it.
///
/// In a field of one line the return key is free to do something: `submitLabel` says what is written on it, and
/// `onSubmit` what it does. Both are SwiftUI's own. Type something in the second field and press the keyboard's return
/// key: the app's snackbar says what was typed.
private struct TextFieldValueLinesAndActionSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var message = ""
    @State private var nickname = ""

    var body: some View {
        PantrixTextField(
            text: $message,
            label: String(localized: "Message"),
            singleLine: false,
            minLines: 2,
            maxLines: 4,
            tagKey: "message"
        )
        PantrixTextField(text: $nickname, label: String(localized: "Nickname"), tagKey: "nickname")
            .submitLabel(.done)
            .onSubmit { Task { await snackbars?.show(String(localized: "Nickname: \(nickname)")) } }
    }
}

/// `singleLine: false` with `minLines: 3` starts the box three lines tall; the box grows with its text, and the return
/// key starts a new line.
///
/// With `maxLength: 120` an edit that would pass the limit is turned down whole: typing stops at the limit, and a paste
/// that does not fit is not put in at all. What a person sees as one character counts as one, an emoji too. The count
/// is written under the box, opposite the supporting text. Text set in code is not cut: where it is over the limit, the
/// user can still make it shorter.
private struct TextFieldSeveralLinesSample: View {
    @State private var note = ""

    var body: some View {
        PantrixTextField(
            text: $note,
            label: String(localized: "Note for the courier"),
            placeholder: String(localized: "The doorbell does not work, please knock"),
            supportingText: String(localized: "Passed on to the courier"),
            maxLength: 120,
            singleLine: false,
            minLines: 3,
            tagKey: "note"
        )
    }
}

/// With `minLines` and `maxLines` the same, the box keeps its height whatever is in it: here four lines. Text that does
/// not fit scrolls inside the box; the label stays above it, and the supporting text and the count below.
///
/// Press the clear button: with its text gone, the box is still the same height.
private struct TextFieldFixedHeightSample: View {
    @State private var instructions = String(
        localized: """
            The building's street door is kept locked: ring the bell twice.
            If nobody answers, leave it at the guard's booth.
            If the parcel is heavy, take the lift: third floor.
            There is a dog at the door: it barks but does not bite.
            I am at home after six in the evening.
            If you cannot reach me, call the caretaker.
            """
    )

    var body: some View {
        PantrixTextField(
            text: $instructions,
            label: String(localized: "Delivery instructions"),
            supportingText: String(localized: "The field's height is fixed: the text scrolls inside the box"),
            showClearButton: true,
            maxLength: 400,
            singleLine: false,
            minLines: 4,
            maxLines: 4,
            tagKey: "instructions"
        )
    }
}

/// `inputTransformation` sees every change the user makes before it enters the field: the one here leaves out whatever
/// is not a digit, typed or pasted. With `maxLength`, the transformation runs first and the limit applies to what it
/// lets through.
///
/// `outputTransformation` says how the text is shown, without changing it: the number's spaces are only drawn. Type
/// "5321234567": the box shows "532 123 45 67", while `phone`, which the line below reads, has no spaces.
private struct TextFieldTransformationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var phone = ""

    var body: some View {
        PantrixTextField(
            text: $phone,
            label: String(localized: "Mobile phone"),
            placeholder: "5XX XXX XX XX",
            supportingText: String(localized: "Ten digits, without the leading zero"),
            maxLength: 10,
            showCharacterCount: false,
            inputTransformation: .digitsOnly,
            outputTransformation: .phoneSpaces,
            tagKey: "phone"
        )
        .keyboardType(.phonePad)
        PantrixText(String(localized: "Text held: \"\(phone)\""), color: theme.colors.textSecondary)
    }
}

extension PantrixInputTransformation {
    /// Leaves out whatever is not a digit.
    fileprivate static let digitsOnly = PantrixInputTransformation { $0.filter(\.isNumber) }
}

extension PantrixOutputTransformation {
    /// Shows a number as "532 123 45 67". The spaces are only drawn and are not in the text.
    fileprivate static let phoneSpaces = PantrixOutputTransformation { number in
        number.enumerated().map { ([3, 6, 8].contains($0) ? " " : "") + String($1) }.joined()
    }
}

/// A field a number is typed in, with something to do once it is typed, asks for its keyboard with
/// `numberKeyboard(withReturnKey: true)`. An iPhone's number pad has no return key: ten digits and a key that takes one
/// back, and a number typed there could not be sent. With `withReturnKey` the field gets the keyboard of numbers and
/// punctuation in its place: it opens on its digits and has a return key.
///
/// Type a quantity and press the keyboard's return key: the app's snackbar says the quantity. That keyboard also has
/// signs and, a press away, letters: the field leaves those out (`inputTransformation`).
private struct TextFieldNumberAndActionSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var quantity = ""

    var body: some View {
        PantrixTextField(
            text: $quantity,
            label: String(localized: "Quantity"),
            maxLength: 4,
            showCharacterCount: false,
            inputTransformation: .digitsOnly,
            tagKey: "quantity"
        )
        .numberKeyboard(withReturnKey: true)
        .submitLabel(.done)
        .onSubmit {
            Task { await snackbars?.show(String(localized: "Quantity: \(quantity)"), tagKey: "quantity") }
        }
    }
}

/// The `PantrixTextField` that takes a `field` gets its value, its error and its name from its field in the form. No
/// `tagKey` is given: the field's `id` is the automation key (`TextField_<id>`). When the focus leaves an empty field,
/// the rule's message takes the place of the supporting text; that is when the error first shows.
///
/// In the first field the return key says "Next", and `onSubmit` moves the focus to the next field. The last field is
/// given the `form`: its return key submits the form through the "Save" button, and where a field is in error the focus
/// goes to it. Leave both fields empty and press "Save".
private struct TextFieldProfileFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()
    @FocusState private var isInEmail: Bool

    var body: some View {
        PantrixTextField(
            field: form.field("full_name", "", .notBlank(String(localized: "Enter your name"))),
            label: String(localized: "Full name"),
            supportingText: String(localized: "As it appears on your card")
        )
        .textContentType(.name)
        .textInputAutocapitalization(.words)
        .submitLabel(.next)
        .onSubmit { isInEmail = true }
        PantrixTextField(
            field: form.field(
                "email",
                "",
                .matches(#"\S+@\S+\.\S+"#, String(localized: "Enter a valid email address"))
            ),
            form: form,
            label: String(localized: "Email"),
            placeholder: String(localized: "name@example.com"),
            showClearButton: true
        )
        .keyboardType(.emailAddress)
        .textContentType(.emailAddress)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .submitLabel(.done)
        .focused($isInEmail)
        PantrixButton(String(localized: "Save"), form: form, tagKey: "save_profile") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Details saved"), tagKey: "profile_saved")
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the field in the theme's disabled colours: the field takes no focus, cannot
/// be typed into, and VoiceOver hears that it is disabled.
///
/// `readOnly: true` only stops the text being changed: the field keeps its colours, and its text can still be copied.
/// Hold the order number to copy it.
private struct TextFieldDisabledAndReadOnlySample: View {
    @State private var company = "Pantrix A.Ş."
    @State private var order = "SIP-2026-0914"

    var body: some View {
        PantrixTextField(
            text: $company,
            label: String(localized: "Disabled"),
            supportingText: String(localized: "Set by your organisation"),
            tagKey: "company"
        )
        .disabled(true)
        PantrixTextField(
            text: $order,
            readOnly: true,
            label: String(localized: "Read-only"),
            supportingText: String(localized: "Cannot be changed; can be copied"),
            tagKey: "order_no"
        )
    }
}

/// The colours given with `colors` are used, and those left out stay the theme's roles. The first field's colours are
/// not written as fixed values but taken from the theme's `success` role: they are right in the dark theme too. The
/// box's fill is the role's soft tone; the text and the icon are in the colour that reads on that tone; the border and
/// the caret are the role's own colour. The label, the supporting text and the error colour are not given: they stay as
/// the theme has them.
///
/// The second field is given only two colours, both the app's own purple: the border while the field has the focus, and
/// the caret. Press the field, type something and select it: the selection's handles and its highlight take the caret's
/// colour too.
private struct TextFieldOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var coupon = "PANTRIX10"
    @State private var invitation = ""

    var body: some View {
        let success = theme.colors.success
        PantrixTextField(
            text: $coupon,
            label: String(localized: "Discount code"),
            supportingText: String(localized: "Code valid: 10% off"),
            showClearButton: true,
            colors: PantrixTextFieldColors(
                container: success.container,
                border: success.color,
                hoveredBorder: success.color,
                focusedBorder: success.color,
                text: success.onContainer,
                icon: success.onContainer,
                cursor: success.color
            ),
            tagKey: "coupon"
        ) {
            FieldIcon(icon: .check)
        }
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        PantrixTextField(
            text: $invitation,
            label: String(localized: "Invitation code"),
            placeholder: "PX-0000",
            colors: PantrixTextFieldColors(focusedBorder: theme.ownColor.color, cursor: theme.ownColor.color),
            tagKey: "own_colors"
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
    }
}

/// `style` is this field's own style: only what it sets changes, and the rest comes from the theme's style.
///
/// The first field is a fully round box: `PantrixTextFieldStyle(shape: .full)`. The second takes the same style but
/// holds several lines: the curve of a fully round box would run into the first line of its text, so the field is drawn
/// with `.large`. In the third, `height` raises the box's least height; the one line stands in the middle of the box.
private struct TextFieldOwnStyleSample: View {
    @State private var product = ""
    @State private var comment = ""
    @State private var title = ""

    var body: some View {
        PantrixTextField(
            text: $product,
            placeholder: String(localized: "Search products"),
            showClearButton: true,
            style: PantrixTextFieldStyle(shape: .full),
            accessibilityLabel: String(localized: "Search products"),
            tagKey: "pill"
        )
        PantrixTextField(
            text: $comment,
            label: String(localized: "Comment"),
            singleLine: false,
            minLines: 2,
            style: PantrixTextFieldStyle(shape: .full),
            tagKey: "pill_comment"
        )
        PantrixTextField(
            text: $title,
            label: String(localized: "Title"),
            style: PantrixTextFieldStyle(height: 56),
            tagKey: "tall"
        )
    }
}

/// Both are SwiftUI's own modifiers, written after the field. `focused` ties the field to a `@FocusState`: it says
/// whether the field has the focus, and setting it puts the caret in the field or takes it out. `onHover` says whether
/// a pointer is over the field, as on an iPad with a mouse or a trackpad. The line below reads both: press the field,
/// then bring the pointer over it.
///
/// `onHover` hears the whole field: a pointer over the label or over the supporting text counts too.
private struct TextFieldInteractionsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var subject = ""
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    var body: some View {
        let yes = String(localized: "yes")
        let no = String(localized: "no")
        PantrixTextField(
            text: $subject,
            label: String(localized: "Subject"),
            supportingText: String(localized: "The pointer counts over the label and over this line too"),
            tagKey: "observed"
        )
        .focused($isFocused)
        .onHover { isHovered = $0 }
        PantrixText(
            String(localized: "Focused: \(isFocused ? yes : no) · Pointer over it: \(isHovered ? yes : no)"),
            color: theme.colors.textSecondary
        )
    }
}

/// The count at the label's end (`PantrixTextFieldStyle(countPlacement: .label)`), where "Optional" stands; the label
/// in a column at the field's start (`labelPlacement: .start`, `labelWidth`), the box beside it: a wide form lines its
/// names up so. A field with no label keeps its count under it. A field that has to be filled in (`required`) writes
/// the theme's "Required" at its label's end.
private struct TextFieldPlacementsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var project = "Pantrix Shop"
    @State private var website = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            PantrixTextField(
                text: $project,
                label: String(localized: "Project name"),
                maxLength: 100,
                style: PantrixTextFieldStyle(countPlacement: .label),
                required: true,
                tagKey: "count_at_label"
            )
            .frame(maxWidth: 420)
            PantrixTextField(
                text: $website,
                label: String(localized: "Website"),
                style: PantrixTextFieldStyle(labelPlacement: .start, labelWidth: 140),
                optional: true,
                tagKey: "label_at_start"
            )
            .keyboardType(.URL)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .frame(maxWidth: 520)
        }
    }
}
