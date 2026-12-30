import PantrixFoundation
import SwiftUI
import Testing
import UIKit

@testable import PantrixComponents

struct DataLogicTests {
    // MARK: Pages

    @Test func `the pages near the one on screen stay, and one alone is never folded`() {
        let fold = PaginationFold(siblings: 1, boundaries: 1)
        #expect(fold.items(page: 1, of: 9) == [1, 2, 3, 4, 5, nil, 9])
        #expect(fold.items(page: 5, of: 9) == [1, nil, 4, 5, 6, nil, 9])
        #expect(fold.items(page: 4, of: 9) == [1, 2, 3, 4, 5, nil, 9])
        #expect(fold.items(page: 3, of: 5) == [1, 2, 3, 4, 5])
        #expect(fold.count(of: 20) == 7)
        #expect(PaginationFold(siblings: 2, boundaries: 2).narrower(than: 50).map(\.siblings) == [2, 1, 0, 0])
    }

    @Test func `a button at the row's end hands its focus on`() {
        let (previous, next, last) = (
            PaginationStop.step(.previous), PaginationStop.step(.next), PaginationStop.step(.last)
        )
        #expect(next.onward(at: 9, of: 9, isNumbered: true) == .page(9))
        #expect(last.onward(at: 9, of: 9, isNumbered: true) == .page(9))
        #expect(PaginationStop.step(.first).onward(at: 1, of: 9, isNumbered: true) == .page(1))
        #expect(next.onward(at: 9, of: 9, isNumbered: false) == previous)
        #expect(previous.onward(at: 1, of: 9, isNumbered: false) == next)
        #expect(next.onward(at: 8, of: 9, isNumbered: true) == nil, "it can still be pressed")
        #expect(previous.onward(at: 9, of: 9, isNumbered: true) == nil)
        #expect(PaginationStop.page(9).onward(at: 9, of: 9, isNumbered: true) == nil, "a page keeps the focus it has")
        #expect(next.onward(at: 1, of: 1, isNumbered: false) == nil, "nothing else can be pressed")
    }

    // MARK: Slides

    @Test func `a pointer presses the dot it is over`() {
        let ring = CarouselRing(count: 4, loop: false)
        #expect([0.01, 0.24, 0.26, 0.6, 0.99].map { ring.dot(at: $0) } == [0, 0, 1, 2, 3])
        #expect([-0.2, 1, 1.3].map { ring.dot(at: $0) } == [0, 3, 3], "past the row's ends")
    }

    @Test func `slides that go round are counted on past the last`() {
        let ring = CarouselRing(count: 3, loop: true)
        #expect(ring.page(of: 0) % 3 == 0)
        #expect(CarouselRing(count: 3, loop: false).page(of: 2) == 2)
    }

    // MARK: A table's columns

    private func ask(
        _ key: String,
        _ fixed: CGFloat?,
        min: CGFloat = 50,
        weight: CGFloat = 1,
        _ pin: PantrixDataTablePin = .none
    )
        -> ColumnAsk
    { ColumnAsk(key: key, fixed: fixed, min: min, weight: weight, pin: pin) }

    @Test func `columns share what the fixed ones leave, and none under its least`() {
        let table = TableGeometry([ask("a", 100), ask("b", nil), ask("c", nil, weight: 2)], viewport: 400, controls: 44)
        #expect(table.columns.map(\.width) == [100, 86, 170])
        #expect(table.columns.map(\.x) == [0, 100, 186])
        #expect(table.scrollRange == 0)
        let short = TableGeometry([ask("a", nil, min: 120), ask("b", nil), ask("c", nil)], viewport: 300, controls: 0)
        #expect(short.columns.map(\.width) == [120, 90, 90])
    }

    @Test func `columns that do not fit keep their least and scroll between the pinned ones`() {
        let asks = [ask("a", 100, .end), ask("b", 200), ask("c", 200), ask("d", 80, .start)]
        let table = TableGeometry(asks, viewport: 400, controls: 0, endControls: 0, edge: 0)
        #expect(table.columns.map(\.index) == [3, 1, 2, 0])
        #expect(table.startWidth == 80 && table.endWidth == 100)
        #expect(table.middleViewport == 220 && table.scrollRange == 180)
        #expect(table.linesDown(isGrid: false, gone: 0) == [300])
        #expect(table.linesDown(isGrid: false, gone: 90) == [80, 300])
        #expect(table.linesDown(isGrid: true, gone: 0) == [80, 300])
        let narrow = TableGeometry(asks, viewport: 250, controls: 0)
        #expect(narrow.startWidth == 0 && narrow.endWidth == 0, "too little would be left to scroll in")
        #expect(narrow.columns(in: .middle).map(\.index) == [3, 1, 2, 0])
    }

    @Test func `a cell the focus comes to is brought into the window by the shorter way`() {
        func way(_ span: ClosedRange<CGFloat>) -> CGFloat { SidewaysScroll.way(to: span, from: 100, window: 200) }
        #expect(way(120...280) == 0 && way(100...300) == 0)
        #expect(way(40...120) == -60, "to its start")
        #expect(way(280...360) == 60, "to its end")
        #expect(way(150...500) == 50, "one wider than the window, to its start")
    }

    @Test func `the keys scroll the rows as far as there are any`() {
        let rows = RowsGone(offset: 100, range: 500, window: 300)
        #expect(rows.target(of: .downArrow, row: 44) == 144)
        #expect(rows.target(of: .upArrow, row: 44) == 56)
        #expect(rows.target(of: .pageDown, row: 44) == 400)
        #expect(rows.target(of: .pageUp, row: 44) == 0, "no further than the first row")
        #expect(rows.target(of: .home, row: 44) == 0 && rows.target(of: .end, row: 44) == 500)
        #expect(rows.target(of: .return, row: 44) == nil)
        let atTheEnd = RowsGone(offset: 500, range: 500, window: 300)
        #expect(atTheEnd.target(of: .downArrow, row: 44) == nil, "the key is the page's")
        #expect(atTheEnd.target(of: .end, row: 44) == nil)
        #expect(RowsGone().target(of: .pageDown, row: 44) == nil)
        #expect(RowsGone.sideways(.rightArrow, isFromTheRight: false) == 1)
        #expect(RowsGone.sideways(.rightArrow, isFromTheRight: true) == -1, "back to the start")
        #expect(RowsGone.sideways(.downArrow, isFromTheRight: false) == nil)
    }

    @Test func `a cell stands across the columns it spans`() {
        let table = TableGeometry([ask("a", 50), ask("b", 60), ask("c", 70)], viewport: 180, controls: 0)
        let spanned = table.columns(in: .middle).spanned([1: 9])
        #expect(spanned.map(\.index) == [0, 1])
        #expect(spanned.map(\.width) == [50, 130])
    }

    @Test func `rows that follow one another in a group are one run`() {
        let groups = ["a", "a", nil, "b", "a", nil]
        let runs = GroupRun<Int>.runs(of: Array(groups.indices)) { place in
            groups[place].map { PantrixDataTableGroup(key: $0, header: "\($0) \(place)") }
        }
        #expect(runs.keys.sorted() == [0, 3, 4])
        #expect(runs[0]?.rows == [0, 1] && runs[0]?.group.header == "a 0", "as the first of them names it")
        #expect(runs[3]?.rows == [3] && runs[4]?.rows == [4])
        #expect(GroupRun<Int>.runs(of: [1, 2], in: nil).isEmpty)
        #expect(GroupRun<Int>.runs(of: []) { _ in PantrixDataTableGroup(key: "a", header: "A") }.isEmpty)
    }

    @Test func `a press on a header goes round its column's orders`() {
        let (up, down) = (PantrixDataTableSort("a"), PantrixDataTableSort("a", descending: true))
        let other = PantrixDataTableSort("b")
        #expect([PantrixDataTableSort]().pressed("a", isMultiple: false) == [up])
        #expect([up].pressed("a", isMultiple: false) == [down])
        #expect([down].pressed("a", isMultiple: false).isEmpty)
        #expect([other].pressed("a", isMultiple: false) == [up])
        #expect([other].pressed("a", isMultiple: true) == [other, up])
        #expect([other, up].pressed("a", isMultiple: true) == [other, down])
        #expect([other, down].pressed("a", isMultiple: true) == [other])
        #expect([other, down].nameToShow(before: nil) == "b")
        #expect([other, down].nameToShow(before: [other, up]) == "a")
        #expect([other].nameToShow(before: [other, up]) == nil)
    }

    @Test func `rows are ordered by the first column, and by the next where it holds them equal`() {
        typealias Guest = (name: String, city: String, total: Int)
        let columns: [PantrixDataTableColumn<Guest>] = [
            .text(key: "city", header: "City", sortable: true) { $0.city },
            .text(key: "total", header: "Total", comparator: { $0.total < $1.total }) { "\($0.total)" },
            .text(key: "name", header: "Name", sortable: true, textOrder: PantrixLocale.turkish.textOrder) { $0.name }
        ]
        let rows: [Guest] = [("Çağrı", "paris", 2), ("Can", "Oslo", 3), ("Deniz", "Paris", 10)]
        func sorted(_ sort: PantrixDataTableSort...) -> [String] {
            rows.sorted(by: sort.comparator(columns)).map(\.name)
        }
        #expect(sorted() == ["Çağrı", "Can", "Deniz"])
        #expect(sorted(.init("city"), .init("total", descending: true)) == ["Can", "Deniz", "Çağrı"])
        #expect(sorted(.init("name")) == ["Can", "Çağrı", "Deniz"])
        #expect(sorted(.init("nothing")) == ["Çağrı", "Can", "Deniz"])
    }

    // MARK: A graph

    private func shape(_ keys: String, _ links: [String], open: Set<String>? = nil) -> GraphShape {
        GraphShape(
            keys.map { PantrixGraphNode(key: String($0), label: String($0)) },
            links.map { PantrixGraphLink(from: String($0.prefix(1)), to: String($0.suffix(1))) },
            expanded: open
        )
    }

    private func plan(
        _ shape: GraphShape,
        _ direction: PantrixGraphDirection = .topToBottom,
        fromTheRight: Bool = false
    )
        -> GraphPlan
    {
        let room = GraphRoom(direction: direction, layerGap: 20, siblingGap: 10, isFromTheRight: fromTheRight)
        let sizes = shape.nodes.indices.map { ($0, CGSize(width: 40, height: 20)) }
        return GraphPlan(shape, room, sizes: Dictionary(uniqueKeysWithValues: sizes))
    }

    @Test func `a reader goes through a graph depth first, and a closed node hides what it leads to`() {
        let links = ["ab", "ac", "bd", "cd", "de"]
        let all = shape("abcde", links)
        #expect(all.reading == [0, 1, 3, 4, 2])
        #expect(all.layer == [0, 1, 1, 2, 3])
        #expect(!all.isTree)
        #expect(all.position == [0, 0, 1, 0, 0] && all.siblings == [1, 2, 2, 1, 1])
        let some = shape("abcde", links, open: ["a", "c"])
        #expect(some.reading == [0, 1, 2, 3])
        #expect(some.shownLinks == [0, 1, 3])
        #expect(some.isTree)
        #expect(PantrixGraph<EmptyView>.expandedToLevel(all.nodes, all.links, level: 2) == ["a", "b", "c"])
    }

    @Test func `a link that closes a circle lays nothing out`() {
        let round = shape("abc", ["ab", "bc", "ca", "bb"])
        #expect(round.isBack == [false, false, true, true])
        #expect(round.cycles == ["c → a", "b → b"])
        #expect(round.layer == [0, 1, 2])
        #expect(shape("ab", ["ab", "ba"]).reading == [0, 1])
    }

    @Test func `a tree sets each parent across from the middle of its children`() throws {
        let tree = plan(shape("abcdef", ["ab", "ac", "cd", "ce", "cf"]))
        func middle(_ key: String) throws -> CGFloat { try #require(tree.box(of: key)).midX }
        #expect(try middle("a") == (try middle("b") + middle("c")) / 2)
        #expect(try middle("c") == middle("e"))
        #expect(tree.size.height == 100)
        #expect(tree.boxes.values.map(\.minX).min() == 0)
        let across = plan(shape("ab", ["ab"]), .startToEnd, fromTheRight: true)
        #expect(across.box(of: "a")?.minX == 60)
        #expect(across.ways[0] == [CGPoint(x: 60, y: 10), CGPoint(x: 40, y: 10)])
    }

    @Test func `layers cross as few links as they can, and a long link goes beside the cards`() throws {
        let graph = plan(shape("abcdef", ["ac", "ad", "bc", "bd", "ce", "df", "ae"]))
        #expect(!graph.shape.isTree)
        #expect(graph.layers.map(\.count) == [2, 2, 2])
        let long = try #require(graph.ways[6])
        #expect(long.count == 4, "it passes a layer")
        for box in ["c", "d"].compactMap(graph.box) { #expect(!box.insetBy(dx: 1, dy: 1).contains(long[1])) }
        for layer in graph.layers {
            for (one, next) in zip(layer, layer.dropFirst()) {
                let (one, next) = (try #require(graph.boxes[one]), try #require(graph.boxes[next]))
                #expect(next.minX - one.maxX >= 9.99)
            }
        }
        #expect(graph.step(.onward, from: 0) == 2)
        #expect(graph.step(.back, from: 2) == 0)
        #expect(graph.step(.after, from: graph.layers[0][0]) == graph.layers[0][1])
        #expect(graph.step(.before, from: graph.layers[0][0]) == nil)
        #expect(graph.links(in: CGRect(x: -50, y: -50, width: 10, height: 10)).isEmpty)
    }

    @Test func `a deep tree and a wide one are laid out`() {
        let deep = (0..<3000).map { PantrixGraphNode(key: "\($0)", label: "") }
        let down = (1..<3000).map { PantrixGraphLink(from: "\($0 - 1)", to: "\($0)") }
        let sizes = Dictionary(uniqueKeysWithValues: (0..<3000).map { ($0, CGSize(width: 10, height: 10)) })
        let room = GraphRoom(direction: .startToEnd, layerGap: 10, siblingGap: 10, isFromTheRight: false)
        let one = GraphPlan(GraphShape(deep, down, expanded: nil), room, sizes: sizes)
        #expect(one.size == CGSize(width: 59990, height: 10))
        let wide = (1..<3000).map { PantrixGraphLink(from: "0", to: "\($0)") }
        let two = GraphPlan(GraphShape(deep, wide, expanded: nil), room, sizes: sizes)
        #expect(two.size == CGSize(width: 30, height: 59970))
    }

    /// A wheel or a drag, with the keys that are held.
    @MainActor
    private final class Pan: UIPanGestureRecognizer {
        var fingers = 0
        var keys: UIKeyModifierFlags = []

        override var numberOfTouches: Int { fingers }
        override var modifierFlags: UIKeyModifierFlags { keys }
        override func velocity(in view: UIView?) -> CGPoint { CGPoint(x: 0, y: 100) }
    }

    @MainActor
    @Test func `a wheel with control or command held looks closer at a graph, and otherwise is the page's`() {
        let judge = GraphPan.Judge(PantrixGraphState())
        let wheel = Pan()
        #expect(!judge.gestureRecognizerShouldBegin(wheel), "a graph that shows all of itself does not move")
        for keys: UIKeyModifierFlags in [.command, .control] {
            wheel.keys = keys
            #expect(judge.gestureRecognizerShouldBegin(wheel))
        }
        wheel.fingers = 1
        #expect(!judge.gestureRecognizerShouldBegin(wheel), "a finger is no wheel")
    }

    @Test func `a graph is looked at closer about a point, and no further than its edge`() throws {
        let state = PantrixGraphState(initialZoom: 9)
        #expect(state.zoom == 2 && !state.canZoomIn)
        state.zoomTo(1)
        let tree = plan(shape("abcdefgh", ["ab", "ac", "ad", "ae", "af", "ag", "ah"]))
        let view = CGSize(width: 200, height: 200)
        state.laidOut(tree, in: view, padding: 16, foot: 0, isFromTheRight: false, anchor: nil)
        #expect(state.pan == CGPoint(x: 16, y: 16))
        #expect(state.move(by: CGSize(width: 50, height: 50)) == .zero, "it stands at its edge, and fits the other way")
        #expect(state.move(by: CGSize(width: -9999, height: 0)) == CGSize(width: -172, height: 0))
        state.zoom(by: 2, about: .zero)
        #expect(state.zoom == 2)
        state.fit()
        #expect(abs(state.zoom - 168 / 340) < 0.001)
        #expect(!state.canMove(by: CGSize(width: 10, height: 0)))
        state.zoomTo(1)
        state.bringIntoView("h")
        state.show(try #require(tree.box(of: "h")))
        #expect(state.pan?.x == -156)
    }

    // MARK: Trees

    @Test func `a branch is checked as its leaves are`() {
        let nodes = [
            PantrixTreeNode(
                key: "a",
                label: "a",
                children: [PantrixTreeNode(key: "b", label: "b"), PantrixTreeNode(key: "c", label: "c", enabled: false)]
            )
        ]
        let none = TreeChecks(nodes, given: [])
        #expect(none.state(of: "a") == .off)
        let some = TreeChecks(nodes, given: ["b"])
        #expect(some.state(of: "b") == .on)
        #expect(some.state(of: "a") == .indeterminate)
    }
}

struct GlideTests {
    /// Starts a glide of something's own, lets that go at once, and gives the glide if it is still there two seconds
    /// later.
    private func left<Owner: AnyObject>(by make: () -> Owner, _ start: (Owner) -> Void) async throws -> Glide? {
        weak var glide: Glide?
        do {
            let owner = make()
            start(owner)
            glide = Mirror(reflecting: owner).descendant("glide") as? Glide
            #expect(glide != nil, "it is on its way")
        }
        for _ in 0..<100 where glide != nil { try await Task.sleep(for: .milliseconds(20)) }
        return glide
    }

    @Test func `a page left while its table glides sideways leaves no glide behind`() async throws {
        let glide = try await left(by: SidewaysScroll.init) { scroll in
            scroll.limit(to: 100_000, window: 300)
            scroll.fling(at: 5_000)
        }
        #expect(glide == nil)
    }

    @Test func `a page left while its graph glides leaves no glide behind`() async throws {
        let glide = try await left(by: { PantrixGraphState() }) { $0.fling(at: CGSize(width: 5_000, height: 0)) }
        #expect(glide == nil)
    }
}
