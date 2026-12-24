import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A day or a stretch of days chosen from a calendar that is turned a month at a time. The calendar is the choice
/// itself: it stands in the page, or is put in a popover, a dialog or a sheet. The chosen day goes to the binding it is
/// given, `selected`, and a chosen stretch to `selectedRange`.
///
/// - **Navigation.** The arrows turn the month; pressing the title shows the years in place of the days, and choosing a
///   year turns the calendar to the same month of it. Where the chosen day is not on show, the calendar goes to its
///   month.
/// - **Days that cannot be chosen.** The days outside `minDate` and `maxDate`, and those `isDateEnabled` leaves out,
///   are drawn faint and cannot be pressed; the arrows do not go past the two ends.
/// - **Stretch.** The first press chooses the stretch's first day and the second its last; a press on a day before the
///   first starts the stretch again there. While the last is being chosen, the days to the one under a pointer are
///   shown in a lighter colour.
/// - **Keyboard.** To an attached keyboard the calendar is one stop. The arrows walk a day or a week, Page Up and Page
///   Down a month, with Shift a year, Home and End to the week's first and last day; Return and Space choose.
/// - **VoiceOver.** Each day is read in full with the day of the week ("Saturday, October 17, 2026"); chosen, today,
///   and the start, the middle and the end of a stretch are said. When the month changes, the new month is announced
///   politely.
/// - **Week.** It starts on the language's day: Sunday in English, Monday in Turkish, Saturday in Arabic;
///   `firstDayOfWeek` changes it.
/// - **Today.** The ringed day is the today of the screen's clock and turns by itself at midnight. The screen's clock
///   is the environment's `pantrixClock`, the device's by default (`PantrixClock.system`); another place's day is given
///   by `today`, or for a whole screen by `pantrixClock`.
/// - **Size.** A day's room is 44 points, the least a finger needs. In a narrow place the days shrink until they fit;
///   where there is more room the columns widen, up to 66 points each.
/// - **Date type.** Days are `PantrixDate`s: a year, a month and a day, with no time and no time zone.
///   `PantrixDate(_:offset:)` gives the day a `Date` falls on, and `PantrixDate.at(_:offsetAt:)` the `Date` a day has a
///   time at.
enum DatePickerSamples: DemoSamples {
    static let api = [
        "PantrixDatePicker", "PantrixDatePickerStyle", "PantrixDatePickerColors", "PantrixDate", "PantrixDateRange",
        "PantrixToday", "PantrixClock", "EnvironmentValues.pantrixClock"
    ]

    static let examples = [
        DemoExample("One day in a popover") { DatePickerInPopoverSample() },
        DemoExample("A weekday stretch in the page") { DatePickerWeekdayRangeSample() },
        DemoExample("Limited days in a dialog") { DatePickerInDialogSample() },
        DemoExample("A birthday in a sheet, with the years") { DatePickerInSheetSample() },
        DemoExample("Another place's today") { DatePickerAnotherTodaySample() },
        DemoExample("The screen's clock") { DatePickerScreenClockSample() },
        DemoExample("Its own colours and disabled") { DatePickerColorsAndDisabledSample() }
    ]
}

/// A button shows the chosen day and opens the calendar under it in a popover; choosing a day closes the popover. The
/// days before today cannot be chosen. A popover is 320 points tall at the most by itself: `maxHeight` gives this one
/// room for the whole month.
private struct DatePickerInPopoverSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var due: PantrixDate?
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen,
            alignment: .start,
            style: PantrixPopoverStyle(maxHeight: 400),
            tagKey: "due"
        ) {
            PantrixButton(
                due.map(theme.strings.written) ?? String(localized: "Choose a due date"),
                variant: .outline,
                tagKey: "due"
            ) {
                isOpen.toggle()
            } leadingIcon: {
                PantrixIcon(.calendar)
            }
        } content: {
            PantrixToday { today in PantrixDatePicker(selected: chosen, minDate: today, tagKey: "due") }
        }
    }

    /// The due date, which closes the popover as it is chosen.
    private var chosen: Binding<PantrixDate?> {
        Binding {
            due
        } set: {
            due = $0
            isOpen = false
        }
    }
}

/// A stretch of leave from a calendar that stands in the page: only weekdays can be its ends, and the week starts on
/// Monday in every language. The chosen stretch is written under the calendar.
private struct DatePickerWeekdayRangeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var leave: PantrixDateRange?

    var body: some View {
        PantrixDatePicker(
            selectedRange: $leave,
            isDateEnabled: { $0.dayOfWeek <= 5 },
            firstDayOfWeek: 1,
            tagKey: "leave"
        )
        PantrixText(words, style: theme.typography.body)
    }

    private var words: String {
        guard let leave else { return String(localized: "Choose the first and the last day of the leave") }
        let (start, end) = (theme.strings.written(leave.start), theme.strings.written(leave.end))
        return String(localized: "Leave: \(start) – \(end)")
    }
}

/// One of the next thirty days, in a dialog. The choice in the calendar is a draft: "OK" takes it, and "Cancel" or a
/// press outside the dialog leaves it.
private struct DatePickerInDialogSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var appointment: PantrixDate?
    @State private var draft: PantrixDate?
    @State private var isOpen = false

    var body: some View {
        PantrixButton(words, variant: .outline, tagKey: "appointment") {
            draft = appointment
            isOpen = true
        }
        .pantrixDialog(visible: $isOpen, title: String(localized: "Appointment day"), tagKey: "appointment") {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel") { isOpen = false }
            PantrixButton(String(localized: "OK"), tagKey: "accept") { accept() }.disabled(draft == nil)
        } content: {
            PantrixToday { today in
                PantrixDatePicker(
                    selected: $draft,
                    minDate: today,
                    maxDate: today.adding(days: 30),
                    tagKey: "appointment"
                )
            }
        }
    }

    private var words: String {
        guard let appointment else { return String(localized: "Choose the appointment day") }
        return String(localized: "Appointment: \(theme.strings.written(appointment))")
    }

    private func accept() {
        appointment = draft
        isOpen = false
        log(String(localized: "Appointment chosen"))
    }
}

/// A birthday in a sheet: no day after today can be chosen. A year far off is chosen from the years the title opens;
/// the calendar turns to the same month of that year. The calendar fills the sheet's width: its columns widen, and in a
/// very wide sheet it stands in the middle (`.frame(maxWidth: .infinity)`).
private struct DatePickerInSheetSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var birthday: PantrixDate?
    @State private var isOpen = false

    var body: some View {
        PantrixButton(words, variant: .outline, tagKey: "birthday") { isOpen = true }
            .pantrixSheet(visible: $isOpen, title: String(localized: "Birthday"), tagKey: "birthday") {
                PantrixToday { today in
                    PantrixDatePicker(selected: chosen, maxDate: today, tagKey: "birthday")
                        .frame(maxWidth: .infinity)
                }
            }
    }

    private var words: String {
        guard let birthday else { return String(localized: "Choose the birthday") }
        return String(localized: "Birthday: \(theme.strings.written(birthday))")
    }

    /// The birthday, which closes the sheet as it is chosen.
    private var chosen: Binding<PantrixDate?> {
        Binding {
            birthday
        } set: {
            birthday = $0
            isOpen = false
        }
    }
}

/// The calendar's today by a hotel's clock, not the device's: `today` gives the ring of today, and `minDate` with it
/// the first day that can be chosen. Kiritimati (UTC+14) and Pago Pago (UTC-11) are 25 hours apart, so the two are
/// always on different days: as the place changes, the ring and the first day move by a day or two.
///
/// Where `today` is not given it is the day of the screen's clock, which `PantrixToday` gives its content too, and
/// turns by itself at midnight; this example reads the hotel's day only as it is drawn.
private struct DatePickerAnotherTodaySample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hotel = Hotel.kiritimati
    @State private var arrival: PantrixDate?

    var body: some View {
        let today = PantrixDate(Date(), offset: hotel.offset)
        HotelChoice(hotel: $hotel, tagKey: "hotel").onChange(of: hotel) { arrival = nil }
        PantrixDatePicker(selected: $arrival, minDate: today, today: today, tagKey: "arrival")
        PantrixText(
            String(localized: "Today at the hotel: \(theme.strings.written(today)) (\(hotel.zone))"),
            style: theme.typography.body
        )
        PantrixText(
            arrival.map { String(localized: "Arrival: \(theme.strings.written($0))") }
                ?? String(localized: "Choose the day of arrival"),
            style: theme.typography.body
        )
    }
}

/// A whole screen's clock: `.environment(\.pantrixClock, clock)` gives the hotel's clock, and everything inside it
/// reads it. The calendar is given no `today`; its ring, `PantrixToday` and the time itself are by the hotel's clock. A
/// preview or a test shows a screen on a day and at an hour this way: `PantrixClock(now:utcOffset:)` takes a moment of
/// its own as well.
private struct DatePickerScreenClockSample: View {
    @State private var hotel = Hotel.kiritimati

    var body: some View {
        HotelChoice(hotel: $hotel, tagKey: "screen_hotel")
        ArrivalScreen().environment(\.pantrixClock, hotel.clock)
    }
}

/// A screen that knows nothing of the hotel: it reads the clock it is given.
private struct ArrivalScreen: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClock) private var clock
    @State private var arrival: PantrixDate?

    var body: some View {
        PantrixDatePicker(selected: $arrival, tagKey: "screen_arrival")
        PantrixToday { today in
            let now = clock.time()
            let time = theme.strings.clock(hour: now.hour, minute: now.minute)
            PantrixText(
                String(localized: "Today on the screen: \(theme.strings.written(today)), at \(time)"),
                style: theme.typography.body
            )
        }
    }
}

/// The calendar's own colours and measure, and a switch that disables it. The ends of a stretch are in the success
/// colour, the days between in its light fill, and the ring of today in the warning colour; every colour not given is
/// the theme's. The calendar has no padding of its own (`padding: 0`): it stands in the card's. With the switch off the
/// calendar is faint: no day is chosen and the month does not turn, and the chosen stretch stays.
private struct DatePickerColorsAndDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var trip: PantrixDateRange?
    @State private var isEnabled = true

    var body: some View {
        PantrixSwitchButton(checked: $isEnabled, label: String(localized: "Can be chosen"), tagKey: "trip_enabled")
        PantrixDatePicker(
            selectedRange: $trip,
            style: PantrixDatePickerStyle(padding: 0),
            colors: PantrixDatePickerColors(
                selectedContainer: theme.colors.success.color,
                rangeContainer: theme.colors.success.container,
                today: theme.colors.warning.color
            ),
            tagKey: "trip"
        )
        .disabled(!isEnabled)
    }
}

/// A hotel, by the place it is in: how far its clock is ahead of UTC or behind it.
private enum Hotel {
    case kiritimati
    case pagoPago

    var zone: String { self == .kiritimati ? "UTC+14" : "UTC-11" }

    /// In seconds.
    var offset: TimeInterval { (self == .kiritimati ? 14 : -11) * 3600 }

    /// The hotel's own clock: the moment is the same everywhere, and the hour is not.
    var clock: PantrixClock {
        let offset = offset
        return PantrixClock(now: { Date() }, utcOffset: { _ in offset })
    }
}

/// Which of the two hotels.
private struct HotelChoice: View {
    @Binding var hotel: Hotel
    let tagKey: String

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .kiritimati, label: String(localized: "Kiritimati"), tagKey: "kiritimati"),
                PantrixSegmentOption(value: .pagoPago, label: String(localized: "Pago Pago"), tagKey: "pago_pago")
            ],
            selected: $hotel,
            fullWidth: false,
            accessibilityLabel: String(localized: "Hotel"),
            tagKey: tagKey
        )
    }
}

extension PantrixStrings {
    /// A day in the theme's language, with the month's short name: "Oct 17, 2026".
    fileprivate func written(_ day: PantrixDate) -> String { date(day: day.day, month: day.month, year: day.year) }
}
