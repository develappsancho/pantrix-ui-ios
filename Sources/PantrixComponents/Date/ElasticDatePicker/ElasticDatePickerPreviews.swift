#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("ElasticDatePicker") { PreviewFrame { ElasticDatePickerSample() } }

    #Preview("ElasticDatePicker, dark") { PreviewFrame(dark: true) { ElasticDatePickerSample() } }

    private struct ElasticDatePickerSample: View {
        @State private var range = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
        @State private var week = PantrixTimeRange(start: .relative(-1, .weeks), end: .relative(1, .days))

        var body: some View {
            PantrixElasticDatePicker(range: $range)
            PantrixElasticDatePicker(range: $week, updateButton: .icon, timeWindowButtons: .init(zoomIn: true))
            PantrixElasticDatePicker(range: $range).disabled(true)
        }
    }
#endif
