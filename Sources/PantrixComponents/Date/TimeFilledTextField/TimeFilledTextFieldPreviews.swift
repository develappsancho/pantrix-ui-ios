#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("TimeFilledTextField") { PreviewFrame { TimeFilledTextFieldSample() } }

    #Preview("TimeFilledTextField, dark") { PreviewFrame(dark: true) { TimeFilledTextFieldSample() } }

    private struct TimeFilledTextFieldSample: View {
        @State private var start: PantrixTime?
        @State private var pickup: PantrixTime? = PantrixTime(hour: 14, minute: 30)
        @State private var call: PantrixTime? = PantrixTime(hour: 19, minute: 0)

        var body: some View {
            PantrixTimeFilledTextField(value: $start, label: "Meeting start")
            PantrixTimeFilledTextField(
                value: $pickup,
                label: "Pickup time",
                supportingText: "Picked up within the hour",
                showClearButton: true
            )
            PantrixTimeFilledTextField(
                value: $call,
                label: "Call time",
                maxTime: PantrixTime(hour: 18, minute: 0),
                is24Hour: false
            )
        }
    }
#endif
