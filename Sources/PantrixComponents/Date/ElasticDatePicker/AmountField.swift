import PantrixFoundation
import SwiftUI

/// The box an amount of a unit is typed into: the quick select's, a relative end's and the refresh's. It is written in
/// the language's own digits, as the rest of the picker is, whichever digits are typed.
struct AmountField: View {
    /// The amount it shows until one is typed.
    let amount: Int
    /// What is typed, in the digits `0` to `9`, or nil while nothing is.
    @Binding var typed: String?
    var error = false
    /// The room at its sides, where it is to be less than a field's own.
    var horizontalPadding: CGFloat?
    let name: String
    let tagKey: String?
    /// Runs after a digit is typed or deleted.
    var onType: () -> Void = {}
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixTextField(
            text: Binding {
                typed.map(strings.amount(typed:)) ?? strings.number(amount)
            } set: {
                typed = digits(of: $0)
                onType()
            },
            error: error,
            inputTransformation: PantrixInputTransformation { strings.amount(typed: $0) },
            style: horizontalPadding.map { PantrixTextFieldStyle(horizontalPadding: $0) },
            accessibilityLabel: name,
            tagKey: tagKey
        )
        .numberKeyboard(withReturnKey: true)
        .submitLabel(.done)
    }
}

extension PantrixStrings {
    /// What is typed into the box of an amount: its first four digits, of any script, in this language's own.
    func amount(typed text: String) -> String {
        digits(of: text).prefix(4).compactMap(\.wholeNumberValue).map { number($0) }.joined()
    }
}
