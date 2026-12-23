#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("TimePicker") { PreviewFrame { TimePickerSample() } }

    #Preview("TimePicker, dark") { PreviewFrame(dark: true) { TimePickerSample() } }

    private struct TimePickerSample: View {
        @State private var time: PantrixTime? = PantrixTime(hour: 9, minute: 15)

        var body: some View {
            PantrixTimePicker(
                selected: $time,
                minTime: PantrixTime(hour: 9, minute: 10),
                maxTime: PantrixTime(hour: 17, minute: 45),
                minuteStep: 15
            )
        }
    }
#endif
