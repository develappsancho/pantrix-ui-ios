# Pantrix UI iOS

Pantrix UI's design system for iOS alone, in Swift and SwiftUI, on Apple's frameworks and nothing else: the same
components, parameters, tokens, presets, words and automation tags as Pantrix UI's Compose Multiplatform library
(`../pantrix-ui-cmp`, a private repository beside this one). The design is `docs/SWIFTUI_LIBRARY.md`.

## How I want you to work

You are my eyes on the code. If something catches your attention while reading code or logs — a bug, a risk, a smell,
something surprising — flag it, even if it is unrelated to the task at hand. I will never see it unless you tell me.

## The owner's rules

- **The owner commits.** Never a git command that writes (`add`, `commit`, `restore`, `reset`, `stash`, `checkout`, `mv`,
  `rm`, `tag`, `init`); read-only git is fine. Each hand-over ends with one commit message, one line `[TYPE][Summary]`
  with no body and no trailers (`CONTRIBUTING.md#commits`), the new files to add, and a commit by path.
- **This repository is public, its history included.** No path of a machine, no personal detail, no signing team, no key,
  and nothing out of a private repository but what `Parity/` holds.
- **Reports to the owner in Turkish.** Code, its documentation and commit messages in English; the languages of everything
  else are in `CONTRIBUTING.md`.
- **Written by hand, from scratch.** The Compose Multiplatform library is the measure; its files are never converted by a
  tool, and nothing of it is a dependency. Only `./pantrix parity follow` reads it, by git.
- **The measure is that library's `v1.0.0`.** The pin stays there until this library's own 1.0.0 is out; what the other's
  later versions bring comes after it, on purpose, with the difference in the hand-over. Read the tag
  (`git show v1.0.0:<file>`) and not its working tree, which is at a later version.
- **Open items.** What catches your eye and is outside the work at hand goes into `docs/OPEN_ITEMS.md`, under its
  heading, and gets a line in the report. A closed item is ticked and dated, never deleted. A small thing inside the work
  at hand is fixed at once instead.
- **Findings.** What is missing or wrong in the Compose Multiplatform library goes into `docs/PANTRIX_FINDINGS.md` here, and
  gets a line in the report: never into that library's own `docs/OPEN_ITEMS.md`. It is fixed there under its own rules, with
  the owner's yes.
- **Nothing of yours in `.claude/`.**

## Project map

| Path | What it is |
| :--- | :--- |
| `Package.swift` | The package an app takes: four modules, no dependency |
| `Sources/PantrixFoundation` | The theme and presets, the tokens, accessibility, the adaptive window, languages, dates, the platform's services |
| `Sources/PantrixComponents` | The components, a folder for each group and in it one for each component: the view, its `…Style.swift` and its `…Previews.swift`. `Common` has what they share: what a component reads around it (`Surroundings`), how it is pressed (`Press`). Written so far: `Elements`, `Inputs`, `Container`, `Navigation`, `Overlay`, `Date` and `Data`. Every text field is a `FieldCore` (`Inputs/Common`) with parameters of its own, and one that opens a picker is a `PickerField` over it (`Date/Common`). What opens over a screen is drawn in a layer put on the app's own window (`Overlay/Common`, on `WindowLayer` in the foundation), and a bar with too little room is a `FoldingRow` (`Container/Common`). What scrolls sideways together, the lines of code or a table's rows, is placed by one `SidewaysScroll` (`Data/Common`), and the code editor is UIKit's text view with a canvas behind it (`Data/CodeEditor/CodeEditorView`) |
| `Sources/PantrixCharts` | The charts, a product of their own over the components. What a chart draws is a list of steps, a `Sheet` (`Drawing`), which the screen, a PNG, a PDF and an SVG are all made of. `Cartesian` is the engine of the charts with axes: `ChartParts` is what a chart says and `PlotGeometry` where everything is. The other charts are pointed at part by part: each is a `Marks` (`Common/PointedMarks.swift`), stood on the screen by `MarksChart` and `ChartHost`; those of rectangles are `TileParts` (`Tile`). `Common` has the legend, the tooltip, zooming and values on their way, `Export` the files |
| `Sources/PantrixTesting` | Helpers for an app's tests: the test theme, what stands in for the services, the tags |
| `Tests` | The library's tests. `Support/HostedView.swift` shows a view on a screen, finds things in it by their tag and presses them; `Support/Ink.swift` looks at what a view draws. `Screenshots` has the scenes and lays each over the picture that is kept |
| `Screenshots` | The pictures of every component, light and dark, a pixel a point |
| `Demo/PantrixDemo.xcodeproj` | The demo (`PantrixDemo`, `com.pantrixui.ios.demo`, links `pantrixui-ios://page/<key>`; started with `-page colors` it opens that page, and with `-demo_settings none` as on a device that has never had it), the app the tests run in (`PantrixTestHost`), the tests (`PantrixTests`, the folder `Tests`), and the stage (`PantrixStage`, started with `-scene chart`) that the UI tests press (`PantrixUITests`, the folder `UITests`). Its folders are synchronized: a new file needs no entry in the project |
| `Demo/PantrixDemo` | The demo's own code. `Navigation/DemoPage.swift` is the list of the pages, in the measure's order; a page is on the screen once `DemoPage.samples` names its file. `Samples/<Section>/<Name>Samples.swift` is a page: the comment over its `enum` is the summary and the features, each example is a `struct` with its description over it, and the app reads both and the code out of that file, which it carries as it is (`Reading`, `Catalog`). The API tab is read out of `Sources` the same way. The Turkish of the texts is in `tr.lproj/<Name>Samples.md`, of what the examples say in `tr.lproj/<file>.strings`: a text is written `String(localized: "Save")`, in English, and the demo reads it in the language chosen in it. `Earlier` has the pages from before, each to go when its components have their own |
| `Demo/Maestro` | The demo's flows: `flows/shell`, and one for each page in the folder of its section |
| `UITests` | What only a press from outside shows: fingers, a pointer, keys, and what VoiceOver says. `SpeedTests` measures the largest screens |
| `Tools` | A package of its own, so that swift-syntax never reaches an app: the Kotlin reader and the parity check (`Parity/`), the lint rules (`Lint/`; `AppRules.swift` has the ones an app keeps, run by `pantrix-lint` and held over the demo), the dump of the public API (`API/`), the public content, the demo's pages (`DemoCheck.swift`: a text without its Turkish, a page without its flow) and the builds (`Check/`), with their tests |
| `Parity` | `pin.json`, the commit that is followed; `api.json`, `tokens.json` and `words.json`, read out of it; `mapping.txt`, how Kotlin's names are written in Swift; `known-differences.txt` and `complete.txt` |
| `API` | The dumps of the public API, a file a module |
| `docs` | `SWIFTUI_LIBRARY.md`, the design; `OPEN_ITEMS.md`; `PANTRIX_FINDINGS.md`, what was found in the Compose Multiplatform library |

iOS 18 at the least, Swift 6's language mode. In the package nothing is on an actor by default: what draws and what
talks to iOS says `@MainActor`, and tokens, styles, words and dates are values any actor may hold. The demo and the tests
are on the main actor by default.

## Checks

- `./pantrix check`: everything a change has to pass, each module's coverage and size among it (`Measure`), a few minutes with every picture drawn. Its logs and reports are
  in `build/`, which git ignores: `parity.txt` lists what is still to be written.
- `./pantrix screenshots` draws every component and lays it over the picture kept in `Screenshots/`, and over the Compose
  Multiplatform library's of the pinned commit where its checkout stands beside this one; `--record` keeps the ones that changed. What sets them
  apart goes to `build/screenshots`. `TEST_RUNNER_PANTRIX_SCENES=Keycaps` before it draws only the scenes with that in their
  name.
- `swift test --package-path Tools` when the tools changed.
- `./pantrix api --update` when a change of the public API is meant, the new `API/` in the same change. It names the calls
  that would no longer compile.
- `./pantrix uitest --device "iPad mini (A20 Pro)"` when what a finger, a pointer, a key or VoiceOver does changed: it is
  not part of `check`. A test's session takes the keyboard off the device before each key, so what is walked with the
  arrows without a text field, a calendar, a chart or a tree, is tried by hand. A new component that takes a `tagKey` goes
  into `UntaggedControl`'s lists, which a test holds.
- `./pantrix maestro foundations`: the demo pressed by its flows, all of them or a folder or a file of
  `Demo/Maestro/flows`. It needs Maestro and is not part of `check`: run what the change reaches.
- `./pantrix speed`: what the largest screens cost the main thread, in a release build.
- `./pantrix measure`: the lines the tests run through and the size of each module.
- `./pantrix parity follow <commit>` moves the pin. It stops when its reader and the ABI dumps of the Kotlin library do not
  agree.
- The tests run on the iPhone 18 Pro Max simulator, which the owner uses too: leave it running, and take nothing of theirs
  off it.
- Say what was verified, on which device, and what was not.
