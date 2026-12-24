import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A time chosen from columns: the hours, the minutes, and by a clock of twelve hours the half of the day. The picker
/// is the choice itself: it stands in the page, or is put in a popover, a dialog or a sheet. The chosen time goes to
/// the binding it is given, `selected`.
///
/// - **Choosing.** A press on a value gives a whole time, and the other column stays as it is. With nothing chosen yet,
///   an hour comes with its first minute that can be chosen, and a minute with the first such hour. The chosen value
///   scrolls to the middle of its column.
/// - **Times that cannot be chosen.** The minutes outside `minTime` and `maxTime`, and the hours none of whose minutes
///   are between them, are drawn faint and cannot be pressed. Where `maxTime` comes before `minTime`, the times that
///   can be chosen run past midnight; by a clock of 24 hours the column of the hours starts at `minTime`'s hour.
/// - **Minute step.** `minuteStep` sets how far apart the minutes are: with 15, 00, 15, 30 and 45.
/// - **12 or 24 hours.** `is24Hour` gives the picker its shape: `true` 22:00 with two columns, `false` 10:00 PM with a
///   column of the half of the day (AM/PM, ÖÖ/ÖS, ص/م). It is 24 hours in every language by default. To write the time
///   on a screen by the same clock, `theme.strings.time(hour:minute:is24Hour:)`.
/// - **Keyboard.** To an attached keyboard each column is one stop. The arrows choose a value on, Page Up and Page Down
///   six hours or fifteen minutes, Home and End the first and the last value; typing digits goes to the value they
///   write ("1" then "4" is hour 14). ← and → move between the columns.
/// - **VoiceOver.** Each column's name is read before its values and each value as a button; the chosen time is
///   announced politely.
/// - **Size.** A row is 44 points tall, the least a finger needs. A column shows five rows and scrolls through the
///   rest.
/// - **Time type.** Times are `PantrixTime`s: an hour, a minute and a second, with no day. A day and a time become a
///   `Date` on the device's clock with `PantrixDate.at(_:offsetAt:)`; `PantrixTime(_:offset:)` gives the time a `Date`
///   is at.
enum TimePickerSamples: DemoSamples {
    static let api = ["PantrixTimePicker", "PantrixTimePickerStyle", "PantrixTimePickerColors", "PantrixTime"]

    static let examples = [
        DemoExample("An appointment on the quarter hour in a popover") { TimePickerInPopoverSample() },
        DemoExample("Working hours on the page") { TimePickerWorkingHoursSample() },
        DemoExample("A day and a time together in a dialog") { TimePickerWithDateSample() },
        DemoExample("12 or 24 hours") { TimePickerTwelveOrTwentyFourSample() },
        DemoExample("Hours past midnight") { TimePickerNightShiftSample() },
        DemoExample("Its own colours and disabled") { TimePickerColorsAndDisabledSample() }
    ]
}

/// A button shows the chosen time and opens the picker under it in a popover. The minutes are a quarter of an hour
/// apart; the popover stays open while the hour and the minute are chosen, and closes on a press outside it.
private struct TimePickerInPopoverSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var time: PantrixTime?
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(visible: $isOpen, alignment: .start, tagKey: "at") {
            PantrixButton(
                time.map(theme.strings.written) ?? String(localized: "Choose the appointment time"),
                variant: .outline,
                tagKey: "at"
            ) {
                isOpen.toggle()
            } leadingIcon: {
                PantrixIcon(.clock)
            }
        } content: {
            PantrixTimePicker(selected: $time, minuteStep: 15, tagKey: "at")
        }
    }
}

/// A time within working hours from a picker on the page: from 09:00 to 17:30, half an hour apart. The times outside
/// them are faint; the chosen time is written under it.
private struct TimePickerWorkingHoursSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var call: PantrixTime? = PantrixTime(hour: 9, minute: 0)

    var body: some View {
        PantrixTimePicker(
            selected: $call,
            minTime: PantrixTime(hour: 9, minute: 0),
            maxTime: PantrixTime(hour: 17, minute: 30),
            minuteStep: 30,
            tagKey: "call"
        )
        PantrixText(
            call.map { String(localized: "Call at: \(theme.strings.written($0))") }
                ?? String(localized: "Choose a time for the call"),
            style: theme.typography.body
        )
    }
}

/// A meeting's day and time in a dialog. Where there is room the time stands beside the calendar; in a window too
/// narrow for the two, as on a phone, it goes under the calendar (`ViewThatFits`). What the calendar and the picker
/// show is a draft: "OK" turns the two into a `Date` on the device's clock with `PantrixDate.at(_:offsetAt:)`; that
/// moment is written in UTC too.
private struct TimePickerWithDateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var meeting: Date?
    @State private var day: PantrixDate?
    @State private var time: PantrixTime?
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Choose the meeting time"), variant: .outline, tagKey: "meeting") {
            isOpen = true
        }
        .pantrixDialog(
            visible: $isOpen,
            title: String(localized: "Meeting time"),
            // Room for the calendar and the time side by side: the two together are wider than a dialog is unless told.
            style: PantrixDialogStyle(maxWidth: 600),
            tagKey: "meeting"
        ) {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel") { isOpen = false }
            PantrixButton(String(localized: "OK"), tagKey: "accept") { accept() }
                .disabled(day == nil || time == nil)
        } content: {
            DayAndTime(day: $day, time: $time)
        }
        if let meeting {
            let day = PantrixDate(meeting)
            let date = theme.strings.date(day: day.day, month: day.month, year: day.year)
            PantrixText(
                String(localized: "Meeting: \(date) \(theme.strings.written(PantrixTime(meeting)))"),
                style: theme.typography.body
            )
            PantrixText(
                String(localized: "UTC: \(meeting.formatted(.iso8601))"),
                style: theme.typography.footnote
            )
        }
    }

    private func accept() {
        if let day, let time { meeting = day.at(time) }
        isOpen = false
        log(String(localized: "Meeting time chosen"))
    }
}

/// A calendar and a time picker: side by side where both fit, and one under the other where they do not.
private struct DayAndTime: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var day: PantrixDate?
    @Binding var time: PantrixTime?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: theme.spacing.md) { pickers }
            VStack(spacing: theme.spacing.sm) { pickers }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var pickers: some View {
        PantrixToday { today in PantrixDatePicker(selected: $day, minDate: today, tagKey: "meeting") }
        PantrixTimePicker(selected: $time, minuteStep: 5, tagKey: "meeting")
    }
}

/// A reminder's time by the clock chosen. `is24Hour` gives the picker its shape: `true` two columns (00 to 23, 22:00),
/// `false` the hours from 12 to 11 and a column of the half of the day (10:00 PM). The time is still a `PantrixTime` of
/// 24 hours; only how it is shown changes.
private struct TimePickerTwelveOrTwentyFourSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var reminder: PantrixTime? = PantrixTime(hour: 22, minute: 0)
    @State private var is24Hour = true

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: true, label: String(localized: "24 hours"), tagKey: "twenty_four"),
                PantrixSegmentOption(value: false, label: String(localized: "12 hours"), tagKey: "twelve")
            ],
            selected: $is24Hour,
            fullWidth: false,
            accessibilityLabel: String(localized: "Clock"),
            tagKey: "cycle"
        )
        PantrixTimePicker(selected: $reminder, is24Hour: is24Hour, tagKey: "reminder")
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let reminder else { return String(localized: "Choose a time for the reminder") }
        let shown = theme.strings.time(hour: reminder.hour, minute: reminder.minute, is24Hour: is24Hour)
        return String(localized: "Reminder: \(shown) (\(reminder.description))")
    }
}

/// The start of a night shift: between 22:00 and 06:00, half an hour apart. As `maxTime` is before `minTime`, the hours
/// that can be chosen pass midnight, and the column of the hours starts at 22: 22, 23, then 00 to 06, the night's hours
/// together; the others are faint, at the column's end. An hour after midnight falls on the next day, and the line
/// under it says so.
private struct TimePickerNightShiftSample: View {
    private static let opens = PantrixTime(hour: 22, minute: 0)
    @Environment(\.pantrixTheme) private var theme
    @State private var start: PantrixTime? = Self.opens

    var body: some View {
        PantrixTimePicker(
            selected: $start,
            minTime: Self.opens,
            maxTime: PantrixTime(hour: 6, minute: 0),
            minuteStep: 30,
            tagKey: "night"
        )
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let start else { return String(localized: "Choose when the shift starts") }
        let time = theme.strings.written(start)
        return start < Self.opens
            ? String(localized: "Shift starts: \(time), the next day") : String(localized: "Shift starts: \(time)")
    }
}

/// The picker's own colours and measure, and a switch that disables it. The chosen time's fill and the columns' names
/// are in the info colour; every colour not given is the theme's. The picker has no padding of its own (`padding: 0`):
/// it stands in the card's. With the switch off the picker is faint and takes no press, and the chosen time stays.
private struct TimePickerColorsAndDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var alarm: PantrixTime? = PantrixTime(hour: 7, minute: 30)
    @State private var isEnabled = true

    var body: some View {
        PantrixSwitchButton(checked: $isEnabled, label: String(localized: "Can be chosen"), tagKey: "alarm_enabled")
        PantrixTimePicker(
            selected: $alarm,
            style: PantrixTimePickerStyle(padding: 0),
            colors: PantrixTimePickerColors(
                heading: theme.colors.info.color,
                selectedContainer: theme.colors.info.color
            ),
            tagKey: "alarm"
        )
        .disabled(!isEnabled)
    }
}

extension PantrixStrings {
    /// A time by a clock of 24 hours, in the theme's language: "14:05".
    fileprivate func written(_ time: PantrixTime) -> String { clock(hour: time.hour, minute: time.minute) }
}
