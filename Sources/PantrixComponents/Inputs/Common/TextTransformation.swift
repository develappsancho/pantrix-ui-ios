/// What a field does to a text as a person types it: leaves out what does not belong in it, or writes it another way.
///
/// ```swift
/// PantrixTextField(text: $code, label: code, inputTransformation: .init { $0.filter(\.isNumber) })
/// ```
public struct PantrixInputTransformation {
    let transform: (String) -> String

    /// - Parameter transform: Gives the text the field holds for the one that was typed.
    public init(_ transform: @escaping (String) -> String) { self.transform = transform }
}

/// How a field shows a text that stays as it is: a card's number in groups of four, a phone's with its brackets.
///
/// What is shown has the text's own characters in their order, and others between them. The caret passes those by.
///
/// ```swift
/// PantrixTextField(text: $card, label: card, outputTransformation: .init { inGroups($0, of: 4) })
/// ```
public struct PantrixOutputTransformation {
    let transform: (String) -> String

    /// - Parameter transform: Gives what is shown for the text.
    public init(_ transform: @escaping (String) -> String) { self.transform = transform }
}
