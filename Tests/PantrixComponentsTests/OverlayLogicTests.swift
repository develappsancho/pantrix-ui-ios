import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

struct OverlayLogicTests {
    private let room = CGRect(x: 0, y: 0, width: 400, height: 800)

    private func fold(_ bounds: CGRect, _ orientation: PantrixFoldOrientation) -> PantrixWindowFold {
        PantrixWindowFold(
            bounds: bounds,
            orientation: orientation,
            isHalfOpened: true,
            isSeparating: true,
            isOccluding: false
        )
    }

    // MARK: Folds

    @Test func `a fold down the room makes two halves of it`() throws {
        let fold = fold(CGRect(x: 190, y: 0, width: 20, height: 800), .vertical)
        let halves = try #require(FoldHalves(of: room, folds: [fold]))
        #expect(halves.first == CGRect(x: 0, y: 0, width: 190, height: 800))
        #expect(halves.second == CGRect(x: 210, y: 0, width: 190, height: 800))
        #expect(halves.leading(.leftToRight) == halves.first)
        #expect(halves.leading(.rightToLeft) == halves.second)
        #expect(halves.trailing(.rightToLeft) == halves.first)
        #expect(halves.holding(CGPoint(x: 300, y: 10)) == halves.second)
        #expect(halves.holding(CGPoint(x: 200, y: 10)) == nil)
        #expect(halves.holdingMost(of: CGRect(x: 100, y: 0, width: 200, height: 10)) == halves.first)
        #expect(halves.holdingMost(of: CGRect(x: 180, y: 0, width: 200, height: 10)) == halves.second)
        #expect(halves.holdingMost(of: CGRect(x: 192, y: 0, width: 10, height: 10)) == nil)
    }

    @Test func `a fold across the room, one beside it, and one at its edge`() throws {
        let across = fold(CGRect(x: 0, y: 390, width: 400, height: 20), .horizontal)
        let halves = try #require(FoldHalves(of: room, folds: [across]))
        #expect(halves.first.height == 390)
        #expect(halves.second.minY == 410)
        #expect(halves.leading(.rightToLeft) == halves.first, "above comes first whichever way is read")
        #expect(halves.holdingMost(of: CGRect(x: 0, y: 350, width: 10, height: 200)) == halves.second)
        #expect(FoldHalves(of: room, folds: []) == nil)
        #expect(FoldHalves(of: room, folds: [fold(CGRect(x: 500, y: 0, width: 20, height: 800), .vertical)]) == nil)
        #expect(FoldHalves(of: room, folds: [fold(CGRect(x: 0, y: 900, width: 400, height: 2), .horizontal)]) == nil)
    }

    @Test func `a modal stands in the half it is meant for`() throws {
        let book = try #require(
            FoldHalves(of: room, folds: [fold(CGRect(x: 190, y: 0, width: 20, height: 800), .vertical)])
        )
        let table = try #require(
            FoldHalves(of: room, folds: [fold(CGRect(x: 0, y: 390, width: 400, height: 20), .horizontal)])
        )
        func part(_ placement: ModalPlacement, _ halves: FoldHalves?, from: CGPoint? = nil) -> CGRect {
            placement.part(of: room, halves: halves, openedFrom: from, direction: .leftToRight)
        }
        #expect(part(.center, nil) == room)
        #expect(part(.trailing, book) == book.second)
        #expect(part(.leading, book) == book.first)
        #expect(part(.center, book) == book.first)
        #expect(part(.center, book, from: CGPoint(x: 300, y: 5)) == book.second)
        #expect(part(.top, table) == table.first)
        #expect(part(.center, table) == table.second)
        #expect(part(.center, table, from: CGPoint(x: 5, y: 5)) == table.first)
        #expect(part(.bottom, table) == table.second)
    }

    @Test func `a modal keeps clear of the edges it does not stand at`() {
        #expect(ModalPlacement.center.clearEdges == .all)
        #expect(ModalPlacement.bottom.clearEdges == [.top, .horizontal])
        #expect(ModalPlacement.bottomUnderStatusBar.clearEdges == .horizontal)
        #expect(ModalPlacement.trailing.clearEdges == .leading)
        #expect(ModalPlacement.leading.clearEdges == .trailing)
        #expect(ModalPlacement.top.isFloating && !ModalPlacement.bottom.isFloating)
        #expect(ModalPlacement.leading.isAlongASide && !ModalPlacement.top.isAlongASide)
        let still = ModalMotion(placement: .bottom, motion: PantrixMotion(reduceMotion: true))
        let moving = ModalMotion(placement: .bottom, motion: PantrixMotion())
        #expect(still.leaving == 0)
        #expect(moving.leaving > ModalMotion(placement: .center, motion: PantrixMotion()).leaving)
    }

    // MARK: Beside an anchor

    private func origin(
        _ side: PantrixPopoverSide,
        _ alignment: PantrixPopoverAlignment = .center,
        anchor: CGRect,
        keepsItsSide: Bool = false,
        direction: LayoutDirection = .leftToRight
    ) -> CGPoint {
        AnchoredPlacement(side: side, alignment: alignment, gap: 4, margin: 8, keepsItsSide: keepsItsSide)
            .origin(of: CGSize(width: 100, height: 60), beside: anchor, in: room, direction: direction)
    }

    @Test func `an overlay stands on its side of the anchor, and on the other where that has no room`() {
        let middle = CGRect(x: 180, y: 400, width: 40, height: 20)
        #expect(origin(.bottom, anchor: middle) == CGPoint(x: 150, y: 424))
        #expect(origin(.top, anchor: middle) == CGPoint(x: 150, y: 336))
        #expect(origin(.start, anchor: middle) == CGPoint(x: 76, y: 380))
        #expect(origin(.end, anchor: middle) == CGPoint(x: 224, y: 380))
        #expect(origin(.end, anchor: middle, direction: .rightToLeft) == CGPoint(x: 76, y: 380))
        let low = CGRect(x: 180, y: 770, width: 40, height: 20)
        #expect(origin(.bottom, anchor: low).y == 706, "over the anchor")
        #expect(origin(.bottom, anchor: low, keepsItsSide: true).y == 732, "inside the room, over a part of it")
    }

    @Test func `an overlay lines up with its anchor and stays in the room`() {
        let anchor = CGRect(x: 180, y: 400, width: 40, height: 20)
        #expect(origin(.bottom, .start, anchor: anchor).x == 180)
        #expect(origin(.bottom, .end, anchor: anchor).x == 120)
        #expect(origin(.bottom, .start, anchor: anchor, direction: .rightToLeft).x == 120)
        #expect(origin(.bottom, .end, anchor: anchor, direction: .rightToLeft).x == 180)
        #expect(origin(.end, .start, anchor: anchor).y == 400)
        #expect(origin(.end, .end, anchor: anchor).y == 360)
        #expect(origin(.bottom, anchor: CGRect(x: 0, y: 0, width: 20, height: 20)).x == 8)
        #expect(origin(.bottom, anchor: CGRect(x: 390, y: 0, width: 10, height: 20)).x == 292)
    }

    @Test func `a list opens under its box, over it, or not at all`() {
        let least = RoomBeside.Least(toTakeASide: 100, toStay: 40)
        func beside(_ y: CGFloat, wasUnder: Bool? = nil, height: CGFloat = 800) -> RoomBeside? {
            RoomBeside(
                anchor: CGRect(x: 0, y: y, width: 100, height: 40),
                room: CGRect(x: 0, y: 0, width: 400, height: height),
                clear: 10,
                least: least,
                wasUnder: wasUnder
            )
        }
        #expect(beside(100)?.isUnder == true)
        #expect(beside(100)?.height == 650)
        #expect(beside(700)?.isUnder == false)
        #expect(beside(700)?.height == 690)
        #expect(beside(700, wasUnder: true)?.isUnder == true, "it stays where it is while there is any room")
        #expect(beside(200, wasUnder: false)?.isUnder == false)
        #expect(beside(20, height: 120) == nil)
    }

    // MARK: A sheet's drag

    @Test func `a sheet pulled down far enough closes, and one pulled a little goes back`() {
        let drag = SheetDrag()
        drag.measure(extent: 400, window: 800)
        #expect(drag.stop == .full && !drag.hasHalfStop && drag.offset == 0)
        #expect(drag.move(by: 30) == 30)
        #expect(drag.move(by: -80) == -30, "no further than all of it")
        drag.move(by: 40)
        #expect(!drag.isAtRest)
        #expect(drag.release(at: 0) == .settle)
        drag.rest()
        #expect(drag.offset == 0 && !drag.isMoving)
        drag.move(by: 60)
        #expect(drag.release(at: 0) == .dismiss)
        drag.rest()
        drag.move(by: 20)
        #expect(drag.release(at: 500) == .dismiss, "thrown")
        drag.reset()
        #expect(drag.offset == 0)
    }

    @Test func `a sheet that opens halfway stops there both ways`() {
        let drag = SheetDrag()
        drag.isHalfOpen = true
        drag.measure(extent: 700, window: 800)
        #expect(drag.hasHalfStop && drag.stop == .half && drag.offset == 300)
        drag.move(by: -100)
        #expect(drag.release(at: 0) == .settle)
        drag.rest()
        #expect(drag.stop == .full && drag.offset == 0)
        drag.move(by: 100)
        #expect(drag.release(at: 0) == .settle)
        drag.rest()
        #expect(drag.stop == .half)
        drag.move(by: 100)
        #expect(drag.release(at: 0) == .dismiss)
        drag.expand()
        #expect(drag.offset == 0)
        drag.collapse()
        #expect(drag.offset == 300)
        drag.measure(extent: 200, window: 800)
        #expect(drag.stop == .full && !drag.hasHalfStop, "it is no taller than half the window any more")
        drag.collapse()
        #expect(drag.stop == .full)
    }

    @Test func `a sheet that cannot be dismissed is not pulled away`() {
        let drag = SheetDrag()
        drag.isDismissible = false
        drag.measure(extent: 400, window: 800)
        #expect(drag.move(by: 100) == 0)
        #expect(drag.release(at: 900) == .settle)
        let side = SheetDrag()
        side.isAlongTheBottom = false
        side.measure(extent: 300, window: 800)
        side.move(by: 100)
        #expect(side.release(at: 0) == .settle, "a side sheet goes from its half on")
        side.move(by: 60)
        #expect(side.release(at: 0) == .dismiss)
    }

    // MARK: Lists

    @Test func `the keys walk through the rows that can be pressed, round and round`() {
        let walk = RowWalk()
        #expect(!walk.walk(.downArrow), "there are none")
        var pressed: [Int] = []
        let rows = (0..<3).map { index in
            let row = RowWalk.Row()
            row.top = CGFloat(index)
            row.isEnabled = index != 1
            row.press = { pressed.append(index) }
            walk.add(row)
            return row
        }
        #expect(!walk.walk(.return), "none is marked yet")
        #expect(walk.walk(.downArrow) && walk.current === rows[0])
        #expect(walk.walk(.downArrow) && walk.current === rows[2])
        #expect(walk.walk(.downArrow) && walk.current === rows[0])
        #expect(walk.walk(.upArrow) && walk.current === rows[2])
        #expect(walk.walk(.home) && walk.current === rows[0])
        #expect(walk.walk(.end) && walk.walk(.return) && pressed == [2])
        #expect(!walk.walk("x"))
        walk.remove(rows[2])
        #expect(walk.current == nil)
        #expect(walk.walk(.upArrow) && walk.current === rows[0])
    }

    @Test func `the mark goes round a list's stops`() {
        func next(_ mark: Int?, _ start: Int? = nil, _ isForward: Bool = true) -> Int? {
            SelectMark.next(from: mark, start: start, among: [0, 2, 5], isForward: isForward)
        }
        #expect(next(nil) == 0)
        #expect(next(nil, nil, false) == 5)
        #expect(next(nil, 2) == 5)
        #expect(next(5) == 0)
        #expect(next(0, nil, false) == 5)
        #expect(next(3) == 0, "a row that has gone starts anew")
        #expect(SelectMark.next(from: nil, start: nil, among: [], isForward: true) == nil)
    }

    @Test func `a command is found by its words, the closest first`() {
        let commands = [
            PantrixCommand(key: "open", label: "Open a file", group: "File", keywords: ["load"]),
            PantrixCommand(key: "file", label: "File", group: "File"),
            PantrixCommand(key: "zoom", label: "Zoom in", group: "View", enabled: false),
            PantrixCommand(key: "ask", label: "Ask", alwaysListed: true)
        ]
        func found(_ query: String) -> [String] {
            CommandList(commands, matching: query, language: "en").listed.map(\.command.key)
        }
        #expect(found("") == ["open", "file", "zoom", "ask"])
        #expect(found("file").first == "file")
        #expect(found("file").contains("open"))
        #expect(found("load") == ["open", "ask"])
        #expect(found("ZOOM") == ["zoom", "ask"])
        #expect(found("nothing of it") == ["ask"])
        let all = CommandList(commands, matching: "", language: "en")
        #expect(all.sections.map(\.group) == ["File", "View", nil])
        #expect(all.runnable.map(\.key) == ["open", "file", "ask"])
    }

    // MARK: Snackbars

    @Test func `snackbars come one after the other, and each has its answer`() async {
        let state = PantrixSnackbarState()
        let first = Task { await state.show("First") }
        await Task.yield()
        let second = Task { await state.show("Second", actionLabel: "Undo") }
        let third = Task { await state.show("Third") }
        while state.current == nil { await Task.yield() }
        for _ in 0..<5 { await Task.yield() }
        #expect(state.current?.message == "First")
        #expect(state.current?.duration == .short && state.current?.closeButton == false)
        state.current?.dismiss()
        #expect(await first.value == .dismissed)
        #expect(state.current?.message == "Second")
        #expect(state.current?.duration == .untilDismissed && state.current?.closeButton == true)
        third.cancel()
        #expect(await third.value == .dismissed, "one that waits is taken back with its task")
        state.current?.performAction()
        #expect(await second.value == .actionPerformed)
        #expect(state.current == nil)
    }
}
