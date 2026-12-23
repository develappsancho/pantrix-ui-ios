#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Sidebar") { PantrixPreviewTheme { SidebarSample() } }

    #Preview("Sidebar, dark") { PantrixPreviewTheme(dark: true) { SidebarSample() } }

    #Preview("Sidebar, a rail") { PantrixPreviewTheme { SidebarSample(collapsed: true) } }

    private struct SidebarSample: View {
        var collapsed = false
        @State private var destination: String? = "sales"
        @State private var open: Set<String> = ["reports"]

        var body: some View {
            PantrixSidebar(
                groups: [
                    .init(.init(key: "home", label: "Home", icon: .inbox)),
                    .init(
                        items: [
                            .init(
                                key: "reports",
                                label: "Reports",
                                icon: .file,
                                children: [
                                    .init(key: "sales", label: "Sales"), .init(key: "stock", label: "Stock")
                                ]
                            )
                        ],
                        title: "Work"
                    )
                ],
                selected: $destination,
                expanded: $open,
                collapsed: collapsed,
                adaptive: false,
                footerItems: [.init(key: "settings", label: "Settings", icon: .settings)]
            )
        }
    }
#endif
