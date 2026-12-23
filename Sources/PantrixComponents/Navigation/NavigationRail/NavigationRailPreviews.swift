#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Navigation rail") { PantrixPreviewTheme { NavigationRailSample() } }

    #Preview("Navigation rail, dark") { PantrixPreviewTheme(dark: true) { NavigationRailSample() } }

    private struct NavigationRailSample: View {
        @State private var destination = "home"

        var body: some View {
            PantrixNavigationRail(
                items: [
                    .init(key: "home", label: "Home", icon: .inbox),
                    .init(key: "search", label: "Search", icon: .search)
                ],
                selected: $destination
            ) {
                PantrixIconButton(.plus, accessibilityLabel: "New order", variant: .solid) {}
            }
        }
    }
#endif
