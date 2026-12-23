import PantrixFoundation
import SwiftUI

/// A field a time is typed in, in digits, or chosen from a picker that a button at the box's end opens.
///
/// It is drawn as a `PantrixFilledTextField` is and takes digits alone: the colon comes in by itself after the hour,
/// and a first digit that cannot start an hour is an hour of one digit, so `930` shows as `09:30`. While it is empty it
/// shows the pattern, `SS:DD` in Turkish and `HH:MM` in English. A time that is pasted written out is read as it is
/// written: `14:30`, `14.30`, `1430`, or `2:30 PM`. By a clock of twelve hours the half of the day stands in the box
/// beside the digits, as a button that turns it, and `A` and `P` typed in the field set it.
///
/// `value` is the time the field holds: a whole one that it takes, as it is typed or chosen, and nil while the field is
/// empty, half typed, or holds digits that make no time or one it does not take. The field keeps what is typed itself,
/// so a time that is half typed stays on the screen while `value` is nil.
///
/// The field says itself what is wrong with what is typed: digits that make no whole time, once the person has left it;
/// a time that the clock has not, 25 o'clock; and one before `minTime` or after `maxTime`. A value pressed in the
/// picker is the field's at once and leaves it open, so that the minute can be chosen after the hour.
///
/// ```swift
/// PantrixTimeFilledTextField(
///     value: $start,
///     label: String(localized: "Meeting start"),
///     minuteStep: 15,
///     tagKey: "start"
/// )
/// ```
public struct PantrixTimeFilledTextField<Leading: View>: View {
    @Kept private var core: PickerField<TimeKind, Leading>

    /// - Parameters:
    ///   - value: The time the field holds, or nil. One that is set to another time is written in, and nil empties a
    ///     field that holds one.
    ///   - readOnly: Whether the time can only be chosen from the picker, and not typed. A press on the box opens it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its picker's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box, where what the field itself finds wrong stands while there is any, or
    ///     the message while `error` is true.
    ///   - error: Whether the time is wrong for a reason of the caller's: one that is taken already.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minTime: The first time the field takes, or nil for no first. Where it is after `maxTime` the times run
    ///     past midnight, a night's.
    ///   - maxTime: The last time the field takes, or nil for no last.
    ///   - minuteStep: How many minutes apart the picker's minutes are, 1 to 60. A minute typed between them is
    ///     taken.
    ///   - is24Hour: Whether the hours of a day are counted, 00 to 23, or those of its halves, by a clock of twelve.
    ///   - presentation: What the picker opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The picker's own changes to the theme's `PantrixTimePickerStyle`.
    ///   - pickerColors: The picker's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - tagKey: The field's automation key: the field is `TimeFilledTextField_<tagKey>`, its button
    ///     `TimeFilledTextFieldClock_<tagKey>`, its half of the day `TimeFilledTextFieldPeriod_<tagKey>`, the one that
    ///     empties it `TimeFilledTextFieldClear_<tagKey>` and its picker `TimePicker_<tagKey>`. Without one they have
    ///     no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        value: Binding<PantrixTime?>,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        minTime: PantrixTime? = nil,
        maxTime: PantrixTime? = nil,
        minuteStep: Int = 1,
        is24Hour: Bool = true,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixTimePickerStyle? = nil,
        pickerColors: PantrixTimePickerColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "TimeFilledTextField",
            kind: TimeKind(
                clock: TimeOptions(
                    first: minTime,
                    last: maxTime,
                    step: minuteStep,
                    is24Hour: is24Hour,
                    style: pickerStyle,
                    colors: pickerColors,
                    tagKey: tagKey
                ),
                presentation: presentation
            ),
            value: value,
            isReadOnly: readOnly,
            words: PickerWords(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                error: error,
                showsClearButton: showClearButton,
                accessibilityLabel: accessibilityLabel
            ),
            skin: .filled(style, colors),
            leading: leadingIcon(),
            tagKey: tagKey
        )
    }

    /// Makes a field on a state its caller keeps.
    ///
    /// - Parameters:
    ///   - state: The digits typed and the time they make, for a caller that keeps them: its `text` tells a field
    ///     that is half typed from an empty one.
    ///   - readOnly: Whether the time can only be chosen from the picker, and not typed. A press on the box opens it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its picker's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box, where what the field itself finds wrong stands while there is any, or
    ///     the message while `error` is true.
    ///   - error: Whether the time is wrong for a reason of the caller's: one that is taken already.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minTime: The first time the field takes, or nil for no first. Where it is after `maxTime` the times run
    ///     past midnight, a night's.
    ///   - maxTime: The last time the field takes, or nil for no last.
    ///   - minuteStep: How many minutes apart the picker's minutes are, 1 to 60. A minute typed between them is
    ///     taken.
    ///   - is24Hour: Whether the hours of a day are counted, 00 to 23, or those of its halves, by a clock of twelve.
    ///   - presentation: What the picker opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The picker's own changes to the theme's `PantrixTimePickerStyle`.
    ///   - pickerColors: The picker's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - tagKey: The field's automation key: the field is `TimeFilledTextField_<tagKey>`, its button
    ///     `TimeFilledTextFieldClock_<tagKey>`, its half of the day `TimeFilledTextFieldPeriod_<tagKey>`, the one that
    ///     empties it `TimeFilledTextFieldClear_<tagKey>` and its picker `TimePicker_<tagKey>`. Without one they have
    ///     no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        state: PantrixTimeTextFieldState,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        minTime: PantrixTime? = nil,
        maxTime: PantrixTime? = nil,
        minuteStep: Int = 1,
        is24Hour: Bool = true,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixTimePickerStyle? = nil,
        pickerColors: PantrixTimePickerColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "TimeFilledTextField",
            kind: TimeKind(
                clock: TimeOptions(
                    first: minTime,
                    last: maxTime,
                    step: minuteStep,
                    is24Hour: is24Hour,
                    style: pickerStyle,
                    colors: pickerColors,
                    tagKey: tagKey
                ),
                presentation: presentation
            ),
            value: Bindable(state).time,
            typing: state.typing,
            isReadOnly: readOnly,
            words: PickerWords(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                error: error,
                showsClearButton: showClearButton,
                accessibilityLabel: accessibilityLabel
            ),
            skin: .filled(style, colors),
            leading: leadingIcon(),
            tagKey: tagKey
        )
    }

    /// Makes the field of a form, which shows the form's message and is in it by its name. The field is checked as the
    /// person leaves it; going to its picker and back is not leaving it.
    ///
    /// - Parameters:
    ///   - field: The form's field: its value is the time, its error the message under the box, and its name the
    ///     automation key. Digits that make no time leave the value nil, for a rule that a time is required.
    ///   - form: The form the return key submits, or nil where the key only puts the keyboard away.
    ///   - readOnly: Whether the time can only be chosen from the picker, and not typed. A press on the box opens it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its picker's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box. The form's message, and what the field itself finds wrong, take its
    ///     place.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minTime: The first time the field takes, or nil for no first. Where it is after `maxTime` the times run
    ///     past midnight, a night's.
    ///   - maxTime: The last time the field takes, or nil for no last.
    ///   - minuteStep: How many minutes apart the picker's minutes are, 1 to 60. A minute typed between them is
    ///     taken.
    ///   - is24Hour: Whether the hours of a day are counted, 00 to 23, or those of its halves, by a clock of twelve.
    ///   - presentation: What the picker opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The picker's own changes to the theme's `PantrixTimePickerStyle`.
    ///   - pickerColors: The picker's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        field: PantrixFormField<PantrixTime?>,
        form: PantrixFormState? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        showClearButton: Bool = false,
        minTime: PantrixTime? = nil,
        maxTime: PantrixTime? = nil,
        minuteStep: Int = 1,
        is24Hour: Bool = true,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixTimePickerStyle? = nil,
        pickerColors: PantrixTimePickerColors? = nil,
        accessibilityLabel: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "TimeFilledTextField",
            kind: TimeKind(
                clock: TimeOptions(
                    first: minTime,
                    last: maxTime,
                    step: minuteStep,
                    is24Hour: is24Hour,
                    style: pickerStyle,
                    colors: pickerColors,
                    tagKey: field.id
                ),
                presentation: presentation
            ),
            value: Bindable(field).value,
            field: field,
            form: form,
            isReadOnly: readOnly,
            words: PickerWords(
                label: label,
                placeholder: placeholder,
                supportingText: supportingText,
                showsClearButton: showClearButton,
                accessibilityLabel: accessibilityLabel
            ),
            skin: .filled(style, colors),
            leading: leadingIcon(),
            tagKey: field.id
        )
    }

    public var body: some View { core }
}
