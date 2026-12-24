import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text field for a time of day: the time is typed in digits, or chosen from a time picker that the button at the
/// box's end opens. The label stands above the box; the field is drawn as a `PantrixTextField`.
///
/// - **Digits alone.** The field takes four digits at most; once the hour is whole the colon comes by itself: `1430`
///   becomes `14:30`. A first digit that cannot start an hour is an hour of one digit: `930` becomes `09:30`. The
///   keyboard opens at its digits.
/// - **A pasted time.** A time written out is read as it is written: `14:30`, `14.30`, `1430`, or with a half of the
///   day, `2:30 PM`, or in Turkish `ÖS 2:30`. A second written after the minute is let go.
/// - **Twelve hours.** With `is24Hour: false` the hours are typed 01 to 12, and the half of the day stands in the box
///   beside the digits as a button: a press turns it, and an A or a P typed in the field sets it. The default is 24
///   hours, as the picker's.
/// - **Value.** `value` is a binding, set each time the field's time changes: to a whole time the field takes, or to
///   nil while the field is empty, half typed, or holds digits that make no time or one it does not take. A half-typed
///   time stays on the screen while `value` is nil; another time from outside is written into the field, its second
///   kept until the hour and the minute are typed over.
/// - **Its own error.** The field writes what is wrong under the box itself: an unfinished time on leaving the field, a
///   time the clock has not (25:00), a time outside `minTime` and `maxTime`. Where `minTime` is after `maxTime` the
///   times run past midnight, as a night shift's. The app's `error` comes first; its message is `supportingText`.
/// - **Picker.** It opens with the button, with ⌥↓ on a keyboard, and by pressing the box of a read-only field;
///   `presentation` chooses what it opens in: by default a sheet in a narrow window and a popover in a wider one; or in
///   every window a popover, a sheet or a dialog. Every press in the picker writes the time into the field at once and
///   the picker stays open, so the hour is chosen first and then the minutes; Escape and pressing outside close it.
///   Opened with the keyboard the focus goes to the chosen hour, or else to the current one. `minuteStep` sets only the
///   picker's minutes; a minute in between can be typed.
/// - **Three initializers.** The one with `value`; the one with `state` (`PantrixTimeTextFieldState`): `time` is the
///   field's time, `text` tells a half-typed field from an empty one; the one with `field` binds to a form's field.
/// - **Time type.** Times are `PantrixTime`s: an hour, a minute and a second, with no day. A day and a time become a
///   `Date` on the device's clock with `PantrixDate.at(_:offsetAt:)`.
enum TimeTextFieldSamples: DemoSamples {
    static let api = ["PantrixTimeTextField", "PantrixTimeTextFieldState", "PantrixDatePickerPresentation"]

    static let examples = [
        DemoExample("A meeting's start, on the quarter hour") { TimeTextFieldMeetingSample() },
        DemoExample("Within working hours") { TimeTextFieldWorkingHoursSample() },
        DemoExample("A clock of twelve hours") { TimeTextFieldTwelveHoursSample() },
        DemoExample("The picker in a sheet or a dialog") { TimeTextFieldPresentationsSample() },
        DemoExample("The app's error and disabled") { TimeTextFieldErrorAndDisabledSample() },
        DemoExample("Read-only: from the picker alone") { TimeTextFieldReadOnlySample() },
        DemoExample("Bound to a form") { TimeTextFieldFormSample() },
        DemoExample("On a state") { TimeTextFieldOnAStateSample() }
    ]
}

/// A meeting's start, on the quarter hour: the picker's minutes come fifteen apart. A minute between them can be typed
/// too. Once the time is whole it is written below.
private struct TimeTextFieldMeetingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var start: PantrixTime?

    var body: some View {
        PantrixTimeTextField(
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

/// A call within working hours: a time typed before 09:00 or after 18:00 is not taken, and the field says the two ends.
/// In the picker the hours outside are faint and cannot be pressed.
private struct TimeTextFieldWorkingHoursSample: View {
    @State private var call: PantrixTime?

    var body: some View {
        PantrixTimeTextField(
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

/// A clock of twelve hours: the hours are typed 01 to 12, and the half of the day stands in the box beside the digits.
/// A press on it turns it between AM and PM; the picker has it as a third column too.
private struct TimeTextFieldTwelveHoursSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var alarm: PantrixTime? = PantrixTime(hour: 7, minute: 30)

    var body: some View {
        PantrixTimeTextField(value: $alarm, label: String(localized: "Alarm"), is24Hour: false, tagKey: "alarm")
            .frame(maxWidth: 360)
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let alarm else { return String(localized: "Alarm off") }
        let time = theme.strings.time(hour: alarm.hour, minute: alarm.minute, is24Hour: false)
        return String(localized: "Alarm: \(time)")
    }
}

/// The picker opens in a sheet: near the thumb on a phone, and as wide as its screen. `presentation: .dialog` opens it
/// in a dialog in the middle of the window. The sheet stays open at each press; a press outside or a drag down closes
/// it.
private struct TimeTextFieldPresentationsSample: View {
    @State private var pickup: PantrixTime?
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
            accessibilityLabel: String(localized: "The picker opens in"),
            tagKey: "presentation"
        )
        PantrixTimeTextField(
            value: $pickup,
            label: String(localized: "Pickup time"),
            minuteStep: 5,
            presentation: presentation,
            tagKey: "pickup"
        )
        .frame(maxWidth: 360)
    }
}

/// The app's own error comes before the field's: a time already taken is said with `error` and `supportingText`. The
/// field under it is disabled: it takes no focus and opens no picker.
private struct TimeTextFieldErrorAndDisabledSample: View {
    private static let taken = PantrixTime(hour: 14, minute: 0)
    @State private var slot: PantrixTime? = Self.taken

    var body: some View {
        let isTaken = slot == Self.taken
        PantrixTimeTextField(
            value: $slot,
            label: String(localized: "Appointment time"),
            supportingText: isTaken
                ? String(localized: "This time is taken, choose another")
                : String(localized: "A half-hour appointment"),
            error: isTaken,
            tagKey: "slot"
        )
        .frame(maxWidth: 360)
        PantrixTimeTextField(
            value: .constant(PantrixTime(hour: 9, minute: 0)),
            label: String(localized: "Opening time"),
            tagKey: "opening"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// A read-only field is not typed into: the time is chosen from the picker alone. A press on the box opens the picker,
/// as its button does. For a place where a time must be chosen from a list.
private struct TimeTextFieldReadOnlySample: View {
    @State private var departure: PantrixTime?

    var body: some View {
        PantrixTimeTextField(
            value: $departure,
            readOnly: true,
            label: String(localized: "Departure time"),
            placeholder: String(localized: "Choose from the picker"),
            minuteStep: 15,
            tagKey: "departure"
        )
        .frame(maxWidth: 360)
    }
}

/// Bound to a form's field: with no time, "Save" shows the error and sends the focus to the field. The error shows on
/// leaving the field too; going into the picker is no leaving it. Digits that make no time leave the value nil, and the
/// rule catches it.
private struct TimeTextFieldFormSample: View {
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixTimeTextField(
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
private struct TimeTextFieldOnAStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClock) private var clock
    @State private var state = PantrixTimeTextFieldState()

    var body: some View {
        PantrixTimeTextField(state: state, label: String(localized: "Reminder"), is24Hour: false, tagKey: "reminder")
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
