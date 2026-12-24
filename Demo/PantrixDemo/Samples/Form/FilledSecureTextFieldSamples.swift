import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A secure text field whose label is inside its box: a password, a PIN or a card's security code, in the filled text
/// field's box. What is typed is drawn as dots; while it is hidden it cannot be cut or copied, and it is kept out of
/// screenshots. The eye button at the box's end shows the text and hides it again.
///
/// It does all that `PantrixSecureTextField` does, in `PantrixFilledTextField`'s box. It takes the filled field's
/// `style` and `colors`: the two filled fields are restyled together. The field holds one line; it takes a binding to
/// its text, and has another initializer that takes a form's field.
///
/// - **The label inside the box.** `label` rests in the text's place while the field is empty and without the focus;
///   with the focus, or while the field holds a text, it moves up to its own line above the text. `placeholder` shows
///   while the label is out of its place: while the field is empty and has the focus.
/// - **Fill and outline.** At rest the box is filled and has no outline; it is outlined with the focus and in error. A
///   disabled field has no fill.
/// - **Hidden text.** It is iOS's own password field: VoiceOver does not read the password out and the keyboard does
///   not learn it, while a password manager still fills the field.
/// - **The reveal button.** The eye shows the text and hides it again, and the field keeps the focus. That the text was
///   shown is not kept. `showRevealButton: false` takes the button away.
/// - **The dots are iOS's.** Which character stands in place of a hidden one, and whether the last one typed shows for
///   a moment, is for the system to say: the field has no parameter for either.
/// - **Keyboard and autofill.** What is typed is not corrected, hidden or shown, and `numberKeyboard()` makes the
///   keyboard a PIN's. SwiftUI's `textContentType` tells iOS which password it is, the saved one or a new one; the
///   field sets none by itself.
/// - **Reading the text.** The text is the caller's own `String`: the binding writes every change to it, and
///   `onChange(of:)` follows it as it is typed.
/// - **Form.** The initializer that takes a `field` gets its value, its error and its name from its field in the form;
///   given `form`, the keyboard's return key submits the form.
/// - **What comes from the filled field.** `supportingText`, `error`, `leadingIcon`, `showClearButton` and `maxLength`
///   are as they are in the filled text field. `trailingIcon` stands after the clear button and the reveal button.
/// - **Automation.** With `tagKey` the field is named `FilledSecureTextField_<tagKey>`, the clear button
///   `FilledSecureTextFieldClear_<tagKey>` and the reveal button `FilledSecureTextFieldReveal_<tagKey>`. The field
///   never reports its text.
enum FilledSecureTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixFilledSecureTextField", "PantrixFilledTextFieldStyle", "PantrixFilledTextFieldColors",
        "PantrixInputTransformation", "View.numberKeyboard", "PantrixFormState", "PantrixFormState.field",
        "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { FilledSecureTextFieldPlainSample() },
        DemoExample("Supporting text and error") { FilledSecureTextFieldSupportingTextAndErrorSample() },
        DemoExample("Icon, clear button and count") { FilledSecureTextFieldIconAndButtonsSample() },
        DemoExample("A password change bound to a form") { FilledSecureTextFieldChangePasswordFormSample() },
        DemoExample("A security code read when it is used") { FilledSecureTextFieldCardCodeSample() },
        DemoExample("A text followed as it is typed") { FilledSecureTextFieldFollowedSample() },
        DemoExample("A PIN that is never shown") { FilledSecureTextFieldPinSample() },
        DemoExample("Disabled and read-only") { FilledSecureTextFieldDisabledAndReadOnlySample() },
        DemoExample("Its own colours and style") { FilledSecureTextFieldOwnColorsAndStyleSample() }
    ]
}

/// The least there is to write: a binding to a `String` and a label. The label is inside the box: it rests in the
/// text's place while the field is empty, and moves up to its own line above the text when the field is pressed. What
/// is typed is drawn as dots; while it is hidden it cannot be cut or copied.
///
/// Type something and press the eye button at the end of the box: the text shows, and another press hides it again. The
/// field keeps the focus meanwhile. That the text was shown is not kept.
private struct FilledSecureTextFieldPlainSample: View {
    @State private var password = ""

    var body: some View {
        PantrixFilledSecureTextField(
            text: $password,
            label: String(localized: "Vault password"),
            tagKey: "safe_password"
        )
    }
}

/// `supportingText` stands under the box. `error: true` outlines the box in the `danger` colour; the supporting text
/// and the caret turn to that colour too, and VoiceOver reads the message with the field's name. The label keeps its
/// own colour.
///
/// The field starts in error: there is a space in its text. Press the eye button to see the text, and delete the space:
/// the error goes. It is the caller, not the field, that works out the error; here by reading `password`.
private struct FilledSecureTextFieldSupportingTextAndErrorSample: View {
    @State private var password = String(localized: "secret password")

    var body: some View {
        let hasSpace = password.contains(" ")
        PantrixFilledSecureTextField(
            text: $password,
            label: String(localized: "App lock"),
            supportingText: hasSpace
                ? String(localized: "A password cannot contain a space")
                : String(localized: "A password without spaces"),
            error: hasSpace,
            showClearButton: true,
            tagKey: "app_lock"
        )
    }
}

/// `leadingIcon` stands before the label and the text. A slot does not size what is put in it: the example itself gives
/// this icon the size in the filled field's style, `theme.style(PantrixFilledTextFieldStyle.self).iconSize`. What is at
/// the box's end is always in the same order: first the clear button, then the button that shows the text, and last
/// `trailingIcon`, where one is given.
///
/// The clear button shows while the field is not empty, and leaves the caret in the field. `maxLength: 16` turns down a
/// longer password, and writes the count under the box.
private struct FilledSecureTextFieldIconAndButtonsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var password = ""

    var body: some View {
        PantrixFilledSecureTextField(
            text: $password,
            label: String(localized: "Admin password"),
            showClearButton: true,
            maxLength: 16,
            tagKey: "admin_password"
        ) {
            PantrixIcon(.person, size: theme.style(PantrixFilledTextFieldStyle.self).iconSize.map(theme.iconSize))
        }
    }
}

/// Both fields get their value, their error and their name from their field in the form. In the current password the
/// keyboard's "Next" key moves the focus to the new password; in the new password, which is given the `form`, the
/// return key submits the form through the "Change password" button. Leave both fields empty and press the button: the
/// form is not submitted, and the first field in error takes the focus.
///
/// iOS is told that the new password is one that is being chosen (`textContentType(.newPassword)`): it offers to
/// suggest a new one here, not to fill in the saved one. The current password is given `textContentType(.password)`.
private struct FilledSecureTextFieldChangePasswordFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()
    @FocusState private var isInNewPassword: Bool

    var body: some View {
        PantrixFilledSecureTextField(
            field: form.field(
                "current_password",
                "",
                .notBlank(String(localized: "Enter your current password"))
            ),
            label: String(localized: "Current password")
        )
        .textContentType(.password)
        .submitLabel(.next)
        .onSubmit { isInNewPassword = true }
        PantrixFilledSecureTextField(
            field: form.field(
                "new_password",
                "",
                .minLength(8, String(localized: "The new password must be at least 8 characters"))
            ),
            form: form,
            label: String(localized: "New password"),
            supportingText: String(localized: "At least 8 characters"),
            showClearButton: true
        )
        .textContentType(.newPassword)
        .submitLabel(.done)
        .focused($isInNewPassword)
        PantrixButton(String(localized: "Change password"), form: form, tagKey: "change_password") { change() }
    }

    private func change() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Password changed"), tagKey: "password_changed")
        }
    }
}

/// The three-digit security code on the back of a card: its keyboard is the number pad, an input transformation leaves
/// out what is not a digit, and its count is not shown. The eye button stays, so that the user can compare the code
/// they typed with the one on the card. `textContentType(.creditCardSecurityCode)` tells iOS what the field holds.
///
/// The text is read when it is used: `code`, when the button is pressed. It is copied nowhere in between; the `@State`
/// the field is bound to is its only source. The snackbar says how many digits were received, not the code itself.
private struct FilledSecureTextFieldCardCodeSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var code = ""

    var body: some View {
        PantrixFilledSecureTextField(
            text: $code,
            label: String(localized: "Security code"),
            placeholder: "000",
            supportingText: String(localized: "The three digits on the back of the card"),
            maxLength: 3,
            showCharacterCount: false,
            inputTransformation: .digitsOnly,
            tagKey: "card_code"
        )
        .numberKeyboard()
        .textContentType(.creditCardSecurityCode)
        PantrixButton(String(localized: "Verify card"), tagKey: "verify_card") { verify() }
    }

    private func verify() {
        let message =
            code.count == 3
            ? String(localized: "Code received: \(code.count) digits")
            : String(localized: "The code must be 3 digits, you entered \(code.count)")
        Task { await snackbars?.show(message, tagKey: "card_code_read") }
    }
}

extension PantrixInputTransformation {
    /// Leaves out whatever is not a digit.
    fileprivate static let digitsOnly = PantrixInputTransformation { $0.filter(\.isNumber) }
}

/// A caller that wants the text as it is typed has it already: the binding writes every change to `password`, and what
/// is drawn from it follows. The supporting text is made from that `String`, and says what the password still lacks.
///
/// What is to be done at each change, and not only drawn, goes into SwiftUI's `onChange(of: password)`. A text that is
/// in a model is bound in the same way: `$account.password`.
private struct FilledSecureTextFieldFollowedSample: View {
    @State private var password = ""

    var body: some View {
        PantrixFilledSecureTextField(
            text: $password,
            label: String(localized: "New account password"),
            supportingText: advice,
            tagKey: "followed_password"
        )
        .textContentType(.newPassword)
    }

    private var advice: String {
        if password.isEmpty { return String(localized: "At least 10 characters, including a digit") }
        if password.count < 10 { return String(localized: "Characters to go: \(10 - password.count)") }
        return password.contains(where: \.isNumber)
            ? String(localized: "The password is good enough") : String(localized: "Add a digit")
    }
}

/// `showRevealButton: false` takes away the eye button: the text stays hidden, drawn in iOS's own dots.
///
/// Its keyboard is a PIN's: `numberKeyboard()`, the pad with digits alone. `maxLength: 4` takes no fifth digit, and
/// writes the count under the box.
private struct FilledSecureTextFieldPinSample: View {
    @State private var pin = ""

    var body: some View {
        PantrixFilledSecureTextField(
            text: $pin,
            label: String(localized: "Card PIN"),
            supportingText: String(localized: "Four digits"),
            showRevealButton: false,
            maxLength: 4,
            inputTransformation: .digitsOnly,
            tagKey: "card_pin"
        )
        .numberKeyboard()
    }
}

/// `.disabled(true)`, SwiftUI's own, takes the field's fill away: the field is drawn in the theme's disabled text
/// colour, takes no focus and has no button to show its text.
///
/// With `readOnly: true` the field keeps its fill: its text can be shown with the eye button, and copied then, but it
/// cannot be changed.
private struct FilledSecureTextFieldDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixFilledSecureTextField(
            text: .constant("unchanging"),
            label: String(localized: "App password"),
            supportingText: String(localized: "Set by your organisation"),
            tagKey: "managed_password"
        )
        .disabled(true)
        PantrixFilledSecureTextField(
            text: .constant("PX-7730-1184"),
            readOnly: true,
            label: String(localized: "Backup code"),
            supportingText: String(localized: "Shown with the eye button, cannot be changed"),
            tagKey: "backup_code"
        )
    }
}

/// The filled secure field takes the filled text field's `PantrixFilledTextFieldColors` and
/// `PantrixFilledTextFieldStyle`: the two filled fields are restyled together.
///
/// The first field's fill, label, text, icon, outline and caret are from the app's own purple; the eye button is drawn
/// in the icon colour. What is not given, such as the fill with the focus, stays the theme's role. The second's box is
/// fully round: `PantrixFilledTextFieldStyle(shape: .full)`.
private struct FilledSecureTextFieldOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var membership = ""
    @State private var archive = ""

    var body: some View {
        let own = theme.ownColor
        PantrixFilledSecureTextField(
            text: $membership,
            label: String(localized: "Membership password"),
            colors: PantrixFilledTextFieldColors(
                container: own.container,
                focusedOutline: own.color,
                text: own.onContainer,
                label: own.onContainer,
                icon: own.onContainer,
                cursor: own.color
            ),
            tagKey: "own_colors"
        )
        PantrixFilledSecureTextField(
            text: $archive,
            label: String(localized: "Archive password"),
            style: PantrixFilledTextFieldStyle(shape: .full),
            tagKey: "pill"
        )
    }
}
