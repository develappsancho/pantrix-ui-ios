import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var dates: [Scene] {
        [
            Scene("PantrixDatePicker") { DatePickerScene() },
            Scene("PantrixTimePicker", hasFields: true) { TimePickerScene() },
            Scene("PantrixDateTextField", hasFields: true) { DateTextFieldScene() },
            Scene("PantrixDateFilledTextField", hasFields: true) { DateFilledTextFieldScene() },
            Scene("PantrixTimeTextField", hasFields: true) { TimeTextFieldScene() },
            Scene("PantrixTimeFilledTextField", hasFields: true) { TimeFilledTextFieldScene() },
            Scene("PantrixElasticDatePicker") { ElasticDatePickerScene() }
        ]
    }
}

/// Ranges on a clock that stands at 14:25 on the 17th of October 2026, three hours ahead of UTC.
private struct ElasticDatePickerScene: View {
    private let lastQuarter = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
    private let sinceTheFifteenth = PantrixTimeRange(
        // 09:30 on the 15th.
        start: .absolute(Date(timeIntervalSince1970: 1_792_045_800)),
        end: .now
    )

    var body: some View {
        SceneFrame { theme in
            PantrixElasticDatePicker(range: .constant(lastQuarter))
            PantrixElasticDatePicker(range: .constant(sinceTheFifteenth), updateButton: .icon)
            PantrixElasticDatePicker(
                range: .constant(PantrixQuickRange.commonlyUsed(theme.strings)[0].range)
            )
            .disabled(true)
            PantrixElasticDatePicker(range: .constant(lastQuarter)).frame(width: 260)
        }
        .environment(
            \.pantrixClock,
            PantrixClock(now: { Date(timeIntervalSince1970: 1_792_236_330) }, utcOffset: { _ in 10_800 })
        )
    }
}

/// The day the scenes are drawn on, so that what a calendar marks as today never moves.
private let today = PantrixDate(year: 2026, month: 10, day: 14)

private struct DatePickerScene: View {
    var body: some View {
        SceneFrame { _ in
            PantrixDatePicker(
                selectedRange: .constant(
                    PantrixDateRange(
                        start: PantrixDate(year: 2026, month: 10, day: 12),
                        end: PantrixDate(year: 2026, month: 10, day: 21)
                    )
                ),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                firstDayOfWeek: 1,
                today: today
            )
        }
    }
}

private struct TimePickerScene: View {
    var body: some View {
        SceneFrame { _ in
            PantrixTimePicker(
                selected: .constant(PantrixTime(hour: 9, minute: 15)),
                minTime: PantrixTime(hour: 9, minute: 10),
                maxTime: PantrixTime(hour: 17, minute: 45),
                minuteStep: 15
            )
            PantrixTimePicker(selected: .constant(PantrixTime(hour: 21, minute: 5)), is24Hour: false)
        }
    }
}

private struct DateTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixDateTextField(
                value: .constant(nil),
                label: "Birthday",
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateTextField(
                value: .constant(PantrixDate(year: 2026, month: 10, day: 16)),
                label: "Delivery day",
                supportingText: "Delivered on weekdays only",
                showClearButton: true,
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateTextField(
                value: .constant(PantrixDate(year: 2026, month: 11, day: 2)),
                label: "Check-out",
                maxDate: PantrixDate(year: 2026, month: 10, day: 31),
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateTextField(
                value: .constant(PantrixDate(year: 2026, month: 10, day: 1)),
                label: "Contract start",
                today: today,
                format: .monthDayYearSlashes
            )
            .disabled(true)
            PantrixDateTextField(
                value: .constant(PantrixDate(year: 2026, month: 10, day: 20)),
                readOnly: true,
                label: "Check-in",
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateTextField(value: .constant(nil), label: "Report day", today: today, format: .iso)
                .frame(width: 280)
        }
    }
}

private struct DateFilledTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixDateFilledTextField(
                value: .constant(nil),
                label: "Birthday",
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateFilledTextField(
                value: .constant(PantrixDate(year: 2026, month: 10, day: 16)),
                label: "Delivery day",
                supportingText: "Delivered on weekdays only",
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateFilledTextField(
                value: .constant(PantrixDate(year: 2026, month: 11, day: 2)),
                label: "Check-out",
                maxDate: PantrixDate(year: 2026, month: 10, day: 31),
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateFilledTextField(
                value: .constant(PantrixDate(year: 2026, month: 10, day: 1)),
                label: "Contract start",
                today: today,
                format: .monthDayYearSlashes
            )
            .disabled(true)
        }
    }
}

private struct TimeTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixTimeTextField(value: .constant(nil), label: "Meeting start")
            PantrixTimeTextField(
                value: .constant(PantrixTime(hour: 14, minute: 30)),
                label: "Pickup time",
                supportingText: "Picked up within the hour",
                showClearButton: true
            )
            PantrixTimeTextField(
                value: .constant(PantrixTime(hour: 19, minute: 0)),
                label: "Call time",
                minTime: PantrixTime(hour: 9, minute: 0),
                maxTime: PantrixTime(hour: 18, minute: 0)
            )
            PantrixTimeTextField(value: .constant(PantrixTime(hour: 9, minute: 0)), label: "Opening time")
                .disabled(true)
            PantrixTimeTextField(
                value: .constant(PantrixTime(hour: 7, minute: 45)),
                readOnly: true,
                label: "Departure"
            )
            PantrixTimeTextField(
                value: .constant(PantrixTime(hour: 19, minute: 30)),
                label: "Alarm",
                is24Hour: false
            )
        }
    }
}

private struct TimeFilledTextFieldScene: View {
    var body: some View {
        PageFrame { _ in
            PantrixTimeFilledTextField(value: .constant(nil), label: "Start")
            PantrixTimeFilledTextField(
                value: .constant(PantrixTime(hour: 14, minute: 30)),
                label: "Pickup time",
                showClearButton: true
            )
            PantrixTimeFilledTextField(
                value: .constant(PantrixTime(hour: 19, minute: 0)),
                label: "Call time",
                maxTime: PantrixTime(hour: 18, minute: 0)
            )
            PantrixTimeFilledTextField(
                value: .constant(PantrixTime(hour: 7, minute: 30)),
                label: "Alarm",
                is24Hour: false
            )
        }
    }
}
