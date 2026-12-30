import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct DataTests {
    // MARK: Tags, rows and pages

    @Test func `a tag and a row are pressed and say what they are`() async throws {
        let pressed = Heard<String>()
        let stage = try await Stage {
            PantrixTag("Late", tone: .danger, dot: true, tagKey: "state") { pressed.append("tag") }
            PantrixTag("New", variant: .outline, pulse: true)
            PantrixListItem(
                "Ada Lovelace",
                supportingText: "The engine",
                overline: "Today",
                trailingText: "12:40",
                chevron: true,
                selected: true,
                divider: .full,
                tagKey: "ada",
                action: { pressed.append("row") },
                leading: { PantrixIcon(.person) },
                trailing: { PantrixTag("1") }
            )
            PantrixListItem("Read only")
        }
        try await stage.activate("Tag_state")
        try await stage.activate("ListItem_ada")
        #expect(pressed.all == ["tag", "row"])
        let row = try stage.element("ListItem_ada")
        #expect(row.traits.contains(.selected))
        for words in ["Ada Lovelace", "The engine", "Today", "12:40"] { #expect(row.label.contains(words)) }
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a row that is a switch or a checkbox is turned by a press anywhere on it`() async throws {
        let (isDark, isChosen) = (Box(false), Box(true))
        let stage = try await Stage {
            PantrixListItem(
                "Dark mode",
                checked: Bindable(isDark).value,
                supportingText: "At night",
                tagKey: "dark"
            ) {
                PantrixIcon(.settings)
            }
            PantrixListItem(
                "Ada",
                checked: Bindable(isChosen).value,
                control: .checkbox,
                controlPosition: .start,
                tagKey: "ada"
            )
            PantrixListItem("Kept", checked: .constant(true), readOnly: true, tagKey: "kept")
            PantrixListItem("Off", checked: .constant(false), tagKey: "off").disabled(true)
        }
        let row = try stage.element("ListItem_dark")
        #expect(row.label == "Dark mode, At night" && row.value == "Off" && row.traits.contains(.toggleButton))
        try await stage.activate("ListItem_dark")
        try await stage.activate("ListItem_ada")
        #expect(isDark.value && !isChosen.value)
        #expect(try stage.element("ListItem_dark").value == "On")
        #expect(stage.haptics.played == [.toggleOn, .toggleOff])
        #expect(stage.told == ["ListItem.toggle(ListItem_dark)", "ListItem.toggle(ListItem_ada)"])
        #expect(stage.analytics.events.map { $0.props["checked"] } == ["true", "false"])
        let kept = try stage.element("ListItem_kept")
        #expect(kept.value == "On" && !kept.traits.contains(.toggleButton) && !kept.traits.contains(.button))
        #expect(try !stage.element("ListItem_off").isEnabled)
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `what leads a row's supporting text stands before it, and is read by itself`() async throws {
        let (tag, rows) = (Box(CGRect.zero), Box<[String: CGFloat]>([:]))
        let pressed = Heard<String>()
        let long = String(repeating: "Kadıköy to Beşiktaş ", count: 20)
        let stage = try await Stage {
            PantrixListItem(
                "Route",
                supportingText: long,
                supportingMaxLines: 1,
                tagKey: "route",
                action: { pressed.append("row") },
                supportingLeading: { PantrixTag("Open", tagKey: "state").placed { tag.value = $0 } }
            )
            .sized { rows.value["marked"] = $0.width }
            PantrixListItem("Route", supportingText: long, supportingMaxLines: 1).sized {
                rows.value["plain"] = $0.width
            }
            PantrixListItem(
                "Nothing now",
                supportingText: "Words",
                supportingLeading: { if pressed.all.count > 9 { Text("x") } }
            )
        }
        let row = try stage.element("ListItem_route")
        #expect(row.label.hasPrefix("Route, Kadıköy"))
        #expect(stage.said.contains("Open") && !row.label.contains("Open"))
        #expect(tag.value.minX == row.frame.minX + 16 && tag.value.maxX < row.frame.midX, "\(tag.value) \(row.frame)")
        #expect(tag.value.minY > row.frame.midY - 4, "on the second line")
        #expect(rows.value["marked"] == rows.value["plain"], "the text is cut, and the row is no wider")
        try await stage.activate("ListItem_route")
        #expect(pressed.all == ["row"])
    }

    @Test func `a pagination turns the pages`() async throws {
        let page = Box(5)
        let size = Box(25)
        let jumped = Box(0)
        let stage = try await Stage {
            PantrixPagination(page: Bindable(page).value, pageCount: 9, firstAndLast: true, tagKey: "rows")
            PantrixPagination(page: .constant(4), pageCount: 9, tagKey: "waiting").disabled(true)
            PantrixPageSize(pageSize: Bindable(size).value, tagKey: "rows")
            PantrixPageJump(pageCount: 9, tagKey: "rows") { jumped.value = $0 }
        }
        let buttons = stage.tags.filter { $0.hasPrefix("Pagination_rows.") }
        #expect(buttons.count > 4)
        try await stage.activate(try #require(buttons.first { $0.lowercased().contains("next") }))
        #expect(page.value == 6)
        try await stage.activate(try #require(buttons.first { $0.lowercased().contains("first") }))
        #expect(page.value == 1)
        #expect(stage.told.contains { $0.hasPrefix("Pagination.") })
        #expect(stage.said.contains("Per page") && stage.said.contains("Go to page"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `a pagination narrower than its buttons is drawn smaller, and whole`(_ locale: PantrixLocale) async throws {
        let page = Box(5)
        let room = Box(CGRect.zero)
        let stage = try await Stage(locale: locale) {
            PantrixPagination(page: Bindable(page).value, pageCount: 90, firstAndLast: true, tagKey: "narrow")
                .frame(width: 120, alignment: .leading)
                .placed { room.value = $0 }
                .padding(.leading, 40)
        }
        let steps = ["first", "previous", "next", "last"].map { "Pagination_narrow.Step_\($0)" }
        let frames = try steps.map { try stage.element($0).frame }
        #expect(frames.allSatisfy { room.value.insetBy(dx: -1, dy: -1).contains($0) }, "\(frames) in \(room.value)")
        let edges = locale == .arabic ? (frames[0].maxX, room.value.maxX) : (frames[0].minX, room.value.minX)
        #expect(abs(edges.0 - edges.1) < 1, "it starts where its place does")
        #expect(frames.allSatisfy { $0.width > 20 })
        try await stage.activate(steps[2])
        #expect(page.value == 6)
    }

    @Test func `a carousel is turned by its buttons and by its caller`() async throws {
        let slide = Box(0)
        let stage = try await Stage {
            PantrixCarousel(
                pageCount: 3,
                currentPage: Bindable(slide).value,
                loop: true,
                style: PantrixCarouselStyle(controls: .always),
                tagKey: "photos"
            ) { index in PantrixText("Slide \(index + 1)").frame(maxWidth: .infinity, minHeight: 80) }
        }
        let buttons = stage.tags.filter { $0.hasPrefix("Carousel_photos.") }
        try await stage.activate(try #require(buttons.first { $0.lowercased().contains("next") }))
        try await stage.view.settle { slide.value == 1 }
        try await stage.activate(try #require(buttons.first { $0.lowercased().contains("previous") }))
        try await stage.view.settle { slide.value == 0 }
        slide.value = 2
        try await stage.view.settle { stage.said.contains("Slide 3") }
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `a carousel starts on the slide it is given, however narrow its room`(_ locale: PantrixLocale) async throws {
        let starts = [1, 1, 3, 6]
        let rooms = Box([Int: CGRect]())
        let slides = Box([Int: CGRect]())
        let stage = try await Stage(locale: locale) {
            VStack {
                ForEach(starts.indices, id: \.self) { place in
                    PantrixCarousel(pageCount: 7, currentPage: .constant(starts[place])) { index in
                        Color.red.frame(maxWidth: .infinity, minHeight: 56).placed {
                            if index == starts[place] { slides.value[place] = $0 }
                        }
                    }
                    .placed { rooms.value[place] = $0 }
                    .padding(CGFloat(20 * place))
                }
            }
        }
        try await stage.view.settle { rooms.value.count == 4 && slides.value.count == 4 }
        for place in starts.indices {
            let (slide, room) = (try #require(slides.value[place]), try #require(rooms.value[place]))
            #expect(abs(slide.minX - room.minX) < 1 && abs(slide.maxX - room.maxX) < 1, "\(place): \(slide) in \(room)")
        }
    }

    @Test func `a carousel is as tall as its slide each time it comes to it`() async throws {
        let slide = Box(3)
        let room = Box(CGRect.zero)
        let stage = try await Stage {
            PantrixCarousel(pageCount: 6, currentPage: Bindable(slide).value) { index in
                PantrixText("Slide").frame(maxWidth: .infinity, minHeight: index == 4 ? 240 : 60)
            }
            .placed { room.value = $0 }
            .padding(60)
        }
        let first = room.value.height
        slide.value = 4
        try? await stage.view.settle { abs(room.value.height - first - 180) < 1 }
        #expect(abs(room.value.height - first - 180) < 1, "\(room.value.height), and \(first) at first")
        slide.value = 3
        try? await stage.view.settle { abs(room.value.height - first) < 1 }
        #expect(abs(room.value.height - first) < 1, "\(room.value.height), and \(first) at first")
    }

    // MARK: Trees

    private var files: [PantrixTreeNode] {
        [
            PantrixTreeNode(
                key: "app",
                label: "app",
                children: [
                    PantrixTreeNode(key: "app/a", label: "a.swift"), PantrixTreeNode(key: "app/b", label: "b.swift")
                ],
                icon: .folder
            ), PantrixTreeNode(key: "docs", label: "docs", hasChildren: true)
        ]
    }

    @Test func `a tree opens its branches and chooses a row`() async throws {
        let open = Box<Set<String>>([])
        let chosen = Box<Set<String>>([])
        let acted = Heard<String>()
        let stage = try await Stage {
            PantrixTreeView(
                nodes: files,
                expanded: Bindable(open).value,
                selection: .single,
                selected: Bindable(chosen).value,
                loading: ["docs"],
                guides: true,
                tagKey: "files",
                rowAction: { node in PantrixTreeRowAction(.delete, label: "Delete") { acted.append(node.key) } },
                trailing: { node in if node.key == "docs" { PantrixTag("2") } }
            )
        }
        #expect(!stage.has("TreeView_files.Node_app_a"))
        #expect(try stage.element("TreeView_files.Node_app").value.contains("Collapsed"))
        open.value = ["app"]
        try await stage.view.settle { stage.has("TreeView_files.Node_app_a") }
        try await stage.activate("TreeView_files.Node_app_a")
        #expect(chosen.value == ["app/a"])
        #expect(try stage.element("TreeView_files.Node_app_a").traits.contains(.selected))
        #expect(stage.told == ["TreeView.select(TreeView_files)"])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a checked branch checks what it holds`() async throws {
        let chosen = Box<Set<String>>([])
        let stage = try await Stage {
            PantrixTreeView(
                nodes: files,
                expanded: .constant(["app"]),
                selection: .checkbox,
                selected: Bindable(chosen).value,
                filter: "a",
                tagKey: "files"
            )
        }
        try await stage.activate("TreeView_files.Node_app")
        #expect(chosen.value.isSuperset(of: ["app/a", "app/b"]))
        try await stage.activate("TreeView_files.Node_app_a")
        #expect(!chosen.value.contains("app/a"))
    }

    /// A tree of a hundred thousand rows, as a source gives it.
    private struct Many: PantrixTreeSource {
        func childCount(of parent: PantrixTreeNode?) -> Int { parent == nil ? 100_000 : 3 }
        func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode {
            let key = parent.map { "\($0.key)/\(index)" } ?? "\(index)"
            return PantrixTreeNode(key: key, label: "Row \(key)", hasChildren: parent == nil)
        }
    }

    @Test func `a tree of a hundred thousand rows builds the ones in view`() async throws {
        let state = PantrixTreeViewState()
        let clock = ContinuousClock()
        var stage: Stage?
        let time = try await clock.measure {
            stage = try await Stage {
                PantrixLazyTreeView(source: Many(), expanded: .constant(["1"]), state: state, tagKey: "many")
                    .frame(height: 400)
            }
        }
        let shown = try #require(stage)
        #expect(shown.has("LazyTreeView_many.Node_1_2"))
        #expect(shown.tags.count < 60)
        state.scrollToKey("50000")
        try await shown.view.settle { shown.has("LazyTreeView_many.Node_50000") }
        #expect(time < .seconds(5), "\(time)")
    }

    @Test func `a branch opened and a row in it asked for at once is scrolled to`() async throws {
        let orders = (0..<60).map { order in
            PantrixTreeNode(
                key: "o\(order)",
                label: "Order \(order)",
                children: (0..<60).map { PantrixTreeNode(key: "o\(order)i\($0)", label: "Item \($0)") }
            )
        }
        let state = PantrixTreeViewState()
        let open = Box<Set<String>>([])
        let room = Box(CGRect.zero)
        let stage = try await Stage {
            // With the motion the test theme leaves out: the rows of the branch are on their way as the tree scrolls.
            PantrixTheme(motion: PantrixMotion(reduceMotion: false)) {
                PantrixLazyTreeView(nodes: orders, expanded: Bindable(open).value, state: state, tagKey: "orders")
                    .frame(height: 360)
                    .placed { room.value = $0 }
            }
        }
        for key in ["o40i42", "o3i50", "o59i59"] {
            open.value.insert(String(key.prefix { $0 != "i" }))
            state.scrollToKey(key)
            try await stage.view.settle { stage.inSight("LazyTreeView_orders.Node_\(key)", of: room.value) }
            try await Task.sleep(for: .milliseconds(400))
            #expect(stage.inSight("LazyTreeView_orders.Node_\(key)", of: room.value), "\(key) stays")
        }
    }

    @Test func `what opens a branch, a value and a card says what it does`() async throws {
        let branches = Box<Set<String>>([])
        let values = Box<Set<String>>([""])
        let cards = Box<Set<String>>(["a"])
        let stage = try await Stage(locale: .turkish) {
            PantrixTreeView(
                nodes: files,
                expanded: Bindable(branches).value,
                selection: .single,
                selected: .constant([]),
                tagKey: "files"
            )
            PantrixJsonView(
                #"{"user": {"name": "Ada"}}"#,
                expanded: Bindable(values).value,
                tagKey: "a",
                onSelect: { _ in }
            )
            PantrixGraph(
                nodes: ["a", "b"].map { PantrixGraphNode(key: $0, label: $0) },
                links: [PantrixGraphLink(from: "a", to: "b")],
                expanded: Bindable(cards).value,
                tagKey: "g"
            ) { PantrixText($0.label) }
            .frame(height: 300)
        }
        try await stage.view.act("Genişlet", on: "TreeView_files.Node_app")
        #expect(branches.value == ["app"])
        #expect(try stage.element("TreeView_files.Node_app").value.contains("Genişletildi"))
        try await stage.view.act("Daralt", on: "TreeView_files.Node_app")
        #expect(branches.value.isEmpty)
        try await stage.view.act("Genişlet", on: "JsonView_a.Row_/user")
        #expect(values.value == ["", "/user"])
        try await stage.view.settle { stage.has("Graph_g.Node_a") }
        try await stage.view.act("Daralt", on: "Graph_g.Node_a")
        #expect(cards.value.isEmpty)
    }

    // MARK: Code

    @Test func `a code block copies all of its code`() async throws {
        let clipboard = PantrixTestClipboard()
        let copied = Heard<Bool>()
        let stage = try await Stage {
            PantrixCodeBlock(
                "let a = 1\n\tlet b = 2\n",
                title: "a.swift",
                lineNumbers: true,
                firstLineNumber: 9,
                tagKey: "code",
                onCopy: { copied.append($0) },
                trailing: { PantrixTag("2") }
            )
            .environment(\.pantrixClipboard, clipboard)
            PantrixCodeBlock(
                lines: [
                    PantrixCodeLine(
                        "x",
                        mark: PantrixCodeMark(.warning, message: "Unused", source: "lint", gutter: "~")
                    ),
                    PantrixCodeLine("y", mark: PantrixCodeMark(.info, bar: .primary, description: "Changed"))
                ],
                softWrap: true,
                copyable: false,
                tagKey: "marked"
            )
        }
        #expect(try stage.element("CodeBlock_code.Line_9").label == "let a = 1")
        #expect(try stage.element("CodeBlock_marked.Line_2").value == "Changed")
        #expect(try stage.element("CodeBlock_marked.Note_1").label.contains("Unused"))
        try await stage.activate("CodeBlock_code.Button_copy")
        try await stage.view.settle { clipboard.text != nil }
        #expect(clipboard.text == "let a = 1\n\tlet b = 2")
        #expect(copied.all == [true])
        #expect(stage.told == ["CodeBlock.copy(CodeBlock_code)"])
        #expect(try stage.element("CodeBlock_code.Button_copy").label == "Copied")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `code and a document of ten thousand lines open at once`() async throws {
        let code = (1...10_000).map { "let value\($0) = \($0)" }.joined(separator: "\n")
        let json = "[" + (1...10_000).map(String.init).joined(separator: ",") + "]"
        let clock = ContinuousClock()
        var stage: Stage?
        let editor = PantrixCodeEditorState(code)
        let time = try await clock.measure {
            stage = try await Stage {
                PantrixCodeBlock(code, lineNumbers: true, tagKey: "long").frame(height: 200)
                PantrixJsonView(json, tagKey: "long").frame(height: 200)
                PantrixCodeEditor(editor, highlighter: Comments(), tagKey: "long").frame(height: 200)
            }
        }
        let shown = try #require(stage)
        #expect(shown.has("CodeBlock_long.Line_1") && !shown.has("CodeBlock_long.Line_9000"))
        #expect(shown.has("JsonView_long.Row_/0") && !shown.has("JsonView_long.Row_/9000"))
        #expect(time < .seconds(5), "\(time)")
        let typing = clock.measure {
            for _ in 0..<20 { editor.edit(kind: .typing) { $0.replace(0..<0, with: "x") } }
        }
        #expect(typing < .seconds(1), "\(typing)")
    }

    @Test func `a JSON view folds, selects and is walked to a value`() async throws {
        let json = #"{"user": {"name": "Ada", "tags": ["a", "b"]}, "ok": true}"#
        let path = Box<String?>(nil)
        let state = PantrixJsonViewState()
        let stage = try await Stage {
            PantrixJsonView(
                json,
                expandedDepth: 1,
                lineNumbers: true,
                selectedPath: path.value,
                state: state,
                tagKey: "a",
                onSelect: { path.value = $0 }
            )
            PantrixJsonView("[1", softWrap: false, copyable: false, tagKey: "b")
        }
        #expect(!stage.has("JsonView_a.Row_/user/name"))
        #expect(try stage.element("JsonView_a.Row_/user").label.contains("user"))
        #expect(try stage.element("JsonView_a.Row_/user").value == "Collapsed")
        #expect(stage.has("JsonView_a.Row_root"))
        try await stage.activate("JsonView_a.Row_/ok")
        #expect(path.value == "/ok")
        #expect(try stage.element("JsonView_a.Row_/ok").traits.contains(.selected))
        state.scrollToPath("/user/tags/1")
        try await stage.view.settle { stage.has("JsonView_a.Row_/user/tags/1") }
        #expect(state.wanted == nil)
        #expect(stage.has("JsonView_b.Note_fault"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a document scrolls in its own height, and the page round it stands still`() async throws {
        let orders = (0..<40).map { #"{"id": \#($0), "status": "sent", "total": 1}"# }
        let json = "[\(orders.joined(separator: ","))]"
        let state = PantrixJsonViewState()
        let room = Box(CGRect.zero)
        let stage = try await Stage {
            ScrollView {
                VStack(spacing: 0) {
                    PantrixJsonView(json, expandedDepth: 1, state: state, tagKey: "orders")
                        .frame(height: 240)
                        .placed { room.value = $0 }
                    Color.clear.frame(height: 2000)
                }
            }
        }
        let stood = room.value
        state.scrollToPath("/36/status")
        try await stage.view.settle { stage.inSight("JsonView_orders.Row_/36/status", of: stood) }
        try await Task.sleep(for: .milliseconds(400))
        #expect(room.value == stood)
        #expect(stage.inSight("JsonView_orders.Row_/36/status", of: stood))
    }

    @Test func `a JSON view asks its caller to open a value`() async throws {
        let open = Box<Set<String>>([""])
        let stage = try await Stage {
            PantrixJsonView(
                #"{"a": [1], "b": 2}"#,
                expanded: Bindable(open).value,
                search: "2",
                softWrap: false,
                tagKey: "a"
            )
        }
        try await stage.activate("JsonView_a.Row_/a")
        #expect(open.value == ["", "/a"])
        try await stage.view.settle { stage.has("JsonView_a.Row_/a/0") }
        #expect(stage.has("JsonView_a.End_/a") || !stage.said.contains("]"))
        #expect(stage.told == ["JsonView.expand(JsonView_a)"])
    }

    @Test func `a comparison opens what it folds and goes to a change`() async throws {
        let before = (1...40).map { "line \($0)" }.joined(separator: "\n")
        let after = before.replacing("line 20\n", with: "line x\n") + "\nmore"
        let state = PantrixDiffViewState()
        let stage = try await Stage {
            PantrixDiffView(
                before: before,
                after: after,
                layout: .unified,
                beforeTitle: "a",
                afterTitle: "b",
                state: state,
                tagKey: "d"
            )
            .frame(height: 500)
        }
        #expect(state.changes.count == 2)
        #expect(stage.has("DiffView_d.Header_titles"))
        #expect(stage.has("DiffView_d.Fold_0"))
        #expect(try stage.element("DiffView_d.Fold_0").label == "Unchanged lines: 16")
        #expect(stage.has("DiffView_d.Row_19_before") && stage.has("DiffView_d.Row_19_after"))
        try await stage.activate("DiffView_d.Fold_0")
        try await stage.view.settle { stage.has("DiffView_d.Row_0") }
        state.scrollToChange(1)
        try await stage.view.settle { state.shownChange == 1 }
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `two long texts are compared away from the screen`() async throws {
        let before = (1...6000).map { "a line of some length, number \($0)" }.joined(separator: "\n")
        let state = PantrixDiffViewState()
        let stage = try await Stage {
            PantrixDiffView(
                before: before,
                after: before.replacing("number 3000\n", with: "x\n"),
                layout: .sideBySide,
                softWrap: false,
                state: state
            )
            .frame(height: 300)
        }
        try await stage.view.settle { state.changes.count == 1 }
        #expect(state.changes.first?.firstLine == 2999)
    }

    // MARK: Tables

    private struct Guest {
        let name: String
        let city: String
        let total: Int
    }

    private let guests = [
        Guest(name: "Ada", city: "London", total: 12), Guest(name: "Grace", city: "New York", total: 3),
        Guest(name: "Alan", city: "London", total: 87)
    ]

    private var columns: [PantrixDataTableColumn<Guest>] {
        [
            .text(key: "name", header: "Name", minWidth: 60, pin: .start) { $0.name },
            .text(key: "city", header: "City", minWidth: 60, sortable: true, resizable: true, subtitle: "text") {
                $0.city
            },
            PantrixDataTableColumn(key: "total", header: "Total", alignment: .trailing, fitsContent: true) { guest in
                PantrixTag("\(guest.total)")
            }
        ]
    }

    @Test(arguments: [PantrixDataTableLayout.table, .list])
    func `a table orders, chooses and opens its rows`(_ layout: PantrixDataTableLayout) async throws {
        let sort = Box<[PantrixDataTableSort]>([])
        let chosen = Box<Set<String>>(["elsewhere"])
        let open = Box<Set<String>>([])
        let pressed = Heard<String>()
        let stage = try await Stage {
            PantrixDataTable(
                rows: guests.sorted(by: sort.value.comparator(columns)),
                columns: columns,
                rowKey: { $0.name },
                rowLabel: { $0.name },
                rowEnabled: { $0.name != "Alan" },
                rowTone: { $0.name == "Grace" ? .warning : nil },
                sort: Bindable(sort).value,
                selected: Bindable(chosen).value,
                expanded: Bindable(open).value,
                expansion: .single,
                variant: .grid,
                striped: true,
                layout: layout,
                selectedCell: PantrixDataTableCell(row: "Ada", column: "city"),
                rowAccent: { $0.total > 50 ? .danger : nil },
                tagKey: "guests",
                onRowClick: { pressed.append($0.name) },
                rowDetail: { PantrixText("\($0.name) lives in \($0.city).") },
                toolbar: { PantrixText("Guests") },
                footer: { PantrixText("3 rows") }
            )
        }
        try await stage.activate("DataTable_guests.Header_city")
        #expect(sort.value == [PantrixDataTableSort("city")])
        #expect(try stage.element("DataTable_guests.Header_city").value == "Sorted ascending")
        try await stage.activate("DataTable_guests.SelectAll_rows")
        #expect(chosen.value == ["elsewhere", "Ada", "Grace"], "a closed row is not chosen")
        try await stage.activate("DataTable_guests.Select_Ada")
        #expect(chosen.value == ["elsewhere", "Grace"])
        #expect(try stage.element("DataTable_guests.Select_Ada").label == "Select Ada")
        try await stage.activate("DataTable_guests.Toggle_Ada")
        try await stage.view.settle { stage.said.contains("Ada lives in London.") }
        try await stage.activate("DataTable_guests.Toggle_Grace")
        #expect(open.value == ["Grace"])
        try await stage.activate("DataTable_guests.Row_Grace")
        #expect(pressed.all == ["Grace"])
        #expect(try !stage.element("DataTable_guests.Row_Alan").isEnabled)
        try await stage.activate("DataTable_guests.Toggle_Alan")
        #expect(open.value == ["Alan"], "what a closed row holds is read all the same")
        #expect(try stage.element("DataTable_guests.Cell_Ada/city").traits.contains(.selected))
        #expect(stage.has("DataTable_guests.Slot_toolbar") && stage.has("DataTable_guests.Slot_footer"))
        #expect(
            stage.told
                == ["sort", "selectAll", "select", "expand", "expand", "open", "expand"].map {
                    "DataTable.\($0)(DataTable_guests)"
                }
        )
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test(arguments: [PantrixDataTableLayout.table, .list])
    func `rows in groups have a heading over each run of them`(_ layout: PantrixDataTableLayout) async throws {
        let chosen = Box<Set<String>>([])
        func group(_ guest: Guest) -> PantrixDataTableGroup? {
            guest.city == "London" ? .init(key: "London", header: "In London", count: 1200) : nil
        }
        let stage = try await Stage {
            PantrixDataTable(
                rows: guests,
                columns: columns,
                rowKey: { $0.name },
                selected: Bindable(chosen).value,
                layout: layout,
                style: PantrixDataTableStyle(groupMinHeight: 30),
                rowGroup: { guest in group(guest) },
                tagKey: "plain"
            )
            PantrixDataTable(
                rows: guests.sorted { $0.city < $1.city },
                columns: columns,
                rowKey: { $0.name },
                layout: layout,
                rowGroup: { .init(key: $0.city, header: $0.city) },
                tagKey: "own",
                groupHeader: { group, rows in PantrixText("\(group.header): \(rows.map(\.total).reduce(0, +))") }
            )
        }
        let headings = stage.view.elements.filter { $0.tag == "DataTable_plain.Group_London" }
        #expect(headings.count == 2, "the group's rows are not together, and each part has one")
        #expect(headings.first?.label == "In London, 1,200" || headings.first?.label == "In London, 1200")
        #expect(headings.first?.traits.contains(.header) == true)
        #expect(headings.first?.frame.height == 30 || headings.first?.frame.height ?? 0 > 30)
        let first = try stage.element("DataTable_plain.Row_Ada").frame
        #expect((headings.first?.frame.maxY ?? 0) <= first.minY + 1)
        try await stage.activate("DataTable_plain.SelectAll_rows")
        #expect(chosen.value == ["Ada", "Grace", "Alan"], "a heading is no row")
        #expect(try stage.element("DataTable_own.Group_London").label == "London: 99")
        #expect(try stage.element("DataTable_own.Group_New York").label == "New York: 3")
        let found = await stage.findings.settled()
        let isInParts = found.allSatisfy {
            $0.check == .duplicateTestTag && $0.testTag == "DataTable_plain.Group_London"
        }
        #expect(
            isInParts,
            "a test cannot tell a group's parts apart, and nothing else is found: \(found.map(\.message))"
        )
    }

    @Test func `a header that fits its content is as wide in the rows' order as out of it`() async throws {
        let sort = Box<[PantrixDataTableSort]>([])
        let widths = Box<[Int: CGFloat]>([:])
        let light = PantrixTextStyle(weight: .light)
        let stage = try await Stage {
            PantrixDataTable(
                rows: guests,
                columns: [
                    .text(key: "name", header: "Name", minWidth: 60, sortable: true) { $0.name },
                    .text(key: "total", header: "Total of all orders", sortable: true, fitsContent: true) {
                        "\($0.total)"
                    }
                ],
                rowKey: { $0.name },
                sort: Bindable(sort).value,
                multiSort: true,
                layout: .table,
                sortedHeaderTextStyle: light,
                tagKey: "fits"
            )
        }
        widths.value[0] = try stage.element("DataTable_fits.Header_total").frame.width
        sort.value = [PantrixDataTableSort("name"), PantrixDataTableSort("total")]
        await stage.view.settle()
        widths.value[1] = try stage.element("DataTable_fits.Header_total").frame.width
        #expect(widths.value[0] == widths.value[1], "\(widths.value)")
        // Its words in the heavier type, its arrow and its place in the order have room.
        let type = CodeType(
            PantrixTypography.standard.label.merged(with: PantrixTextStyle(weight: .semibold)),
            for: .large
        )
        #expect(widths.value[0] ?? 0 >= type.width(of: "Total of all orders") + 32 + 4 + 16)
    }

    @Test func `a column is made wider, and brought into view`() async throws {
        let state = PantrixDataTableState()
        let stage = try await Stage {
            PantrixDataTable(rows: guests, columns: columns, layout: .table, state: state, tagKey: "t")
        }
        try await stage.view.adjust("DataTable_t.Resize_city", larger: true)
        let wide = try #require(state.columnWidths["city"])
        #expect(wide > 60)
        state.columnWidths = ["city": 900]
        try await stage.view.settle { state.columnScrollRange > 400 }
        state.scrollToColumn("total", animated: false)
        #expect(state.columnScroll == state.columnScrollRange)
        state.scrollToColumn("name", animated: false)
        state.scrollColumns(by: -9999, animated: false)
        #expect(state.columnScroll == 0)
    }

    @Test func `a table waits for its rows, and says that there are none`() async throws {
        let stage = try await Stage {
            PantrixDataTable(rows: guests, columns: columns, loading: true, loadingRows: 2, layout: .table, tagKey: "a")
            PantrixDataTable(rows: guests, columns: columns, loading: true, loadingRows: 2, layout: .list, tagKey: "b")
            PantrixDataTable(rows: [], columns: columns, tagKey: "c")
            PantrixDataTable(rows: [], columns: columns, tagKey: "d", empty: { PantrixText("Nobody yet") })
            PantrixDataTable(rows: guests, columns: columns, loading: true, loadingRows: 40, layout: .list, tagKey: "e")
                .frame(height: 200)
                .pantrixTestTag("room")
        }
        #expect(try stage.element("DataTable_a.State_loading").label == "Loading")
        #expect(try stage.element("DataTable_b.State_loading").label == "Loading")
        // Where they end at the window's foot they go on under the home indicator, as everything that scrolls does.
        let (room, rows) = (try stage.element("room").frame, try stage.element("DataTable_e.State_loading").frame)
        #expect(room.height < 250 && rows.height <= room.height, "they keep to the room they have")
        #expect(stage.said.contains("No rows") && stage.said.contains("Nobody yet"))
    }

    @Test(arguments: [PantrixDataTableLayout.table, .list])
    func `a table of few rows takes the height it is given where its style asks`(
        _ layout: PantrixDataTableLayout
    ) async throws {
        let room = Box<[String: CGRect]>([:])
        let stage = try await Stage {
            ForEach(["fills", "hugs", "waits", "empty"], id: \.self) { key in
                PantrixDataTable(
                    rows: key == "empty" ? [] : Array(guests.prefix(1)),
                    columns: columns,
                    loading: key == "waits",
                    loadingRows: 1,
                    layout: layout,
                    style: key == "hugs" ? nil : PantrixDataTableStyle(fillsHeight: true),
                    tagKey: key,
                    footer: { PantrixText("Foot").placed { room.value[key + ".foot"] = $0 } }
                )
                .placed { room.value[key] = $0 }
                .frame(height: 240, alignment: .top)
            }
        }
        for key in ["fills", "waits", "empty"] {
            let table = try #require(room.value[key])
            #expect(table.height == 240, "\(key)")
            #expect(try table.maxY - #require(room.value[key + ".foot"]).maxY < 20, "the foot of \(key) is at its foot")
        }
        #expect(try #require(room.value["hugs"]).height < 200)
        let first = try stage.element("DataTable_fills.Row_0").frame
        #expect(try first.minY - #require(room.value["fills"]).minY < 60, "the rows stay under the header")
    }

    @Test func `a table that fills its height is as tall as its rows in a page that scrolls`() async throws {
        let tall = Box<[Bool: CGFloat]>([:])
        _ = try await Stage {
            ScrollView {
                ForEach([true, false], id: \.self) { fills in
                    PantrixDataTable(rows: guests, columns: columns, style: PantrixDataTableStyle(fillsHeight: fills))
                        .sized { tall.value[fills] = $0.height }
                }
            }
        }
        #expect(tall.value.count == 2 && tall.value[true] == tall.value[false])
    }

    @Test func `a table of ten thousand rows builds the ones in view`() async throws {
        let rows = (0..<10_000).map { Guest(name: "Guest \($0)", city: "City \($0 % 90)", total: $0) }
        let state = PantrixDataTableState()
        let clock = ContinuousClock()
        var stage: Stage?
        let time = try await clock.measure {
            stage = try await Stage {
                PantrixDataTable(
                    rows: rows,
                    columns: Array(columns.prefix(2)),
                    rowKey: { $0.name },
                    layout: .table,
                    state: state,
                    tagKey: "big"
                )
                .frame(height: 600)
            }
        }
        let shown = try #require(stage)
        #expect(shown.has("DataTable_big.Row_Guest 0"))
        #expect(shown.tags.count < 150)
        state.scrollToRow("Guest 7000")
        try await shown.view.settle { shown.has("DataTable_big.Row_Guest 7000") }
        #expect(time < .seconds(5), "\(time)")
    }

    // MARK: Graphs

    @Test func `a graph chooses a card, closes one, and looks closer`() async throws {
        let chosen = Box<String?>(nil)
        let open = Box<Set<String>>(["a"])
        let state = PantrixGraphState()
        let stage = try await Stage {
            PantrixGraph(
                nodes: ["a", "b", "c"].map { PantrixGraphNode(key: $0, label: "Card \($0)") },
                links: [
                    PantrixGraphLink(from: "a", to: "b", label: "one"), PantrixGraphLink(from: "a", to: "c"),
                    PantrixGraphLink(from: "c", to: "a")
                ],
                state: state,
                selectedKey: chosen.value,
                expanded: Bindable(open).value,
                panning: .twoFingers,
                tagKey: "g",
                onSelect: { chosen.value = $0 }
            ) { node in
                HStack {
                    PantrixText(node.label)
                    PantrixGraphFoldButton()
                }
                .padding(8)
            }
            .frame(height: 400)
        }
        try await stage.view.settle { stage.has("Graph_g.Node_b") }
        let card = try stage.element("Graph_g.Node_a")
        #expect(card.label == "Card a")
        #expect(card.value.contains("Expanded"))
        try await stage.activate("Graph_g.Node_b")
        #expect(chosen.value == "b")
        #expect(try stage.element("Graph_g.Node_b").traits.contains(.selected))
        open.value = []
        try await stage.view.settle { !stage.has("Graph_g.Node_b") }
        #expect(state.zoom == 1)
        try await stage.activate("g.IconButton_zoom_in")
        #expect(abs(state.zoom - 1.2) < 0.001)
        try await stage.activate("g.IconButton_fit")
        #expect(state.zoom == 1)
        #expect(await stage.findings.settled().map(\.check) == [.graphCycle])
    }

    // MARK: What 1.0.0 brought

    @Test func `names are joined as the language joins them`() {
        #expect(PantrixStrings.english.listed("a", nil, "b") == "a, b")
        #expect(PantrixStrings.arabic.listed("a", "b") == "a، b")
    }
}
