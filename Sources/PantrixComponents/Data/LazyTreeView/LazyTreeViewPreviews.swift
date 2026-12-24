#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Lazy tree view") { PreviewFrame { LazyTreeViewSample() } }

    #Preview("Lazy tree view, dark") { PreviewFrame(dark: true) { LazyTreeViewSample() } }

    /// Ten thousand folders of ten files each.
    private struct Folders: PantrixTreeSource {
        func childCount(of parent: PantrixTreeNode?) -> Int { parent == nil ? 10_000 : 10 }

        func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode {
            let key = [parent?.key, "\(index)"].compactMap(\.self).joined(separator: "/")
            return PantrixTreeNode(key: key, label: "Item \(key)", hasChildren: parent == nil)
        }
    }

    private struct LazyTreeViewSample: View {
        @State private var open: Set<String> = ["1"]

        var body: some View {
            PantrixLazyTreeView(source: Folders(), expanded: $open, guides: true).frame(height: 320)
        }
    }
#endif
