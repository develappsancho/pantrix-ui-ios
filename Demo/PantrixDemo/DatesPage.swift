import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Days, times and ranges of time: the pickers by themselves, and the fields that open them.
struct DatesPage: View {
    @State private var presentation = PantrixDatePickerPresentation.adaptive

    var body: some View {
        Page("Dates") {
            Part("Calendars") { Calendars() }
            Part("Times") { Times() }
            PantrixSegmentButton(
                options: [
                    .init(value: .adaptive, label: String(localized: "Adaptive")),
                    .init(value: .popover, label: String(localized: "Popover")),
                    .init(value: .sheet, label: String(localized: "Sheet")),
                    .init(value: .dialog, label: String(localized: "Dialog"))
                ],
                selected: $presentation,
                accessibilityLabel: String(localized: "Presentation"),
                tagKey: "presentation"
            )
            Part("Date fields") { DateFields(presentation: presentation) }
            Part("Time fields") { TimeFields(presentation: presentation) }
            Part("Ranges") { Ranges(presentation: presentation) }
        }
    }
}

private struct Calendars: View {
    @State private var delivery: PantrixDate?
    @State private var stay: PantrixDateRange?

    var body: some View {
        PantrixToday { today in
            PantrixDatePicker(
                selected: $delivery,
                minDate: today.adding(days: 1),
                maxDate: today.adding(months: 2),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                tagKey: "delivery"
            )
            PantrixText(delivery?.description ?? "–").pantrixTestTag("Text_delivery")
            PantrixDatePicker(selectedRange: $stay, tagKey: "stay")
            PantrixText(stay?.description ?? "–").pantrixTestTag("Text_stay")
        }
    }
}

private struct Times: View {
    @State private var visit: PantrixTime?
    @State private var alarm: PantrixTime? = PantrixTime(hour: 21, minute: 5)

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top) { pickers }
            VStack(alignment: .leading) { pickers }
        }
        PantrixText("\(visit?.description ?? "–") · \(alarm?.description ?? "–")").pantrixTestTag("Text_times")
    }

    @ViewBuilder
    private var pickers: some View {
        PantrixTimePicker(
            selected: $visit,
            minTime: PantrixTime(hour: 9, minute: 10),
            maxTime: PantrixTime(hour: 17, minute: 45),
            minuteStep: 15,
            tagKey: "visit"
        )
        PantrixTimePicker(selected: $alarm, is24Hour: false, tagKey: "alarm")
    }
}

private struct DateFields: View {
    let presentation: PantrixDatePickerPresentation
    @State private var birthday: PantrixDate?
    @State private var delivery: PantrixDate? = PantrixDate.today()
    @State private var checkIn: PantrixDate? = PantrixDate.today()
    @State private var start = PantrixDateTextFieldState()
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixToday { today in
            PantrixDateTextField(
                value: $birthday,
                label: String(localized: "Birthday"),
                showClearButton: true,
                maxDate: today,
                presentation: presentation,
                tagKey: "birthday"
            )
            PantrixDateFilledTextField(
                value: $delivery,
                label: String(localized: "Delivery day"),
                supportingText: String(localized: "Delivered on weekdays only"),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                presentation: presentation,
                tagKey: "delivery_day"
            )
            PantrixDateTextField(
                value: $checkIn,
                readOnly: true,
                label: String(localized: "Check-in"),
                presentation: presentation,
                tagKey: "check_in"
            )
            PantrixDateTextField(
                state: start,
                label: String(localized: "Start date"),
                supportingText: start.date?.description ?? (start.text.isEmpty ? "–" : "…"),
                format: .iso,
                presentation: presentation,
                tagKey: "start"
            )
            PantrixDateTextField(
                field: form.field("due", PantrixDate?.none, .required(String(localized: "Choose a day"))),
                form: form,
                label: String(localized: "Due"),
                presentation: presentation
            )
            PantrixButton(String(localized: "Send"), form: form, tagKey: "send_due") {}
        }
    }
}

private struct TimeFields: View {
    let presentation: PantrixDatePickerPresentation
    @State private var meeting: PantrixTime?
    @State private var pickup: PantrixTime? = PantrixTime(hour: 14, minute: 30)
    @State private var alarm: PantrixTime? = PantrixTime(hour: 7, minute: 30)

    var body: some View {
        PantrixTimeTextField(
            value: $meeting,
            label: String(localized: "Meeting start"),
            minTime: PantrixTime(hour: 9, minute: 0),
            maxTime: PantrixTime(hour: 18, minute: 0),
            minuteStep: 15,
            presentation: presentation,
            tagKey: "meeting"
        )
        PantrixTimeFilledTextField(
            value: $pickup,
            label: String(localized: "Pickup time"),
            showClearButton: true,
            presentation: presentation,
            tagKey: "pickup"
        )
        PantrixTimeTextField(
            value: $alarm,
            label: String(localized: "Alarm"),
            is24Hour: false,
            presentation: presentation,
            tagKey: "alarm_time"
        )
        PantrixText("\(meeting?.description ?? "–") · \(pickup?.description ?? "–") · \(alarm?.description ?? "–")")
            .pantrixTestTag("Text_time_fields")
    }
}

private struct Ranges: View {
    let presentation: PantrixDatePickerPresentation
    @State private var range = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
    @State private var recent = PantrixRecentRanges()
    @State private var refresh = PantrixAutoRefresh(every: 5)
    @State private var turns = 0

    var body: some View {
        PantrixElasticDatePicker(
            range: $range,
            recentlyUsed: recent,
            presentation: presentation,
            onRefresh: {
                try await Task.sleep(for: .seconds(1))
                turns += 1
            },
            autoRefresh: refresh,
            onAutoRefreshChange: { refresh = $0 },
            timeZoneName: TimeZone.current.identifier,
            tagKey: "dashboard"
        )
        PantrixText("\(range.toDateMath().start) → \(range.toDateMath().end) · \(turns)").pantrixTestTag("Text_range")
        PantrixElasticDatePicker(
            range: $range,
            updateButton: .none,
            presentation: presentation,
            is24Hour: false,
            style: PantrixElasticDatePickerStyle(shape: .full, fillsWidth: false),
            tagKey: "pill"
        ) { menu in
            menu.commonlyUsed
            menu.panel(String(localized: "Releases")) {
                PantrixButton(
                    String(localized: "Since the last release"),
                    variant: .outline,
                    size: .small,
                    tagKey: "since_release"
                ) {
                    range = PantrixTimeRange(start: .relative(-3, .weeks), end: .now)
                }
            }
            menu.quickSelect
        }
        PantrixElasticDatePicker(
            range: $range,
            autoRefresh: refresh,
            onAutoRefreshChange: { refresh = $0 },
            layout: .autoRefreshOnly,
            tagKey: "refresh"
        )
        PantrixElasticDatePicker(
            range: $range,
            updateButton: .icon,
            presentation: presentation,
            layout: .quickSelectOnly,
            timeWindowButtons: .init(zoomIn: true),
            tagKey: "window"
        )
        PantrixElasticDatePicker(range: $range, disabledText: String(localized: "No range"), tagKey: "no_range")
            .disabled(true)
    }
}
