import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A form's fields, its rules and its submission. Not the components themselves but the state that holds them together:
/// which field is in error, what waits while it is submitted and what the return key does are known not by each
/// component but by the form.
///
/// - **Fields.** A `PantrixFormState` kept in `@State` is a form's state, and `form.field(id, initial, rules…)` gives
///   one of its fields, made the first time it is asked for. A field's id is its name in the form and the automation
///   key of the component bound to it: a component in a form needs no `tagKey`.
/// - **Bound components.** The text fields, the checkbox, the radio group, the switch, Select, MultiSelect, and the
///   date and time fields take a `field`: they show its `value`, write it as it changes, call `onFocusLost()` once the
///   person has left them or has chosen, and write the error under themselves. A component that is none of them is
///   bound to a field by hand.
/// - **Rules.** A `PantrixRule` gives what is wrong with a value, or nil. The most common ones are there: `.notBlank`,
///   `.required`, `.mustBeTrue`, `.minLength`, `.maxLength`, `.matches`, and `.satisfies` for a rule that looks at
///   something else. A field's rules are tried in turn; the first that fails gives the error.
/// - **When an error shows.** A field that is not touched shows no error: the error shows when the focus leaves the
///   field, or when the form is submitted. A touched field is checked again at every change, and an error that is put
///   right goes at once.
/// - **Submitting.** `await form.submit { … }` checks every field first; where one fails, the focus goes to the first
///   field in error and the closure does not run. While the closure runs `isSubmitting` is true: a button given the
///   `form` looks loading for that time and takes no second press.
/// - **Return key.** In a text field given a `form`, the keyboard's return key submits the form: with the work of the
///   button given the `form`, or the work given with `registerSubmit(for:perform:)`. It is given to the form's last
///   field; in the others the key puts the keyboard away.
/// - **By hand.** `validateAll()` checks every field and counts it touched, `focusFirstError()` gives the focus to the
///   first field in error, `isValid` says whether the form passes without showing any error, and `reset()` takes the
///   form back to its start. `field.reset(_:)` gives a field another value as if nobody had been at it: a saved address
///   that comes from a server.
enum FormSamples: DemoSamples {
    static let api = [
        "PantrixFormState", "PantrixFormState.field", "PantrixFormField", "PantrixRule", "View.registerSubmit",
        "View.pantrixFormField"
    ]

    static let examples = [
        DemoExample("A sign-up form") { FormSignUpSample() },
        DemoExample("Your own rule") { FormOwnRuleSample() },
        DemoExample("The return key and your own send button") { FormRegisterSubmitSample() },
        DemoExample("The form's state, and starting over") { FormStateAndResetSample() },
        DemoExample("A component bound by hand") { FormBoundByHandSample() }
    ]
}

/// A sign-up form with every rule there is: the name is not left blank (`.notBlank`), the email fits a pattern
/// (`.matches`), the password is at least eight and at most sixty-four characters (`.minLength`, `.maxLength`), the
/// second password looks at the first (`.satisfies`), the birthday and the country are not passed over (`.required`),
/// and the terms are accepted (`.mustBeTrue`).
///
/// Press "Open account" without typing anything: all the errors show at once and the focus goes to the first field in
/// error. Fill a field in: its error goes as you type. Once the form is valid the button looks loading while it is
/// submitted; the return key in the last field that is typed into, the birthday, does the same.
private struct FormSignUpSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        let name = form.field("name", "", .notBlank(String(localized: "Type your name")))
        let email = form.field(
            "email",
            "",
            .notBlank(String(localized: "Type your email address")),
            .matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+", String(localized: "This is not an email address"))
        )
        let password = form.field(
            "password",
            "",
            .minLength(8, String(localized: "The password must be at least 8 characters")),
            .maxLength(64, String(localized: "The password can be at most 64 characters"))
        )
        let again = form.field(
            "password_again",
            "",
            .notBlank(String(localized: "Type the password again")),
            .satisfies(String(localized: "The passwords are not the same")) { [first = password.value] in $0 == first }
        )
        let birthday = form.field("birthday", PantrixDate?.none, .required(String(localized: "Type your birthday")))
        let country = form.field("country", String?.none, .required(String(localized: "Choose a country")))
        let terms = form.field("terms", false, .mustBeTrue(String(localized: "Accept the terms")))
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixTextField(field: name, label: String(localized: "Name"))
                .textContentType(.name)
            PantrixTextField(field: email, label: String(localized: "Email"))
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
            PantrixSecureTextField(
                field: password,
                label: String(localized: "Password"),
                supportingText: String(localized: "At least 8 characters")
            )
            .textContentType(.newPassword)
            PantrixSecureTextField(field: again, label: String(localized: "Password, again"))
                .textContentType(.newPassword)
            PantrixDateTextField(
                field: birthday,
                form: form,
                label: String(localized: "Birthday"),
                maxDate: PantrixDate.today()
            )
            PantrixSelect(
                field: country,
                options: countries,
                label: String(localized: "Country"),
                placeholder: String(localized: "Choose")
            )
            PantrixCheckbox(field: terms, label: String(localized: "I accept the terms of use"))
            PantrixButton(String(localized: "Open account"), fullWidth: true, form: form, tagKey: "sign_up") {
                openAccount(for: email.value)
            }
        }
        .frame(maxWidth: 400)
    }

    private var countries: [PantrixSelectOption<String>] {
        [
            PantrixSelectOption(value: "TR", label: String(localized: "Türkiye")),
            PantrixSelectOption(value: "DE", label: String(localized: "Germany")),
            PantrixSelectOption(value: "NL", label: String(localized: "the Netherlands")),
            PantrixSelectOption(value: "GB", label: String(localized: "United Kingdom"))
        ]
    }

    private func openAccount(for email: String) {
        Task {
            await form.submit {
                try? await Task.sleep(for: .milliseconds(1200))
                log(String(localized: "Account opened: \(email)"))
            }
        }
    }
}

/// The app's own rule: a `PantrixRule` is a single function that gives what is wrong with a value, or nil. Here the
/// user name has three rules: at least three characters (`.minLength`), only a to z in lower case, digits and
/// underscores (`.matches`), and the app's own: the name must not be taken. The rules are tried in turn; the first that
/// fails gives the error.
///
/// "Check" checks the form by hand: `validateAll()` counts every field touched and checks it, and where one fails
/// `focusFirstError()` gives the focus to the first field in error. Type "admin", "pantrix" or "support" and try.
private struct FormOwnRuleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        let handle = form.field(
            "handle",
            "",
            .minLength(3, String(localized: "The user name must be at least 3 characters")),
            .matches("[a-z0-9_]+", String(localized: "Only a–z, digits and underscores")),
            .notTaken(String(localized: "This user name is taken"))
        )
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixTextField(
                field: handle,
                label: String(localized: "User name"),
                supportingText: String(localized: "For example ayse_42")
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            PantrixButton(String(localized: "Check"), variant: .outline, tagKey: "check_handle") {
                if form.validateAll() {
                    log(String(localized: "“\(handle.value)” is free"))
                } else {
                    form.focusFirstError()
                }
            }
        }
        .frame(maxWidth: 400)
    }
}

extension PantrixRule where Value == String {
    /// The app's own rule: a user name that is taken does not pass.
    fileprivate static func notTaken(_ message: String) -> PantrixRule {
        let taken: Set = ["admin", "pantrix", String(localized: "support")]
        return PantrixRule { taken.contains($0.lowercased()) ? message : nil }
    }
}

/// A comment row: what sends it is not a `PantrixButton` given a `form` but the icon button at the row's end.
/// `registerSubmit(for:perform:)` points the return key at its work; in a text field given a `form`, the key submits
/// the form with that work.
///
/// `isSubmitting` is true while the submission runs: a spinner stands in the icon button's place. When the work is done
/// `reset()` takes the field back to its start: a new comment begins empty and with no error. Try to send an empty
/// comment: the error shows, and the field has the focus.
private struct FormRegisterSubmitSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        let comment = form.field(
            "comment",
            "",
            .notBlank(String(localized: "Write something")),
            .maxLength(280, String(localized: "A comment can be at most 280 characters"))
        )
        HStack(alignment: .top, spacing: theme.spacing.sm) {
            PantrixTextField(
                field: comment,
                form: form,
                placeholder: String(localized: "Write a comment"),
                accessibilityLabel: String(localized: "Comment")
            )
            .submitLabel(.send)
            if form.isSubmitting {
                PantrixSpinner(accessibilityLabel: String(localized: "Sending")).frame(width: 44, height: 44)
            } else {
                PantrixIconButton(
                    .arrowForward,
                    accessibilityLabel: String(localized: "Send"),
                    variant: .solid,
                    tagKey: "send"
                ) {
                    send(comment)
                }
            }
        }
        .frame(maxWidth: 480)
        .registerSubmit(for: form) { send(comment) }
    }

    private func send(_ comment: PantrixFormField<String>) {
        Task {
            await form.submit {
                try? await Task.sleep(for: .milliseconds(1200))
                log(String(localized: "Sent: \(comment.value)"))
                form.reset()
            }
        }
    }
}

/// Reading the form's state: `isValid` says whether the form passes without showing any error; each field has its
/// `isValid()`, its `touched` and its `error`. The lines underneath change as you type.
///
/// "Bring the saved address" gives the fields another value with `reset(_:)`: as a record that comes from a server,
/// untouched and with no error. "Start over" takes every field back to its first value with `form.reset()`.
private struct FormStateAndResetSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var form = PantrixFormState()

    var body: some View {
        let street = form.field("street", "", .notBlank(String(localized: "Type the street")))
        let city = form.field("city", "", .notBlank(String(localized: "Type the city")))
        let postcode = form.field("postcode", "", .matches("[0-9]{5}", String(localized: "A postcode is five digits")))
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixTextField(field: street, label: String(localized: "Street"))
            PantrixTextField(field: city, label: String(localized: "City"))
            PantrixTextField(field: postcode, label: String(localized: "Postcode")).numberKeyboard()
            AddressState(form: form, fields: [street, city, postcode])
            FlowRow(spacing: theme.spacing.sm) {
                PantrixButton(
                    String(localized: "Bring the saved address"),
                    variant: .outline,
                    tagKey: "saved_address"
                ) {
                    street.reset("Atatürk Bulvarı 12")
                    city.reset("Ankara")
                    postcode.reset("06690")
                }
                PantrixButton(String(localized: "Start over"), variant: .text, tagKey: "start_over") { form.reset() }
            }
        }
        .frame(maxWidth: 400)
    }
}

/// What an address still lacks, and how many of its fields were touched and show an error.
private struct AddressState: View {
    @Environment(\.pantrixTheme) private var theme
    let form: PantrixFormState
    let fields: [PantrixFormField<String>]

    /// The names of the fields as they are said in a sentence, by their ids.
    private var names: [String: String] {
        [
            "street": String(localized: "street"),
            "city": String(localized: "city"),
            "postcode": String(localized: "postcode")
        ]
    }

    var body: some View {
        let missing = fields.filter { !$0.isValid() }.compactMap { names[$0.id] }.joined(separator: ", ")
        let touched = fields.count { $0.touched }
        let wrong = fields.count { $0.error != nil }
        PantrixText(
            form.isValid ? String(localized: "The address is complete") : String(localized: "Missing: \(missing)"),
            style: theme.typography.footnote,
            tagKey: "address_state"
        )
        PantrixText(
            String(localized: "Fields touched: \(touched) / \(fields.count), showing an error: \(wrong)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// A component that takes no `field` joins a form too: it is given a binding to the field's `value`, and the `error` is
/// written under it by hand. `pantrixFormField(_:)` says that it is the field, so that `focusFirstError()` finds it.
/// Here the delivery time is a `PantrixSegmentButton`, and no order is placed until one is chosen. A component that is
/// typed into also calls `onFocusLost()` when the focus leaves it.
///
/// Press "Place the order" without choosing a time: the error shows under the segments, and they are brought into view.
private struct FormBoundByHandSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    private var slots: [PantrixSegmentOption<String>] {
        [
            PantrixSegmentOption(value: "morning", label: String(localized: "Morning"), tagKey: "morning"),
            PantrixSegmentOption(value: "afternoon", label: String(localized: "Afternoon"), tagKey: "afternoon"),
            PantrixSegmentOption(value: "evening", label: String(localized: "Evening"), tagKey: "evening")
        ]
    }

    var body: some View {
        let slot = form.field("delivery", String?.none, .required(String(localized: "Choose a delivery time")))
        let note = form.field("note", "", .maxLength(80, String(localized: "A note can be at most 80 characters")))
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText(String(localized: "Delivery time"), style: theme.typography.footnote)
                PantrixSegmentButton(
                    options: slots,
                    selected: Bindable(slot).value,
                    fullWidth: false,
                    accessibilityLabel: String(localized: "Delivery time"),
                    tagKey: slot.id
                )
                .pantrixFormField(slot)
                if let error = slot.error {
                    PantrixText(error, style: theme.typography.footnote, color: theme.colors.danger.color)
                }
            }
            PantrixTextField(field: note, form: form, label: String(localized: "Note to the courier"))
            PantrixButton(String(localized: "Place the order"), form: form, tagKey: "order") {
                let chosen = slots.first { $0.value == slot.value }?.label ?? ""
                log(String(localized: "Order placed: \(chosen)"))
            }
        }
        .frame(maxWidth: 400)
    }
}
