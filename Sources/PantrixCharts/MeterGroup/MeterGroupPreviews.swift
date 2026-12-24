#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Meter group") { PreviewFrame { MeterGroupSample() } }

    #Preview("Meter group, dark") { PreviewFrame(dark: true) { MeterGroupSample() } }

    private struct MeterGroupSample: View {
        var body: some View {
            PantrixMeterGroup(
                items: [
                    PantrixMeterItem("apps", "Apps", 16), PantrixMeterItem("photos", "Photos", 24),
                    PantrixMeterItem("system", "System", 10)
                ],
                max: 64
            )
        }
    }
#endif
