#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Candlestick chart") { PreviewFrame { CandlestickChartSample() } }

    #Preview("Candlestick chart, dark") { PreviewFrame(dark: true) { CandlestickChartSample() } }

    private struct CandlestickChartSample: View {
        var body: some View {
            PantrixCandlestickChart(
                data: SampleMonth.all,
                x: { $0.name },
                open: { $0.desktop },
                high: { max($0.desktop, $0.mobile) + 40 },
                low: { min($0.desktop, $0.mobile) - 20 },
                close: { $0.mobile },
                name: "Price"
            )
            .frame(height: 220)
        }
    }
#endif
