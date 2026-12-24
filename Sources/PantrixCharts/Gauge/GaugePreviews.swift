#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Gauge") { PreviewFrame { GaugeSample() } }

    #Preview("Gauge, dark") { PreviewFrame(dark: true) { GaugeSample() } }

    private struct GaugeSample: View {
        private let ranges = [
            PantrixGaugeSegment(upTo: 60, name: "Normal"), PantrixGaugeSegment(upTo: 100, name: "High")
        ]

        var body: some View {
            PantrixGauge(value: 72, segments: ranges).frame(height: 160)
            PantrixGauge(value: 40, segments: ranges, needle: true).frame(height: 160)
        }
    }
#endif
