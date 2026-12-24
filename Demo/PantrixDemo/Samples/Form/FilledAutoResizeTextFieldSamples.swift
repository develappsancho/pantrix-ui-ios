import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text field whose label is inside its box and whose text gets smaller to stay in view: an amount, a card number, a
/// short note, in the filled text field's box. The text is as large as its style says while it fits the box; when it
/// does not, it is set as small as it takes to fit, and it grows back as it is deleted.
///
/// It does all that `PantrixAutoResizeTextField` does, in `PantrixFilledTextField`'s box. It takes the filled field's
/// `style` and `colors`: the filled fields are restyled together. It takes a binding to its text, and has another
/// initializer that takes a form's field.
///
/// - **The label inside the box.** At rest `label` stands in the text's place: in the `body` size, whatever the text's
///   style. With the focus, or while the field holds a text, it moves up to its own line above the text.
/// - **A box that does not change.** The box is as wide as its place, or as the frame it is given; a text that grows
///   longer does not widen it: it is set as small as it takes to fit, and grows back when it is shortened.
/// - **The largest size.** `textStyle` is the style of the text at its largest: a role of the theme's typography, such
///   as `title` for an amount. A large style makes the box taller only by what its label and one line of that style
///   need.
/// - **The smallest size.** `minFontSize` is the smallest the text gets, in points: the theme's `footnote` size unless
///   given. A text that still does not fit at that size scrolls, as the text of any field does.
/// - **Several lines.** With `singleLine: false` the box grows with its text from `minLines` to `maxLines`; from there
///   the box keeps its height, and the text is set smaller, its line spacing with it.
/// - **A fixed height.** With `minLines` and `maxLines` the same, the box is as tall whatever is in it, and the text is
///   fitted to that height.
/// - **Placeholder.** `placeholder` shows while the label is out of its place: while the field is empty and has the
///   focus. It is in the text's style, and where it is long it shrinks too.
/// - **Fill, outline and error.** At rest the box is filled and has no outline; it is outlined with the focus and in
///   error. `error` does not change the label's colour. A disabled field has no fill.
/// - **Two initializers.** The one that takes `text` writes what is typed into a binding to a `String`. The one that
///   takes a `field` is bound to a form's field.
/// - **Automation key.** With `tagKey` the field is named `FilledAutoResizeTextField_<tagKey>`, and its clear button
///   `FilledAutoResizeTextFieldClear_<tagKey>`. The field reports that it took the focus and that it was cleared, and
///   never its text.
enum FilledAutoResizeTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixFilledAutoResizeTextField", "PantrixFilledTextFieldStyle", "PantrixFilledTextFieldColors",
        "PantrixInputTransformation", "View.numberKeyboard", "PantrixFormState", "PantrixFormState.field",
        "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { FilledAutoResizeTextFieldPlainSample() },
        DemoExample("The text style and the box's height") { FilledAutoResizeTextFieldTextStyleSample() },
        DemoExample("The smallest size") { FilledAutoResizeTextFieldSmallestSizeSample() },
        DemoExample("An amount that is written to a model") { FilledAutoResizeTextFieldPaymentSample() },
        DemoExample("A field with a binding of its own") { FilledAutoResizeTextFieldCustomerNumberSample() },
        DemoExample("A reference code bound to a form") { FilledAutoResizeTextFieldReferenceFormSample() },
        DemoExample("An address of several lines") { FilledAutoResizeTextFieldDeliveryAddressSample() },
        DemoExample("Supporting text and error") { FilledAutoResizeTextFieldSupportingTextAndErrorSample() },
        DemoExample("Disabled and read-only") { FilledAutoResizeTextFieldDisabledAndReadOnlySample() },
        DemoExample("Its own colours and style") { FilledAutoResizeTextFieldOwnColorsAndStyleSample() }
    ]
}

/// The least there is to write: a binding to a `String` and a label. A field is as wide as its place; this one is held
/// to 280 points with SwiftUI's `frame`, and does not grow wider with its text. The account name is too long for that
/// box, so it is drawn smaller; and since the field holds a text, the label is on its own line above the text.
///
/// Delete the text: what is left grows back. Once the field is empty and loses the focus, the label comes down to the
/// text's place.
private struct FilledAutoResizeTextFieldPlainSample: View {
    @State private var account = "Yılmaz Mimarlık ve Mühendislik Limited Şirketi"

    var body: some View {
        PantrixFilledAutoResizeTextField(
            text: $account,
            label: String(localized: "Account name"),
            tagKey: "account_name"
        )
        .frame(maxWidth: 280)
    }
}

/// `textStyle` is the style of the text at its largest; without it the text is in the `body` size. A large style makes
/// the box taller only by what its label and one line of that style need: compare the first two fields.
///
/// The third field is empty and in the `display` style. Whatever the text's style, the label rests in the text's place
/// in the `body` size. Press the field: the label moves up, and the placeholder appears in the text's style.
private struct FilledAutoResizeTextFieldTextStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var small = "1250"
    @State private var large = "1250"
    @State private var largest = ""

    var body: some View {
        PantrixFilledAutoResizeTextField(
            text: $small,
            label: String(localized: "No style given"),
            tagKey: "style_body"
        )
        .numberKeyboard()
        PantrixFilledAutoResizeTextField(
            text: $large,
            label: String(localized: "In the title style"),
            textStyle: theme.typography.title,
            tagKey: "style_title"
        )
        .numberKeyboard()
        PantrixFilledAutoResizeTextField(
            text: $largest,
            label: String(localized: "In the display style, empty"),
            placeholder: "0",
            textStyle: theme.typography.display,
            tagKey: "style_display"
        )
        .numberKeyboard()
    }
}

/// Both fields hold the same name in the `title` style, in boxes held to 280 points, and the name fits neither. The
/// first is given no `minFontSize`: the text shrinks as far as the theme's `footnote` size. In the second it is never
/// set smaller than 16 points. `minFontSize` is for the usual type size: Dynamic Type makes it larger with the rest.
///
/// A text that still does not fit at its smallest size stops shrinking and scrolls, as the text of any field does.
private struct FilledAutoResizeTextFieldSmallestSizeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var company = "Yılmaz Mimarlık, Mühendislik ve Danışmanlık Limited Şirketi"

    var body: some View {
        Group {
            PantrixFilledAutoResizeTextField(
                text: $company,
                label: String(localized: "Not given: footnote size"),
                textStyle: theme.typography.title,
                tagKey: "smallest_default"
            )
            PantrixFilledAutoResizeTextField(
                text: $company,
                label: String(localized: "Smallest 16 points"),
                textStyle: theme.typography.title,
                minFontSize: 16,
                tagKey: "smallest_sp"
            )
        }
        .frame(maxWidth: 280)
    }
}

/// A payment amount, in the `headline` style. The text belongs to a model of the app's: the field is bound to its
/// property, `$payment.amount`, and every change is in the model as it is typed.
///
/// It goes both ways: a change made in the model shows in the field. The model here is kept in the example's `@State`,
/// and is gone with it; one that is to outlive the screen is made outside it and handed in.
///
/// The line below shows what the model holds, and the button reads from it too: it cannot be pressed until an amount
/// has arrived.
private struct FilledAutoResizeTextFieldPaymentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var payment = PaymentModel()

    var body: some View {
        PantrixFilledAutoResizeTextField(
            text: $payment.amount,
            label: String(localized: "Amount to pay"),
            placeholder: "0",
            supportingText: String(localized: "Shrinks as you type, grows back as you delete"),
            showClearButton: true,
            textStyle: theme.typography.headline,
            inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
            tagKey: "payment_amount",
            trailingIcon: { PantrixText(String(localized: "TL")) }
        )
        .numberKeyboard()
        PantrixText(
            String(localized: "In the model: amount \"\(payment.amount)\", digits: \(payment.amount.count)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "payment_state"
        )
        PantrixButton(String(localized: "Pay"), tagKey: "pay") { pay() }.disabled(!payment.isComplete)
    }

    private func pay() {
        Task { await snackbars?.show(String(localized: "\(payment.amount) TL paid"), tagKey: "payment_made") }
    }
}

/// What the payment form holds, and whether it is enough to pay.
@Observable
private final class PaymentModel {
    var amount = ""

    var isComplete: Bool { amount.contains { $0 != "0" } }
}

/// A customer number of twelve digits. The binding is made here with `Binding(get:set:)` and has the last word: it
/// keeps a change that is all digits, and one that is not it turns down whole, so the field does not show it either.
/// The supporting text is made from the `String` the caller holds.
///
/// After a change that was turned down the caret goes to the text's end. Where what does not belong can simply be left
/// out, `inputTransformation` is shorter: it does so before the text enters the field, and the caret keeps its place.
private struct FilledAutoResizeTextFieldCustomerNumberSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var number = ""

    var body: some View {
        let missing = 12 - number.count
        PantrixFilledAutoResizeTextField(
            text: digits,
            label: String(localized: "Customer number"),
            supportingText: missing == 0
                ? String(localized: "Number complete") : String(localized: "Digits to go: \(missing)"),
            maxLength: 12,
            showCharacterCount: false,
            textStyle: theme.typography.title,
            tagKey: "customer_number"
        )
        .numberKeyboard()
    }

    private var digits: Binding<String> {
        Binding {
            number
        } set: { typed in
            if typed.allSatisfy(\.isNumber) { number = typed }
        }
    }
}

/// The initializer that takes a `field` gets its value, its error and its name from its field in the form: leave the
/// code empty and move on, and the rule's message takes the place of the supporting text. In a field that is given
/// `form`, the keyboard's return key submits the form through the "Save reference" button.
///
/// The text of a field bound to a form is the value of the form's field: it does not have to be kept separately.
private struct FilledAutoResizeTextFieldReferenceFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixFilledAutoResizeTextField(
            field: form.field("reference", "", .notBlank(String(localized: "Enter a reference code"))),
            form: form,
            label: String(localized: "Reference code"),
            supportingText: String(localized: "The code on the receipt"),
            showClearButton: true,
            maxLength: 40
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        .submitLabel(.done)
        PantrixButton(String(localized: "Save reference"), form: form, tagKey: "save_reference") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Reference saved"), tagKey: "reference_saved")
        }
    }
}

/// A delivery address of several lines: with `singleLine: false` the field takes its lines as `minLines` and
/// `maxLines`. The box is two lines tall and grows to three; once the address passes three lines the box stays as it
/// is, and the text is set as small as it takes to fit, its line spacing with it.
///
/// The supporting text is made from the `String` the caller holds. Its limit is 240 characters; its count is hidden
/// with `showCharacterCount: false`.
private struct FilledAutoResizeTextFieldDeliveryAddressSample: View {
    @State private var address = ""

    var body: some View {
        PantrixFilledAutoResizeTextField(
            text: $address,
            label: String(localized: "Delivery address"),
            supportingText: address.allSatisfy(\.isWhitespace)
                ? String(localized: "Neighbourhood, street, house number")
                : String(localized: "Characters: \(address.count)"),
            showClearButton: true,
            maxLength: 240,
            showCharacterCount: false,
            singleLine: false,
            minLines: 2,
            maxLines: 3,
            tagKey: "delivery_address"
        )
        .textContentType(.fullStreetAddress)
    }
}

/// `supportingText` stands under the box. `error: true` outlines the box in the `danger` colour; the supporting text
/// and the caret turn to that colour too, and VoiceOver reads the message with the field's name. The label keeps its
/// own colour.
///
/// The field starts in error: the plate has lowercase letters. Type them again in capitals: the error goes. It is the
/// caller, not the field, that works out the error; here by reading `plate`.
private struct FilledAutoResizeTextFieldSupportingTextAndErrorSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var plate = "34 abc 1903"

    var body: some View {
        let hasLowercase = plate.contains(where: \.isLowercase)
        PantrixFilledAutoResizeTextField(
            text: $plate,
            label: String(localized: "Licence plate"),
            supportingText: hasLowercase
                ? String(localized: "Type the plate in capitals")
                : String(localized: "As written on the registration document"),
            error: hasLowercase,
            showClearButton: true,
            maxLength: 12,
            showCharacterCount: false,
            textStyle: theme.typography.title,
            tagKey: "plate"
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
    }
}

/// `.disabled(true)`, SwiftUI's own, takes the field's fill away: the field is drawn in the theme's disabled text
/// colour and takes no focus. Its text is still fitted to its box: the IBAN is in the `title` style, and is set smaller
/// in a box it does not fit.
///
/// With `readOnly: true` the field keeps its fill: its text can be selected and copied, by holding it; it just cannot
/// be changed.
private struct FilledAutoResizeTextFieldDisabledAndReadOnlySample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixFilledAutoResizeTextField(
            text: .constant("TR330006100519786457841326"),
            label: String(localized: "Saved IBAN"),
            supportingText: String(localized: "Disabled: in the title style, shrunk to fit"),
            textStyle: theme.typography.title,
            tagKey: "saved_iban"
        )
        .disabled(true)
        .frame(maxWidth: 360)
        PantrixFilledAutoResizeTextField(
            text: .constant("PX-2026-0914-TR-000187"),
            readOnly: true,
            label: String(localized: "Contract number"),
            supportingText: String(localized: "Read-only: it can be selected and copied"),
            textStyle: theme.typography.title,
            tagKey: "contract_no"
        )
        .frame(maxWidth: 360)
    }
}

/// This field takes the filled text field's `PantrixFilledTextFieldColors` and `PantrixFilledTextFieldStyle`: the
/// filled fields are restyled together.
///
/// The first field's fill, label, text, outline and caret are from the app's own purple; the fill with the focus was
/// not given, and is the theme's surface colour. The second's box is fully round:
/// `PantrixFilledTextFieldStyle(shape: .full)`. `textStyle` is the style of the text, `style` that of the box.
private struct FilledAutoResizeTextFieldOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var list = String(localized: "Summer 2026 Collection")
    @State private var coupon = "KP-48213"

    var body: some View {
        let own = theme.ownColor
        PantrixFilledAutoResizeTextField(
            text: $list,
            label: String(localized: "List name"),
            textStyle: theme.typography.title,
            colors: PantrixFilledTextFieldColors(
                container: own.container,
                focusedOutline: own.color,
                text: own.onContainer,
                label: own.onContainer,
                cursor: own.color
            ),
            tagKey: "own_colors"
        )
        PantrixFilledAutoResizeTextField(
            text: $coupon,
            label: String(localized: "Coupon"),
            textStyle: theme.typography.title,
            style: PantrixFilledTextFieldStyle(shape: .full),
            tagKey: "pill"
        )
    }
}
