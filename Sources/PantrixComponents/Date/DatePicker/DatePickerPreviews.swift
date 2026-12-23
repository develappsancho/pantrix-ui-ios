#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("DatePicker") { PreviewFrame { DatePickerSample() } }

    #Preview("DatePicker, dark") { PreviewFrame(dark: true) { DatePickerSample() } }

    private struct DatePickerSample: View {
        @State private var stay: PantrixDateRange? = PantrixDateRange(
            start: PantrixDate(year: 2026, month: 10, day: 12),
            end: PantrixDate(year: 2026, month: 10, day: 21)
        )

        var body: some View {
            PantrixDatePicker(
                selectedRange: $stay,
                isDateEnabled: { $0.dayOfWeek <= 5 },
                firstDayOfWeek: 1,
                today: PantrixDate(year: 2026, month: 10, day: 14)
            )
        }
    }
#endif
