import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A filled text field for a day: `PantrixDateTextField` in a filled box. The label is inside the box: while the field
/// is empty and without the focus it rests in the text's place, it moves up as the field takes the focus, and the
/// pattern (`MM/DD/YYYY` in American English) shows.
///
/// - **The same field.** The digits, the format, its own errors, the calendar and the three initializers (`value`,
///   `state`, `field`) are `PantrixDateTextField`'s; only the box is drawn as `PantrixFilledTextField`'s.
/// - **Style and colours.** `style` (`PantrixFilledTextFieldStyle`) and `colors` (`PantrixFilledTextFieldColors`) are
///   the box's, `pickerStyle` and `pickerColors` the calendar's.
enum DateFilledTextFieldSamples: DemoSamples {
    static let api = [
        "PantrixDateFilledTextField", "PantrixDateTextFieldState", "PantrixDateFieldFormat",
        "PantrixDatePickerPresentation"
    ]

    static let examples = [
        DemoExample("A birthday") { DateFilledTextFieldBirthdaySample() },
        DemoExample("The calendar in a dialog") { DateFilledTextFieldDialogSample() },
        DemoExample("The app's error and disabled") { DateFilledTextFieldErrorAndDisabledSample() },
        DemoExample("Bound to a form") { DateFilledTextFieldFormSample() },
        DemoExample("On a state") { DateFilledTextFieldOnAStateSample() }
    ]
}

/// A birthday, in a filled box: a day after today is not taken. The label moves up as the field takes the focus, and
/// the pattern shows.
private struct DateFilledTextFieldBirthdaySample: View {
    @State private var birthday: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateFilledTextField(
                value: $birthday,
                label: String(localized: "Birthday"),
                showClearButton: true,
                maxDate: today,
                tagKey: "birthday"
            )
            .frame(maxWidth: 360)
        }
    }
}

/// A delivery day on a weekday; the calendar opens in a dialog in the middle of the window.
private struct DateFilledTextFieldDialogSample: View {
    @State private var delivery: PantrixDate?

    var body: some View {
        PantrixToday { today in
            PantrixDateFilledTextField(
                value: $delivery,
                label: String(localized: "Delivery day"),
                minDate: today.adding(days: 1),
                maxDate: today.adding(months: 1),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                presentation: .dialog,
                tagKey: "delivery"
            )
            .frame(maxWidth: 360)
        }
    }
}

/// The app's error and a disabled field, in a filled box.
private struct DateFilledTextFieldErrorAndDisabledSample: View {
    private static let taken = PantrixDate(year: 2026, month: 11, day: 2)
    @State private var meeting: PantrixDate? = Self.taken

    var body: some View {
        let isTaken = meeting == Self.taken
        PantrixDateFilledTextField(
            value: $meeting,
            label: String(localized: "Meeting day"),
            supportingText: isTaken
                ? String(localized: "This day is taken, choose another")
                : String(localized: "A day the office is open"),
            error: isTaken,
            tagKey: "meeting"
        )
        .frame(maxWidth: 360)
        PantrixDateFilledTextField(
            value: .constant(PantrixDate(year: 2026, month: 10, day: 1)),
            label: String(localized: "Contract start"),
            tagKey: "contract"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// Bound to a form's field, in a filled box: with no day, "Save" shows the error.
private struct DateFilledTextFieldFormSample: View {
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixToday { today in
            PantrixDateFilledTextField(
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
/// half-typed one. The button changes the state's day, and the field writes it in itself.
private struct DateFilledTextFieldOnAStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClock) private var clock
    @State private var state = PantrixDateTextFieldState()

    var body: some View {
        PantrixDateFilledTextField(state: state, label: String(localized: "Report day"), tagKey: "report_day")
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
