import PantrixFoundation
import SwiftUI

/// A text field whose text is set smaller as it grows, drawn as a filled box with its label inside, as
/// `PantrixFilledTextField` is. It does all that `PantrixAutoResizeTextField` does.
///
/// ```swift
/// PantrixFilledAutoResizeTextField(text: $code, label: String(localized: "Code"), tagKey: "code")
/// ```
public struct PantrixFilledAutoResizeTextField<Leading: View, Trailing: View>: View {
    @Kept private var core: FieldCore<Leading, Trailing>

    /// - Parameters:
    ///   - text: The text, which is written as a person types.
    ///   - selection: What is selected, or where the caret stands, for a screen that moves it.
    ///   - readOnly: Whether the text can be read and copied, and not typed into.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name.
    ///   - placeholder: What stands in the field while it is empty, once the label has risen.
    ///   - supportingText: Help under the box, or the message while there is an error.
    ///   - error: Whether the text is wrong: the edge, the message and the caret turn to the danger role, and a screen
    ///     reader is told.
    ///   - showClearButton: Whether a field with a text has a button that empties it.
    ///   - maxLength: The most characters the text may have. An edit that passes it is turned down whole.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
    ///   - textStyle: The type the text is set in at its largest: the style's unless given.
    ///   - minFontSize: The smallest size it is set in: the theme's `footnote` unless given.
    ///   - singleLine: Whether the text is one line, or wraps and takes the return key as a new line.
    ///   - minLines: The least lines a field of several is tall.
    ///   - maxLines: The most lines a field of several is tall. A longer text scrolls inside.
    ///   - inputTransformation: What is done to a text as it is typed. A limit counts what is left of it.
    ///   - outputTransformation: How the text is shown while it stays as it is: its characters in their order, with
    ///     others between them, as a card's number is in groups of four.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field in place of its label, as a search field without
    ///     one needs.
    ///   - tagKey: The field's automation key: the field is `FilledAutoResizeTextField_<tagKey>`, and its button that
    ///     empties it `FilledAutoResizeTextFieldClear_<tagKey>`. Without one it has no tag.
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
        textStyle: PantrixTextStyle? = nil,
        minFontSize: CGFloat? = nil,
        singleLine: Bool = true,
        minLines: Int = 1,
        maxLines: Int = .max,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() }
    ) {
        core = FieldCore(
            "FilledAutoResizeTextField",
            text: text,
            error: error,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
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
                lines: FieldInput.lines(isOneLine: singleLine, minLines, maxLines),
                fit: FieldInput.Fit(style: textStyle, least: minFontSize)
            ),
            skin: .filled(style, colors),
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
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name.
    ///   - placeholder: What stands in the field while it is empty, once the label has risen.
    ///   - supportingText: Help under the box. The form's message takes its place while there is one.
    ///   - showClearButton: Whether a field with a text has a button that empties it.
    ///   - maxLength: The most characters the text may have. An edit that passes it is turned down whole.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
    ///   - textStyle: The type the text is set in at its largest: the style's unless given.
    ///   - minFontSize: The smallest size it is set in: the theme's `footnote` unless given.
    ///   - singleLine: Whether the text is one line, or wraps and takes the return key as a new line.
    ///   - minLines: The least lines a field of several is tall.
    ///   - maxLines: The most lines a field of several is tall. A longer text scrolls inside.
    ///   - inputTransformation: What is done to a text as it is typed. A limit counts what is left of it.
    ///   - outputTransformation: How the text is shown while it stays as it is: its characters in their order, with
    ///     others between them, as a card's number is in groups of four.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field in place of its label, as a search field without
    ///     one needs.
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
        textStyle: PantrixTextStyle? = nil,
        minFontSize: CGFloat? = nil,
        singleLine: Bool = true,
        minLines: Int = 1,
        maxLines: Int = .max,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() }
    ) {
        core = FieldCore(
            "FilledAutoResizeTextField",
            text: Bindable(field).value,
            field: field,
            form: form,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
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
                lines: FieldInput.lines(isOneLine: singleLine, minLines, maxLines),
                fit: FieldInput.Fit(style: textStyle, least: minFontSize)
            ),
            skin: .filled(style, colors),
            leading: leadingIcon(),
            trailing: trailingIcon(),
            tagKey: field.id
        )
    }

    public var body: some View { core }
}
