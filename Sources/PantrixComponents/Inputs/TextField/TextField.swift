import PantrixFoundation
import SwiftUI

/// A field a person types a line of text in, or several: a box with its label over it and its help under it.
///
/// It is the system's own field: the keyboard, the caret, the selection and the corrections are iOS's, and SwiftUI's
/// modifiers say what the keyboard is and what its return key does.
///
/// ```swift
/// PantrixTextField(
///     text: $email,
///     label: String(localized: "Email"),
///     supportingText: problem,
///     error: problem != nil,
///     tagKey: "email"
/// )
/// .keyboardType(.emailAddress)
/// .textContentType(.emailAddress)
/// ```
public struct PantrixTextField<Leading: View, Trailing: View>: View {
    @Kept private var core: FieldCore<Leading, Trailing>

    /// - Parameters:
    ///   - text: The text, which is written as a person types.
    ///   - selection: What is selected, or where the caret stands, for a screen that moves it.
    ///   - readOnly: Whether the text can be read and copied, and not typed into.
    ///   - label: What the field is for, over the box. A screen reader hears it as the field's name.
    ///   - placeholder: What stands in the field while it is empty.
    ///   - supportingText: Help under the box, or the message while there is an error.
    ///   - error: Whether the text is wrong: the edge, the message and the caret turn to the danger role, and a screen
    ///     reader is told.
    ///   - showClearButton: Whether a field with a text has a button that empties it.
    ///   - maxLength: The most characters the text may have. An edit that passes it is turned down whole.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
    ///   - singleLine: Whether the text is one line, or wraps and takes the return key as a new line.
    ///   - minLines: The least lines a field of several is tall.
    ///   - maxLines: The most lines a field of several is tall. A longer text scrolls inside.
    ///   - inputTransformation: What is done to a text as it is typed. A limit counts what is left of it.
    ///   - outputTransformation: How the text is shown while it stays as it is: its characters in their order, with
    ///     others between them, as a card's number is in groups of four.
    ///   - style: This field's own changes to the theme's `PantrixTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field in place of its label, as a search field without
    ///     one needs.
    ///   - optional: Whether the label says that the field may stay empty.
    ///   - prefix: What stands before the text on the same line: `https://`.
    ///   - suffix: What follows the text at the box's end: `kg`.
    ///   - required: Whether the label says that the field has to be filled in.
    ///   - tagKey: The field's automation key: the field is `TextField_<tagKey>`, and its button that empties it
    ///     `TextFieldClear_<tagKey>`. Without one it has no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    ///   - trailingIcon: What stands in the slot after it.
    public init(
        text: Binding<String>,
        selection: Binding<TextSelection?>? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        maxLength: Int? = nil,
        showCharacterCount: Bool = true,
        singleLine: Bool = true,
        minLines: Int = 1,
        maxLines: Int = .max,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixTextFieldStyle? = nil,
        colors: PantrixTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        optional: Bool = false,
        prefix: String? = nil,
        suffix: String? = nil,
        required: Bool = false,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() }
    ) {
        core = FieldCore(
            "TextField",
            text: text,
            error: error,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
                isOptional: optional,
                isRequired: required,
                prefix: prefix,
                suffix: suffix,
                showsClearButton: showClearButton,
                countLimit: showCharacterCount ? maxLength : nil
            ),
            input: FieldInput(
                rules: FieldRules(
                    maxLength: maxLength,
                    input: inputTransformation?.transform,
                    output: outputTransformation?.transform
                ),
                selection: selection,
                isReadOnly: readOnly,
                lines: FieldInput.lines(isOneLine: singleLine, minLines, maxLines)
            ),
            skin: .outlined(style, colors),
            leading: leadingIcon(),
            trailing: trailingIcon(),
            tagKey: tagKey
        )
    }

    /// Makes the field of a form, which shows the form's message and is in it by its name.
    ///
    /// - Parameters:
    ///   - field: The form's field: its value is the text, its error the message under the box, and its name the
    ///     automation key.
    ///   - form: The form the return key submits, for its last field, or nil where the key only puts the keyboard away.
    ///   - readOnly: Whether the text can be read and copied, and not typed into.
    ///   - label: What the field is for, over the box. A screen reader hears it as the field's name.
    ///   - placeholder: What stands in the field while it is empty.
    ///   - supportingText: Help under the box. The form's message takes its place while there is one.
    ///   - showClearButton: Whether a field with a text has a button that empties it.
    ///   - maxLength: The most characters the text may have. An edit that passes it is turned down whole.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
    ///   - singleLine: Whether the text is one line, or wraps and takes the return key as a new line.
    ///   - minLines: The least lines a field of several is tall.
    ///   - maxLines: The most lines a field of several is tall. A longer text scrolls inside.
    ///   - inputTransformation: What is done to a text as it is typed. A limit counts what is left of it.
    ///   - outputTransformation: How the text is shown while it stays as it is: its characters in their order, with
    ///     others between them, as a card's number is in groups of four.
    ///   - style: This field's own changes to the theme's `PantrixTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field in place of its label, as a search field without
    ///     one needs.
    ///   - optional: Whether the label says that the field may stay empty.
    ///   - prefix: What stands before the text on the same line: `https://`.
    ///   - suffix: What follows the text at the box's end: `kg`.
    ///   - required: Whether the label says that the field has to be filled in.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    ///   - trailingIcon: What stands in the slot after it.
    public init(
        field: PantrixFormField<String>,
        form: PantrixFormState? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        showClearButton: Bool = false,
        maxLength: Int? = nil,
        showCharacterCount: Bool = true,
        singleLine: Bool = true,
        minLines: Int = 1,
        maxLines: Int = .max,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixTextFieldStyle? = nil,
        colors: PantrixTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        optional: Bool = false,
        prefix: String? = nil,
        suffix: String? = nil,
        required: Bool = false,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() }
    ) {
        core = FieldCore(
            "TextField",
            text: Bindable(field).value,
            field: field,
            form: form,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
                isOptional: optional,
                isRequired: required,
                prefix: prefix,
                suffix: suffix,
                showsClearButton: showClearButton,
                countLimit: showCharacterCount ? maxLength : nil
            ),
            input: FieldInput(
                rules: FieldRules(
                    maxLength: maxLength,
                    input: inputTransformation?.transform,
                    output: outputTransformation?.transform
                ),
                isReadOnly: readOnly,
                lines: FieldInput.lines(isOneLine: singleLine, minLines, maxLines)
            ),
            skin: .outlined(style, colors),
            leading: leadingIcon(),
            trailing: trailingIcon(),
            tagKey: field.id
        )
    }

    public var body: some View { core }
}
