import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

/// What the scaffolds of two panes tell the panes, and how what opens over them is left.
struct PaneTests {
    /// Tells the window it is drawn in.
    private struct Told: View {
        @Environment(\.pantrixWindow) private var window
        let tell: (PantrixWindow) -> Void

        var body: some View { Color.clear.onChange(of: window, initial: true) { tell(window) } }
    }

    @Test(arguments: PantrixTwoPaneOrientation.allCases)
    func `each of two panes is told its own room`(_ orientation: PantrixTwoPaneOrientation) async throws {
        let told = Box<[String: PantrixWindow]>([:])
        let stage = try await Stage(size: CGSize(width: 1000, height: 700)) {
            PantrixTwoPane(orientation: orientation, firstSize: .fixed(300), gap: 20) {
                Told { told.value["first"] = $0 }
            } second: {
                Told { told.value["second"] = $0 }
            }
            .frame(width: 900, height: 600)
        }
        let isSideBySide = orientation == .sideBySide
        let second = isSideBySide ? CGSize(width: 580, height: 600) : CGSize(width: 900, height: 280)
        try await stage.view.settle { told.value["second"]?.size == second }
        #expect(told.value["first"]?.size == CGSize(width: isSideBySide ? 300 : 900, height: isSideBySide ? 600 : 300))
        #expect(told.value["second"]?.widthClass == (isSideBySide ? .compact : .expanded))
    }

    @Test func `the handle is caught past its gap by a finger, and by a drag along its way`() {
        let grip = PaneGrip()
        grip.strip = CGRect(x: 100, y: 0, width: 44, height: 300)
        grip.gap = 8
        let edge = CGPoint(x: 104, y: 20)
        #expect(grip.isReached(at: edge, byPointer: false))
        #expect(!grip.isReached(at: edge, byPointer: true), "a pointer there is the pane's")
        #expect(grip.isReached(at: CGPoint(x: 120, y: 20), byPointer: true))
        #expect(!grip.isReached(at: CGPoint(x: 90, y: 20), byPointer: false))
        #expect(grip.isMoved(by: CGPoint(x: -40, y: 10)) && !grip.isMoved(by: CGPoint(x: 10, y: 40)))
        grip.isStacked = true
        #expect(!grip.isMoved(by: CGPoint(x: -40, y: 10)) && grip.isMoved(by: CGPoint(x: 10, y: 40)))
        grip.strip = .null
        #expect(!grip.isReached(at: .zero, byPointer: false) && !grip.isReached(at: .zero, byPointer: true))
    }

    @Test func `a finger that comes in from the leading edge goes back`() {
        let room = CGRect(x: 100, y: 0, width: 400, height: 800)
        func goesBack(_ start: CGFloat, _ way: CGFloat, down: CGFloat = 0, isRightToLeft: Bool = false) -> Bool {
            EdgeSwipe(room: room, isRightToLeft: isRightToLeft).goesBack(
                from: CGPoint(x: start, y: 100),
                to: CGPoint(x: start + way / 2, y: 100 + down),
                thrownBy: CGSize(width: way, height: down)
            )
        }
        #expect(goesBack(110, 260))
        #expect(!goesBack(110, 150), "it would not come past the middle")
        #expect(!goesBack(140, 260), "it began inside")
        #expect(!goesBack(90, 260), "it began beside the room")
        #expect(!goesBack(110, 260, down: 200), "it scrolls")
        #expect(goesBack(490, -260, isRightToLeft: true) && !goesBack(110, 260, isRightToLeft: true))
    }

    @Test func `a scaffold's sheet is told its own room, and left with a screen reader's gesture`() async throws {
        let told = Box(PantrixWindow(size: .zero))
        let notes = PantrixSupportingPaneState()
        let orders = PantrixListDetailState(initialSelectedKey: "one")
        let stage = try await Stage {
            PantrixSupportingPaneScaffold(state: notes, supportingTitle: "Notes", tagKey: "notes") { _ in
                PantrixText("Report", tagKey: "report")
            } supporting: { _ in
                PantrixText("None yet", tagKey: "none").background { Told { told.value = $0 } }
            }
            .frame(height: 400)
            PantrixListDetailScaffold(state: orders, extraTitle: "More", tagKey: "orders") { _ in
                PantrixText("One", tagKey: "one")
            } detail: { _, _ in
                PantrixText("Detail", tagKey: "detail")
            } extra: { _, _ in
                PantrixText("Extra", tagKey: "extra")
            }
        }
        notes.show()
        try await stage.view.settle { told.value.size.height > 0 && told.value.size.height < 400 }
        #expect(told.value.size.width == 402)
        try await stage.view.escape("SupportingPaneSupporting_notes")
        #expect(!notes.isShown)
        orders.showExtra()
        try await stage.view.settle { stage.has("Text_extra") }
        try await stage.view.escape("ListDetailExtra_orders")
        #expect(!orders.isExtraVisible && orders.selectedKey == "one", "the pane under the sheet stays")
        try await stage.view.settle { !stage.has("Text_extra") }
        try await stage.view.escape("ListDetailDetail_orders")
        #expect(orders.selectedKey == nil)
    }

    @Test func `the panes either side of a fold are told their halves and the window's fold`() async throws {
        let told = Box<[String: PantrixWindow]>([:])
        let fold = PantrixWindowFold(
            bounds: CGRect(x: 440, y: 0, width: 20, height: 600),
            orientation: .vertical,
            isHalfOpened: true,
            isSeparating: true,
            isOccluding: false
        )
        let book = PantrixWindow(
            size: CGSize(width: 900, height: 600),
            posture: PantrixWindowPosture(folds: [fold])
        )
        let stage = try await Stage(size: CGSize(width: 1000, height: 700)) {
            PantrixWindowFrame(book) {
                PantrixTwoPane {
                    Told { told.value["first"] = $0 }
                } second: {
                    Told { told.value["second"] = $0 }
                }
                .frame(width: 900, height: 600)
            }
        }
        try await stage.view.settle { told.value["first"]?.size.width == fold.clearance.minX }
        #expect(told.value["second"]?.size.width == 900 - fold.clearance.maxX)
        #expect(told.value["second"]?.posture == book.posture)
    }
}
