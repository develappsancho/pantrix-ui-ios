#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("ProgressCircle") { PreviewFrame { ProgressCircleSample() } }

    #Preview("ProgressCircle, dark") { PreviewFrame(dark: true) { ProgressCircleSample() } }

    private struct ProgressCircleSample: View {
        var body: some View {
            HStack {
                ForEach([0, 25, 100], id: \.self) { PantrixProgressCircle(value: $0) }
            }
            PantrixProgressCircle(value: 3, max: 8, style: PantrixProgressCircleStyle(size: 96, strokeWidth: 10)) {
                PantrixText("3/8")
            }
        }
    }
#endif
