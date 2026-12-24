#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Sparkline") { PreviewFrame { SparklineSample() } }

    #Preview("Sparkline, dark") { PreviewFrame(dark: true) { SparklineSample() } }

    private struct SparklineSample: View {
        var body: some View {
            HStack {
                ForEach(PantrixSparklineKind.allCases, id: \.self) { kind in
                    PantrixSparkline(values: [3, 5, 4, 7, 6, 9, 8, 12], kind: kind, reference: 6, markLast: true)
                }
            }
        }
    }
#endif
