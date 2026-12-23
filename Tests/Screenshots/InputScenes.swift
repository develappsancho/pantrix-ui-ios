import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var inputs: [Scene] {
        [
            Scene("PantrixTextField", hasFields: true) { TextFieldScene() },
            Scene("PantrixFilledTextField", hasFields: true, gaps: 6) { FilledTextFieldScene() },
            Scene("PantrixSecureTextField", hasFields: true) { SecureTextFieldScene() },
            Scene("PantrixFilledSecureTextField", hasFields: true) { FilledSecureTextFieldScene() },
            Scene("PantrixAutoResizeTextField", hasFields: true) { AutoResizeTextFieldScene() },
            Scene("PantrixFilledAutoResizeTextField", hasFields: true) { FilledAutoResizeTextFieldScene() },
            // Two of its texts are broken into lines at another word.
            Scene("PantrixAutoResizeTextFieldLines", hasFields: true, allowance: 0.01, gaps: 2) {
                AutoResizeTextFieldLinesScene()
            },
            Scene("PantrixFilledAutoResizeTextFieldLines", hasFields: true, gaps: 2) {
                FilledAutoResizeTextFieldLinesScene()
            },
            Scene("PantrixTextArea", hasFields: true, gaps: 1) { TextAreaScene() },
            Scene("PantrixFilledTextArea", hasFields: true, gaps: 8) { FilledTextAreaScene() }
        ]
    }
}

private struct FieldIcon: View {
    @Environment(\.pantrixTheme) private var theme
    let icon: PantrixVector
    var isFilled = false

    init(_ icon: PantrixVector, isFilled: Bool = false) {
        self.icon = icon
        self.isFilled = isFilled
    }

    var body: some View {
        let size =
            isFilled
            ? theme.style(PantrixFilledTextFieldStyle.self).iconSize : theme.style(PantrixTextFieldStyle.self).iconSize
        PantrixIcon(icon, size: size.map(theme.iconSize))
    }
}

/// Longer than three lines of a field.
private let note =
    "Mathematician, and the author of the first program written for a machine: a way to compute the numbers of "
    + "Bernoulli on the engine that Charles Babbage designed and never finished building."

private struct TextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixTextField(text: .constant(""), label: "Email", placeholder: "name@example.com")
            PantrixTextField(
                text: .constant("Ada Lovelace"),
                label: "Name",
                supportingText: "As it is on your card",
                showClearButton: true
            ) {
                FieldIcon(.person)
            }
            PantrixTextField(
                text: .constant("ada@"),
                label: "Email",
                supportingText: "Enter a valid email",
                error: true
            )
            PantrixTextField(
                text: .constant("Mathematician, and the author of the first program written for a machine."),
                label: "About you",
                supportingText: "Shown on your profile",
                maxLength: 120,
                singleLine: false,
                minLines: 3
            )
            PantrixTextField(
                text: .constant(""),
                placeholder: "Search orders",
                accessibilityLabel: "Search orders"
            ) {
                FieldIcon(.search)
            }
            .fixedSize()
            PantrixTextField(
                text: .constant("Pantrix Ltd"),
                label: "Disabled",
                supportingText: "Its label and its help are disabled with it"
            )
            .disabled(true)
            PantrixTextField(text: .constant("ORD-2026-0914"), readOnly: true, label: "Read-only")
            PantrixTextField(text: .constant("Istanbul"), label: "City", supportingText: "Held as a String")
        }
    }
}

private struct FilledTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFilledTextField(text: .constant(""), label: "Label")
            PantrixFilledTextField(text: .constant("Input text"), label: "Label")
            PantrixFilledTextField(
                text: .constant("ada@"),
                label: "Email",
                supportingText: "Enter a valid email",
                error: true
            )
            PantrixFilledTextField(text: .constant(""), label: "Label", error: true)
            PantrixFilledTextField(text: .constant("Input text"), label: "Disabled").disabled(true)
            PantrixFilledTextField(text: .constant("Ada Lovelace"), label: "Name", showClearButton: true) {
                FieldIcon(.person, isFilled: true)
            }
            PantrixFilledTextField(
                text: .constant(""),
                placeholder: "Search orders",
                accessibilityLabel: "Search orders"
            ) {
                FieldIcon(.search, isFilled: true)
            }
            .fixedSize()
            PantrixFilledTextField(text: .constant(""), label: "Label", singleLine: false, minLines: 3, maxLines: 3)
            PantrixFilledTextField(
                text: .constant(note),
                label: "About you",
                supportingText: "Shown on your profile",
                maxLength: 280,
                singleLine: false,
                minLines: 3,
                maxLines: 3
            )
        }
    }
}

private struct SecureTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixSecureTextField(text: .constant(""), label: "Password", placeholder: "At least 8 characters")
            PantrixSecureTextField(
                text: .constant("correct horse"),
                label: "Password",
                supportingText: "Drawn as dots, kept as typed"
            )
            PantrixSecureTextField(
                text: .constant("horse"),
                label: "Password",
                supportingText: "Use at least 8 characters",
                error: true
            )
            PantrixSecureTextField(text: .constant("123"), label: "Security code", showClearButton: true) {
            } trailingIcon: {
                FieldIcon(.info)
            }
            PantrixSecureTextField(text: .constant("1234"), label: "PIN", showRevealButton: false, maxLength: 6)
            PantrixSecureTextField(
                text: .constant("correct horse"),
                label: "Disabled",
                supportingText: "It has no button to show its text"
            )
            .disabled(true)
            PantrixSecureTextField(text: .constant("correct horse"), readOnly: true, label: "Read-only")
            PantrixTextField(text: .constant("correct horse"), label: "Shown by its caller")
        }
    }
}

private struct FilledSecureTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFilledSecureTextField(text: .constant(""), label: "Password")
            PantrixFilledSecureTextField(
                text: .constant("correct horse"),
                label: "Password",
                supportingText: "Drawn as dots, kept as typed"
            )
            PantrixFilledSecureTextField(
                text: .constant("horse"),
                label: "Password",
                supportingText: "Use at least 8 characters",
                error: true
            )
            PantrixFilledSecureTextField(text: .constant("123"), label: "Security code", showClearButton: true) {
            } trailingIcon: {
                FieldIcon(.info, isFilled: true)
            }
            PantrixFilledSecureTextField(text: .constant("1234"), label: "PIN", showRevealButton: false, maxLength: 6)
            PantrixFilledSecureTextField(text: .constant("correct horse"), label: "Disabled").disabled(true)
        }
    }
}

/// Amounts and a number that fit a line of a large type, and that do not.
private enum Amount {
    static let short = "1250"
    static let long = "1250000000000000,00"
    static let longest = "31415926535897932384626433832795028841971693993751058209749445923078"
    static let iban = "TR330006100519786457841326"
}

private struct AutoResizeTextFieldScene: View {
    var body: some View {
        PageFrame { theme in
            let large = theme.typography.headline
            PantrixAutoResizeTextField(text: .constant(Amount.short), label: "Amount", textStyle: large) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixAutoResizeTextField(
                text: .constant(Amount.long),
                label: "Amount",
                supportingText: "The same box, and a text drawn smaller",
                textStyle: large
            ) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixAutoResizeTextField(
                text: .constant(Amount.longest),
                label: "At its smallest",
                supportingText: "It scrolls from here",
                textStyle: large
            )
            PantrixAutoResizeTextField(
                text: .constant(""),
                label: "Reference",
                placeholder: "The code on your receipt",
                textStyle: large
            )
            PantrixAutoResizeTextField(
                text: .constant(Amount.iban),
                label: "IBAN",
                showClearButton: true,
                maxLength: Amount.iban.count
            ) {
                FieldIcon(.info)
            }
            PantrixAutoResizeTextField(
                text: .constant(Amount.long),
                label: "Amount",
                supportingText: "More than the account holds",
                error: true,
                textStyle: large
            )
            PantrixAutoResizeTextField(text: .constant(Amount.long), label: "Disabled", textStyle: large)
                .disabled(true)
        }
    }
}

private struct FilledAutoResizeTextFieldScene: View {
    var body: some View {
        PageFrame { theme in
            let large = theme.typography.headline
            PantrixFilledAutoResizeTextField(text: .constant(""), label: "Amount", textStyle: large)
            PantrixFilledAutoResizeTextField(text: .constant(Amount.short), label: "Amount", textStyle: large) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixFilledAutoResizeTextField(
                text: .constant(Amount.long),
                label: "Amount",
                supportingText: "The same box, and a text drawn smaller",
                textStyle: large
            ) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixFilledAutoResizeTextField(
                text: .constant(Amount.longest),
                label: "At its smallest",
                supportingText: "It scrolls from here",
                textStyle: large
            )
            PantrixFilledAutoResizeTextField(
                text: .constant(Amount.iban),
                label: "IBAN",
                showClearButton: true,
                maxLength: Amount.iban.count
            ) {
                FieldIcon(.info, isFilled: true)
            }
            PantrixFilledAutoResizeTextField(
                text: .constant(Amount.long),
                label: "Amount",
                supportingText: "More than the account holds",
                error: true,
                textStyle: large
            )
            PantrixFilledAutoResizeTextField(text: .constant(Amount.long), label: "Disabled", textStyle: large)
                .disabled(true)
        }
    }
}

private struct AutoResizeTextFieldLinesScene: View {
    var body: some View {
        PageFrame { theme in
            let title = theme.typography.title
            PantrixAutoResizeTextField(
                text: .constant("Leave it with the neighbour at number 12"),
                label: "Note",
                supportingText: "At its size, on the lines it takes",
                textStyle: title,
                singleLine: false,
                maxLines: 3
            )
            PantrixAutoResizeTextField(
                text: .constant(note),
                label: "Note",
                supportingText: "As tall as three lines, and a text set smaller",
                textStyle: title,
                singleLine: false,
                maxLines: 3
            )
            PantrixAutoResizeTextField(
                text: .constant(""),
                label: "Message",
                placeholder: note,
                textStyle: title,
                singleLine: false,
                minLines: 3,
                maxLines: 3
            )
            PantrixAutoResizeTextField(
                text: .constant(note),
                label: "At its smallest",
                supportingText: "It scrolls from here",
                singleLine: false,
                minLines: 2,
                maxLines: 2
            )
        }
    }
}

private struct FilledAutoResizeTextFieldLinesScene: View {
    var body: some View {
        PageFrame { theme in
            let title = theme.typography.title
            PantrixFilledAutoResizeTextField(
                text: .constant("Leave it with the neighbour at number 12"),
                label: "Note",
                supportingText: "At its size, on the lines it takes",
                textStyle: title,
                singleLine: false,
                maxLines: 3
            )
            PantrixFilledAutoResizeTextField(
                text: .constant(note),
                label: "Note",
                supportingText: "As tall as three lines, and a text set smaller",
                textStyle: title,
                singleLine: false,
                maxLines: 3
            )
            PantrixFilledAutoResizeTextField(
                text: .constant(""),
                placeholder: note,
                textStyle: title,
                singleLine: false,
                minLines: 3,
                maxLines: 3
            )
            PantrixFilledAutoResizeTextField(
                text: .constant(note),
                label: "At its smallest",
                supportingText: "It scrolls from here, and shows how far",
                singleLine: false,
                minLines: 2,
                maxLines: 2
            )
        }
    }
}

/// What the text areas hold.
private enum Remark {
    static let comment = "The new checkout reads well. Could the total stay in view while it scrolls?"
    static let tooLong = "Ships in two days, and the box is recyclable."
    static let lines = "Call before noon\nLeave it with the porter\nThe lift is out on Fridays\nRing twice"
    static let kept = "Approved by the finance team on 14 September."
}

private struct TextAreaScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixTextArea(text: .constant(""), label: "Comment", placeholder: "What did you think of it?")
            PantrixTextArea(
                text: .constant(Remark.comment),
                label: "Comment",
                supportingText: "Seen by the whole team",
                showClearButton: true,
                maxLength: 500,
                leadingIcon: { FieldIcon(.person) }
            )
            PantrixTextArea(text: .constant(Remark.tooLong), label: "Summary", minLines: 2, maxLength: 33)
            PantrixTextArea(text: .constant(Remark.lines), label: "Notes", maxLines: 3)
            PantrixTextArea(text: .constant(Remark.kept), label: "Disabled", minLines: 2).disabled(true)
            PantrixTextArea(text: .constant(Remark.kept), readOnly: true, label: "Read-only", minLines: 2)
        }
    }
}

private struct FilledTextAreaScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixFilledTextArea(text: .constant(""), label: "Comment")
            PantrixFilledTextArea(
                text: .constant(Remark.comment),
                label: "Comment",
                supportingText: "Seen by the whole team",
                showClearButton: true,
                maxLength: 500,
                leadingIcon: { FieldIcon(.person, isFilled: true) }
            )
            PantrixFilledTextArea(text: .constant(Remark.tooLong), label: "Summary", minLines: 2, maxLength: 33)
            PantrixFilledTextArea(text: .constant(Remark.lines), label: "Notes", maxLines: 3)
            PantrixFilledTextArea(text: .constant(Remark.kept), label: "Disabled", minLines: 2).disabled(true)
            PantrixFilledTextArea(text: .constant(Remark.kept), readOnly: true, label: "Read-only", minLines: 2)
        }
    }
}
