#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("TimeTextField") { PreviewFrame { TimeTextFieldSample() } }

    #Preview("TimeTextField, dark") { PreviewFrame(dark: true) { TimeTextFieldSample() } }

    private struct TimeTextFieldSample: View {
        @State private var start: PantrixTime?
        @State private var pickup: PantrixTime? = PantrixTime(hour: 14, minute: 30)
        @State private var call: PantrixTime? = PantrixTime(hour: 19, minute: 0)

        var body: some View {
            PantrixTimeTextField(value: $start, label: "Meeting start")
            PantrixTimeTextField(
                value: $pickup,
                label: "Pickup time",
                supportingText: "Picked up within the hour",
                showClearButton: true
            )
            PantrixTimeTextField(
                value: $call,
                label: "Call time",
                maxTime: PantrixTime(hour: 18, minute: 0),
                is24Hour: false
            )
        }
    }
#endif
