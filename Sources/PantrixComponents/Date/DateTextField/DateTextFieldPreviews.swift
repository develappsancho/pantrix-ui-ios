#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("DateTextField") { PreviewFrame { DateTextFieldSample() } }

    #Preview("DateTextField, dark") { PreviewFrame(dark: true) { DateTextFieldSample() } }

    private struct DateTextFieldSample: View {
        @State private var birthday: PantrixDate?
        @State private var delivery: PantrixDate? = PantrixDate(year: 2026, month: 10, day: 16)
        @State private var leaves: PantrixDate? = PantrixDate(year: 2026, month: 11, day: 2)
        private let today = PantrixDate(year: 2026, month: 10, day: 14)

        var body: some View {
            PantrixDateTextField(value: $birthday, label: "Birthday", today: today, format: .monthDayYearSlashes)
            PantrixDateTextField(
                value: $delivery,
                label: "Delivery day",
                supportingText: "Delivered on weekdays only",
                showClearButton: true,
                today: today,
                format: .monthDayYearSlashes
            )
            PantrixDateTextField(
                value: $leaves,
                label: "Check-out",
                maxDate: PantrixDate(year: 2026, month: 10, day: 31),
                today: today,
                format: .monthDayYearSlashes
            )
        }
    }
#endif
