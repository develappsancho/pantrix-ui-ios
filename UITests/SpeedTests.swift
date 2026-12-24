import XCTest

/// What large screens cost the main thread, said in the log: `./pantrix speed` runs them as an app ships.
@MainActor
final class SpeedTests: StageCase {
    /// Opens a scene, throws what it shows about and says what that came to.
    private func measure(_ scene: String, _ identifier: String, _ move: (XCUIElement) -> Void) {
        open(scene)
        self["Button", "open"].tap()
        let isOpened = NSPredicate(format: "label BEGINSWITH 'opened'")
        let waiting = XCTNSPredicateExpectation(predicate: isOpened, object: app.staticTexts["said"])
        XCTAssertEqual(XCTWaiter.wait(for: [waiting], timeout: 30), .completed)
        print("SPEED \(scene) \(said)")
        let shown = part(identifier)
        XCTAssertTrue(shown.exists, tree)
        if scene == "speedChart" { self["Button", "middle"].tap() }
        self["Button", "measure"].tap()
        for _ in 0..<3 { move(shown) }
        self["Button", "stop"].tap()
        print("SPEED \(scene) \(said)")
    }

    func testATable() { measure("speedTable", "DataTable_speed") { $0.swipeUp(velocity: .fast) } }
    func testATree() { measure("speedTree", "LazyTreeView_speed") { $0.swipeUp(velocity: .fast) } }
    func testAnEditor() { measure("speedCode", "CodeEditor_speed") { $0.swipeUp(velocity: .fast) } }
    func testAList() { measure("speedList", "list") { $0.swipeUp(velocity: .fast) } }

    func testAChart() {
        measure("speedChart", "Chart_speed.Plot") { plot in
            plot.at(0.8, 0.5).press(forDuration: 0, thenDragTo: plot.at(0.2, 0.5))
            plot.pinch(withScale: 1.5, velocity: 1.5)
        }
    }
}
