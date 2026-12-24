#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Pagination") { PreviewFrame { PaginationSample() } }

    #Preview("Pagination, dark") { PreviewFrame(dark: true) { PaginationSample() } }

    private struct PaginationSample: View {
        @State private var page = 5
        @State private var size = 25

        var body: some View {
            PantrixPagination(page: $page, pageCount: 20)
            PantrixPagination(page: $page, pageCount: 20, style: PantrixPaginationStyle(layout: .compact))
            PantrixPagination(page: $page, pageCount: 20).disabled(true)
            PantrixPageSize(pageSize: $size)
            PantrixPageJump(pageCount: 20) { page = $0 }
        }
    }
#endif
