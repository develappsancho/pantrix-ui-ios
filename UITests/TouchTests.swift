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

    func testAPaneKeepsWhatIsPressedAndScrolledBesideTheHandle() {
        open("grip")
        let handle = part("TwoPaneHandle_halves")
        XCTAssertTrue(handle.exists, tree)
        // Past the gap, which is 4 points wide, and within the 44 a finger takes hold of the handle in.
        let edge = handle.at(0.5, 0.5).withOffset(CGVector(dx: 14, dy: 0))
        let start = handle.frame.midX
        edge.tap()
        XCTAssertNotEqual(said, "pressed 0")
        XCTAssertEqual(handle.frame.midX, start, accuracy: 1)
        let row = part("row_1").frame.minY
        edge.press(forDuration: 0.05, thenDragTo: edge.withOffset(CGVector(dx: 0, dy: -150)))
        XCTAssertLessThan(part("row_1").frame.minY, row - 60)
        XCTAssertEqual(handle.frame.midX, start, accuracy: 1)
        let pressed = said
        edge.press(forDuration: 0.1, thenDragTo: edge.withOffset(CGVector(dx: -30, dy: 0)))
        XCTAssertEqual(handle.frame.midX, start - 30, accuracy: 6)
        expect(pressed)
    }

    func testAScaffoldsSheetIsSwipedAwayBeforeThePaneUnderIt() {
        open("over")
        let window = app.windows.firstMatch
        func swipe() { window.at(0, 0.6).press(forDuration: 0.05, thenDragTo: window.at(0.9, 0.6)) }
        self["Button", "open"].tap()
        expect("|| detail")
        self["Button", "tags"].tap()
        // The sheet leaves a strip of the scrim, and what it holds is told the room that is left.
        XCTAssertTrue(part("ListDetailExtra_orders").waitForExistence(timeout: 5), tree)
        expect("|| sheet \(Int(part("ListDetailExtra_orders").frame.width))")
        swipe()
        expect("|| detail")
        swipe()
        expect("|| list")
    }

    func testASectionOfARailIsPressedForItsCard() {
        open("rail")
        let page = part("Sidebar_cards.Item_sales")
        part("Sidebar_cards.Section_reports").tap()
        XCTAssertTrue(page.waitForExistence(timeout: 5), tree)
        // A press beside the card closes it, and goes no further.
        app.windows.firstMatch.at(0.9, 0.9).tap()
        XCTAssertTrue(page.waitForNonExistence(timeout: 5))
        part("Sidebar_cards.Section_reports").tap()
        XCTAssertTrue(page.waitForExistence(timeout: 5), tree)
        page.tap()
        expect("sales")
        XCTAssertTrue(page.waitForNonExistence(timeout: 5))
    }

    func testAnAlertsSmallButtonIsPressedPastItsEdges() {
        open("alert")
        let button = self["Button", "update"]
        // It is drawn 32 points tall, and is there for a finger in 44.
        XCTAssertEqual(button.frame.height, 44, accuracy: 1)
        button.at(0.5, 0).withOffset(CGVector(dx: 0, dy: 2)).tap()
        expect("pressed 1")
        button.at(0.5, 1).withOffset(CGVector(dx: 0, dy: -2)).tap()
        expect("pressed 2")
    }

    func testASlideIsThrownAside() {
        open("pointer")
        self["Carousel", "slides"].swipeLeft()
        expect("page 1, pressed 0")
    }

    func testAFingerPressesTheHalvesOfTheDots() {
        open("pointer")
        let dots = part("Carousel_slides.Indicator_position")
        dots.at(0.9, 0.5).tap()
        expect("page 1, pressed 0")
        dots.at(0.1, 0.5).tap()
        expect("page 0, pressed 0")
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

    func testAHalfOpenSheetIsOpenedByWhatItHolds() {
        open("overlays")
        self["Button", "half"].tap()
        let row = app.staticTexts["Order 3"]
        XCTAssertTrue(row.waitForExistence(timeout: 5), tree)
        let half = row.frame.minY
        let list = app.scrollViews.firstMatch
        row.at(0.5, 0.5).press(forDuration: 0.05, thenDragTo: row.at(0.5, 0.5).withOffset(CGVector(dx: 0, dy: -200)))
        XCTAssertTrue(app.staticTexts["Orders"].firstMatch.frame.minY < half - 150, list.debugDescription)
        // Down again, what it holds scrolls and the sheet stays.
        let title = app.staticTexts["Orders"].firstMatch.frame.minY
        list.at(0.5, 0.3).press(forDuration: 0.05, thenDragTo: list.at(0.5, 0.7))
        XCTAssertEqual(app.staticTexts["Orders"].firstMatch.frame.minY, title, accuracy: 2)
    }

    func testAPageIsSwipedBackFromTheEdge() {
        open("back")
        func swipe() {
            let edge = app.windows.firstMatch.at(0, 0.6)
            edge.press(forDuration: 0.05, thenDragTo: app.windows.firstMatch.at(0.9, 0.6))
        }
        // The first page has nowhere to go, and what comes after a swipe on it still does.
        swipe()
        self["Button", "open"].tap()
        expect("[1] no item")
        swipe()
        expect("[] no item")
        swipe()
        self["Button", "open"].tap()
        expect("[1] no item")
        // A page that would lose something is not left.
        self["SwitchButton", "keep"].tap()
        swipe()
        expect("[1] no item")
        self["SwitchButton", "keep"].tap()
        self["Button", "list"].tap()
        expect("[1, 2] no item")
        // An item over its list goes back to the list first.
        self["Button", "item"].tap()
        expect("[1, 2] item")
        swipe()
        expect("[1, 2] no item")
        swipe()
        expect("[1] no item")
    }

    func testTheKeyboardComesOverTheBarAtTheFootAndUnderTheField() throws {
        open("foot")
        let (field, bar) = (self["TextField", "note"], self["Button", "home"])
        let foot = bar.frame.maxY
        field.tap()
        let keyboard = app.keyboards.firstMatch
        try XCTSkipUnless(keyboard.waitForExistence(timeout: 5), "the simulator has a keyboard attached")
        let isOver = NSPredicate { _, _ in field.frame.maxY <= keyboard.frame.minY + 1 }
        expectation(for: isOver, evaluatedWith: nil)
        waitForExpectations(timeout: 5)
        XCTAssertTrue(!bar.exists || bar.frame.maxY >= foot - 1, "the bar stays at the foot, under the keyboard")
    }

    func testADialogOpensOverASheetOfSwiftUIs() {
        open("systemSheet")
        self["Button", "sheet"].tap()
        XCTAssertTrue(self["Button", "dialog"].waitForExistence(timeout: 5), tree)
        self["Button", "dialog"].tap()
        XCTAssertTrue(part("Dialog_delete").waitForExistence(timeout: 5), tree)
        self["Button", "delete"].tap()
        XCTAssertTrue(part("Dialog_delete").waitForNonExistence(timeout: 5), tree)
        expect("deleted 1")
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
        // The label over the box is the field's too.
        field.at(0.05, 0).withOffset(.init(dx: 0, dy: -26)).tap()
        expect(field, hasFocus: true)
    }

    func testASwitchIsDragged() {
        open("keys")
        let control = self["SwitchButton", "wifi"]
        control.at(0.1, 0.5).press(forDuration: 0.05, thenDragTo: control.at(0.9, 0.5))
        expect("1 day 0 on")
    }
}
