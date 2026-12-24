import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A field for text that is not to be read over a shoulder: a password, a PIN, a card's security code. What is typed is
/// drawn as dots; while it is hidden it cannot be cut or copied, and it is kept out of screenshots. The eye button at
/// the box's end shows the text and hides it again.
///
/// Its label, its box and its supporting text are those of `PantrixTextField`, and it takes that component's `style`
/// and `colors`: a product that restyles its text fields restyles its password fields with them. The field holds one
/// line. It takes a binding to its text, and has another initializer that takes a form's field.
///
/// - **Hidden text.** It is iOS's own password field: VoiceOver does not read the password out and the keyboard does
///   not learn it, while a password manager still fills the field.
/// - **The reveal button.** The eye at the box's end shows the text and hides it again, and the field keeps the focus.
///   VoiceOver calls it "Show password" or "Hide password", in the theme's language. `showRevealButton: false` removes
///   the button.
/// - **That the text was shown is not kept.** When the field is made anew, as it is when its page is opened again, the
///   text is hidden again.
/// - **The dots are iOS's.** Which character stands in place of a hidden one, and whether the last one typed shows for
///   a moment, is for the system to say: the field has no parameter for either.
/// - **Keyboard.** What is typed is not corrected, hidden or shown. `numberKeyboard()` makes the keyboard a PIN's;
///   SwiftUI's `submitLabel` names the return key, and `onSubmit` runs when it is pressed.
/// - **Autofill.** SwiftUI's `textContentType(.password)` has iOS offer the saved password, and
///   `textContentType(.newPassword)` a new one, for a password that is being chosen. The field sets neither by itself.
/// - **Reading the text.** The text is the caller's own `String`: the binding writes every change to it, and
///   `onChange(of:)` follows it as it is typed.
/// - **Form.** The initializer that takes a `field` gets its value, its error and its name from its field in the form.
///   The field is checked when the focus leaves it; if `form` is given, the return key submits the form.
/// - **What comes from the text field.** `label`, `placeholder`, `supportingText`, `error`, `leadingIcon`,
///   `showClearButton` and `maxLength` are as they are in the text field. `trailingIcon` stands after the clear button
///   and the reveal button.
/// - **Automation.** With `tagKey` the field is named `SecureTextField_<tagKey>`, the clear button
///   `SecureTextFieldClear_<tagKey>` and the reveal button `SecureTextFieldReveal_<tagKey>`. The field reports that it
///   took the focus, that it was cleared and that its text was shown or hidden; never its text.
enum SecureTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixSecureTextField", "PantrixTextFieldStyle", "PantrixTextFieldColors", "PantrixInputTransformation",
        "View.numberKeyboard", "PantrixFormState", "PantrixFormState.field", "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { SecureTextFieldPlainSample() },
        DemoExample("Supporting text and error") { SecureTextFieldSupportingTextAndErrorSample() },
        DemoExample("Clear button, count and icon") { SecureTextFieldButtonsAndIconSample() },
        DemoExample("A sign-in bound to a form") { SecureTextFieldLoginFormSample() },
        DemoExample("A form that writes its text to a model") { SecureTextFieldAccountFormSample() },
        DemoExample("A PIN field of the app's own") { SecureTextFieldPinSample() },
        DemoExample("Disabled and read-only") { SecureTextFieldDisabledAndReadOnlySample() },
        DemoExample("Its own colours and style") { SecureTextFieldOwnColorsAndStyleSample() }
    ]
}

/// The least there is to write: a binding to a `String` and a label. What is typed is drawn as dots; while it is hidden
/// it cannot be cut or copied. The text is the caller's: the line below reads only the length of `password`.
///
/// The eye button at the box's end shows the text and hides it again, and the field keeps the focus. That the text was
/// shown is not kept: when the field is made anew it is hidden again. Once the text is hidden again, the next letter
/// starts it afresh, as it does in every password field of iOS that has just taken the focus.
private struct SecureTextFieldPlainSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var password = ""

    var body: some View {
        PantrixSecureTextField(text: $password, label: String(localized: "Wi-Fi password"), tagKey: "wifi_password")
        PantrixText(String(localized: "Characters typed: \(password.count)"), color: theme.colors.textSecondary)
    }
}

/// `supportingText` stands under the box. `error: true` turns the border, the label, the supporting text and the caret
/// to the `danger` role, and VoiceOver reads the message with the field's name. Type different things into the two
/// fields: the second one goes into error and says what is wrong.
///
/// Each field's text is a `String` of the example's; the comparison reads both. The return key of the first field says
/// "Next" (`submitLabel`), and `onSubmit` moves the focus to the second field. `textContentType(.newPassword)` tells
/// iOS that both hold a password that is being chosen.
private struct SecureTextFieldSupportingTextAndErrorSample: View {
    @State private var password = ""
    @State private var repeated = ""
    @FocusState private var isInRepeated: Bool

    var body: some View {
        let differs = !repeated.isEmpty && repeated != password
        PantrixSecureTextField(
            text: $password,
            label: String(localized: "Account password"),
            supportingText: String(localized: "Include letters and digits"),
            tagKey: "chosen_password"
        )
        .textContentType(.newPassword)
        .submitLabel(.next)
        .onSubmit { isInRepeated = true }
        PantrixSecureTextField(
            text: $repeated,
            label: String(localized: "Account password (again)"),
            supportingText: differs
                ? String(localized: "The two passwords do not match")
                : String(localized: "Type the same password once more"),
            error: differs,
            tagKey: "repeated_password"
        )
        .textContentType(.newPassword)
        .focused($isInRepeated)
    }
}

/// Three things can stand side by side at the box's end, always in the same order: the clear button, the button that
/// shows the text, and `trailingIcon`. The icon here says whether the password is long enough; it is not decoration, so
/// it has an `accessibilityLabel`.
///
/// The clear button of `showClearButton` shows while the field is not empty, and leaves the caret in the field.
/// `maxLength: 32` does not take a longer password; the count is written under the box, opposite the supporting text.
/// `placeholder` shows only while the field is empty.
private struct SecureTextFieldButtonsAndIconSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var password = ""

    var body: some View {
        let isLongEnough = password.count >= 12
        PantrixSecureTextField(
            text: $password,
            label: String(localized: "Master password"),
            placeholder: String(localized: "It can be a sentence too"),
            supportingText: String(localized: "At least 12 characters"),
            showClearButton: true,
            maxLength: 32,
            tagKey: "master_password",
            trailingIcon: {
                PantrixIcon(
                    isLongEnough ? .success : .warning,
                    accessibilityLabel: isLongEnough
                        ? String(localized: "Long enough") : String(localized: "Still too short"),
                    size: theme.style(PantrixTextFieldStyle.self).iconSize.map(theme.iconSize)
                )
            }
        )
    }
}

/// The `PantrixSecureTextField` that takes a `field` gets its value, its error and its name from its field in the form:
/// if the field is left with the password too short, the rule's message takes the place of the supporting text. A press
/// on the eye button does not count as leaving the field, so the error does not show then. The text of a field bound to
/// a form is the value of the form's field: it does not have to be kept separately.
///
/// In the last field, which is given the `form`, the keyboard's return key submits the form through the "Sign in"
/// button; in the email field the "Next" key moves the focus to the password. The email field is a `PantrixTextField`:
/// the two components draw the same label and the same box.
private struct SecureTextFieldLoginFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()
    @FocusState private var isInPassword: Bool

    var body: some View {
        PantrixTextField(
            field: form.field(
                "login_email",
                "",
                .matches(#"\S+@\S+\.\S+"#, String(localized: "Enter a valid email address"))
            ),
            label: String(localized: "Email"),
            placeholder: String(localized: "name@example.com")
        )
        .keyboardType(.emailAddress)
        .textContentType(.emailAddress)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .submitLabel(.next)
        .onSubmit { isInPassword = true }
        PantrixSecureTextField(
            field: form.field(
                "login_password",
                "",
                .minLength(8, String(localized: "The password must be at least 8 characters long"))
            ),
            form: form,
            label: String(localized: "Password"),
            supportingText: String(localized: "At least 8 characters"),
            showClearButton: true
        )
        .textContentType(.password)
        .submitLabel(.go)
        .focused($isInPassword)
        PantrixButton(String(localized: "Sign in"), form: form, tagKey: "sign_in") { signIn() }
    }

    private func signIn() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Signed in"), tagKey: "signed_in")
        }
    }
}

/// Where the text belongs to a model of the app's, the field is bound to the model's property: `$account.password`.
/// Every change is in the model as it is typed, with no code to carry it. This is how the text is taken from a field:
/// the same way in a plain text field and in a secure one.
///
/// It goes both ways: a change made in the model shows in the field. The model here is kept in the example's `@State`,
/// and is gone with it; one that is to outlive the screen is made outside it and handed in.
///
/// The line below shows what the model holds: the username, and the length of the password rather than the password
/// itself. The button reads from it too: it cannot be pressed until there is a username and a long enough password.
private struct SecureTextFieldAccountFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var account = AccountModel()
    @FocusState private var isInPassword: Bool

    var body: some View {
        PantrixTextField(text: $account.username, label: String(localized: "Username"), tagKey: "account_username")
            .textContentType(.username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.next)
            .onSubmit { isInPassword = true }
        PantrixSecureTextField(
            text: $account.password,
            label: String(localized: "New password"),
            supportingText: String(localized: "At least 8 characters"),
            tagKey: "account_password"
        )
        .textContentType(.newPassword)
        .focused($isInPassword)
        PantrixText(
            String(
                localized: "In the model: username \"\(account.username)\", password length \(account.password.count)"
            ),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "account_state"
        )
        PantrixButton(String(localized: "Create account"), tagKey: "create_account") { createAccount() }
            .disabled(!account.isComplete)
    }

    private func createAccount() {
        Task {
            await snackbars?.show(
                String(localized: "Account created for \(account.username)"),
                tagKey: "account_created"
            )
        }
    }
}

/// What the account form holds, and whether it is enough to make an account of.
@Observable
private final class AccountModel {
    var username = ""
    var password = ""

    var isComplete: Bool { !username.allSatisfy(\.isWhitespace) && password.count >= 8 }
}

/// A PIN is asked for in more than one place of an app, and is the same field in each: `PinInput` is made once out of
/// the secure field, and takes a binding to the PIN as the field itself does. The supporting text is made from the
/// `String` the caller holds, and says how many digits are missing.
///
/// This is a PIN: with `showRevealButton: false` it has no button to show its text. Its keyboard is the number pad
/// (`numberKeyboard()`); an input transformation leaves out whatever is not a digit, in a pasted text too.
private struct SecureTextFieldPinSample: View {
    @State private var pin = ""

    var body: some View {
        PinInput(
            pin: $pin,
            label: String(localized: "PIN"),
            supportingText: pin.count == 6
                ? String(localized: "PIN complete") : String(localized: "Digits left: \(6 - pin.count)")
        )
    }
}

/// A PIN of six digits, which is never shown.
private struct PinInput: View {
    @Binding var pin: String
    let label: String
    let supportingText: String

    var body: some View {
        PantrixSecureTextField(
            text: $pin,
            label: label,
            supportingText: supportingText,
            showRevealButton: false,
            maxLength: 6,
            inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
            tagKey: "pin"
        )
        .numberKeyboard()
    }
}

/// A field with `.disabled(true)`, SwiftUI's own, takes no focus, is drawn in the theme's disabled colours and has no
/// button to show its text.
///
/// A field with `readOnly: true` cannot be typed into, but its text can be shown with the button, and copied then: like
/// a recovery code that is given once.
private struct SecureTextFieldDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixSecureTextField(
            text: .constant("unchanging"),
            label: String(localized: "Disabled"),
            supportingText: String(localized: "It has no button to show its text"),
            tagKey: "locked_password"
        )
        .disabled(true)
        PantrixSecureTextField(
            text: .constant("PX-4821-9930"),
            readOnly: true,
            label: String(localized: "Recovery code"),
            supportingText: String(localized: "Read-only: it can be shown but not changed"),
            tagKey: "recovery_code"
        )
    }
}

/// The secure field has no style or colours of its own: it takes the `PantrixTextFieldColors` and the
/// `PantrixTextFieldStyle` of `PantrixTextField`. A product that restyles its text fields in the theme restyles its
/// password fields with them.
///
/// In the first field the focused border, the caret and the icon colour are the app's own purple: the eye button is
/// drawn in the icon colour too. The colours that are not given keep their role in the theme. The second field's box is
/// fully round: `PantrixTextFieldStyle(shape: .full)`.
private struct SecureTextFieldOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var wallet = ""
    @State private var vault = ""

    var body: some View {
        let own = theme.ownColor
        PantrixSecureTextField(
            text: $wallet,
            label: String(localized: "Wallet password"),
            colors: PantrixTextFieldColors(focusedBorder: own.color, icon: own.color, cursor: own.color),
            tagKey: "own_colors"
        )
        PantrixSecureTextField(
            text: $vault,
            label: String(localized: "Vault password"),
            style: PantrixTextFieldStyle(shape: .full),
            tagKey: "pill"
        )
    }
}
