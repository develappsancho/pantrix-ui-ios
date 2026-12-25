import PantrixFoundation
import SwiftUI

/// A box for a text of several lines drawn filled, with its label inside, as `PantrixFilledTextField` is. It does all
/// that `PantrixTextArea` does.
///
/// ```swift
/// PantrixFilledTextArea(text: $note, label: String(localized: "Note"), tagKey: "note")
/// ```
public struct PantrixFilledTextArea<Leading: View, Trailing: View>: View {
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
    ///   - minLines: The least lines the box is tall.
    ///   - maxLines: The most lines the box is tall. A longer text scrolls inside.
    ///   - maxLength: The most characters the text is to have. What an edit that passes it does is said by `overLimit`.
    ///   - overLimit: Whether the text may pass `maxLength`, and then says that it is too long, or stops there.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
    ///   - inputTransformation: What is done to a text as it is typed. A limit counts what is left of it.
    ///   - outputTransformation: How the text is shown while it stays as it is: its characters in their order, with
    ///     others between them, as a card's number is in groups of four.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field in place of its label, as a search field without
    ///     one needs.
    ///   - tagKey: The field's automation key: the field is `FilledTextArea_<tagKey>`, and its button that empties it
    ///     `FilledTextAreaClear_<tagKey>`. Without one it has no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    ///   - trailingIcon: What stands in the slot after it.
    ///   - onSubmit: What `⌘↩` does while the field has the focus, or nil. The return key alone makes a new line. It
    ///     is written with its name: a closure after the call is the `leadingIcon`.
    public init(
        text: Binding<String>,
        selection: Binding<TextSelection?>? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        minLines: Int = 3,
        maxLines: Int = 8,
        maxLength: Int? = nil,
        overLimit: PantrixTextLimit = .allow,
        showCharacterCount: Bool = true,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() },
        onSubmit: (() -> Void)? = nil
    ) {
        core = FieldCore(
            "FilledTextArea",
            text: text,
            error: error,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
                showsClearButton: showClearButton,
                countLimit: showCharacterCount ? maxLength : nil,
                countsInWords: true
            ),
            input: FieldInput(
                rules: FieldRules(
                    maxLength: overLimit == .block ? maxLength : nil,
                    input: inputTransformation?.transform,
                    output: outputTransformation?.transform
                ),
                selection: selection,
                isReadOnly: readOnly,
                lines: FieldInput.lines(isOneLine: false, minLines, maxLines),
                softLimit: overLimit == .allow ? maxLength : nil,
                onSubmit: onSubmit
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
    ///   - form: The form `⌘↩` submits, where there is no `onSubmit`, or nil.
    ///   - readOnly: Whether the text can be read and copied, and not typed into.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name.
    ///   - placeholder: What stands in the field while it is empty, once the label has risen.
    ///   - supportingText: Help under the box. The form's message takes its place while there is one.
    ///   - showClearButton: Whether a field with a text has a button that empties it.
    ///   - minLines: The least lines the box is tall.
    ///   - maxLines: The most lines the box is tall. A longer text scrolls inside.
    ///   - maxLength: The most characters the text is to have. What an edit that passes it does is said by `overLimit`.
    ///   - overLimit: Whether the text may pass `maxLength`, and then says that it is too long, or stops there.
    ///   - showCharacterCount: Whether a field with a limit shows how many characters there are.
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
    ///   - onSubmit: What `⌘↩` does while the field has the focus, or nil. The return key alone makes a new line. It
    ///     is written with its name: a closure after the call is the `leadingIcon`.
    public init(
        field: PantrixFormField<String>,
        form: PantrixFormState? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        showClearButton: Bool = false,
        minLines: Int = 3,
        maxLines: Int = 8,
        maxLength: Int? = nil,
        overLimit: PantrixTextLimit = .allow,
        showCharacterCount: Bool = true,
        inputTransformation: PantrixInputTransformation? = nil,
        outputTransformation: PantrixOutputTransformation? = nil,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() },
        onSubmit: (() -> Void)? = nil
    ) {
        core = FieldCore(
            "FilledTextArea",
            text: Bindable(field).value,
            field: field,
            form: form,
            parts: FieldParts(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                accessibilityLabel: accessibilityLabel,
                showsClearButton: showClearButton,
                countLimit: showCharacterCount ? maxLength : nil,
                countsInWords: true
            ),
            input: FieldInput(
                rules: FieldRules(
                    maxLength: overLimit == .block ? maxLength : nil,
                    input: inputTransformation?.transform,
                    output: outputTransformation?.transform
                ),
                isReadOnly: readOnly,
                lines: FieldInput.lines(isOneLine: false, minLines, maxLines),
                softLimit: overLimit == .allow ? maxLength : nil,
                onSubmit: onSubmit
            ),
            skin: .filled(style, colors),
            leading: leadingIcon(),
            trailing: trailingIcon(),
            tagKey: field.id
        )
    }

    public var body: some View { core }
}
