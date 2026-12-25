import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A tree and a document, gone through by the keys.
struct RowsScene: View {
    @State private var open: Set<String> = []
    @State private var chosen: Set<String> = []
    @State private var path: String?

    private let nodes = [
        PantrixTreeNode(
            key: "app",
            label: "app",
            children: [
                PantrixTreeNode(key: "page", label: "Page.swift"), PantrixTreeNode(key: "theme", label: "Theme.swift")
            ]
        ),
        PantrixTreeNode(key: "docs", label: "docs")
    ]

    var body: some View {
        SceneFrame("open \(open.sorted()), chosen \(chosen.sorted()), at \(path ?? "nothing")") {
            PantrixTreeView(
                nodes: nodes,
                expanded: $open,
                selection: .single,
                selected: $chosen,
                tagKey: "files"
            )
            PantrixJsonView(
                #"{"id": 42, "name": "Ada", "address": {"city": "London"}}"#,
                expandedDepth: 1,
                selectedPath: path,
                tagKey: "person",
                onSelect: { path = $0 }
            )
        }
    }
}

/// A table whose columns are drawn wider and sorted.
struct TableScene: View {
    @State private var sort: [PantrixDataTableSort] = []
    @State private var chosen: Set<String> = []
    @State private var state = PantrixDataTableState()

    private let names = ["Ada", "Grace", "Alan"]
    private let columns: [PantrixDataTableColumn<String>] = [
        .text(key: "name", header: "Name", width: 160, sortable: true, resizable: true) { $0 },
        .text(key: "length", header: "Letters", width: 160) { "\($0.count)" }
    ]

    var body: some View {
        let sorted = sort.map { "\($0.columnKey)\($0.descending ? " down" : " up")" }.joined(separator: " ")
        SceneFrame("sorted \(sorted), chosen \(chosen.sorted())") {
            PantrixDataTable(
                rows: names.sorted(by: sort.comparator(columns)),
                columns: columns,
                rowKey: { $0 },
                sort: $sort,
                selected: $chosen,
                layout: .table,
                state: state,
                tagKey: "people"
            )
            .frame(height: 280)
        }
    }
}

/// A table whose cells are typed into, with columns past its edge and more rows than are in view.
struct CellsScene: View {
    @State private var state = PantrixDataTableState()
    @State private var typed: [String: String] = [:]

    var body: some View {
        SceneFrame("at \(Int(state.columnScroll))") {
            PantrixDataTable(
                rows: (0..<30).map(String.init),
                columns: [
                    .text(key: "name", header: "Name", width: 120, pin: .start) { "Row \($0)" },
                    field("first"), field("second"), field("third")
                ],
                rowKey: { $0 },
                layout: .table,
                state: state,
                tagKey: "cells"
            )
            .frame(height: 280)
        }
    }

    private func field(_ key: String) -> PantrixDataTableColumn<String> {
        PantrixDataTableColumn(key: key, header: key, width: 200) { row in
            let place = "\(key)_\(row)"
            PantrixTextField(
                text: Binding {
                    typed[place] ?? ""
                } set: {
                    typed[place] = $0
                },
                accessibilityLabel: place,
                tagKey: place
            )
        }
    }
}

/// The parts that turn pages, typed into and gone through by the keys.
struct PagesScene: View {
    @State private var page = 1
    @State private var slide = 0
    @State private var typed = ""

    var body: some View {
        SceneFrame("page \(page), slide \(slide), \(typed)") {
            PantrixPageJump(pageCount: 90, tagKey: "orders") { page = $0 }
            PantrixPagination(page: $page, pageCount: 90, tagKey: "orders")
            PantrixCarousel(pageCount: 4, currentPage: $slide, tagKey: "slides") { index in
                PantrixTextField(text: $typed, label: "Note \(index)", tagKey: "note_\(index)").padding(16)
            }
        }
    }
}

/// A graph that is taken hold of and looked at closer.
struct GraphScene: View {
    @State private var graph = PantrixGraphState()
    @State private var chosen: String?

    var body: some View {
        SceneFrame("zoom \(Int((graph.zoom * 100).rounded())), at \(chosen ?? "nothing")") {
            PantrixGraph(
                nodes: ["order", "customer", "items"].map {
                    PantrixGraphNode(key: $0, label: $0, size: CGSize(width: 120, height: 40), tagKey: $0)
                },
                links: [.init(from: "order", to: "customer"), .init(from: "order", to: "items")],
                state: graph,
                selectedKey: chosen,
                tagKey: "order",
                onSelect: { chosen = $0 }
            ) { node in
                PantrixText(node.label).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            // Small enough that the graph, looked at closer, does not fit in it.
            .frame(maxWidth: 340, maxHeight: 260)
        }
    }
}

/// Rows of a list, pressed and scrolled.
struct ListScene: View {
    @State private var pressed = 0

    var body: some View {
        SceneFrame("pressed \(pressed)") {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(1..<200) { row in
                        PantrixListItem("Row \(row)", tagKey: "row_\(row)") { pressed = row }
                    }
                }
            }
        }
    }
}
