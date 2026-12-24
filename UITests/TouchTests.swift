import XCTest

/// Fingers: what is dragged, thrown and pulled apart, and what is left to the page.
@MainActor
final class TouchTests: StageCase {
    func testAFingerGoesAlongAChart() {
        open("chart")
        let plot = part("Chart_months.Plot")
        plot.at(0.1, 0.5).press(
            forDuration: 0.3,
            thenDragTo: plot.at(0.9, 0.5),
            withVelocity: .slow,
            thenHoldForDuration: 0.2
        )
        expect("at Apr, pressed ")
    }

    func testTwoFingersLookCloser() {
        open("closer")
        part("Chart_load.Plot").pinch(withScale: 2, velocity: 2)
        XCTAssertNotEqual(said, "0-100")
    }

    func testTheNavigatorMovesTheWindow() {
        open("closer")
        self["Button", "middle"].tap()
        expect("40-60")
        let navigator = part("Chart_load.Navigator")
        XCTAssertTrue(navigator.exists, tree)
        navigator.at(0.5, 0.5).press(forDuration: 0.1, thenDragTo: navigator.at(0.8, 0.5))
        XCTAssertNotEqual(said, "40-60")
    }

    func testAPaneIsDrawnWiderByItsHandle() {
        open("panes")
        let handle = part("TwoPaneHandle_halves")
        XCTAssertTrue(handle.exists, tree)
        let start = handle.frame.midX
        handle.at(0.5, 0.5).press(
            forDuration: 0.1,
            thenDragTo: handle.at(0.5, 0.5).withOffset(CGVector(dx: -30, dy: 0))
        )
        XCTAssertEqual(handle.frame.midX, start - 30, accuracy: 6)
    }

    func testASlideIsThrownAside() {
        open("pointer")
        self["Carousel", "slides"].swipeLeft()
        expect("page 1, pressed 0")
    }

    func testAListScrollsUnderAFingerAndIsPressed() {
        open("list")
        let row = self["ListItem", "row_3"]
        row.swipeUp()
        expect("pressed 0")
        app.swipeDown(velocity: .fast)
        row.tap()
        expect("pressed 3")
    }

    func testASheetIsPulledDown() {
        open("overlays")
        self["Button", "sheet"].tap()
        let words = app.staticTexts["It is on its way."]
        XCTAssertTrue(words.waitForExistence(timeout: 5), tree)
        let title = app.staticTexts["Details"].firstMatch
        title.at(0.5, 0.5).press(forDuration: 0.05, thenDragTo: title.at(0.5, 0.5).withOffset(CGVector(dx: 0, dy: 500)))
        XCTAssertTrue(words.waitForNonExistence(timeout: 5))
    }

    func testATapBesideTheFieldsPutsTheKeyboardAwayAndTakesNoPressFromAButton() {
        open("beside")
        self["Button", "past"].tap()
        expect("pressed 1")
        let field = app.textFields.firstMatch
        for place in [
            self["Text", "words"].at(0.5, 0.5), self["Text", "words"].at(0.5, 0.5).withOffset(.init(dx: 0, dy: 60))
        ] {
            field.tap()
            expect(field, hasFocus: true)
            place.tap()
            expect(field, hasFocus: false)
        }
    }

    func testASwitchIsDragged() {
        open("keys")
        let control = self["SwitchButton", "wifi"]
        control.at(0.1, 0.5).press(forDuration: 0.05, thenDragTo: control.at(0.9, 0.5))
        expect("1 day 0 on")
    }

    /// Waits until a field takes what is typed, or no longer does.
    private func expect(_ field: XCUIElement, hasFocus: Bool, line: UInt = #line) {
        let isSo = NSPredicate(format: "hasKeyboardFocus == %@", NSNumber(value: hasFocus))
        let waiting = XCTNSPredicateExpectation(predicate: isSo, object: field)
        XCTAssertEqual(XCTWaiter.wait(for: [waiting], timeout: 5), .completed, tree, line: line)
    }
}
