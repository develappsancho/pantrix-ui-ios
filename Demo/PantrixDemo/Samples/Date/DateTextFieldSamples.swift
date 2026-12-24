import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text field for a day: the day is typed in digits, or chosen from a calendar that the button at the box's end
/// opens. The label stands above the box; the field is drawn as a `PantrixTextField`.
///
/// - **Digits alone.** The field takes digits alone; as each part is whole its mark comes by itself: in Turkish
///   `18102026` becomes `18.10.2026`, in American English `10182026` becomes `10/18/2026`. The keyboard opens at its
///   digits. The delete key after a mark deletes the digit before it.
/// - **A pasted day.** A day written out is read as it is written: in the field's order first, and else with the year
///   first, as in ISO 8601. In Turkish `2026-10-18` becomes `18.10.2026` too; a year of two digits is one of the
///   hundred years around today (`18.10.26`, 2026). A text not read so comes in as its digits.
/// - **Format.** `format` gives the order of the parts and the mark between them; by default it comes from the theme's
///   language and region: Turkish and German `GG.AA.YYYY`, Britain and Arabic `DD/MM/YYYY`, the US `MM/DD/YYYY`, a
///   language not known ISO 8601 (`YYYY-MM-DD`). While empty the field shows the pattern; VoiceOver reads it as the
///   order of the parts ("Day, Month, Year").
/// - **Value.** `value` is a binding, set each time the field's day changes: to a whole day the calendar takes, or to
///   nil where the field holds nothing, half a day, digits that make no day or a day it does not take. A half-typed day
///   stays on the screen while `value` is nil; another day from outside is written into the field.
/// - **Its own error.** The field writes what is typed wrong under the box itself: a date not finished, once the field
///   is left, a day the calendar has not (31 February), a day outside `minDate` and `maxDate`, a day `isDateEnabled`
///   does not take. The app's `error` comes first; its message is `supportingText`.
/// - **Calendar.** It opens with the button, with ⌥↓ on a keyboard, and by pressing the box of a read-only field.
///   `presentation` says what it opens in: by default a sheet in a narrow window and a popover under the box in a wider
///   one; or in every window a popover, a sheet or a dialog. Pressing a day in the calendar takes the day and closes
///   the calendar; Escape and pressing outside close it with nothing changed. Opened with the keyboard the focus goes
///   to the chosen day, or else to today; once it closes it is back on the field.
/// - **Three initializers.** The one with `value`; the one with `state` (`PantrixDateTextFieldState`): `date` is the
///   field's day, setting it puts the day in the field, `text` tells a half-typed field from an empty one; the one with
///   `field` binds to a form's field.
/// - **Date type.** Days are `PantrixDate`s: a year, a month and a day, with no time and no time zone.
///   `PantrixDate(_:offset:)` gives the day a `Date` falls on, and `PantrixDate.at(_:offsetAt:)` the `Date` a day has a
///   time at.
enum DateTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixDateTextField", "PantrixDateTextFieldState", "PantrixDateFieldFormat", "PantrixDateFieldOrder",
        "PantrixDatePickerPresentation"
    ]

    static let examples = [
        DemoExample("A birthday, typed") { DateTextFieldBirthdaySample() },
        DemoExample("A delivery day on a weekday") { DateTextFieldDeliverySample() },
        DemoExample("The calendar in a sheet or a dialog") { DateTextFieldPresentationsSample() },
        DemoExample("The app's error and disabled") { DateTextFieldErrorAndDisabledSample() },
        DemoExample("Read-only: from the calendar alone") { DateTextFieldReadOnlySample() },
        DemoExample("Bound to a form") { DateTextFieldFormSample() },
        DemoExample("On a state, as ISO 8601 writes a day") { DateTextFieldOnAStateSample() },
        DemoExample("An own format") { DateTextFieldOwnFormatSample() },
        DemoExample("A sheet in a narrow window", windowed: true) { DateTextFieldAdaptiveSample() }
    ]
}

/// A birthday, typed: a day after today is not taken. The calendar opens too, but typing a far year is quicker. Once
/// the day is whole it is written below; left half typed, the field shows its error that says the pattern.
private struct DateTextFieldBirthdaySample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var birthday: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                value: $birthday,
                label: String(localized: "Birthday"),
                showClearButton: true,
                maxDate: today,
                tagKey: "birthday"
            )
            .frame(maxWidth: 360)
        }
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let birthday else { return String(localized: "No day yet") }
        let day = theme.strings.date(day: birthday.day, month: birthday.month, year: birthday.year)
        return String(localized: "Birthday: \(day)")
    }
}

/// A delivery day on a weekday within the next month. In the calendar the weekends are faint. A Saturday typed is not
/// taken and the field says "This day cannot be chosen"; a day past the month says the bounds.
private struct DateTextFieldDeliverySample: View {
    @State private var delivery: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                value: $delivery,
                label: String(localized: "Delivery day"),
                supportingText: String(localized: "Delivered on weekdays only"),
                minDate: today.adding(days: 1),
                maxDate: today.adding(months: 1),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                tagKey: "delivery"
            )
            .frame(maxWidth: 360)
        }
    }
}

/// The calendar opens in a sheet: near the thumb on a phone, and as wide as its screen. `presentation: .dialog` opens
/// it in a dialog in the middle of the window. A day chosen closes the sheet and is written into the field.
private struct DateTextFieldPresentationsSample: View {
    @State private var appointment: PantrixDate?
    @State private var presentation = PantrixDatePickerPresentation.sheet

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .popover, label: String(localized: "Popover"), tagKey: "popover"),
                PantrixSegmentOption(value: .sheet, label: String(localized: "Sheet"), tagKey: "sheet"),
                PantrixSegmentOption(value: .dialog, label: String(localized: "Dialog"), tagKey: "dialog")
            ],
            selected: $presentation,
            fullWidth: false,
            accessibilityLabel: String(localized: "The calendar opens in"),
            tagKey: "presentation"
        )
        PantrixToday { today in
            PantrixDateTextField(
                value: $appointment,
                label: String(localized: "Appointment day"),
                minDate: today,
                presentation: presentation,
                tagKey: "appointment"
            )
            .frame(maxWidth: 360)
        }
    }
}

/// The app's own error comes before the field's: a day already taken is said with `error` and `supportingText`. The
/// field under it is disabled: it takes no focus and opens no calendar.
private struct DateTextFieldErrorAndDisabledSample: View {
    private static let taken = PantrixDate(year: 2026, month: 11, day: 2)
    @State private var meeting: PantrixDate? = Self.taken

    var body: some View {
        let isTaken = meeting == Self.taken
        PantrixDateTextField(
            value: $meeting,
            label: String(localized: "Meeting day"),
            supportingText: isTaken
                ? String(localized: "This day is taken, choose another")
                : String(localized: "A day the office is open"),
            error: isTaken,
            tagKey: "meeting"
        )
        .frame(maxWidth: 360)
        PantrixDateTextField(
            value: .constant(PantrixDate(year: 2026, month: 10, day: 1)),
            label: String(localized: "Contract start"),
            tagKey: "contract"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// A read-only field is not typed into: the day is chosen from the calendar alone. A press on the box opens the
/// calendar, as its button does. For a place where a day must be chosen, and what is typed must not be misread.
private struct DateTextFieldReadOnlySample: View {
    @State private var checkIn: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                value: $checkIn,
                readOnly: true,
                label: String(localized: "Check-in day"),
                placeholder: String(localized: "Choose from the calendar"),
                minDate: today,
                tagKey: "check_in"
            )
            .frame(maxWidth: 360)
        }
    }
}

/// Bound to a form's field: with no day, "Save" shows the error and sends the focus to the field. The error shows on
/// leaving the field too; going into the calendar is no leaving it. Digits that make no day leave the value nil, and
/// the rule catches it.
private struct DateTextFieldFormSample: View {
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                field: form.field(
                    "start",
                    PantrixDate?.none,
                    .required(String(localized: "Enter the start day"))
                ),
                form: form,
                label: String(localized: "Start day"),
                minDate: today
            )
            .frame(maxWidth: 360)
        }
        PantrixButton(String(localized: "Save"), form: form, tagKey: "save_start") { save() }
    }

    private func save() {
        Task { await form.submit { log(String(localized: "Saved")) } }
    }
}

/// On a state: `state.date` is the field's day, `state.text` the digits typed. Together they tell an empty field from a
/// half-typed one. ISO 8601 reads the same in every language. The button changes the state's day, and the field writes
/// it in itself.
private struct DateTextFieldOnAStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClock) private var clock
    @State private var state = PantrixDateTextFieldState()

    var body: some View {
        PantrixDateTextField(
            state: state,
            label: String(localized: "Report day"),
            format: .iso,
            tagKey: "report_day"
        )
        .frame(maxWidth: 360)
        PantrixText(words, style: theme.typography.body)
        PantrixButton(String(localized: "Write today"), variant: .outline, tagKey: "write_today") {
            state.date = clock.today()
        }
    }

    private var words: String {
        if let date = state.date { return String(localized: "Day: \(date.description)") }
        return state.text.isEmpty
            ? String(localized: "The field is empty") : String(localized: "Half typed: \(state.text)")
    }
}

/// The field's format comes from the theme's language; `format` says another. The formats of most languages are ready
/// in `PantrixDateFieldFormat` (`.dayMonthYearDots`, `.monthDayYearSlashes`, `.iso`, …); an own format is the order of
/// the parts (`PantrixDateFieldOrder`) and a mark: the first here puts the year first, with slashes, as Japanese does.
/// Change the format: the field's day stays the same, only the way it is written changes.
private struct DateTextFieldOwnFormatSample: View {
    private static let yearFirst = PantrixDateFieldFormat(order: .yearMonthDay, separator: "/")
    private static let dayFirst = PantrixDateFieldFormat(order: .dayMonthYear, separator: "-")
    @Environment(\.pantrixTheme) private var theme
    @State private var shipping: PantrixDate? = PantrixDate(year: 2026, month: 10, day: 18)
    @State private var format = Self.yearFirst

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(
                    value: Self.yearFirst,
                    label: String(localized: "YYYY/MM/DD"),
                    tagKey: "year_first"
                ),
                PantrixSegmentOption(
                    value: .monthDayYearSlashes,
                    label: String(localized: "MM/DD/YYYY"),
                    tagKey: "month_first"
                ),
                PantrixSegmentOption(value: Self.dayFirst, label: String(localized: "DD-MM-YYYY"), tagKey: "day_first")
            ],
            selected: $format,
            fullWidth: false,
            labelStyle: theme.typography.footnote,
            accessibilityLabel: String(localized: "Format"),
            tagKey: "format"
        )
        PantrixDateTextField(
            value: $shipping,
            label: String(localized: "Shipping day"),
            format: format,
            tagKey: "shipping"
        )
        .frame(maxWidth: 360)
    }
}

/// The default `presentation`, `.adaptive`: in a narrow window the calendar opens in a sheet from the bottom, near the
/// finger and as wide as the window; in a wider window in a popover under the box. Pick "Narrow", and then "Medium", in
/// the card's window selector and open the calendar. It is chosen as the calendar opens: it does not change while it is
/// open, even if the window does.
private struct DateTextFieldAdaptiveSample: View {
    @State private var day: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                value: $day,
                label: String(localized: "Meeting day"),
                minDate: today,
                presentation: .adaptive,
                tagKey: "adaptive_day"
            )
        }
        // The card's window is as tall as the example: it is kept tall so that a sheet opened in it has room.
        .frame(height: 460, alignment: .top)
    }
}
