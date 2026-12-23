import PantrixFoundation
import SwiftUI

/// A field a day is typed in, in digits, or chosen from a calendar that a button at the box's end opens.
///
/// It is drawn as a `PantrixFilledTextField` is and takes digits alone: the format's mark comes in by itself as each
/// part of the day is whole, so `18102026` shows as `18.10.2026` in Turkish and `10182026` as `10/18/2026` in American
/// English. While it is empty it shows the pattern, `GG.AA.YYYY` or `MM/DD/YYYY`. A day that is pasted written out is
/// read as it is written, in the format's order or else with the year first.
///
/// `value` is the day the field holds: a whole one that it takes, as it is typed or chosen, and nil while the field is
/// empty, half typed, or holds digits that make no day or one it does not take. The field keeps what is typed itself,
/// so a day that is half typed stays on the screen while `value` is nil.
///
/// The field says itself what is wrong with what is typed: digits that make no whole day, once the person has left it;
/// a day that the calendar has not, the 31st of February; and one before `minDate`, after `maxDate` or that
/// `isDateEnabled` turns down. A day pressed in the calendar is the field's at once and closes it.
///
/// ```swift
/// PantrixDateFilledTextField(
///     value: $birthday,
///     label: String(localized: "Birthday"),
///     maxDate: PantrixDate.today(),
///     tagKey: "birthday"
/// )
/// ```
public struct PantrixDateFilledTextField<Leading: View>: View {
    @Kept private var core: PickerField<DateKind, Leading>

    /// - Parameters:
    ///   - value: The day the field holds, or nil. One that is set to another day is written in, and nil empties a
    ///     field that holds one.
    ///   - readOnly: Whether the day can only be chosen from the calendar, and not typed. A press on the box opens
    ///     it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its calendar's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box, where what the field itself finds wrong stands while there is any, or
    ///     the message while `error` is true.
    ///   - error: Whether the day is wrong for a reason of the caller's: one that is taken already.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minDate: The first day the field takes, or nil for no first. Not after `maxDate`.
    ///   - maxDate: The last day the field takes, or nil for no last.
    ///   - isDateEnabled: Whether the field takes a day between the two, or nil for every one.
    ///   - firstDayOfWeek: The day the calendar's weeks start on, 1 for Monday to 7 for Sunday: the language's unless
    ///     given.
    ///   - today: The day the calendar marks as today: the one the screen's clock shows unless given.
    ///   - format: The order the parts are typed in and the mark between them: the language's and its region's unless
    ///     given.
    ///   - presentation: What the calendar opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The calendar's own changes to the theme's `PantrixDatePickerStyle`.
    ///   - pickerColors: The calendar's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - tagKey: The field's automation key: the field is `DateFilledTextField_<tagKey>`, its button
    ///     `DateFilledTextFieldCalendar_<tagKey>`, the one that empties it `DateFilledTextFieldClear_<tagKey>` and its
    ///     calendar `DatePicker_<tagKey>`. Without one they have no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        value: Binding<PantrixDate?>,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        isDateEnabled: ((PantrixDate) -> Bool)? = nil,
        firstDayOfWeek: Int? = nil,
        today: PantrixDate? = nil,
        format: PantrixDateFieldFormat? = nil,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixDatePickerStyle? = nil,
        pickerColors: PantrixDatePickerColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "DateFilledTextField",
            kind: DateKind(
                minDate: minDate,
                maxDate: maxDate,
                isDateEnabled: isDateEnabled,
                firstDayOfWeek: firstDayOfWeek,
                today: today,
                format: format,
                presentation: presentation,
                style: pickerStyle,
                colors: pickerColors,
                tagKey: tagKey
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
    ///   - state: The digits typed and the day they make, for a caller that keeps them: its `text` tells a field that
    ///     is half typed from an empty one.
    ///   - readOnly: Whether the day can only be chosen from the calendar, and not typed. A press on the box opens
    ///     it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its calendar's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box, where what the field itself finds wrong stands while there is any, or
    ///     the message while `error` is true.
    ///   - error: Whether the day is wrong for a reason of the caller's: one that is taken already.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minDate: The first day the field takes, or nil for no first. Not after `maxDate`.
    ///   - maxDate: The last day the field takes, or nil for no last.
    ///   - isDateEnabled: Whether the field takes a day between the two, or nil for every one.
    ///   - firstDayOfWeek: The day the calendar's weeks start on, 1 for Monday to 7 for Sunday: the language's unless
    ///     given.
    ///   - today: The day the calendar marks as today: the one the screen's clock shows unless given.
    ///   - format: The order the parts are typed in and the mark between them: the language's and its region's unless
    ///     given.
    ///   - presentation: What the calendar opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The calendar's own changes to the theme's `PantrixDatePickerStyle`.
    ///   - pickerColors: The calendar's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - tagKey: The field's automation key: the field is `DateFilledTextField_<tagKey>`, its button
    ///     `DateFilledTextFieldCalendar_<tagKey>`, the one that empties it `DateFilledTextFieldClear_<tagKey>` and its
    ///     calendar `DatePicker_<tagKey>`. Without one they have no tag.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        state: PantrixDateTextFieldState,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        showClearButton: Bool = false,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        isDateEnabled: ((PantrixDate) -> Bool)? = nil,
        firstDayOfWeek: Int? = nil,
        today: PantrixDate? = nil,
        format: PantrixDateFieldFormat? = nil,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixDatePickerStyle? = nil,
        pickerColors: PantrixDatePickerColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "DateFilledTextField",
            kind: DateKind(
                minDate: minDate,
                maxDate: maxDate,
                isDateEnabled: isDateEnabled,
                firstDayOfWeek: firstDayOfWeek,
                today: today,
                format: format,
                presentation: presentation,
                style: pickerStyle,
                colors: pickerColors,
                tagKey: tagKey
            ),
            value: Bindable(state).date,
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
    /// person leaves it; going to its calendar and back is not leaving it.
    ///
    /// - Parameters:
    ///   - field: The form's field: its value is the day, its error the message under the box, and its name the
    ///     automation key. Digits that make no day leave the value nil, for a rule that a day is required.
    ///   - form: The form the return key submits, or nil where the key only puts the keyboard away.
    ///   - readOnly: Whether the day can only be chosen from the calendar, and not typed. A press on the box opens
    ///     it.
    ///   - label: What the field is for, in the box: over the text once there is one. A screen reader hears it as the
    ///     field's name, and its calendar's.
    ///   - placeholder: What stands in the field while it is empty, in place of the pattern it shows by itself.
    ///   - supportingText: Help under the box. The form's message, and what the field itself finds wrong, take its
    ///     place.
    ///   - showClearButton: Whether a field that is not empty has a button that empties it.
    ///   - minDate: The first day the field takes, or nil for no first. Not after `maxDate`.
    ///   - maxDate: The last day the field takes, or nil for no last.
    ///   - isDateEnabled: Whether the field takes a day between the two, or nil for every one.
    ///   - firstDayOfWeek: The day the calendar's weeks start on, 1 for Monday to 7 for Sunday: the language's unless
    ///     given.
    ///   - today: The day the calendar marks as today: the one the screen's clock shows unless given.
    ///   - format: The order the parts are typed in and the mark between them: the language's and its region's unless
    ///     given.
    ///   - presentation: What the calendar opens in: a sheet in a window as narrow as a phone and a popover under the
    ///     box in a wider one, unless told.
    ///   - style: This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - pickerStyle: The calendar's own changes to the theme's `PantrixDatePickerStyle`.
    ///   - pickerColors: The calendar's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the field where it has no label.
    ///   - leadingIcon: What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own
    ///     colour.
    public init(
        field: PantrixFormField<PantrixDate?>,
        form: PantrixFormState? = nil,
        readOnly: Bool = false,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        showClearButton: Bool = false,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        isDateEnabled: ((PantrixDate) -> Bool)? = nil,
        firstDayOfWeek: Int? = nil,
        today: PantrixDate? = nil,
        format: PantrixDateFieldFormat? = nil,
        presentation: PantrixDatePickerPresentation = .adaptive,
        style: PantrixFilledTextFieldStyle? = nil,
        colors: PantrixFilledTextFieldColors? = nil,
        pickerStyle: PantrixDatePickerStyle? = nil,
        pickerColors: PantrixDatePickerColors? = nil,
        accessibilityLabel: String? = nil,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() }
    ) {
        core = PickerField(
            "DateFilledTextField",
            kind: DateKind(
                minDate: minDate,
                maxDate: maxDate,
                isDateEnabled: isDateEnabled,
                firstDayOfWeek: firstDayOfWeek,
                today: today,
                format: format,
                presentation: presentation,
                style: pickerStyle,
                colors: pickerColors,
                tagKey: field.id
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
