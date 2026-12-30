# Languages and the system's services

What the theme and the environment give a screen beyond its look: the language and the words the components say,
numbers, dates and alphabetical order by language, the system's settings, and the services of iOS. The pages
`language`, `platform`, `haptics`, `clipboard`, `files`, `shortcuts`, `analytics` and `diagnostics` have every
example; the guides `number-format`, `date-time`, `clipboard`, `files`, `sharing`, `keyboard-shortcuts` and
`analytics` go further.

Contents: Language and direction · Numbers and order · Dates and today · The system's settings · Services · Analytics · Diagnostics · Mistakes

## Language and direction

- **`PantrixLocale`** is a language, the direction of its script and the first day of its week: `.english`,
  `.turkish`, `.arabic`, `PantrixLocale("de-DE")`. A theme takes the app's language unless it is given one:
  `PantrixTheme(locale: .turkish) { … }`. `theme.locale` is the nearest theme's.
- **The direction** follows the language: the theme sets SwiftUI's `layoutDirection`, and a layout of `.leading` and
  `.trailing` turns round by itself. `PantrixLocale("en", layoutDirection: .rightToLeft)` tries it in English.
- **The components' words** are `theme.strings`: "Close", "Loading", what VoiceOver is told. Turkish, English and
  Arabic come with it; another language is a copy, `PantrixStrings.english.copy { $0.close = "Schließen" }`, given as
  `PantrixTheme(strings:)`. A language with no words speaks English, and the diagnostics say so.
- **The app's own texts** are never the theme's: `String(localized:)` with the app's String Catalog, in the language
  iOS runs the app in. `PantrixTheme(locale:)` does not change them, and neither does `String(localized:locale:)`,
  whose `locale` only writes the numbers in a text.
- **The person's choice** is iOS's: Settings offers a language for an app that has two or more, and
  `UIApplication.openSettingsURLString` opens it. The theme and the texts then agree by themselves.

## Numbers and order

Each is written in the theme's language, its digits included.

| Call on `theme.strings` | English | Turkish |
| :--- | :--- | :--- |
| `decimal(1234.5)`, with `fractionDigits`, `minFractionDigits`, `grouped` | `1,234.5` | `1.234,5` |
| `compact(1234)` | `1.2K` | `1,2 B` |
| `percent(0.256)`, 1 being the whole | `26%` | `%26` |
| `number(2026)`, for a year or a count | `2026` | `2026` |
| `fileSize(1_200_000)` | `1.2 MB` | `1,2 MB` |
| `list(["A", "B"], conjunction: .or)` | `A or B` | `A veya B` |
| `date(day: 17, month: 10, year: 2026)` | `Oct 17, 2026` | `17 Eki 2026` |
| `longDate(day: 17, month: 10, year: 2026)` | `Saturday, October 17, 2026` | `17 Ekim 2026 Cumartesi` |
| `time(hour: 14, minute: 5, is24Hour: true)` | `14:05` | `14:05` |
| `timeWords.ago(2, .hours, approximate: false)` | `2 hours ago` | `2 saat önce` |

- **Money** is not the library's: `price.formatted(.currency(code: "EUR"))`, given the theme's language with
  `.locale(Locale(identifier: theme.locale.languageTag))`.
- **A number that was typed** is read by the region the decimal pad writes it in:
  `try? Double(text, format: .number)`, never `Double(text)`, which knows no comma.
- **Alphabetical order.** `names.sorted { theme.locale.areInOrder($0, $1) }`: in Turkish `ç` comes after `c`, and `ı`
  before `i`. `theme.locale.contains(name, query)` searches whatever the capitals.

## Dates and today

| Type | What it is |
| :--- | :--- |
| `PantrixDate` | A day, with no time and no time zone: a birthday. Its `dayOfWeek` is 1 for Monday |
| `PantrixTime` | A time by the clock on the wall |
| `Date` | A moment, the same everywhere: when a message was sent |
| `PantrixTimeRange` of two `PantrixTimePoint`s | "The last 15 minutes": `resolve()` gives the two moments it is now |

- **Stored and sent** as ISO 8601: `day.description` (`2026-10-17`) and `PantrixDate.parse(_:)`, which gives nil for a
  day there is not. `PantrixDate(year:month:day:)` stops the app for one. None of them is `Codable`.
- **Between them.** `day.at(time)` is a moment on the device's clock, `PantrixDate(moment)` the day it falls on there;
  another place is `offsetAt:` and `offset:`.
- **Today** in a view is `PantrixToday { today in … }`: it reads the screen's clock, and draws again at midnight.
  `@Environment(\.pantrixClock)` is that clock, which a test gives. `PantrixDate.today()` reads the device once.

```swift
struct OrderLine: View {
    @Environment(\.pantrixTheme) private var theme
    let total: Double
    let paidShare: Double
    let due: PantrixDate

    var body: some View {
        let strings = theme.strings
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixText(strings.decimal(total, minFractionDigits: 2))
            PantrixText(String(localized: "Paid: \(strings.percent(paidShare))"))
            PantrixToday { today in
                PantrixText(
                    strings.date(day: due.day, month: due.month, year: due.year),
                    color: due < today ? theme.colors.danger.color : nil
                )
            }
        }
    }
}
```

## The system's settings

- **Read by the theme.** Dark mode, Increase Contrast (a focus ring of 3 points for 2), Reduce Motion (nothing of the
  library's moves), Dynamic Type and Differentiate Without Color (a chart's patterns). A screen's own animation rests
  with them if it is
  `theme.motion.reduceMotion ? nil : .timingCurve(theme.motion.standardEasing.curve, duration: theme.motion.normal)`.
- **Read by the screen** with SwiftUI's own environment: `accessibilityReduceMotion`, `colorSchemeContrast`,
  `accessibilityDifferentiateWithoutColor`, `dynamicTypeSize`.
- **`theme.platform`** is iOS's conventions: `minTouchTarget`, 44 points, and `focusRingWidth`.

## Services

They are in the environment, so that a test or a preview gives others. The files' and the sharing's are optional: nil
outside every `PantrixTheme`.

| For | Read | Call | What comes back |
| :--- | :--- | :--- | :--- |
| Copying a text | `\.pantrixClipboard` | `await clipboard.copyText(link)` | Whether it got there |
| Reading one, for a paste button | `\.pantrixClipboard` | `await clipboard.readText()` | The text or nil. iOS asks the person first |
| `⌘V` where no field has the focus | | `.onPaste { text in … }` on a view that is `focusable()` | The text |
| Choosing files or photos | `\.pantrixFilePicker` | `await picker?.pick(PantrixFilePickRequest(accept: [.pdf], multiple: true))` | `[PantrixFile]`, empty where it was closed |
| Files dropped on a view | | `.fileDropTarget(onOver:onFiles:)` | `[PantrixFile]` |
| Keeping a file the app made | `\.pantrixFileSaver` | `await saver?.save(PantrixFile(name: "report.csv", data: data))` | `.saved`, `.cancelled`, `.failed` |
| Handing a text to another app | `\.pantrixShareSheet` | `await sheet?.share(text, title: title)` | `.shared`, `.cancelled`, `.failed` |
| Handing files to another app | `\.pantrixShareSheet` | `await sheet?.share(files: [file], text: text)` | The same. `takesFiles` says whether a sheet of the app's own does |
| A touch that is felt | `theme.haptics` | `theme.haptics.perform(.success)` | |
| A keyboard's shortcut | | `.onShortcut(PantrixShortcut("s", command: true), title:) { … }` | |

```swift
struct InviteActions: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.pantrixShareSheet) private var sheet
    @Environment(\.pantrixSnackbars) private var snackbars
    let link: String

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Copy the link"), variant: .outline, tagKey: "copy_link", action: copy)
            if let sheet {
                PantrixButton(String(localized: "Send"), tagKey: "send_link") {
                    Task { _ = await sheet.share(link, title: String(localized: "An invitation")) }
                }
            }
        }
        .onShortcut(
            PantrixShortcut("c", command: true, shift: true),
            title: String(localized: "Copy the link"),
            onTrigger: copy
        )
    }

    private func copy() {
        Task {
            // iOS shows nothing after a copy: the screen says it.
            let isCopied = await clipboard.copyText(link)
            theme.haptics.perform(isCopied ? .success : .error)
            await snackbars?.show(
                isCopied ? String(localized: "Link copied") : String(localized: "The link was not copied"),
                tone: isCopied ? .success : .danger
            )
        }
    }
}
```

- **Haptics** are meanings and not patterns: `selection`, `toggleOn`, `toggleOff`, `success`, `warning`, `error`,
  `impact`, `longPress`, and `keyPress` for a key of a keyboard the app draws. The components play their own. `PantrixTheme(haptics: .noOp)` turns them off.
- **A `PantrixFile`** has a `name`, a `size` and a `mimeType`; `readBytes()` reads it when it is asked. A chosen one
  is a copy in the temporary folder: move what has to stay. `PantrixFileDrop` is the component built on the picker and
  on dropping.
- **Pasting without iOS's question** is SwiftUI's `PasteButton`, or `⌘V` and the menu in a text field.
- **Shortcuts.** `onShortcut` is heard wherever the focus is, while its view is on the screen. iOS lists it by its
  `title` while Command is held; `written()` is `⌘S`, and `PantrixKeycaps(shortcut:)` draws it. A mark that stands on
  another key of each keyboard is `PantrixShortcut(character: "?")`, heard where nothing takes the key. Under an
  open dialog, sheet or menu only the shortcuts bound in it are heard. A list of them is `commandShortcuts(_:onRun:)`
  with `pantrixCommandPalette`.
- **A pointer** over a handle that is dragged: iOS offers no shapes. Use SwiftUI's `hoverEffect(_:)`.

## Analytics

`PantrixTheme(analytics:)` takes a class of the app's that conforms to `PantrixAnalytics`. Its `track(_:)` gets a
`PantrixUIEvent` for every press and change: `component`, `action`, `testTag`, `screen` (the `PantrixTestScope`) and
`props`; never what was typed or read. The app's own events go to the same place, `theme.analytics.track(…)`.

```swift
import OSLog
import PantrixFoundation
import SwiftUI

final class EventLog: PantrixAnalytics {
    private let log = Logger(subsystem: "com.example.shop", category: "Analytics")

    func track(_ event: PantrixUIEvent) {
        log.debug("\(event.testTag ?? event.component, privacy: .public) \(event.action, privacy: .public)")
    }
}

@main
struct ShopApp: App {
    /// Kept: a theme that is given another one each time it is drawn draws everything in it again.
    @State private var analytics = EventLog()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
                PantrixTheme(analytics: analytics, diagnostics: .log) { ContentView() }
            #else
                PantrixTheme(testTagPolicy: .off, analytics: analytics) { ContentView() }
            #endif
        }
    }
}
```

What is counted has a `tagKey`: without one its `testTag` is nil. The events carry the tags also where `testTagPolicy`
is `.off`. Names, consent, batches and what waits offline are the app's: the checkout in `Samples/PantrixAnalytics` is
a whole one, with its tests.

## Diagnostics

`PantrixTheme(diagnostics:)`, in a debug build, looks at the running screen: one tag on two views, colours that do not
read, a squeezed touch target, a blank name, a language with no words, a shortcut that another one hides, a graph
whose links run in a circle.

| Given | What it does |
| :--- | :--- |
| `.off`, the default | Nothing is looked for |
| `.log` | Writes each finding to the system's log, subsystem `com.pantrixui` |
| A `PantrixFindings`, kept in `@State` | Keeps them in `all`: for a test, and for `PantrixDiagnosticsInspector(findings:)` round the app, which lists them over it and outlines where each stands |

## Mistakes

- **`"\(count)"`, `formatted()` or `String(format:)` in a sentence** beside the components' numbers: they are in the
  device's region, or in English digits. `theme.strings` writes both alike.
- **`UIPasteboard.general` in a screen.** A test then writes on the device's clipboard, and a component's copy button
  goes to another one than the app's.
- **Reading the clipboard as a screen opens.** iOS asks the person, who did nothing. Read it after a press.
- **"Sent" after `.shared`.** The person may have copied the text; the app is not told.
- **`PantrixDate.today()` in a `body`.** It stays yesterday after midnight, and a test's clock does not move it.
- **A listener made in `body`,** or a listener that works in `track(_:)`: it runs on the main actor within the press.
- **A key that is personal data.** The keys an app gives a row or an option go into the events.
