#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Scaffold") { PantrixPreviewTheme { ScaffoldSample() } }

    #Preview("Scaffold, dark") { PantrixPreviewTheme(dark: true) { ScaffoldSample() } }

    private struct ScaffoldSample: View {
        @State private var destination = "home"
        @State private var snackbars = PantrixSnackbarState()

        var body: some View {
            let items: [PantrixNavigationItem] = [
                .init(key: "home", label: "Home", icon: .inbox), .init(key: "search", label: "Search", icon: .search),
                .init(key: "settings", label: "Settings", icon: .settings)
            ]
            PantrixScaffold(snackbars: snackbars) {
                PantrixPageScaffold("Orders", actions: [.init(key: "new", label: "New order", icon: .plus)]) {
                    PantrixText("What is shown stands between the bars.")
                }
            } navigation: { placement in
                if placement == .start {
                    PantrixNavigationRail(items: items, selected: $destination)
                } else {
                    PantrixNavigationBar(
                        items: items,
                        selected: $destination,
                        orientation: placement == .verticalBar ? .vertical : .horizontal
                    )
                }
            }
        }
    }
#endif
