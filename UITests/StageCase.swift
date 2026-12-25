import PantrixTesting
import XCTest

/// A test that presses the stage from outside: with fingers, with a pointer and with the keys of a keyboard.
///
/// What a test inside the app can reckon is tested there. These look at what only a real press shows: that iOS hands it
/// to the component, and that the component leaves to iOS what is not its own.
@MainActor
class StageCase: XCTestCase {
    /// The stage, once a test has opened it.
    private(set) var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        // However the device was left: a pointer's places are those of a screen that stands upright.
        XCUIDevice.shared.orientation = .portrait
    }

    /// Starts the stage with one of its scenes.
    ///
    /// - Parameters:
    ///   - scene: The scene's name.
    ///   - language: The language it is written in.
    func open(_ scene: String, language: String = "en") {
        app = XCUIApplication()
        app.launchArguments = ["-scene", scene, "-language", language]
        app.launch()
        XCTAssertTrue(app.staticTexts["said"].waitForExistence(timeout: 20))
    }

    /// What the scene says it has come to.
    var said: String { app.staticTexts["said"].label }

    /// Waits until the scene says something.
    func expect(_ words: String, file: StaticString = #filePath, line: UInt = #line) {
        let isSaid = NSPredicate(format: "label == %@", words)
        let waiting = XCTNSPredicateExpectation(predicate: isSaid, object: app.staticTexts["said"])
        let result = XCTWaiter.wait(for: [waiting], timeout: 5)
        XCTAssertEqual(result, .completed, "it says “\(said)”, not “\(words)”", file: file, line: line)
    }

    /// A component by its tag.
    subscript(component: String, key: String) -> XCUIElement {
        app.descendants(matching: .any).matching(hasPantrixTag(component, tagKey: key)).firstMatch
    }

    /// Waits until a field takes what is typed, or no longer does.
    func expect(_ field: XCUIElement, hasFocus: Bool, line: UInt = #line) {
        let isSo = NSPredicate(format: "hasKeyboardFocus == %@", NSNumber(value: hasFocus))
        let waiting = XCTNSPredicateExpectation(predicate: isSo, object: field)
        XCTAssertEqual(XCTWaiter.wait(for: [waiting], timeout: 5), .completed, tree, line: line)
    }

    /// Something in the scene by its whole identifier.
    func part(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// The screen as a screen reader has it, for a test that failed to say what was there.
    var tree: String { app.debugDescription }

    /// Presses a key of the keyboard, as many times as told.
    func key(_ key: XCUIKeyboardKey, _ flags: XCUIElement.KeyModifierFlags = [], times: Int = 1) {
        for _ in 0..<times { app.typeKey(key, modifierFlags: flags) }
    }

    /// Presses a key that writes a letter or a sign.
    func key(_ letter: String, _ flags: XCUIElement.KeyModifierFlags = []) {
        app.typeKey(letter, modifierFlags: flags)
    }

    /// Whether the device has a pointer: an iPad does.
    var hasPointer: Bool { UIDevice.current.userInterfaceIdiom == .pad }
}

@MainActor
extension XCUIElement {
    /// A place in the element, as a share of its width and of its height.
    func at(_ x: Double, _ y: Double) -> XCUICoordinate { coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)) }
}
