#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Navigation bar") { PreviewFrame { NavigationBarSample() } }

    #Preview("Navigation bar, dark") { PreviewFrame(dark: true) { NavigationBarSample() } }

    private struct NavigationBarSample: View {
        @State private var destination = "home"

        var body: some View {
            let items: [PantrixNavigationItem] = [
                .init(key: "home", label: "Home", icon: .inbox, badge: .init(accessibilityLabel: "3 new", count: 3)),
                .init(key: "search", label: "Search", icon: .search),
                .init(key: "settings", label: "Settings", icon: .settings, enabled: false)
            ]
            PantrixNavigationBar(items: items, selected: $destination)
            PantrixNavigationBar(
                items: items,
                selected: $destination,
                style: PantrixNavigationBarStyle(indicator: .underline)
            )
            PantrixNavigationBar(items: items, selected: $destination, orientation: .vertical)
        }
    }
#endif
