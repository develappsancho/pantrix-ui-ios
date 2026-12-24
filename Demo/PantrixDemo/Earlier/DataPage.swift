import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What shows data: rows, pages, trees, code, documents, tables and graphs.
struct DataPage: View {
    var body: some View {
        Page("Data") {
            Part("Tags") { Tags() }
            Part("Rows") { Rows() }
            Part("Pages") { Pages() }
            Part("Slides") { Slides() }
            Part("Trees") { Trees() }
            Part("Tables") { Tables() }
            Part("Code") { Code() }
            Part("Documents") { Documents() }
            Part("Graphs") { Graphs() }
        }
    }
}

private struct Tags: View {
    @State private var presses = 0

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack { tags }
            VStack(alignment: .leading) { tags }
        }
    }

    @ViewBuilder
    private var tags: some View {
        PantrixTag(String(localized: "New"), tone: .success, dot: true, pulse: true)
        PantrixTag(String(localized: "Late"), tone: .danger, variant: .solid)
        PantrixTag(String(localized: "Draft"), variant: .outline)
        PantrixTag(String(localized: "Pressed \(presses)"), tone: .primary, tagKey: "presses") { presses += 1 }
    }
}

private struct Rows: View {
    @State private var chosen = "ada"

    var body: some View {
        PantrixCard(variant: .outlined, contentPadding: EdgeInsets()) {
            ForEach(["ada", "grace", "alan"], id: \.self) { key in
                PantrixListItem(
                    key.capitalized,
                    supportingText: String(localized: "The agenda of Monday's meeting"),
                    trailingText: "12:40",
                    chevron: true,
                    selected: chosen == key,
                    divider: key == "alan" ? .none : .inset,
                    tagKey: key,
                    action: { chosen = key },
                    leading: { PantrixAvatar(accessibilityLabel: nil, initials: String(key.prefix(1)).capitalized) }
                )
            }
        }
    }
}

private struct Pages: View {
    @State private var page = 5
    @State private var size = 25

    var body: some View {
        PantrixPagination(page: $page, pageCount: 40, firstAndLast: true, tagKey: "rows")
        PantrixPageSize(pageSize: $size, tagKey: "rows")
        PantrixPageJump(pageCount: 40, tagKey: "rows") { page = $0 }
    }
}

private struct Slides: View {
    @State private var slide = 0
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCarousel(
            pageCount: 5,
            currentPage: $slide,
            loop: true,
            autoAdvanceMillis: 6000,
            style: PantrixCarouselStyle(peek: 24, controls: .always),
            tagKey: "slides"
        ) { index in
            PantrixCard(variant: .filled) {
                PantrixText(String(localized: "Slide \(index + 1)"), style: theme.typography.title)
                    .frame(maxWidth: .infinity, minHeight: 96)
            }
        }
    }
}

/// Ten thousand folders of ten files each, made as they are looked at.
private struct Folders: PantrixTreeSource {
    func childCount(of parent: PantrixTreeNode?) -> Int { parent == nil ? 10_000 : 10 }

    func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode {
        let key = [parent?.key, "\(index)"].compactMap(\.self).joined(separator: "/")
        return PantrixTreeNode(key: key, label: key, icon: parent == nil ? .folder : .file, hasChildren: parent == nil)
    }
}

private struct Trees: View {
    @State private var open: Set<String> = ["app"]
    @State private var file: Set<String> = ["app/App.swift"]
    @State private var checked: Set<String> = []
    @State private var words = ""
    @State private var folders: Set<String> = ["1"]
    @State private var many = PantrixTreeViewState()

    private let files = [
        PantrixTreeNode(
            key: "app",
            label: "app",
            children: [
                PantrixTreeNode(key: "app/App.swift", label: "App.swift", trailing: "4 KB"),
                PantrixTreeNode(key: "app/Theme.swift", label: "Theme.swift", trailing: "2 KB"),
                PantrixTreeNode(key: "app/Secret.swift", label: "Secret.swift", enabled: false)
            ],
            icon: .folder
        ),
        PantrixTreeNode(
            key: "docs",
            label: "docs",
            children: [PantrixTreeNode(key: "docs/README.md", label: "README.md")],
            icon: .folder
        )
    ]

    var body: some View {
        PantrixTreeView(
            nodes: files,
            expanded: $open,
            selection: .single,
            selected: $file,
            guides: true,
            tagKey: "files",
            rowAction: { node in
                node.children.isEmpty ? PantrixTreeRowAction(.copy, label: String(localized: "Copy")) {} : nil
            }
        )
        PantrixTextField(
            text: $words,
            placeholder: String(localized: "Find a file"),
            showClearButton: true,
            tagKey: "find"
        )
        PantrixTreeView(
            nodes: files,
            expanded: $open,
            selection: .checkbox,
            selected: $checked,
            filter: words,
            tagKey: "checks"
        )
        PantrixButton(String(localized: "Go to folder 5,000"), variant: .soft, tagKey: "far") {
            many.scrollToKey("5000")
        }
        PantrixLazyTreeView(source: Folders(), expanded: $folders, state: many, guides: true, tagKey: "folders")
            .frame(height: 260)
    }
}

private struct Order {
    let id: Int
    let customer: String
    let city: String
    let total: Int

    static let all = (1...60).map { place in
        Order(
            id: place,
            customer: ["Ada Lovelace", "Grace Hopper", "Alan Turing", "Çağla Şen", "İpek Güneş"][place % 5],
            city: ["London", "New York", "İzmir", "Ağrı"][place % 4],
            total: place * 7919 % 9000
        )
    }
}

private struct Tables: View {
    @State private var sort = [PantrixDataTableSort("total", descending: true)]
    @State private var chosen: Set<String> = []
    @State private var open: Set<String> = []
    @State private var layout = PantrixDataTableLayout.auto
    @State private var state = PantrixDataTableState()
    @Environment(\.pantrixTheme) private var theme

    private var columns: [PantrixDataTableColumn<Order>] {
        let locale = Locale(identifier: theme.locale.languageTag)
        return [
            .text(
                key: "customer",
                header: String(localized: "Customer"),
                minWidth: 140,
                sortable: true,
                pin: .start,
                resizable: true,
                textOrder: theme.locale.textOrder
            ) { $0.customer },
            .text(key: "city", header: String(localized: "City"), sortable: true, textOrder: theme.locale.textOrder) {
                $0.city
            },
            .text(
                key: "total",
                header: String(localized: "Total"),
                width: 130,
                alignment: .trailing,
                comparator: { $0.total < $1.total }
            ) { $0.total.formatted(.number.locale(locale)) },
            PantrixDataTableColumn(key: "state", header: String(localized: "State"), width: 120) { order in
                PantrixTag(
                    order.total > 6000 ? String(localized: "Late") : String(localized: "New"),
                    tone: order.total > 6000 ? .danger : .success
                )
            }
        ]
    }

    var body: some View {
        PantrixSegmentButton(
            options: [
                .init(value: .auto, label: String(localized: "Adaptive")),
                .init(value: .table, label: String(localized: "Table")),
                .init(value: .list, label: String(localized: "List"))
            ],
            selected: $layout,
            accessibilityLabel: String(localized: "Layout"),
            tagKey: "layout"
        )
        PantrixDataTable(
            rows: Order.all.sorted(by: sort.comparator(columns)),
            columns: columns,
            rowKey: { "\($0.id)" },
            rowLabel: { $0.customer },
            sort: $sort,
            selected: $chosen,
            expanded: $open,
            expansion: .single,
            variant: .bordered,
            layout: layout,
            state: state,
            tagKey: "orders",
            rowDetail: { PantrixText("\($0.customer), \($0.city)") },
            toolbar: { PantrixText(String(localized: "Orders"), style: theme.typography.title) }
        )
        .frame(height: 480)
    }
}

/// Words of Swift, its strings, its numbers and its comments of one line.
private struct SwiftHighlighter: PantrixCodeHighlighter, Hashable {
    let initialState = 0

    func highlight(_ line: String, from state: Int) -> PantrixCodeHighlight<Int> {
        let kinds: [(String, PantrixCodeTokenKind)] = [
            (#"\b(let|var|func|return|struct|if|else|for|in)\b"#, .keyword), (#"\b[A-Z]\w*\b"#, .type),
            (#"\b\d+\b"#, .number), (#""[^"]*""#, .stringLiteral), (#"//.*"#, .comment)
        ]
        let tokens = kinds.flatMap { pattern, kind in
            let found =
                (try? NSRegularExpression(pattern: pattern))?
                .matches(in: line, range: NSRange(line.startIndex..., in: line)) ?? []
            return found.map { PantrixCodeToken(start: $0.range.lowerBound, end: $0.range.upperBound, kind: kind) }
        }
        return PantrixCodeHighlight(tokens, state: state)
    }
}

private struct Code: View {
    private static let source = """
        struct Greeting {
            let name: String

            // Says hello, as many times as it is told.
            func say(times: Int) -> [String] {
                (1...times).map { "\\($0). Hello, \\(name)" }
            }
        }
        """
    @State private var code = PantrixCodeEditorState(source)

    var body: some View {
        let highlighter = SwiftHighlighter()
        PantrixCodeEditor(
            code,
            highlighter: highlighter,
            syntax: PantrixCodeSyntax(lineComment: "//"),
            lineMarks: [
                1: PantrixCodeMark(.warning, message: String(localized: "A name may be empty."), source: "lint")
            ],
            tagKey: "greeting"
        )
        .frame(height: 260)
        PantrixButton(String(localized: "Find in the code"), variant: .soft, tagKey: "findInCode") { code.find.open() }
        PantrixCodeBlock(
            lines: PantrixCodeLine.lines(of: code.text).map { line in
                PantrixCodeLine(line.text, tokens: highlighter.highlight(line.text, from: 0).tokens)
            },
            title: "Greeting.swift",
            language: "Swift",
            lineNumbers: true,
            tagKey: "greeting"
        )
        PantrixDiffView(
            before: Self.source,
            after: code.text == Self.source ? Self.source.replacing("times: Int", with: "times count: Int") : code.text,
            highlighter: highlighter,
            beforeTitle: String(localized: "Before"),
            afterTitle: String(localized: "After"),
            tagKey: "greeting"
        )
    }
}

private struct Documents: View {
    @State private var words = ""
    @State private var path: String?
    @State private var view = PantrixJsonViewState()

    private let person = """
        {"id": 42, "name": "Ada Lovelace", "active": true, "manager": null, "tags": ["maths", "engine", "notes"], \
        "address": {"city": "London", "zip": "W1"}, "notes": {}}
        """

    var body: some View {
        PantrixTextField(
            text: $words,
            placeholder: String(localized: "Search"),
            showClearButton: true,
            tagKey: "searchDocument"
        )
        PantrixJsonView(
            person,
            expandedDepth: 1,
            search: words,
            lineNumbers: true,
            selectedPath: path,
            state: view,
            tagKey: "person",
            onSelect: { path = $0 }
        )
        PantrixButton(String(localized: "Show the city"), variant: .soft, tagKey: "city") {
            path = "/address/city"
            view.scrollToPath("/address/city")
        }
        PantrixJsonView(#"{"retries": 3,}"#, tagKey: "broken")
    }
}

private struct Graphs: View {
    @State private var chosen: String? = "order"
    @State private var open: Set<String> = ["order", "items", "customer"]
    @State private var graph = PantrixGraphState()

    private let nodes = ["order", "customer", "items", "shipping", "address", "first", "second"].map {
        PantrixGraphNode(key: $0, label: $0, size: CGSize(width: 116, height: 36))
    }
    private let links = [
        PantrixGraphLink(from: "order", to: "customer", label: "customer"),
        PantrixGraphLink(from: "order", to: "items", label: "items"),
        PantrixGraphLink(from: "order", to: "shipping", label: "shipping"),
        PantrixGraphLink(from: "customer", to: "address"), PantrixGraphLink(from: "items", to: "first", label: "[0]"),
        PantrixGraphLink(from: "items", to: "second", label: "[1]")
    ]

    var body: some View {
        PantrixGraph(
            nodes: nodes,
            links: links,
            state: graph,
            selectedKey: chosen,
            expanded: $open,
            panning: .twoFingers,
            tagKey: "order",
            onSelect: { chosen = $0 }
        ) { node in
            HStack(spacing: 0) {
                PantrixText(node.label, maxLines: 1).frame(maxWidth: .infinity, alignment: .leading)
                PantrixGraphFoldButton()
            }
            .padding(.leading, 8)
            .frame(maxHeight: .infinity)
        }
        .frame(height: 320)
        PantrixButton(String(localized: "Fit"), variant: .soft, tagKey: "fit") { graph.fit() }
    }
}
