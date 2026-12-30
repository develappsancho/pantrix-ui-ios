import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

struct ContainerLogicTests {
    // MARK: Rows that fold

    private func entry(
        _ key: String,
        _ priority: Int = 0,
        forms: Int = 1,
        divider: Bool = false,
        folded: Bool = false
    ) -> FoldEntry {
        FoldEntry(key: key, priority: priority, forms: forms, isDivider: divider, isAlwaysFolded: folded) { _ in
            AnyView(EmptyView())
        }
    }

    @Test func `what is least needed gives way first, in a narrower form before it goes`() {
        let row = [entry("a", 2), entry("b", forms: 2), entry("c")]
        let plans = FoldPlan.all(row, hasOwnMenu: false)
        #expect(plans.map(\.folded) == [[], ["c"], ["c"], ["b", "c"], ["a", "b", "c"]])
        #expect(plans[2].forms["b"] == 1)
        #expect(plans.map(\.hasMenu) == [false, true, true, true, true])
        #expect(FoldPlan.all([entry("a")], hasOwnMenu: true)[0].hasMenu)
    }

    @Test func `a line stands only between two others, and what is always in the menu is there from the start`() {
        let row = [
            entry("a", 1), entry("1", divider: true), entry("b"), entry("2", divider: true), entry("c", folded: true)
        ]
        let plans = FoldPlan.all(row, hasOwnMenu: false)
        #expect(plans[0].folded == ["c"])
        #expect(plans[0].shown(of: row).map(\.key) == ["a", "1", "b"])
        #expect(plans[1].shown(of: row).map(\.key) == ["a"])
        #expect(plans[2].shown(of: row).isEmpty)
    }

    @Test func `a trail keeps its first page and its last ones`() {
        let pages = (0..<5).map { PantrixBreadcrumbItem(key: "\($0)", label: "\($0)") }
        #expect(BreadcrumbTrail(pages, most: 5).folded.isEmpty)
        let short = BreadcrumbTrail(pages, most: 3)
        #expect(short.shown.map(\.key) == ["0", "3", "4"])
        #expect(short.folded.map(\.key) == ["1", "2"])
        #expect(BreadcrumbTrail(pages, most: 2).shown.map(\.key) == ["0", "4"])
    }

    // MARK: Panes

    @Test func `two panes share a length, or stand either side of a fold`() {
        let pair = PanePair(length: 100, first: 30, gap: 10, strip: nil)
        #expect(pair.first == PaneStretch(start: 0, end: 30))
        #expect(pair.second == PaneStretch(start: 40, end: 100))
        #expect(pair.middle == 35)
        #expect(PanePair(length: 100, first: 500, gap: 10, strip: nil).first.length == 90)
        let folded = PanePair(length: 100, first: 30, gap: 10, strip: PaneStretch(start: 45, end: 55))
        #expect(folded.first.length == 45 && folded.second == PaneStretch(start: 55, end: 100))
    }

    @Test func `a pane is as wide as it is dragged, and leaves the other its least`() {
        let span = PaneWidth(500, in: 600, gap: 20, least: 100, otherLeast: 200)
        #expect(span.width == 380 && span.most == 380 && span.least == 100)
        #expect(PaneWidth(10, in: 600, gap: 20, least: 100, otherLeast: 200).width == 100)
        #expect(PaneWidth(10, in: 100, gap: 20, least: 100, otherLeast: 200).width == 0, "there is no room for it")
    }

    @Test func `a list and its detail are two panes on a folding screen opened flat`() {
        let style = PantrixListDetailScaffoldStyle.preset
        func panes(
            _ width: CGFloat,
            fold: PantrixFoldOrientation? = nil,
            halfOpen: Bool = false,
            most: Int = 2
        ) -> Int {
            let folds = fold.map {
                PantrixWindowFold(
                    bounds: .zero,
                    orientation: $0,
                    isHalfOpened: halfOpen,
                    isSeparating: halfOpen,
                    isOccluding: false
                )
            }
            let room = PantrixWindow(size: CGSize(width: width, height: 669))
            return style.paneCount(in: room, folds: folds.map { [$0] } ?? [], gap: 24, maxPanes: most)
        }
        #expect(panes(787) == 1 && panes(840) == 2, "without a fold the room's class says")
        #expect(panes(787, fold: .vertical) == 2, "what a rail and the clock's column leave of an iPhone Duo")
        #expect(panes(584, fold: .vertical) == 2 && panes(583, fold: .vertical) == 1, "each has its least width")
        #expect(panes(400, fold: .vertical, halfOpen: true) == 2, "a book has two pages at any width")
        #expect(panes(589, fold: .horizontal) == 1, "held upright the fold lies across")
        #expect(panes(1200, fold: .vertical, most: 3) == 3)
    }

    @Test func `a list and its detail stand side by side from the class the style names on`() {
        let style = PantrixListDetailScaffoldStyle.preset.merged(with: .init(besideFrom: .medium))
        func panes(_ width: CGFloat, most: Int = 2) -> Int {
            let room = PantrixWindow(size: CGSize(width: width, height: 900))
            return style.paneCount(in: room, folds: [], gap: 24, maxPanes: most)
        }
        #expect(panes(744) == 2, "a tablet held upright")
        #expect(panes(599) == 1 && panes(600) == 2)
        #expect(panes(744, most: 3) == 2 && panes(1200, most: 3) == 3)
        let wide = style.merged(with: .init(minDetailWidth: 500))
        let room = PantrixWindow(size: CGSize(width: 744, height: 900))
        #expect(wide.paneCount(in: room, folds: [], gap: 24, maxPanes: 2) == 1, "each keeps its least width")
    }

    @Test func `a supporting pane stands beside, under or over the main one`() {
        let style = PantrixSupportingPaneScaffoldStyle.preset
        let rules = SupportingRules(style: style, gap: 16)
        func arrangement(
            _ width: CGFloat,
            _ height: CGFloat = 900,
            fold: PantrixFoldOrientation? = nil,
            _ presentation: PantrixSupportingPanePresentation = .sheet
        ) -> SupportingArrangement {
            let folds = fold.map {
                PantrixWindowFold(
                    bounds: .zero,
                    orientation: $0,
                    isHalfOpened: true,
                    isSeparating: true,
                    isOccluding: false
                )
            }
            return rules.arrangement(
                in: PantrixWindow(size: CGSize(width: width, height: height)),
                folds: folds.map { [$0] } ?? [],
                presentation: presentation
            )
        }
        #expect(arrangement(1200) == .sideBySide)
        #expect(arrangement(400) == .bottomSheet)
        #expect(arrangement(700) == .sideSheet)
        #expect(arrangement(400, fold: nil, .pane) == .inPlace)
        #expect(arrangement(700, fold: .vertical) == .sideBySide)
        #expect(arrangement(700, fold: .horizontal) == .stacked)
        #expect(rules.span(nil, in: 1200).width == style.supportingWidth)
    }

    @Test func `a supporting pane is shown and hidden where it stands`() {
        let state = PantrixSupportingPaneState()
        #expect(state.isShown)
        state.laidOut(isBeside: false)
        #expect(!state.isShown, "beside is no sheet that is open")
        state.show()
        #expect(state.isOpenOver && state.isShown)
        state.laidOut(isBeside: true)
        #expect(state.isShownBeside && !state.isOpenOver, "a wider window takes the sheet beside")
        state.hide()
        #expect(!state.isShown && !state.isShownBeside)
    }

    @Test func `going back from a detail closes all that is open beside it`() {
        let state = PantrixListDetailState(initialSelectedKey: "a")
        state.showExtra()
        #expect(state.isExtraVisible)
        state.back()
        #expect(!state.isExtraVisible && state.selectedKey == nil)
        state.select("b")
        #expect(state.selectedKey == "b")
    }

    // MARK: A form's column

    @Test func `a form's parts stand together or spread down their side`() {
        func column(_ isSpread: Bool, header: Bool = true, footer: Bool = true) -> FormColumn {
            FormColumn(isSpread: isSpread, hasHeader: header, hasFooter: footer, gap: 10, least: 0)
        }
        #expect(column(false).tops([20, 40, 20], in: 200) == [50, 80, 130])
        #expect(column(false).tops([20, 40, 20], in: 50) == [0, 30, 80], "from the top where there is no room")
        #expect(column(true).tops([20, 40, 20], in: 200) == [0, 80, 180])
        #expect(column(true).tops([20, 40, 20], in: 60) == [0, 30, 80])
        #expect(column(true, header: false).tops([40, 20], in: 200) == [65, 180])
        #expect(column(true, footer: false).tops([20, 40], in: 200) == [0, 95])
        #expect(column(true, header: false, footer: false).tops([40], in: 200) == [80])
    }

    @Test func `a bar's title goes from its band to its row as the content scrolls`() {
        let bar = PantrixTopBarState()
        #expect(bar.rowTitleOpacity == 1, "a bar with no band")
        bar.collapseRange = 100
        bar.scrolled(by: 25)
        #expect(bar.collapsedFraction == 0.25)
        #expect(bar.rowTitleOpacity == 0 && bar.bandTitleOpacity == 1)
        bar.scrolled(by: 75)
        #expect(bar.rowTitleOpacity == 0.5 && bar.bandTitleOpacity == 0)
        bar.scrolled(by: 400)
        #expect(bar.collapsedFraction == 1)
        bar.scrolled(by: -40)
        #expect(bar.collapsedFraction == 0)
        #expect(PantrixTopBarState(collapsedFraction: 7).collapsedFraction == 1)
    }

    @Test func `a sidebar knows the section of a page`() {
        let groups = [
            PantrixSidebarGroup(.init(key: "home", label: "Home")),
            PantrixSidebarGroup(
                items: [.init(key: "work", label: "Work", children: [.init(key: "tasks", label: "Tasks")])],
                title: "More"
            )
        ]
        #expect(groups.section(of: "tasks")?.key == "work")
        #expect(groups.section(of: "home") == nil)
        #expect(groups.section(of: nil) == nil)
        #expect(PantrixTextStyle(weight: .medium).aStepHeavier.weight == .semibold)
        #expect(PantrixTextStyle(weight: .black).aStepHeavier.weight == .black)
        #expect(PantrixTextStyle().aStepHeavier.weight == .medium)
    }

    @Test func `a row keeps what fits with one gap between its two groups`() throws {
        // The menu is taller than the two entries: it is seen by the drawing's height.
        func height(in width: CGFloat) throws -> CGFloat {
            let ink = Ink {
                FoldingRow(start: [block("start")], end: [block("end")], gap: 16) { _ in
                    Color.black.frame(width: 20, height: 30)
                } trailing: {
                    EmptyView()
                }
                .frame(width: width)
            }
            return try #require(ink).bounds.height
        }
        #expect(try height(in: 216) == 10)
        #expect(try height(in: 215) == 30)
    }

    @Test func `a bar gives way to the window's buttons and not to a rounded corner`() {
        // What an iPad mini tells of its corner in a small window, in one as large as the screen, and an iPhone of its
        // own.
        let buttons = CGSize(width: 66, height: 53)
        #expect(controlsRoom(at: buttons) == buttons)
        // A panel that begins a little inside the corner is told what is left of their room.
        let rest = CGSize(width: 38, height: 18)
        #expect(controlsRoom(at: rest) == rest)
        for round in [15.0, 22, 55] { #expect(controlsRoom(at: CGSize(width: round, height: round)) == .zero) }
        #expect(controlsRoom(at: .zero) == .zero)
    }

    private func block(_ key: String) -> FoldEntry {
        FoldEntry(key: key) { _ in AnyView(Color.black.frame(width: 100, height: 10)) }
    }
}
