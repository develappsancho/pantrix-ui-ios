import XCTest

/// A pointer: what it stands over, what its wheel turns and what it takes hold of.
@MainActor
final class PointerTests: StageCase {
    override func setUp() async throws {
        try await super.setUp()
        try XCTSkipUnless(hasPointer, "an iPhone has no pointer")
    }

    func testAPointerOverAChartPointsAtItsPlaces() {
        open("chart")
        part("Chart_months.Point_2").hover()
        expect("at Feb, pressed ")
        part("Chart_months.Point_4").hover()
        expect("at Apr, pressed ")
        app.staticTexts["said"].hover()
        expect("at nothing, pressed ")
        part("Chart_months.Point_3").click()
        expect("at Mar, pressed Mar")
    }

    func testAWheelMovesAChartThatIsLookedAtCloser() {
        open("closer")
        self["Button", "middle"].click()
        expect("40-60")
        let plot = part("Chart_load.Plot")
        plot.scroll(byDeltaX: -120, deltaY: 0)
        XCTAssertNotEqual(said, "40-60")
        let moved = said
        plot.at(0.7, 0.4).click(forDuration: 0.1, thenDragTo: plot.at(0.4, 0.4))
        XCTAssertNotEqual(said, moved)
    }

    func testATooltipOpensUnderAPointer() {
        open("pointer")
        self["IconButton", "refresh"].hover()
        XCTAssertTrue(app.staticTexts["Reads it again"].waitForExistence(timeout: 5), tree)
        app.staticTexts["said"].hover()
        XCTAssertTrue(app.staticTexts["Reads it again"].waitForNonExistence(timeout: 5))
        expect("page 0, pressed 0")
    }

    func testASectionOfARailOpensUnderAPointer() {
        open("rail")
        let section = part("Sidebar_cards.Section_reports")
        let page = part("Sidebar_cards.Item_sales")
        section.hover()
        XCTAssertTrue(page.waitForExistence(timeout: 5), tree)
        // The click of the pointer that brought the card up changes nothing.
        section.click()
        XCTAssertTrue(page.exists, tree)
        // It stays while the pointer goes on to it, and leaves with the pointer.
        page.hover()
        XCTAssertFalse(page.waitForNonExistence(timeout: 1))
        app.staticTexts["said"].hover()
        XCTAssertTrue(page.waitForNonExistence(timeout: 5))
        section.hover()
        XCTAssertTrue(page.waitForExistence(timeout: 5), tree)
        page.click()
        expect("sales")
        // A section that opens a column does that at a press alone.
        part("Sidebar_columns.Section_reports").hover()
        XCTAssertFalse(part("Sidebar_columns.Item_stock").waitForExistence(timeout: 1))
    }

    func testAGraphIsTakenHoldOfByAPointer() {
        open("graph")
        let node = part("Graph_order.Node_order")
        XCTAssertTrue(node.waitForExistence(timeout: 5), tree)
        // What is larger than its room can be moved in it.
        for _ in 0..<4 { part("order.IconButton_zoom_in").click() }
        let start = node.frame
        let ground = self["Graph", "order"]
        ground.at(0.4, 0.05).click(forDuration: 0.1, thenDragTo: ground.at(0.8, 0.05))
        XCTAssertNotEqual(node.frame.origin, start.origin)
        node.click()
        XCTAssertTrue(said.hasSuffix("at order"), said)
    }

    func testAColumnIsDrawnWiderByItsEdge() {
        open("table")
        let edge = part("DataTable_people.Resize_name")
        XCTAssertTrue(edge.waitForExistence(timeout: 5), tree)
        let second = part("DataTable_people.Header_length").frame
        // The edge is caught under a pointer that stands on it, and is the table's under a finger that scrolls it.
        edge.hover()
        edge.at(0.5, 0.5).click(forDuration: 0.1, thenDragTo: edge.at(0.5, 0.5).withOffset(CGVector(dx: 80, dy: 0)))
        XCTAssertEqual(part("DataTable_people.Header_length").frame.minX, second.minX + 80, accuracy: 8)
    }

    func testACarouselsButtonsComeAndGoWithThePointer() {
        open("pointer")
        let next = part("Carousel_slides.Control_next")
        XCTAssertFalse(next.exists)
        let carousel = self["Carousel", "slides"]
        // A click brings the pointer there too, for a moment even on a simulator that no window shows.
        carousel.at(0.5, 0.3).click()
        XCTAssertTrue(next.exists, tree)
        let height = carousel.frame.height
        app.staticTexts["said"].click()
        XCTAssertTrue(next.waitForNonExistence(timeout: 5), tree)
        XCTAssertEqual(carousel.frame.height, height, "what is under the carousel stays where it is")
    }

    func testAPointerPressesTheDotOfASlide() {
        open("pointer")
        let dots = part("Carousel_slides.Indicator_position")
        dots.at(0.875, 0.5).click()
        expect("page 3, pressed 0")
        dots.at(0.375, 0.5).click()
        expect("page 1, pressed 0")
    }

    func testAMessageStaysUnderThePointer() {
        open("marks")
        // The word the mark is on, past the number of its line.
        self["CodeEditor", "code"].at(0, 0).withOffset(CGVector(dx: 105, dy: 20)).hover()
        let action = part("CodeEditor_code.NoteAction_1")
        XCTAssertTrue(action.waitForExistence(timeout: 5), tree)
        action.hover()
        sleep(1)
        XCTAssertTrue(action.exists, "it stays while the pointer is on it")
        action.click()
        expect("fixed 1")
        app.staticTexts["said"].hover()
        XCTAssertTrue(action.waitForNonExistence(timeout: 5), tree)
    }
}
