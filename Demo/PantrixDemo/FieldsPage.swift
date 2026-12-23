import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The text fields, each to be typed into.
struct FieldsPage: View {
    var body: some View {
        Page("Fields") {
            Part("Sign in") { SignIn() }
            Part("Text fields") { TextFields() }
            Part("Filled fields") { FilledFields() }
            Part("Several lines") { Areas() }
            Part("Smaller to fit") { Fitting() }
        }
    }
}

/// A form of two fields: the first hands the focus on, and the last one's return key sends it.
private struct SignIn: View {
    @State private var form = PantrixFormState()
    @State private var isSent = false
    @FocusState private var isInPassword: Bool

    var body: some View {
        PantrixTextField(
            field: form.field(
                "email",
                "",
                .notBlank(String(localized: "Enter your email")),
                .matches(".+@.+\\..+", String(localized: "Enter a valid email"))
            ),
            label: String(localized: "Email"),
            placeholder: "name@example.com",
            required: true
        )
        .keyboardType(.emailAddress)
        .textContentType(.emailAddress)
        .textInputAutocapitalization(.never)
        .submitLabel(.next)
        .onSubmit { isInPassword = true }
        PantrixSecureTextField(
            field: form.field("password", "", .minLength(8, String(localized: "Use at least 8 characters"))),
            form: form,
            label: String(localized: "Password"),
            supportingText: String(localized: "At least 8 characters"),
            required: true
        )
        .textContentType(.password)
        .submitLabel(.go)
        .focused($isInPassword)
        PantrixButton(
            String(localized: "Sign in"),
            loading: form.isSubmitting,
            fullWidth: true,
            form: form,
            tagKey: "sign_in"
        ) {
            Task {
                await form.submit {
                    try? await Task.sleep(for: .seconds(1))
                    isSent = true
                }
            }
        }
        if isSent { PantrixText(String(localized: "You are signed in"), tagKey: "signed_in") }
    }
}

private struct TextFields: View {
    @State private var query = ""
    @State private var name = "Ada Lovelace"
    @State private var card = ""
    @State private var weight = ""

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search orders"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search orders"),
            tagKey: "search"
        ) {
            PantrixIcon(.search, size: 18)
        }
        .submitLabel(.search)
        PantrixTextField(
            text: $card,
            label: String(localized: "Card number"),
            placeholder: "0000 0000 0000 0000",
            maxLength: 16,
            inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
            outputTransformation: PantrixOutputTransformation { text in
                text.enumerated().map { ($0 > 0 && $0 % 4 == 0 ? " " : "") + String($1) }.joined()
            },
            tagKey: "card"
        )
        .numberKeyboard()
        PantrixTextField(
            text: $weight,
            label: String(localized: "Weight"),
            optional: true,
            suffix: "kg",
            tagKey: "weight"
        )
        .numberKeyboard(decimal: true)
        PantrixTextField(text: $name, readOnly: true, label: String(localized: "Read-only"), tagKey: "read_only")
        PantrixTextField(text: $name, label: String(localized: "Disabled"), tagKey: "disabled").disabled(true)
    }
}

private struct FilledFields: View {
    @State private var name = ""
    @State private var pin = ""

    var body: some View {
        PantrixFilledTextField(
            text: $name,
            label: String(localized: "Name"),
            placeholder: "Ada Lovelace",
            showClearButton: true,
            tagKey: "name"
        ) {
            PantrixIcon(.person)
        }
        PantrixFilledSecureTextField(text: $pin, label: "PIN", maxLength: 6, tagKey: "pin").numberKeyboard()
    }
}

private struct Areas: View {
    @State private var comment = ""

    var body: some View {
        PantrixTextArea(
            text: $comment,
            label: String(localized: "Comment"),
            placeholder: String(localized: "What did you think of it?"),
            maxLength: 60,
            tagKey: "comment"
        )
        PantrixFilledTextArea(text: $comment, label: String(localized: "Comment"), tagKey: "comment")
    }
}

private struct Fitting: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var amount = "1250000000000"
    @State private var note = ""

    var body: some View {
        PantrixAutoResizeTextField(
            text: $amount,
            label: String(localized: "Amount"),
            textStyle: theme.typography.headline,
            tagKey: "amount"
        ) {
        } trailingIcon: {
            PantrixText("TL")
        }
        .numberKeyboard(decimal: true)
        PantrixFilledAutoResizeTextField(
            text: $note,
            label: String(localized: "Note"),
            textStyle: theme.typography.title,
            singleLine: false,
            maxLines: 3,
            tagKey: "note"
        )
    }
}
