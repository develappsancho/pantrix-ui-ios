import XCTest

/// What VoiceOver itself says, going through a scene from one stop to the next.
///
/// The tests inside the app look at each component's words. These hear them in their order, as a person does who does
/// not see the screen.
@MainActor
final class VoiceOverTests: StageCase {
    override func setUp() async throws {
        try await super.setUp()
        guard #available(iOS 27, *) else { throw XCTSkip("VoiceOver is driven from iOS 27 on") }
    }

    override func tearDown() async throws {
        guard #available(iOS 27, *), XCUIDevice.shared.voiceOverService.isEnabled else { return }
        try XCUIDevice.shared.voiceOverService.disable()
    }

    /// Hears a number of stops, the first one that VoiceOver stands on among them.
    ///
    /// - Parameter stops: How many.
    private func hear(_ stops: Int) throws -> [String] {
        guard #available(iOS 27, *) else { return [] }
        let voice = XCUIDevice.shared.voiceOverService
        try voice.enable()
        return try [voice.currentSpeech().utterance] + (1..<stops).map { _ in try voice.moveForward().utterance }
    }

    /// Checks that the stops say these words, each in its place. VoiceOver adds words of its own to them.
    private func expect(_ words: [String], in heard: [String], file: StaticString = #filePath, line: UInt = #line) {
        for (index, words) in words.enumerated() {
            let said = index < heard.count ? heard[index] : "nothing"
            XCTAssertTrue(said.contains(words), "stop \(index) says “\(said)”, not “\(words)”", file: file, line: line)
        }
    }

    func testAChartSaysItsNameAndThenItsPlaces() throws {
        open("chart")
        try expect(["at nothing", "Chart: Visits", "Jan: 1", "Feb: 2"], in: hear(4))
    }

    func testACalendarSaysItsMonthAndItsDays() throws {
        open("calendar")
        try expect(
            ["2026-06-15", "Previous month", "June 2026", "Next month", "Monday, June 1, 2026"],
            in: hear(5)
        )
    }

    func testTabsSayThatTheyAreTabs() throws {
        open("keys")
        let heard = try hear(8)
        expect(["1 day 0 off", "selected Size 1", "Size 2"], in: heard)
        XCTAssertTrue(heard[7].contains("One") && heard[7].contains("Tab"), heard[7])
    }

    func testATableSaysTheColumnOfACellAfterIt() throws {
        open("table")
        let heard = try hear(8)
        expect(["Ada Name", "3 Letters"], in: Array(heard.suffix(2)))
    }

    func testAGraphReadsItsCardsBeforeItsButtons() throws {
        open("graph")
        try expect(["zoom 100", "order", "customer", "items", "Zoom out"], in: hear(5))
    }

    func testATreeSaysWhatIsOpenAndHowDeepItIs() throws {
        open("rows")
        try expect(["open []", "app Collapsed, Items: 2, Level 1", "docs Level 1"], in: hear(3))
    }

    func testAnEditorSaysWhatAMarkMeansAfterTheWordsItReads() throws {
        open("marks")
        guard #available(iOS 27, *) else { return }
        let voice = XCUIDevice.shared.voiceOverService
        try voice.enable()
        let text = self["CodeEditor", "code"]
        for (line, words) in ["let name = 1 Changed", "let old = 2", "let last = 3 Unused"].enumerated() {
            text.at(0, 0).withOffset(CGVector(dx: 105, dy: 20 + 23 * line)).tap()
            sleep(1)
            let said = try voice.currentSpeech().utterance
            XCTAssertTrue(said.hasSuffix(words), "it says “\(said)”, not “\(words)”")
        }
    }

    func testADialogIsReadAloneAndCanBeClosed() throws {
        open("overlays")
        self["Button", "dialog"].tap()
        XCTAssertTrue(part("Dialog_delete").waitForExistence(timeout: 5), tree)
        try expect(["Delete the order? Heading", "Delete Button", "Close Button"], in: hear(3))
    }

    func testWhatClosesGivesTheReaderBackToWhereItStood() throws {
        open("overlays")
        XCTAssertTrue(try hear(4).last?.contains("Half sheet") == true)
        // A tap only moves the reader, so the commands are opened by their shortcut.
        key("k", .command)
        XCTAssertTrue(part("CommandPalette_commands").waitForExistence(timeout: 5), tree)
        key(".", .command)
        XCTAssertTrue(part("CommandPalette_commands").waitForNonExistence(timeout: 5), tree)
        guard #available(iOS 27, *) else { return }
        // What was said last may be of the keyboard. The next stop tells where it stands.
        let next = try XCUIDevice.shared.voiceOverService.moveForward().utterance
        XCTAssertTrue(next.contains("Menu"), "after “Half sheet” it says “\(next)”")
    }

    func testTheCommandsAreReadFromTheSearchOn() throws {
        open("overlays")
        self["Button", "palette"].tap()
        XCTAssertTrue(part("CommandPalette_commands").waitForExistence(timeout: 5), tree)
        try expect(["Search commands Text field", "New file", "Open", "Print", "Close"], in: hear(5))
    }
}
