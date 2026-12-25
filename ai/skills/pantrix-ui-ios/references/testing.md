# Testing a screen

How an app's tests find Pantrix's components in every language, draw a screen the same on every machine, keep the
device's clipboard, files and clock out of it, and look at what VoiceOver meets. The helpers are the product
`PantrixTesting`, for the test targets alone. The guides `testing`, `previews` and `accessibility-tree` go further.

Contents: Automation tags · Which test · A test inside the app · The test theme · Stand-ins · Previews and pictures · From outside · Mistakes

## Automation tags

A component given a `tagKey` carries `Component_key` as its accessibility identifier, the same in every language:

- `PantrixButton(…, tagKey: "pay")` is `Button_pay`; one bound to a form's field is tagged by the field's `id`:
  `TextField_email`. Without a key there is no tag.
- `PantrixTestScope("Checkout") { … }` puts the section before what is in it, and sections nest:
  `Checkout.Payment.Button_pay`. A page scaffold with `tagKey: "orders"` is a section too: `orders.Button_save`.
- A part is named inside its component, after a point: `Select_country.SelectOption_tr`,
  `SegmentButton_sort.Segment_newest`, `NavigationBar_main.Item_home`, `Chart_sales.Point_2`.
  `references/components.md` and each component's documentation list them.
- **The component's name** is mostly the view's without `Pantrix`: `Button`, `TextField`, `Select`. The charts with
  axes are all `Chart`.
- **A key** is written in small letters and digits, everything else as `_`, and cut after 32: `"Save draft"` and
  `"save_draft"` are one tag. Never build one from visible text. A table's row keeps its key as it is:
  `DataTable_guests.Row_Ada`.
- `pantrixTestTagOf("Button", tagKey: "pay", scope: "Checkout")` gives the tag to a test.
  `PantrixTheme(testTagPolicy: .off)` keeps the tags out of a release build's tree; the analytics events still carry
  them.

## Which test

| What is asked | Where |
| :--- | :--- |
| What a screen shows, says, reports and does after a press; in dark, Arabic, a large type, another window | Inside the app, with Swift Testing, `HostedView` and `PantrixTestTheme` |
| A rule, a date, what is written in a language | A plain test with no view: `PantrixRule`, `PantrixDate`, `PantrixStrings.turkish` |
| Whether a finger reaches a button; the keyboard, the system's windows, a whole way through the app | From outside: XCUITest or Maestro, by the same tags |

## A test inside the app

SwiftUI builds the accessibility tree only for a screen reader or an automation tool. The library's tests turn on what
such a tool turns on, in `Tests/Support/HostedView.swift` of its checkout. Copy that file into the app's unit test
target, whose **Host Application** is the app: it is not in `PantrixTesting`, since the switch is none of Apple's
public ones and belongs in no app.

```swift
import PantrixFoundation
import PantrixTesting
import Testing
import UIKit

@MainActor
struct SignUpFormTests {
    /// What the form handed over.
    private final class Sent { var emails: [String] = [] }

    @Test func `a form is sent once it is right`() async throws {
        let sent = Sent()
        let findings = PantrixFindings()
        let analytics = PantrixRecordingAnalytics()
        let screen = try await HostedView {
            PantrixTestTheme(findings: findings, analytics: analytics) {
                SignUpForm { email, _ in
                    sent.emails.append(email)
                    return true
                }
            }
        }
        #expect(await findings.settled().isEmpty)

        try await screen.activate("Button_sign_up")
        #expect(sent.emails.isEmpty, "a form with nothing in it was sent")
        #expect(try screen.element(tagged: "Checkbox_terms").value.contains("Invalid input"))

        try await type("ada@example.com", in: screen.fields[0], of: screen)
        try await type("correct horse", in: screen.fields[1], of: screen)
        try await screen.activate("Checkbox_terms")
        try await screen.activate("Button_sign_up")
        try await screen.settle { sent.emails == ["ada@example.com"] }
        #expect(analytics.events(of: "Button").map(\.testTag) == ["Button_sign_up", "Button_sign_up"])
    }

    private func type(_ text: String, in field: UITextField, of screen: HostedView) async throws {
        #expect(field.becomeFirstResponder())
        field.insertText(text)
        // The field has the text at once, and the screen's binding a moment later.
        await screen.settle()
        #expect(field.text == text)
    }
}
```

| Member of `HostedView` | What it does |
| :--- | :--- |
| `HostedView(size:content:)` | Shows the view in a window of its own, an iPhone's size unless told |
| `element(tagged:)`, `elements` | What VoiceOver finds: `tag`, `label`, `value`, `traits`, `isEnabled`, `frame`; dialogs, sheets and menus too |
| `activate(_:)` | Presses by the tag, as VoiceOver does, and lets SwiftUI draw |
| `settle()` | Lets SwiftUI draw what changed: after each `insertText`, or the next press finds the old value |
| `settle(until:)` | Waits until something holds, two seconds at the most: for what a `Task` does after a press |
| `fields`, `inputs` | UIKit's own fields, of one line and of any, to type into |
| `adjust(_:larger:)`, `act(_:on:)`, `escape()`, `resize(to:)` | A step, a named action, the way out of an overlay, another window |

- **The main actor.** Views and all stand-ins but the clock belong to it. `HostedView.swift` is written for a target
  whose Default Actor Isolation is `MainActor`; in another the compiler warns in that file, and each test type is
  written `@MainActor`.
- **An overlay's tags** have the scope of the view its modifier is written on. `.pantrixDialog` on the page itself makes
  `Dialog_delete`; inside a page with `tagKey: "orders"` it is `orders.Dialog_delete`. A snackbar's are those of its host.
- **An activation is no touch.** It reaches a button that something lies over: a UI test says whether a finger does.
- **`findings.settled()`** waits as long as the slowest check takes. `findings.all` is empty right after the start.
- **A tag is not found:** `pantrixTags(in: screen.elements.map(\.tag))` lists what is there.
- **A whole app's tests** are those of `Samples/PantrixAnalytics` in the checkout, which take `HostedView.swift` this
  way.

## The test theme

`PantrixTestTheme` goes round the screen, the app's own theme in it or not. It fixes what a screen would take from the
device, and nothing of the library's moves in it.

| Parameter | Unless given |
| :--- | :--- |
| `dark`, `density`, `dynamicTypeSize` | `false`, `.comfortable`, `.large` |
| `locale` | `.english`; `.arabic` for a layout from the right. The app's own texts stay in the language of the run |
| `window` | The one it is drawn in. `PantrixWindow(size:posture:)` tells it another, a fold too, without giving it the room |
| `findings` | Findings go to the log |
| `analytics`, `haptics`, `clipboard`, `filePicker`, `fileSaver`, `shareSheet` | Stand-ins that nobody reads |
| `clock` | The device's |

One test runs over several:
`@Test(arguments: [PantrixLocale.english, .arabic], [DynamicTypeSize.large, .accessibility3])`.

## Stand-ins

| Give | To read |
| :--- | :--- |
| `PantrixRecordingAnalytics()` | `events`, `events(of: "Button")` |
| `PantrixRecordingHaptics()` | `played` |
| `PantrixTestClipboard()`; `putText(_:)` is another app's copy, `traits:` one that cannot be written or read | `text`, `texts` |
| `PantrixTestFilePicker(files:)`; none is a person who closed the window | `requests` |
| `PantrixTestFileSaver(result: .failed)` | `files` |
| `PantrixTestShareSheet(result: .cancelled)` | `shared` |
| `PantrixTestClock(now:utcOffset:)`; `advance(by:)` moves it | |

```swift
@Test @MainActor func `the report is given to the person to keep`() async throws {
    let saver = PantrixTestFileSaver()
    // Still the 23rd in UTC, and the 24th on a clock three hours ahead of it.
    let now = try Date("2026-10-23T22:30:00Z", strategy: .iso8601)
    let clock = PantrixTestClock(now: now, utcOffset: { _ in 3 * 3600 })
    let screen = try await HostedView {
        PantrixTestTheme(fileSaver: saver, clock: clock) { ReportScreen() }
    }
    try await screen.activate("Button_save_report")
    try await screen.settle { saver.files.map(\.name) == ["report-2026-10-24.csv"] }
}
```

A screen with a date is tested on a clock, at an offset that is not the computer's own: with the same one a mistake
with time zones passes. `PantrixToday` looks at a clock that was moved once
`UIApplication.significantTimeChangeNotification` is posted.

## Previews and pictures

A preview takes `PantrixPreviewTheme` of `PantrixFoundation`; `PantrixTesting` is for tests. The app's own theme goes
inside:

```swift
#Preview("Dark") {
    PantrixPreviewTheme(dark: true) { AppTheme { ReportScreen() } }
}
```

For pictures to compare, `ImageRenderer(content:).uiImage` draws a view in a `PantrixTestTheme(window:)`: tell it a
window, since it has none. It draws no text field and nothing that scrolls. `PantrixTesting` compares none: the tool
is the app's choice.

## From outside

XCUITest finds the same tags, and `hasPantrixTag` is their predicate:

```swift
import PantrixTesting
import XCTest

@MainActor
final class SignUpUITests: XCTestCase {
    func testAnEmptyFormGoesToItsFirstField() {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"]
        app.launch()
        app.buttons["Button_sign_up"].tap()
        let email = app.descendants(matching: .any).matching(hasPantrixTag("TextField", tagKey: "email")).firstMatch
        let isFocused = NSPredicate(format: "hasKeyboardFocus == true")
        let waiting = XCTNSPredicateExpectation(predicate: isFocused, object: email)
        XCTAssertEqual(XCTWaiter.wait(for: [waiting], timeout: 5), .completed, app.debugDescription)
        email.typeText("ada@example.com")
    }
}
```

A flow of Maestro finds them by `id`, which is a regular expression: the point after a section is written `\\.`.

```yaml
appId: com.example.shop
---
- launchApp
- tapOn:
    id: "TextField_email"
- inputText: "ada@example.com"
- tapOn:
    id: "Checkout\\.Button_pay"
- assertVisible:
    id: "Text_receipt"
```

- **The UI test target** keeps its Default Actor Isolation at `nonisolated`: an `XCTestCase` does not compile where
  the default is the main actor.
- **Wait for what comes,** `waitForExistence(timeout:)` or `extendedWaitUntil`, never for a time.
- **What is on** is `isSelected` of a segment, a chip and a tab, and the value of a switch and a checkbox.
- **Another clock or another state** goes in by the launch's arguments, which the app reads from `UserDefaults` in a
  debug build and gives to its environment.

## Mistakes

- **A test by visible text:** `app.buttons["Pay"]` breaks in the next language and at the next wording.
- **The app's theme inside the test's, with values of its own.** `analytics`, `diagnostics`, `testTagPolicy: .off` or
  `locale` given there stand before the test's. Let the app's theme take them as parameters.
- **`.environment(\.pantrixClipboard, …)` outside `PantrixTestTheme`.** The theme sets the clipboard, the files, the
  share sheet and the type size itself: give them as its parameters.
- **`Date()`, `PantrixDate.today()` and `UIPasteboard.general` in a screen** read the device's clock and clipboard,
  not the ones a test gives.
- **A row far down that is not found.** `PantrixLazyPageScaffold`, a table and a `List` make the rows near the screen.
- **The window that is gone.** `HostedView` closes with its last use: `withExtendedLifetime(screen) {}` at the end of
  a test that goes on without it.
