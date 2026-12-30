import XCTest

/// The keys of a keyboard: what is typed, the shortcuts, and the keys a field hands to what it opened.
///
/// A test's session takes the keyboard off the device before each key, and iOS then gives its focus to text fields
/// alone. What is walked with the arrows without one, such as a calendar or a chart, is tried by hand on a simulator
/// that has its keyboard, and reckoned in the tests inside the app.
@MainActor
final class KeyTests: StageCase {
    func testTheTabKeyGoesThroughTheFields() {
        open("fields")
        self["TextField", "name"].tap()
        app.typeText("Ada")
        key(.tab)
        app.typeText("engine")
        expect("Ada|engine|none||0")
    }

    func testAFieldOpensItsCalendarWithTheKeysAndGetsTheFocusBack() {
        open("fields")
        self["DateTextField", "day"].tap()
        app.typeText("06152026")
        expect("||2026-06-15||0")
        key(.downArrow, .option)
        let next = app.buttons["Tuesday, June 16, 2026"]
        XCTAssertTrue(next.waitForExistence(timeout: 5), tree)
        next.tap()
        expect("||2026-06-16||0")
        let isFocused = NSPredicate(format: "hasKeyboardFocus == true")
        let waiting = XCTNSPredicateExpectation(predicate: isFocused, object: self["DateTextField", "day"])
        XCTAssertEqual(XCTWaiter.wait(for: [waiting], timeout: 5), .completed)
        app.typeText(XCUIKeyboardKey.delete.rawValue)
        expect("||none||0")
    }

    func testAnEditorKeepsItsShortcuts() {
        open("editor")
        self["CodeEditor", "code"].at(0.5, 0.1).tap()
        key(.upArrow, .command)
        key("/", .command)
        expect("// one/two/three")
        key("/", .command)
        key(.downArrow, .option)
        expect("two/one/three")
        key(.tab)
        XCTAssertNotEqual(said, "two/one/three")
        key("z", .command)
        expect("two/one/three")
    }

    /// Which key a question mark stands on is the keyboard's own: a key of it types the mark with Shift.
    func testACharacterIsAShortcutWhereNothingTypesIt() {
        open("typed")
        key("?")
        expect("/page")
        self["Button", "part"].tap()
        key("?")
        expect("/page part")
        self["TextField", "name"].tap()
        app.typeText("a?")
        expect("a?/page part")
        self["Button", "dialog"].tap()
        XCTAssertTrue(self["Button", "close"].waitForExistence(timeout: 5), tree)
        key("?")
        expect("a?/page part dialog")
    }

    func testAViewThatTakesACharacterHasItAlone() throws {
        open("typed")
        self["Button", "take"].tap()
        let isTaking = app.staticTexts["Has the keys"].waitForExistence(timeout: 5)
        try XCTSkipUnless(isTaking, "iOS gives the focus to text fields alone until the device has seen a keyboard")
        key("?")
        expect("/taken")
        key("!")
        expect("/taken bang")
    }

    func testAShortcutOpensTheCommandsAndRunsTheOneThatIsFound() {
        open("overlays")
        key("k", .command)
        XCTAssertTrue(part("CommandPalette_commands.Command_new").waitForExistence(timeout: 5), tree)
        app.typeText("p")
        // “Print” starts with it and stands before “Open”.
        key(.downArrow)
        app.typeText("\n")
        expect("ran open")
    }

    func testAListIsSearchedAndChosenFromByTheKeys() {
        open("select")
        self["Select", "country"].tap()
        XCTAssertTrue(part("Select_country.SelectOption_denmark").waitForExistence(timeout: 5), tree)
        // On a touch screen the search waits for a press, so that no keyboard covers the list.
        part("SelectSearch_country").tap()
        app.typeText("den")
        key(.downArrow)
        app.typeText("\n")
        expect("Denmark 1")
    }

    func testALayerKeepsTheKeysOnceItsFieldHasLetThemGo() {
        open("layerKeys")
        self["TextField", "page"].tap()
        app.typeText("a")
        key("k", .command)
        XCTAssertTrue(part("Dialog_note").waitForExistence(timeout: 5), tree)
        self["TextField", "note"].tap()
        app.typeText("b\n")
        key(".", .command)
        XCTAssertTrue(part("Dialog_note").waitForNonExistence(timeout: 5), tree)
        // The page's field had the keys before the dialog took them, and has them again.
        app.typeText("c")
        expect("ac/b/")
    }

    func testAShortcutOfALayerIsHeardOverThePagesOwn() {
        open("layerKeys")
        key("s", .command)
        expect("//page")
        self["Button", "open"].tap()
        XCTAssertTrue(part("Dialog_note").waitForExistence(timeout: 5), tree)
        key("s", .command)
        expect("//page note")
        // One the layer has not is not heard under it, and is again once the layer is gone.
        key("e", .command)
        key(".", .command)
        XCTAssertTrue(part("Dialog_note").waitForNonExistence(timeout: 5), tree)
        key("s", .command)
        expect("//page note page")
        key("e", .command)
        expect("//page note page under")
    }

    func testTheKeysGoAlongWithThePaneThatOpensAndComeBack() {
        open("over")
        let (search, reply, tag) = (self["TextField", "search"], self["TextField", "reply"], self["TextField", "tag"])
        search.tap()
        app.typeText("a")
        self["Button", "open"].tap()
        expect("a|| detail")
        expect(search, hasFocus: false)
        reply.tap()
        app.typeText("b")
        self["Button", "tags"].tap()
        XCTAssertTrue(tag.waitForExistence(timeout: 5), tree)
        expect(reply, hasFocus: false)
        tag.tap()
        app.typeText("c")
        // There is no other field in the sheet, and the ones it covers are passed over.
        key(.tab)
        app.typeText("d")
        XCTAssertTrue(said.hasPrefix("a|b|") && said.contains("d sheet"), said)
        key(".", .command)
        expect(reply, hasFocus: true)
        app.typeText("e")
        XCTAssertTrue(said.hasPrefix("a|be|"), said)
        key(".", .command)
        expect(search, hasFocus: true)
        app.typeText("f")
        XCTAssertTrue(said.hasPrefix("af|be|"), said)
    }

    func testCommandPeriodClosesWhatIsOpenAsEscDoes() {
        open("overlays")
        for (button, part) in [("dialog", "Dialog_delete"), ("sheet", "Sheet_details"), ("menu", "Menu_file")] {
            self["Button", button].tap()
            XCTAssertTrue(self.part(part).waitForExistence(timeout: 5), "\(button)\n\(tree)")
            key(".", .command)
            XCTAssertTrue(self.part(part).waitForNonExistence(timeout: 5), button)
        }
    }

    func testTheFocusBringsAColumnIntoView() {
        open("cells")
        func cell(_ place: String) -> XCUIElement { part("DataTable_cells.Cell_\(place)") }
        /// Presses Tab, and goes on once the field it leads to takes what is typed. The session puts the keyboard on
        /// the device anew for each key, and iOS now and then moves no focus for the Tab that comes with it: that one
        /// is pressed again.
        func tab(to place: String, _ flags: XCUIElement.KeyModifierFlags = [], line: UInt = #line) {
            let field = cell(place).descendants(matching: .textField).firstMatch
            let hasFocus = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "hasKeyboardFocus == 1"),
                object: field
            )
            key(.tab, flags)
            if XCTWaiter.wait(for: [hasFocus], timeout: 3) != .completed { key(.tab, flags) }
            expect(field, hasFocus: true, line: line)
        }
        cell("0/first").tap()
        tab(to: "0/second")
        tab(to: "0/third")
        app.typeText("33")
        XCTAssertEqual(cell("0/third").value as? String, "33", tree)
        XCTAssertLessThanOrEqual(cell("0/third").frame.maxX, part("DataTable_cells").frame.maxX, "at \(said)")
        XCTAssertNotEqual(said, "at 0")
        tab(to: "1/first")
        app.typeText("44")
        XCTAssertEqual(cell("1/first").value as? String, "44", tree)
        tab(to: "0/third", .shift)
        tab(to: "0/second", .shift)
        tab(to: "0/first", .shift)
        expect("at 0")
    }

    func testAPageIsAskedForAfterAnother() {
        open("pages")
        self["TextField", "orders_page_jump"].tap()
        app.typeText("3\n")
        expect("page 3, slide 0, ")
        app.typeText("90\n")
        expect("page 90, slide 0, ")
    }

    func testAFieldInASlideKeepsItsArrows() {
        open("pages")
        self["TextField", "note_0"].tap()
        app.typeText("ab")
        key(.leftArrow, times: 2)
        // There is a slide after this one for the arrow to turn to.
        key(.rightArrow)
        app.typeText("c")
        expect("page 1, slide 0, acb")
    }
}
