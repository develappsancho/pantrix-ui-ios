import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text field whose text gets smaller to stay in view: an amount, a card number, a short note; anything that is read
/// whole. The text is as large as its style says while it fits the box; when it does not, it gets as small as it takes
/// to fit, and it grows back as it is deleted. The box does not grow wider with its text.
///
/// Its label, its box and its supporting text are those of `PantrixTextField`, and it takes that component's `style`
/// and `colors`. It takes a binding to its text, and has another initializer that takes a form's field.
///
/// - **A box that does not change.** The box is as wide as its place, or as the frame it is given; a text that grows
///   longer does not widen it, but gets as small as it takes to fit.
/// - **The largest size.** `textStyle` is the style of the text at its largest: a role of the theme's typography, such
///   as `headline` for an amount. It is `body` unless given. A box too short for the style grows to hold a line of it.
/// - **The smallest size.** `minFontSize` is the smallest the text gets, in points: the theme's `footnote` size unless
///   given. Dynamic Type makes both sizes larger. A text that still does not fit at its smallest scrolls, as the text
///   of any field does.
/// - **Several lines.** With `singleLine: false` the text wraps, and the box grows with it from `minLines` to
///   `maxLines`. From there the box keeps its height, and the text is set smaller, its line spacing with it.
/// - **A fixed height.** With `minLines` and `maxLines` the same, the box is as tall whatever is in it, and the text is
///   fitted to that height. Without `maxLines` the box grows with its text, and nothing is set smaller.
/// - **What is fitted is the text as it is shown.** The thousands separators that an `outputTransformation` adds only
///   for display count too. The placeholder is in the text's style, and where it is long it shrinks too.
/// - **It is the text's size that gets smaller.** Nothing is drawn smaller than it is: the caret, a selection and its
///   handles are those of the size the text is in.
/// - **Two initializers.** The one that takes `text` writes what is typed into a binding to a `String`. The one that
///   takes a `field` is bound to a form's field.
/// - **What comes from the text field.** `label`, `placeholder`, `supportingText`, `error`, the icons,
///   `showClearButton`, `maxLength` and the transformations are as they are in the text field, and so are SwiftUI's own
///   modifiers for the keyboard.
/// - **Automation.** With `tagKey` the field is named `AutoResizeTextField_<tagKey>`, and its clear button
///   `AutoResizeTextFieldClear_<tagKey>`. The field reports that it took the focus and that it was cleared, and never
///   its text.
enum AutoResizeTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixAutoResizeTextField", "PantrixTextFieldStyle", "PantrixTextFieldColors", "PantrixInputTransformation",
        "PantrixOutputTransformation", "View.numberKeyboard", "PantrixFormState", "PantrixFormState.field",
        "PantrixRule"
    ]

    static let examples = [
        DemoExample("At its plainest") { AutoResizeTextFieldPlainSample() },
        DemoExample("An amount set large") { AutoResizeTextFieldAmountSample() },
        DemoExample("The smallest size") { AutoResizeTextFieldSmallestSizeSample() },
        DemoExample("A field with a binding of its own") { AutoResizeTextFieldCardNumberSample() },
        DemoExample("An IBAN bound to a form") { AutoResizeTextFieldIbanFormSample() },
        DemoExample("A note of several lines") { AutoResizeTextFieldCourierNoteSample() },
        DemoExample("A field of a fixed height") { AutoResizeTextFieldCardMessageSample() },
        DemoExample("Supporting text and error") { AutoResizeTextFieldSupportingTextAndErrorSample() },
        DemoExample("Read-only and disabled") { AutoResizeTextFieldReadOnlyAndDisabledSample() },
        DemoExample("Its own colours and style") { AutoResizeTextFieldOwnColorsAndStyleSample() }
    ]
}

/// The least it takes: a binding to a `String` and a label. A field is as wide as its place; this one is held to 280
/// points with SwiftUI's `frame`, and does not grow wider with its text. The address is too long for that box, so it is
/// drawn in a smaller size.
///
/// Keep typing: the text shrinks down to its smallest size, the theme's `footnote` size; there it stops shrinking and
/// scrolls, as the text of any field does. Delete: the text grows back, but not past its style's size, here `body`.
private struct AutoResizeTextFieldPlainSample: View {
    @State private var address = "Atatürk Bulvarı No: 125, Daire 14, Çankaya"

    var body: some View {
        PantrixAutoResizeTextField(text: $address, label: String(localized: "Address"), tagKey: "plain_address")
            .frame(maxWidth: 280)
    }
}

/// The amount of a money transfer, in the theme's largest style: `textStyle: theme.typography.display`. A few digits
/// fill the box; with the ones that follow, the digits get as small as it takes to fit, and the box keeps both its
/// width and its height. The box is tall enough to hold a line of this style.
///
/// Its keyboard is the decimal one, an input transformation leaves out what is not part of an amount, and an output
/// transformation puts in the dots between the thousands only for display. What is fitted is the text as it is drawn:
/// the dots count too.
///
/// The text is read when it is used: `amount`, when the button is pressed. What is read is the text that was typed; the
/// dots added for display are no part of it.
private struct AutoResizeTextFieldAmountSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var amount = ""

    var body: some View {
        PantrixAutoResizeTextField(
            text: $amount,
            label: String(localized: "Amount"),
            placeholder: "0",
            supportingText: String(localized: "Shrinks as you type, grows back as you delete"),
            showClearButton: true,
            textStyle: theme.typography.display,
            inputTransformation: .moneyAmount,
            outputTransformation: .groupedInThousands,
            tagKey: "transfer_amount",
            trailingIcon: { PantrixText(String(localized: "TL")) }
        )
        .numberKeyboard(decimal: true)
        PantrixButton(String(localized: "Send"), tagKey: "send_amount") { send() }
    }

    private func send() {
        let message =
            amount.isEmpty
            ? String(localized: "Enter an amount") : String(localized: "\(amount) TL will be sent")
        Task { await snackbars?.show(message, tagKey: "amount_read") }
    }
}

extension PantrixInputTransformation {
    /// Keeps an amount: up to twelve digits and, after a comma, two more. The decimal keyboard writes a dot in some
    /// regions, which becomes a comma; the dots between a pasted amount's thousands are left out.
    fileprivate static let moneyAmount = PantrixInputTransformation { typed in
        let endsInADot = typed.wholeMatch(of: /\d*\.\d{0,2}/) != nil
        let parts = (endsInADot ? typed.replacing(".", with: ",") : typed)
            .split(separator: ",", maxSplits: 1, omittingEmptySubsequences: false)
            .map { $0.filter(\.isNumber) }
        let whole = String(parts[0].prefix(12))
        return parts.count > 1 ? "\(whole),\(parts[1].prefix(2))" : whole
    }
}

extension PantrixOutputTransformation {
    /// Puts dots between the thousands of an amount: `1250000,50` is shown as `1.250.000,50`. The dots are only drawn
    /// and are not in the text.
    fileprivate static let groupedInThousands = PantrixOutputTransformation { amount in
        let whole = amount.prefix { $0 != "," }
        let grouped = whole.enumerated().map { place, digit in
            place > 0 && (whole.count - place).isMultiple(of: 3) ? ".\(digit)" : "\(digit)"
        }
        return grouped.joined() + amount.dropFirst(whole.count)
    }
}

/// All three fields hold the same address in the `title` style, in boxes held to 280 points. The address fits none of
/// them, so each is down to its own smallest size. The first is given no `minFontSize`: the text shrinks down to the
/// theme's `footnote` size. In the second the smallest size is 14 points. In the third it is worked out from the style:
/// eight tenths of its own size.
///
/// A text that still does not fit at its smallest size stops shrinking and scrolls, as the text of any field does. With
/// a `minFontSize` at the style's own size or above it, the text never shrinks.
private struct AutoResizeTextFieldSmallestSizeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var address = "Atatürk Bulvarı No: 125, Daire 14, Kızılay Mahallesi, Çankaya, Ankara"

    var body: some View {
        let title = theme.typography.title
        Group {
            PantrixAutoResizeTextField(
                text: $address,
                label: String(localized: "Not given: footnote size"),
                textStyle: title,
                tagKey: "smallest_default"
            )
            PantrixAutoResizeTextField(
                text: $address,
                label: String(localized: "Smallest 14 points"),
                textStyle: title,
                minFontSize: 14,
                tagKey: "smallest_sp"
            )
            PantrixAutoResizeTextField(
                text: $address,
                label: String(localized: "Smallest 0.8 of the style's size"),
                textStyle: title,
                minFontSize: title.size.map { $0 * 0.8 },
                tagKey: "smallest_em"
            )
        }
        .frame(maxWidth: 280)
    }
}

/// A card number of sixteen digits. The binding is made here with `Binding(get:set:)` and has the last word: it keeps a
/// change that is all digits, and one that is not it turns down whole, so the field does not show it either. The
/// supporting text is made from the `String` the caller holds.
///
/// The text is in the `title` style, and shrinks in a box it does not fit. Its smallest size is the label size
/// (`minFontSize: theme.typography.label.size`): the number is never set smaller than that. The placeholder is in the
/// text's style too.
private struct AutoResizeTextFieldCardNumberSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var number = ""

    var body: some View {
        let missing = 16 - number.count
        PantrixAutoResizeTextField(
            text: digits,
            label: String(localized: "Card number"),
            placeholder: "0000000000000000",
            supportingText: missing == 0
                ? String(localized: "Number complete") : String(localized: "Digits to go: \(missing)"),
            maxLength: 16,
            showCharacterCount: false,
            textStyle: theme.typography.title,
            minFontSize: theme.typography.label.size,
            tagKey: "card_number"
        )
        .numberKeyboard()
        .textContentType(.creditCardNumber)
    }

    private var digits: Binding<String> {
        Binding {
            number
        } set: { typed in
            if typed.allSatisfy(\.isNumber) { number = typed }
        }
    }
}

/// The initializer that takes a `field` gets its value, its error and its name from its field in the form: if the focus
/// leaves while the IBAN is incomplete, the rule's message takes the place of the supporting text. In a field that is
/// given `form`, the keyboard's return key submits the form through the "Save IBAN" button. The text of a field bound
/// to a form is the value of the form's field: it does not have to be kept separately.
///
/// Twenty-six characters in the `callout` style do not fit a narrow box: the text shrinks, and the whole IBAN stays in
/// view.
private struct AutoResizeTextFieldIbanFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixAutoResizeTextField(
            field: form.field(
                "iban",
                "",
                .matches(#"TR\d{24}"#, String(localized: "Enter a 26-character IBAN that starts with TR"))
            ),
            form: form,
            label: String(localized: "IBAN"),
            placeholder: "TR000000000000000000000000",
            supportingText: String(localized: "Long as it is, all of it stays in view"),
            showClearButton: true,
            maxLength: 26,
            textStyle: theme.typography.callout
        )
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        .submitLabel(.done)
        PantrixButton(String(localized: "Save IBAN"), form: form, tagKey: "save_iban") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "IBAN saved"), tagKey: "iban_saved")
        }
    }
}

/// With `singleLine: false`, `minLines: 2` and `maxLines: 4` the text wraps: the box is two lines tall, and grows with
/// the text to four lines. Once the note passes four lines the box stays as it is, and the text gets as small as it
/// takes to fit, its line spacing with it. The return key starts a new line.
///
/// The text is read when it is used: `note`, when the button is pressed.
private struct AutoResizeTextFieldCourierNoteSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var note = ""

    var body: some View {
        PantrixAutoResizeTextField(
            text: $note,
            label: String(localized: "Note for the courier"),
            placeholder: String(localized: "Don't ring the bell, leave it at the door"),
            supportingText: String(localized: "Grows to four lines, then the text shrinks"),
            showClearButton: true,
            maxLength: 280,
            singleLine: false,
            minLines: 2,
            maxLines: 4,
            tagKey: "courier_note"
        )
        PantrixButton(String(localized: "Save note"), tagKey: "save_note") { save() }
    }

    private func save() {
        let message =
            note.allSatisfy(\.isWhitespace)
            ? String(localized: "Write a note") : String(localized: "Note saved. Characters: \(note.count)")
        Task { await snackbars?.show(message, tagKey: "note_saved") }
    }
}

/// A message written on a gift card, in a field of a fixed height: `minLines` and `maxLines` are both four, and the box
/// is just as tall while the message is short. The text starts in the `title` style; when it does not fit the box it
/// goes down to the largest size in which all of it is in view, and it grows back as it is deleted.
///
/// The height is that of four lines of the text at its largest. A smaller text has more than four lines in it.
private struct AutoResizeTextFieldCardMessageSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var message = String(
        localized: """
            Happy birthday! May the year ahead bring you health, happiness and plenty of joy. \
            Here's to many more good years together.
            """
    )

    var body: some View {
        PantrixAutoResizeTextField(
            text: $message,
            label: String(localized: "Card message"),
            supportingText: String(localized: "The field's height is fixed: the text shrinks to fit"),
            showClearButton: true,
            maxLength: 280,
            textStyle: theme.typography.title,
            singleLine: false,
            minLines: 4,
            maxLines: 4,
            tagKey: "card_message"
        )
    }
}

/// `supportingText` stands under the box. `error: true` turns the border, the label, the supporting text and the caret
/// to the `danger` role, and VoiceOver reads the message with the field's name. The field starts in error: 75.000 is
/// over the daily limit. Delete a digit: the error goes.
///
/// It is the caller that works out the error, not the field; here by reading `amount`. What is read is the digits that
/// were typed: the dots between the thousands are only drawn.
private struct AutoResizeTextFieldSupportingTextAndErrorSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var amount = "75000"

    var body: some View {
        let isOverLimit = (Int(amount) ?? 0) > 50_000
        PantrixAutoResizeTextField(
            text: $amount,
            label: String(localized: "Amount to withdraw"),
            supportingText: isOverLimit
                ? String(localized: "Over the daily limit: 50.000 TL at most")
                : String(localized: "Daily limit 50.000 TL"),
            error: isOverLimit,
            showClearButton: true,
            maxLength: 9,
            showCharacterCount: false,
            textStyle: theme.typography.headline,
            inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
            outputTransformation: .groupedInThousands,
            tagKey: "withdrawal",
            trailingIcon: { PantrixText(String(localized: "TL")) }
        )
        .numberKeyboard()
    }
}

/// A field with `readOnly: true` cannot be typed into, but its text can be selected and copied: hold it. The balance is
/// in the `headline` style and is shown with the dots between its thousands; in a box it does not fit, it shrinks as it
/// does in a field that can be typed into.
///
/// A field with `.disabled(true)`, SwiftUI's own, is drawn in the theme's disabled colours and takes no focus. Its text
/// is still fitted to its box.
private struct AutoResizeTextFieldReadOnlyAndDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixAutoResizeTextField(
            text: .constant("125000000000000,00"),
            readOnly: true,
            label: String(localized: "Balance"),
            supportingText: String(localized: "Read-only: in the headline style, shrunk to fit"),
            textStyle: theme.typography.headline,
            outputTransformation: .groupedInThousands,
            tagKey: "balance",
            trailingIcon: { PantrixText(String(localized: "TL")) }
        )
        .frame(maxWidth: 360)
        PantrixAutoResizeTextField(
            text: .constant("4543 60** **** 0719"),
            label: String(localized: "Saved card"),
            supportingText: String(localized: "Disabled: cannot be changed for this payment"),
            textStyle: theme.typography.title,
            tagKey: "saved_card"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// This field has no style or colours of its own: it takes the `PantrixTextFieldColors` and the `PantrixTextFieldStyle`
/// of `PantrixTextField`. A product that restyles its text fields restyles this one with them.
///
/// In the first field the text, the focused border and the caret are the app's own purple. The second field's box is
/// fully round: `PantrixTextFieldStyle(shape: .full)`. `textStyle` and `style` are two different things: the first is
/// the text's style, the second the box's.
private struct AutoResizeTextFieldOwnColorsAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var campaign = String(localized: "2026 Spring Campaign")
    @State private var tracking = "PX-2026-0914"

    var body: some View {
        let own = theme.ownColor
        PantrixAutoResizeTextField(
            text: $campaign,
            label: String(localized: "Campaign name"),
            textStyle: theme.typography.title,
            colors: PantrixTextFieldColors(focusedBorder: own.color, text: own.color, cursor: own.color),
            tagKey: "own_colors"
        )
        PantrixAutoResizeTextField(
            text: $tracking,
            label: String(localized: "Tracking number"),
            textStyle: theme.typography.title,
            style: PantrixTextFieldStyle(shape: .full),
            tagKey: "pill"
        )
    }
}
