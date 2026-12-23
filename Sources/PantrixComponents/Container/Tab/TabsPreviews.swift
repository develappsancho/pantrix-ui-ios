#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Tabs") { PreviewFrame { TabsSample() } }

    #Preview("Tabs, dark") { PreviewFrame(dark: true) { TabsSample() } }

    private struct TabsSample: View {
        @State private var tab = 0

        var body: some View {
            let tabs: [PantrixTabItem] = [
                .init(label: "Orders", icon: .inbox), .init(label: "Returns", unsaved: true),
                .init(label: "Closed", enabled: false)
            ]
            PantrixTabs(tabs: tabs, selectedIndex: $tab)
            PantrixTabs(tabs: tabs, selectedIndex: $tab, style: PantrixTabsStyle(indicator: .pill))
            PantrixTabs(tabs: tabs, selectedIndex: $tab, scrollable: true)
        }
    }
#endif
