#if DEBUG
    import PantrixComponents
    import PantrixFoundation
    import SwiftUI

    #Preview("Treemap") { PreviewFrame { TreemapSample() } }

    #Preview("Treemap, dark") { PreviewFrame(dark: true) { TreemapSample() } }

    private struct TreemapSample: View {
        var body: some View {
            PantrixTreemap(items: SampleMonth.all.map { PantrixTreemapItem($0.name.lowercased(), $0.name, $0.desktop) })
                .frame(height: 220)
        }
    }
#endif
