#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Tree view") { PreviewFrame { TreeViewSample() } }

    #Preview("Tree view, dark") { PreviewFrame(dark: true) { TreeViewSample() } }

    private struct TreeViewSample: View {
        @State private var open: Set<String> = ["app"]
        @State private var chosen: Set<String> = ["app/App.swift"]

        private let files = [
            PantrixTreeNode(
                key: "app",
                label: "app",
                children: [
                    PantrixTreeNode(key: "app/App.swift", label: "App.swift", trailing: "4 KB"),
                    PantrixTreeNode(key: "app/Theme.swift", label: "Theme.swift", trailing: "2 KB")
                ],
                icon: .folder
            ),
            PantrixTreeNode(key: "docs", label: "docs", icon: .folder, hasChildren: true)
        ]

        var body: some View {
            PantrixTreeView(nodes: files, expanded: $open, selection: .single, selected: $chosen, guides: true)
            PantrixTreeView(nodes: files, expanded: $open, selection: .checkbox, selected: $chosen)
        }
    }
#endif
