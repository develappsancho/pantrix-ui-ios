#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Breadcrumb") { PreviewFrame { BreadcrumbSample() } }

    #Preview("Breadcrumb, dark") { PreviewFrame(dark: true) { BreadcrumbSample() } }

    private struct BreadcrumbSample: View {
        var body: some View {
            let items: [PantrixBreadcrumbItem] = [
                .init(key: "home", label: "Home", icon: .folder, iconOnly: true), .init(key: "orders", label: "Orders"),
                .init(key: "december", label: "December"), .init(key: "1042", label: "Order 1042")
            ]
            PantrixBreadcrumb(items: items) { _ in }
            PantrixBreadcrumb(items: items, style: PantrixBreadcrumbStyle(separator: .slash)) { _ in }.frame(width: 160)
        }
    }
#endif
