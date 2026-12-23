import PantrixFoundation
import SwiftUI

/// What is typed into a field that has a picker, as the field keeps it.
@Observable
@MainActor
final class PickerTyping {
    /// The digits, `0` to `9`, with no marks between them.
    var digits = ""
    /// Whether they are of the half of the day after noon, by a clock of twelve hours.
    var isAfterNoon = false
    /// The half a text that was put in names, until the field has taken it: `2:30 PM`, or a `P` by itself.
    var namedHalf: Bool?
}

/// One kind of field a value is typed into in digits and chosen from a picker: a day, a time. It says how the digits
/// read, what is wrong with them, and what its picker and its button are.
@MainActor
protocol PickerKind {
    associatedtype Value: Equatable
    associatedtype Picker: View
    associatedtype Beside: View

    /// Whether a value chosen in the picker closes it: a day does, a time's hour does not, its minute is to come.
    var closesOnChoice: Bool { get }
    /// What the button that opens the picker adds to the field's name in its tag.
    var buttonPart: String { get }
    var buttonIcon: PantrixVector { get }
    var presentation: PantrixDatePickerPresentation { get }

    /// The kind where the field stands: what it was not given comes from the theme's language and the screen's clock.
    func resolved(_ locale: PantrixLocale, _ clock: PantrixClock) -> Self

    /// What digits make.
    ///
    /// - Parameters:
    ///   - digits: The digits, `0` to `9`.
    ///   - isAfterNoon: The half of the day they are of.
    ///   - value: The field's value, for what of it is not typed.
    func read(_ digits: String, isAfterNoon: Bool, beside value: Value?) -> Typed<Value>
    /// The digits a value is typed as.
    func digits(of value: Value) -> String
    /// The half of the day a value is of, or nil for one that has none.
    func isAfterNoon(_ value: Value) -> Bool?
    /// Whether the field takes a value: one in its bounds.
    func takes(_ value: Value) -> Bool
    /// What is wrong with what is typed, or nil: a part only once the person is not at the field any more.
    func problem(_ typed: Typed<Value>, isEngaged: Bool, in strings: PantrixStrings) -> String?
    /// How the field takes its text, and shows it.
    func rules(_ typing: PickerTyping, _ strings: PantrixStrings) -> FieldRules
    /// What the field shows while it is empty: `DD/MM/YYYY`, `HH:MM`.
    func pattern(in strings: PantrixStrings) -> String
    /// The order of the parts in words, as a screen reader is told it: "Day, Month, Year".
    func partsSaid(in strings: PantrixStrings) -> String
    func buttonName(in strings: PantrixStrings) -> String

    /// The picker, handing on each value chosen in it.
    func picker(value: Value?, fills: Bool, tagKey: String?, choose: @escaping (Value) -> Void) -> Picker
    /// What stands in the box between the text and the button: a time's half of the day.
    func beside(isAfterNoon: Bool, isReadOnly: Bool, tag: String?, turn: @escaping () -> Void) -> Beside
}

/// What the caller put round a field's text.
struct PickerWords {
    var label: String?
    var placeholder: String?
    var supportingText: String?
    var error = false
    var showsClearButton = false
    var accessibilityLabel: String?
}
