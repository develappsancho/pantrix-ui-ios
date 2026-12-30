import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var data: [Scene] {
        [
            Scene("PantrixTag") { TagScene() }, Scene("PantrixListItem") { ListItemScene() },
            Scene("PantrixPagination") { PaginationScene() },
            Scene("PantrixPageSize", hasFields: true) { PageSizeScene() },
            Scene("PantrixPageJump", hasFields: true) { PageJumpScene() },
            Scene("PantrixCarousel", hasFields: true) { CarouselScene() },
            Scene("PantrixCarouselTurning", hasFields: true) { CarouselTurningScene() },
            Scene("PantrixTreeView") { TreeViewScene() },
            Scene("PantrixLazyTreeView", hasFields: true) { LazyTreeViewScene() },
            // iOS breaks a long line at other places.
            Scene("PantrixCodeBlock", hasFields: true, gaps: 60) { CodeBlockScene() },
            Scene("PantrixJsonView", hasFields: true, gaps: 20) { JsonViewScene() },
            Scene("PantrixDiffView", hasFields: true) { DiffViewScene() },
            Scene("PantrixCodeEditor", hasFields: true) { CodeEditorScene() },
            Scene("PantrixCodeEditorWrapped", hasFields: true) { CodeEditorWrappedScene() },
            Scene("PantrixDataTable", hasFields: true) { DataTableScene() },
            Scene("PantrixDataTableGroups", differs: "there is no picture of it there", hasFields: true) {
                DataTableGroupsScene()
            },
            Scene("PantrixGraph", hasFields: true) { GraphScene() }
        ]
    }
}

private struct TagScene: View {
    var body: some View {
        SceneFrame { theme in
            let gap = theme.spacing.xs
            ForEach(PantrixTagVariant.allCases, id: \.self) { variant in
                FlowLayout(spacing: gap, lineSpacing: gap) {
                    ForEach(PantrixTagTone.allCases, id: \.self) { tone in
                        PantrixTag("\(tone)".capitalized, tone: tone, variant: variant)
                    }
                }
            }
            FlowLayout(spacing: gap, lineSpacing: gap) {
                PantrixTag("Verified", tone: .success, icon: .check)
                PantrixTag("Online", tone: .success, dot: true)
                PantrixTag("Outage", tone: .danger, variant: .solid, dot: true)
                PantrixTag("Live", tone: .info, variant: .outline, dot: true)
            }
            PantrixSurface(color: theme.colors.primary.color) {
                HStack(spacing: gap) {
                    PantrixTag("New", tone: .success)
                    PantrixTag("Limited", tone: .warning, variant: .solid)
                    PantrixTag("Version 2.4", variant: .outline, dot: true)
                }
                .padding(theme.spacing.sm)
            }
            PantrixTag("Three changes are waiting for review", tone: .warning).frame(maxWidth: 160, alignment: .leading)
        }
    }
}

private struct ListItemScene: View {
    var body: some View {
        SceneFrame { _ in
            VStack(spacing: 0) {
                PantrixListItem(
                    "Ayşe Demir",
                    supportingText: "The agenda of Monday's meeting",
                    trailingText: "12:40",
                    divider: .inset,
                    action: {},
                    leading: { PantrixAvatar(accessibilityLabel: nil, initials: "AD") }
                )
                PantrixListItem(
                    "Mert Kaya",
                    supportingText: "The design files are ready",
                    trailingText: "11:05",
                    selected: true,
                    divider: .inset,
                    action: {},
                    leading: { PantrixAvatar(accessibilityLabel: nil, initials: "MK") }
                )
                PantrixListItem(
                    "Downloads",
                    trailingText: "Wi-Fi only",
                    chevron: true,
                    divider: .full,
                    action: {},
                    leading: { PantrixIcon(.download) }
                )
                PantrixListItem(
                    "Dark mode",
                    checked: .constant(true),
                    supportingText: "Easier on the eyes at night",
                    divider: .full,
                    leading: { PantrixIcon(.moon) }
                )
                PantrixListItem(
                    "Invoice",
                    checked: .constant(true),
                    control: .checkbox,
                    controlPosition: .start,
                    divider: .full
                )
                PantrixListItem(
                    "Order 1042",
                    supportingText: "Two books and a notebook. Shipped, and expected to arrive tomorrow.",
                    overline: "28 October",
                    divider: .full,
                    trailing: { PantrixTag("On its way", tone: .info) }
                )
                PantrixListItem(
                    "Backup",
                    supportingText: "Not in your plan",
                    chevron: true,
                    action: {},
                    leading: { PantrixIcon(.upload) }
                )
                .disabled(true)
            }
        }
    }
}

/// Rows of pages, one under the other, across the scene.
private struct PagesFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: (PantrixThemeValues) -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) { content(theme) }
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.colors.background)
    }
}

private struct PaginationScene: View {
    var body: some View {
        PagesFrame { theme in
            let colors = theme.colors
            PantrixPagination(page: .constant(5), pageCount: 20)
            PantrixPagination(page: .constant(12), pageCount: 40, firstAndLast: true)
            PantrixPagination(page: .constant(2), pageCount: 3)
            PantrixPagination(page: .constant(10), pageCount: 20, siblingCount: 0, boundaryCount: 0)
            PantrixPagination(page: .constant(1), pageCount: 10, style: PantrixPaginationStyle(layout: .compact))
            PantrixPagination(page: .constant(2), pageCount: 3).disabled(true)
            PantrixSurface(color: colors.primary.color) {
                PantrixPagination(page: .constant(2), pageCount: 3)
                    .padding(theme.spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixPagination(
                page: .constant(3),
                pageCount: 3,
                style: PantrixPaginationStyle(itemSize: 28, itemShape: .full, itemGap: 8),
                colors: PantrixPaginationColors(
                    content: colors.success.color,
                    control: colors.warning.color,
                    selectedContainer: colors.danger.color,
                    selectedContent: colors.danger.onColor
                )
            )
            PantrixPagination(page: .constant(2), pageCount: 3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private struct PageSizeScene: View {
    var body: some View {
        PagesFrame { theme in
            PantrixPageSize(pageSize: .constant(25))
            PantrixPageSize(pageSize: .constant(15), pageSizes: [5, 15, 30])
            PantrixPageSize(pageSize: .constant(10)).disabled(true)
            PantrixSurface(color: theme.colors.primary.color) {
                PantrixPageSize(pageSize: .constant(50))
                    .padding(theme.spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixPageSize(pageSize: .constant(25))
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private struct PageJumpScene: View {
    var body: some View {
        PagesFrame { theme in
            PantrixPageJump(pageCount: 40) { _ in }
            PantrixPageJump(pageCount: 12000) { _ in }
            PantrixPageJump(pageCount: 40) { _ in }.disabled(true)
            PantrixSurface(color: theme.colors.primary.color) {
                PantrixPageJump(pageCount: 40) { _ in }
                    .padding(theme.spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixPageJump(pageCount: 40) { _ in }
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

private struct CarouselScene: View {
    var body: some View {
        PagesFrame { theme in
            let colors = theme.colors
            PantrixCarousel(pageCount: 4, currentPage: .constant(1)) { Slide(index: $0) }
            PantrixCarousel(
                pageCount: 4,
                currentPage: .constant(0),
                style: PantrixCarouselStyle(peek: 24, indicator: .count, controls: .always)
            ) {
                Slide(index: $0)
            }
            PantrixCarousel(pageCount: 12, currentPage: .constant(6), style: PantrixCarouselStyle(controls: .never)) {
                Slide(index: $0)
            }
            PantrixSurface(color: colors.primary.color) {
                PantrixCarousel(
                    pageCount: 3,
                    currentPage: .constant(1),
                    style: PantrixCarouselStyle(controls: .always)
                ) {
                    Slide(index: $0)
                }
                .padding(theme.spacing.md)
            }
            PantrixCarousel(
                pageCount: 3,
                currentPage: .constant(2),
                style: PantrixCarouselStyle(controls: .always),
                colors: PantrixCarouselColors(
                    indicator: colors.success.color,
                    indicatorTrack: colors.warning.color,
                    control: colors.danger.color
                )
            ) {
                Slide(index: $0)
            }
        }
    }
}

/// The carousels that turn by themselves, drawn where the theme moves, which a scene's theme does not.
private struct CarouselTurningScene: View {
    var body: some View {
        PagesFrame { theme in
            PantrixTheme(colors: theme.colors, motion: PantrixMotion(reduceMotion: false)) {
                VStack(spacing: theme.spacing.md) {
                    PantrixCarousel(
                        pageCount: 4,
                        currentPage: .constant(1),
                        loop: true,
                        autoAdvanceMillis: 60_000,
                        style: PantrixCarouselStyle(controls: .always, placement: .overlaid)
                    ) {
                        Slide(index: $0, height: 120)
                    }
                    PantrixCarousel(
                        pageCount: 3,
                        currentPage: .constant(0),
                        autoAdvanceMillis: 60_000,
                        style: PantrixCarouselStyle(controls: .always)
                    ) {
                        Slide(index: $0)
                    }
                }
            }
        }
    }
}

private struct Slide: View {
    let index: Int
    var height: CGFloat = 56
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        let role = [colors.info, colors.success, colors.warning, colors.danger][index % 4]
        PantrixSurface(color: role.container, contentColor: role.onContainer) {
            PantrixText("Slide \(index + 1)").frame(maxWidth: .infinity).frame(height: height)
        }
    }
}

private struct TreeViewScene: View {
    private let files = [
        PantrixTreeNode(
            key: "app",
            label: "app",
            children: [
                PantrixTreeNode(
                    key: "app/src",
                    label: "src",
                    children: [
                        PantrixTreeNode(key: "app/src/App.kt", label: "App.kt", trailing: "4 KB"),
                        PantrixTreeNode(key: "app/src/Theme.kt", label: "Theme.kt", trailing: "2 KB")
                    ],
                    icon: .folder
                ), PantrixTreeNode(key: "app/test", label: "test", icon: .folder, hasChildren: true)
            ],
            icon: .folder
        ), PantrixTreeNode(key: "docs", label: "docs", icon: .folder, hasChildren: true)
    ]
    private let permissions = [
        PantrixTreeNode(
            key: "users",
            label: "Users",
            children: [
                PantrixTreeNode(key: "users.view", label: "View users"),
                PantrixTreeNode(key: "users.edit", label: "Edit users"),
                PantrixTreeNode(key: "users.delete", label: "Delete users", enabled: false)
            ]
        ),
        PantrixTreeNode(
            key: "billing",
            label: "Invoices",
            children: [PantrixTreeNode(key: "billing.pay", label: "Pay")]
        )
    ]

    var body: some View {
        PagesFrame { _ in
            PantrixTreeView(
                nodes: files,
                expanded: .constant(["app", "app/src"]),
                selection: .single,
                selected: .constant(["app/src/App.kt"]),
                guides: true
            )
            PantrixTreeView(
                nodes: permissions,
                expanded: .constant([]),
                selection: .checkbox,
                selected: .constant(["users.view"]),
                filter: "user"
            )
        }
    }
}

private struct LazyTreeViewScene: View {
    private let kinds = ["$": "object", "$.name": "string", "$.web": "link", "$.tags": "array", "$.born": "number"]

    var body: some View {
        PagesFrame { theme in
            PantrixLazyTreeView(
                nodes: [document(theme.colors.primary.color)],
                expanded: .constant(["$", "$.tags"]),
                selection: .single,
                selected: .constant(["$.tags[0]"]),
                guides: true,
                style: PantrixTreeViewStyle(labelRole: .code),
                rowAction: { node in
                    node.key == "$.web" ? PantrixTreeRowAction(.externalLink, label: "Open link") {} : nil
                },
                trailing: { node in if let kind = kinds[node.key] { PantrixTag(kind) } }
            )
            .frame(height: 288)
        }
    }

    private func document(_ ink: Color) -> PantrixTreeNode {
        func value(_ key: String, _ name: String, _ value: String = "", _ children: [PantrixTreeNode] = [])
            -> PantrixTreeNode
        {
            var styled = AttributedString(name)
            styled.foregroundColor = ink
            if !value.isEmpty { styled += AttributedString(": \(value)") }
            return PantrixTreeNode(
                key: key,
                label: String(styled.characters),
                children: children,
                styledLabel: styled
            )
        }
        let tags = [value("$.tags[0]", "0", "\"maths\""), value("$.tags[1]", "1", "\"engines\"")]
        return value(
            "$",
            "person",
            "",
            [
                value("$.name", "name", "\"Ada\""), value("$.web", "web", "\"ada.example\""),
                value("$.tags", "tags", "", tags), value("$.born", "born", "1815")
            ] + (1...6).map { value("$.note\($0)", "note\($0)", "\"…\"") }
        )
    }
}

extension String {
    /// The first of each of some words in the text, as what it is.
    fileprivate func tokens(_ words: KeyValuePairs<String, PantrixCodeTokenKind>) -> [PantrixCodeToken] {
        words.compactMap { word, kind in
            let found = (self as NSString).range(of: word)
            return found.location == NSNotFound
                ? nil : PantrixCodeToken(start: found.lowerBound, end: found.upperBound, kind: kind)
        }
    }
}

private struct CodeBlockScene: View {
    private let reviewed = """
        suspend fun token(): String {
            val cached = cache.token!!
            // Fresh for an hour.
            cache.keep(cached, seconds = 3600)
            return cached.value
        }
        """
    private var tokens: [PantrixCodeToken] {
        reviewed.tokens([
            "suspend": .keyword, "fun": .keyword, "String": .type, "val": .keyword, "// Fresh for an hour.": .comment,
            "3600": .number, "return": .keyword
        ])
    }

    var body: some View {
        PagesFrame { theme in
            PantrixCodeBlock(
                lines: PantrixCodeLine.lines(of: reviewed, tokens: tokens).map(marked),
                title: "AuthRepository.kt",
                language: "Kotlin",
                icon: .folder,
                lineNumbers: true,
                firstLineNumber: 98
            )
            PantrixSurface(color: theme.colors.primary.color) {
                PantrixCodeBlock(
                    reviewed,
                    tokens: tokens,
                    colors: PantrixCodeBlockColors(container: .clear)
                )
                .padding(theme.spacing.sm)
            }
            PantrixCodeBlock(
                "./gradlew :ui:components:jvmTest --tests 'com.pantrixui.components.CodeBlockTest' "
                    + "--offline --console=plain",
                language: "Shell",
                softWrap: true,
                selectable: false
            )
            PantrixCodeBlock(
                "implementation(\"com.pantrixui:components:0.1.0\")",
                style: PantrixCodeBlockStyle(headerLineWidth: 2, headerHorizontalPadding: theme.spacing.xs),
                textStyle: smallCode(theme),
                leading: {
                    PantrixText("Kotlin", style: theme.typography.label)
                    PantrixText("Groovy", style: theme.typography.label, color: theme.colors.textSecondary)
                }
            )
        }
    }

    private func marked(_ line: PantrixCodeLine) -> PantrixCodeLine {
        var line = line
        if line.text.contains("!!") {
            line.mark = PantrixCodeMark(.danger, message: "It may be null here.", source: "kotlin:S2259")
        } else if line.text.contains("keep") {
            line.mark = PantrixCodeMark(.primary)
        }
        return line
    }

    private func smallCode(_ theme: PantrixThemeValues) -> PantrixTextStyle {
        var style = theme.typography.caption
        style.family = theme.typography.code.family
        return style
    }
}

private struct JsonViewScene: View {
    private let person = """
        {"id":42,"name":"Ada Lovelace","active":true,"manager":null,"tags":["math","engine","notes"],\
        "address":{"city":"London","zip":"W1"},"notes":{}}
        """

    var body: some View {
        PagesFrame { theme in
            let colors = theme.colors
            // What is open is given, so that the search opens nothing: the object that holds "London" stays folded.
            PantrixJsonView(person, expanded: .constant([""]), search: "lo", lineNumbers: true)
            PantrixSurface(color: colors.primary.color) {
                PantrixJsonView(#"{"plan":"team","seats":12}"#, colors: PantrixJsonViewColors(container: .clear))
                    .padding(theme.spacing.sm)
            }
            PantrixJsonView(
                #"{"unit":"kPa","readings":[-1.5e3,null]}"#,
                copyable: false,
                style: PantrixJsonViewStyle(linePadding: 1, indent: 28),
                colors: PantrixJsonViewColors(
                    container: colors.background,
                    key: colors.info.color,
                    string: colors.danger.color,
                    number: colors.success.color,
                    literal: colors.warning.color,
                    punctuation: colors.textPrimary,
                    border: colors.borderStrong,
                    guide: colors.borderStrong
                )
            )
            PantrixJsonView(#"{"retries": 3,}"#)
        }
    }
}

private struct DiffViewScene: View {
    private let before = """
        {
          "age": 36,
          "city": "London",
          "active": true
        }
        """
    private let after = """
        {
          "age": 37,
          "active": true,
          "team": "engines"
        }
        """
    @State private var shown = {
        let state = PantrixDiffViewState()
        state.shownChange = 0
        return state
    }()

    var body: some View {
        PagesFrame { theme in
            PantrixDiffView(
                before: before,
                after: after,
                layout: .sideBySide,
                beforeTitle: "saved.json",
                afterTitle: "edited.json",
                state: shown
            )
            PantrixDiffView(
                before: before,
                after: after,
                layout: .unified,
                colors: PantrixDiffViewColors(
                    removed: theme.colors.warning.container,
                    added: theme.colors.info.container
                )
            )
            PantrixDiffView(lines: marked, layout: .sideBySide)
        }
    }

    private var marked: [PantrixDiffLine] {
        [
            PantrixDiffLine(
                .unchanged,
                before: "{",
                after: "{",
                beforeNumber: 1,
                afterNumber: 1,
                afterMark: PantrixCodeMark(.info)
            ),
            PantrixDiffLine(
                .added,
                before: nil,
                after: "  \"team\": \"engines\"",
                afterNumber: 2,
                afterMark: PantrixCodeMark(
                    .danger,
                    message: "A team is set without a review.",
                    source: "policy",
                    actions: [PantrixCodeMarkAction("Review") {}]
                )
            )
        ]
    }
}

/// Keys before a colon, strings, numbers and words: as much of JSON as the scenes show.
struct SceneJsonHighlighter: PantrixCodeHighlighter, Hashable {
    let initialState = 0

    func highlight(_ line: String, from state: Int) -> PantrixCodeHighlight<Int> {
        let kinds: [(String, PantrixCodeTokenKind)] = [
            (#"-?\b\d+\b"#, .number), (#"\b(true|false|null)\b"#, .keyword), (#""[^"]*""#, .stringLiteral),
            (#""[^"]*"(?=\s*:)"#, .property)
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

private let settings = """
    {
      "name": "Formatico",
      "version": 3,
      "telemetry": false
    }
    """

private struct CodeEditorScene: View {
    @State private var marked = PantrixCodeEditorState(settings)
    @State private var found = {
        let state = PantrixCodeEditorState(settings)
        state.find.search = PantrixCodeSearch("e")
        state.find.open()
        return state
    }()
    @State private var disabled = PantrixCodeEditorState(settings)

    var body: some View {
        let name = (settings as NSString).range(of: "\"Formatico\"")
        PagesFrame { _ in
            PantrixCodeEditor(
                marked,
                highlighter: SceneJsonHighlighter(),
                lineMarks: [2: PantrixCodeMark(.warning, message: "Version 3 is no longer read.")],
                rangeMarks: [
                    PantrixCodeRangeMark(
                        name.lowerBound..<name.upperBound,
                        PantrixCodeMark(.danger, message: "At most eight letters.")
                    )
                ]
            )
            .frame(height: 160)
            PantrixCodeEditor(found, highlighter: SceneJsonHighlighter()).frame(height: 160)
            PantrixCodeEditor(disabled, highlighter: SceneJsonHighlighter(), lineNumbers: false)
                .disabled(true)
                .frame(height: 160)
        }
    }
}

private struct CodeEditorWrappedScene: View {
    @State private var code = PantrixCodeEditorState(
        """
        {
          "name": "Formatico",
          "about": "A line too long for the window goes on under itself when lines wrap.",
          "version": 3
        }
        """
    )

    var body: some View {
        let value = (code.text as NSString).range(of: "\"A line").lowerBound
        PagesFrame { _ in
            PantrixCodeEditor(
                code,
                highlighter: SceneJsonHighlighter(),
                lineMarks: [2: PantrixCodeMark(.warning, gutter: "~")],
                rangeMarks: [
                    PantrixCodeRangeMark(value..<(value + 70), PantrixCodeMark(.warning), style: .highlight)
                ],
                softWrap: true
            )
            .frame(height: 240)
        }
    }
}

private struct TableGuest {
    let name: String
    let city: String
    let total: Int

    static let all = [
        TableGuest(name: "Ada", city: "London", total: 1240), TableGuest(name: "Grace", city: "New York", total: 320),
        TableGuest(name: "Alan", city: "London", total: 8750)
    ]
}

private struct DataTableScene: View {
    private let order = [PantrixDataTableSort("city"), PantrixDataTableSort("total", descending: true)]
    private let columns: [PantrixDataTableColumn<TableGuest>] = [
        .text(key: "name", header: "Name", weight: 0.8, minWidth: 60) { $0.name },
        .text(key: "city", header: "City", weight: 1.1, minWidth: 60, sortable: true) { $0.city },
        .text(
            key: "total",
            header: "Total",
            weight: 1.1,
            minWidth: 60,
            alignment: .trailing,
            comparator: { $0.total < $1.total }
        ) { "\($0.total)" }
    ]
    /// A name pinned at the start and three columns that do not fit beside it.
    private let wide: [PantrixDataTableColumn<TableGuest>] = [
        .text(key: "name", header: "Name", width: 90, pin: .start) { $0.name },
        .text(key: "city", header: "City", width: 110) { $0.city },
        .text(key: "total", header: "Total", width: 110, alignment: .trailing, tone: .info) { "\($0.total)" },
        .text(key: "country", header: "Country", width: 110) { _ in "United Kingdom" }
    ]

    var body: some View {
        PagesFrame { theme in
            PantrixDataTable(
                rows: TableGuest.all,
                columns: columns,
                rowKey: { $0.name },
                rowEnabled: { $0.name != "Ada" },
                rowTone: { $0.name == "Alan" ? .danger : nil },
                sort: .constant(order),
                selected: .constant(["Grace"]),
                variant: .bordered,
                layout: .table,
                toolbar: { PantrixText(theme.strings.selectedCount(1)) }
            )
            PantrixDataTable(
                rows: Array(TableGuest.all.prefix(2)),
                columns: wide,
                rowKey: { $0.name },
                expanded: .constant(["Ada"]),
                variant: .grid,
                striped: true,
                layout: .table,
                colors: PantrixDataTableColors(headerContainer: theme.colors.neutral.container),
                rowDetail: { PantrixText("\($0.name) lives in \($0.city).") }
            )
            PantrixDataTable(
                rows: TableGuest.all,
                columns: columns,
                loading: true,
                loadingRows: 1,
                layout: .table,
                headerTextStyle: spaced(theme.typography.caption)
            )
            PantrixDataTable(
                rows: Array(TableGuest.all.prefix(1)),
                columns: columns,
                rowKey: { $0.name },
                sort: .constant(Array(order.prefix(1))),
                selected: .constant([]),
                variant: .bordered
            )
        }
    }

    private func spaced(_ style: PantrixTextStyle) -> PantrixTextStyle {
        var style = style
        style.letterSpacing = 0.8
        return style
    }
}

/// The headings over groups of rows, in a table and in the list a narrow one becomes, and a row with a mark before its
/// supporting text over them.
private struct DataTableGroupsScene: View {
    private let columns: [PantrixDataTableColumn<TableGuest>] = [
        .text(key: "name", header: "Name", minWidth: 60) { $0.name },
        .text(key: "total", header: "Total", minWidth: 60, alignment: .trailing) { "\($0.total)" }
    ]
    private let guests = TableGuest.all.sorted { $0.city < $1.city }

    var body: some View {
        PagesFrame { theme in
            PantrixListItem(
                "Budget 2027",
                supportingText: "Elif changed it today at 12:40, and Mert before her",
                divider: .full,
                supportingMaxLines: 1,
                leading: { PantrixIcon(.file) },
                supportingLeading: { PantrixTag("Draft", tone: .warning, size: .small) }
            )
            PantrixDataTable(
                rows: guests,
                columns: columns,
                rowKey: { $0.name },
                selected: .constant([]),
                variant: .bordered,
                layout: .table,
                rowGroup: { guest in
                    .init(key: guest.city, header: guest.city, count: guests.count { $0.city == guest.city })
                }
            )
            PantrixDataTable(
                rows: guests,
                columns: columns,
                rowKey: { $0.name },
                layout: .list,
                style: PantrixDataTableStyle(groupMinHeight: 32),
                rowGroup: { .init(key: $0.city, header: $0.city) },
                groupHeader: { city, rows in
                    HStack {
                        PantrixText(city.header, style: theme.typography.label)
                        Spacer()
                        PantrixText("\(rows.map(\.total).reduce(0, +))", style: theme.typography.code)
                    }
                }
            )
        }
    }
}

private struct GraphScene: View {
    private let order = ["order", "customer", "items", "shipping", "first", "second"]
    private let orderLinks = [
        PantrixGraphLink(from: "order", to: "customer", label: "customer"),
        PantrixGraphLink(from: "order", to: "items", label: "items"),
        PantrixGraphLink(from: "order", to: "shipping", label: "shipping"),
        PantrixGraphLink(from: "items", to: "first", label: "[0]"),
        PantrixGraphLink(from: "items", to: "second", label: "[1]"),
        PantrixGraphLink(from: "shipping", to: "first")
    ]
    private let steps = ["code", "build", "unit", "ui", "sign", "ship"]
    private let stepLinks = [
        ("code", "build"), ("build", "unit"), ("build", "ui"), ("unit", "sign"), ("ui", "sign"), ("build", "sign"),
        ("sign", "ship"), ("ship", "unit")
    ].map { PantrixGraphLink(from: $0, to: $1) }
    @State private var fitted = Self.fitted()
    @State private var fittedToo = Self.fitted()

    private static func fitted() -> PantrixGraphState {
        let state = PantrixGraphState()
        state.fit()
        return state
    }

    var body: some View {
        PagesFrame { _ in
            PantrixGraph(
                nodes: order.map { PantrixGraphNode(key: $0, label: $0, size: CGSize(width: 104, height: 32)) },
                links: orderLinks,
                state: fitted,
                selectedKey: "customer",
                expanded: .constant(["order", "items"]),
                onSelect: { _ in }
            ) { node in
                HStack(spacing: 0) {
                    PantrixText(node.label).frame(maxWidth: .infinity, alignment: .leading)
                    PantrixGraphFoldButton()
                }
                .padding(.leading, 8)
                .frame(maxHeight: .infinity)
            }
            .frame(height: 200)
            PantrixGraph(
                nodes: steps.map { PantrixGraphNode(key: $0, label: $0, size: CGSize(width: 72, height: 28)) },
                links: stepLinks,
                state: fittedToo,
                direction: .topToBottom,
                ground: .plain,
                zoomButtons: false,
                style: PantrixGraphStyle(layerGap: 32, linkShape: .elbow, arrowSize: 6)
            ) { node in
                PantrixText(node.label)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .frame(height: 260)
        }
    }
}
