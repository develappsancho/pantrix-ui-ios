import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A filled text field for a time of day: `PantrixTimeTextField` in a filled box. The label is inside the box: while
/// the field is empty and without the focus it rests in the text's place, it moves up as the field takes the focus, and
/// the pattern (`HH:MM` in English) shows. Its digits, pasting, twelve hours, own errors and picker are as
/// `PantrixTimeTextField`'s.
enum TimeFilledTextFieldSamples: DemoSamples {
    static let api = ["PantrixTimeFilledTextField", "PantrixTimeTextFieldState"]

    static let examples = [
        DemoExample("A meeting's start, on the quarter hour") { TimeFilledTextFieldMeetingSample() },
        DemoExample("Within working hours") { TimeFilledTextFieldWorkingHoursSample() },
        DemoExample("A clock of twelve hours") { TimeFilledTextFieldTwelveHoursSample() },
        DemoExample("Bound to a form") { TimeFilledTextFieldFormSample() },
        DemoExample("On a state") { TimeFilledTextFieldOnAStateSample() }
    ]
}

/// A meeting's start, on the quarter hour: the picker's minutes come fifteen apart.
private struct TimeFilledTextFieldMeetingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var start: PantrixTime?

    var body: some View {
        PantrixTimeFilledTextField(
            value: $start,
            label: String(localized: "Meeting start"),
            showClearButton: true,
            minuteStep: 15,
            tagKey: "meeting_start"
        )
        .frame(maxWidth: 360)
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let start else { return String(localized: "No time yet") }
        let time = theme.strings.time(hour: start.hour, minute: start.minute, is24Hour: true)
        return String(localized: "Start: \(time)")
    }
}

/// A call within working hours: a time typed outside them is not taken, and the field says the two ends.
private struct TimeFilledTextFieldWorkingHoursSample: View {
    @State private var call: PantrixTime?

    var body: some View {
        PantrixTimeFilledTextField(
            value: $call,
            label: String(localized: "Call time"),
            supportingText: String(localized: "Weekdays from 09:00 to 18:00"),
            minTime: PantrixTime(hour: 9, minute: 0),
            maxTime: PantrixTime(hour: 18, minute: 0),
            tagKey: "call"
        )
        .frame(maxWidth: 360)
    }
}

/// A clock of twelve hours: the half of the day stands in the box beside the digits and turns at a press.
private struct TimeFilledTextFieldTwelveHoursSample: View {
    @State private var alarm: PantrixTime? = PantrixTime(hour: 7, minute: 30)

    var body: some View {
        PantrixTimeFilledTextField(value: $alarm, label: String(localized: "Alarm"), is24Hour: false, tagKey: "alarm")
            .frame(maxWidth: 360)
    }
}

/// Bound to a form's field: with no time, "Save" shows the error and sends the focus to the field.
private struct TimeFilledTextFieldFormSample: View {
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixTimeFilledTextField(
            field: form.field(
                "shift_start",
                PantrixTime?.none,
                .required(String(localized: "Enter the shift's start"))
            ),
            form: form,
            label: String(localized: "Shift start"),
            minuteStep: 15
        )
        .frame(maxWidth: 360)
        PantrixButton(String(localized: "Save"), form: form, tagKey: "save_shift") { save() }
    }

    private func save() {
        Task { await form.submit { log(String(localized: "Saved")) } }
    }
}

/// On a state: `state.time` is the field's time, `state.text` the digits typed. Together they tell an empty field from
/// a half-typed one. The button changes the state's time, and the field writes it in itself, by a clock of twelve hours
/// with the half of the day.
private struct TimeFilledTextFieldOnAStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClock) private var clock
    @State private var state = PantrixTimeTextFieldState()

    var body: some View {
        PantrixTimeFilledTextField(
            state: state,
            label: String(localized: "Reminder"),
            is24Hour: false,
            tagKey: "reminder"
        )
        .frame(maxWidth: 360)
        PantrixText(words, style: theme.typography.body)
        PantrixButton(String(localized: "Write now"), variant: .outline, tagKey: "write_now") {
            state.time = clock.time()
        }
    }

    private var words: String {
        if let time = state.time { return String(localized: "Time: \(time.description)") }
        return state.text.isEmpty
            ? String(localized: "The field is empty") : String(localized: "Half typed: \(state.text)")
    }
}
