#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Data table") { PreviewFrame { DataTableSample(layout: .table) } }

    #Preview("Data table, dark") { PreviewFrame(dark: true) { DataTableSample(layout: .table) } }

    #Preview("Data table as a list") { PreviewFrame { DataTableSample(layout: .list) } }

    private struct Guest {
        let name: String
        let city: String
        let total: Int
    }

    private struct DataTableSample: View {
        let layout: PantrixDataTableLayout
        @State private var sort = [PantrixDataTableSort("total", descending: true)]
        @State private var chosen: Set<String> = ["Ada"]
        @State private var open: Set<String> = []

        private let guests = [
            Guest(name: "Ada", city: "London", total: 1240), Guest(name: "Grace", city: "New York", total: 320),
            Guest(name: "Alan", city: "London", total: 8750)
        ]
        private let columns: [PantrixDataTableColumn<Guest>] = [
            .text(key: "name", header: "Name", minWidth: 80, sortable: true, pin: .start) { $0.name },
            .text(key: "city", header: "City", sortable: true) { $0.city },
            .text(key: "total", header: "Total", alignment: .trailing, comparator: { $0.total < $1.total }) {
                "\($0.total)"
            }
        ]

        var body: some View {
            PantrixDataTable(
                rows: guests.sorted(by: sort.comparator(columns)),
                columns: columns,
                rowKey: { $0.name },
                sort: $sort,
                selected: $chosen,
                expanded: $open,
                variant: .bordered,
                striped: true,
                layout: layout,
                rowDetail: { PantrixText("\($0.name) lives in \($0.city).") }
            )
        }
    }
#endif
