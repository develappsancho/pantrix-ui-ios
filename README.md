# Pantrix UI iOS

Türkçesi: [README.tr.md](./README.tr.md)

[![Version](https://img.shields.io/github/v/release/develappsancho/pantrix-ui-ios?label=version)](https://github.com/develappsancho/pantrix-ui-ios/releases/latest)
![iOS 18+](https://img.shields.io/badge/iOS-18%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)

Pantrix UI for iOS alone: a design system written in Swift and SwiftUI, with nothing under it but Apple's frameworks. The
components, their parameters, the tokens, the presets, the words and the automation tags are those of Pantrix UI's
Compose Multiplatform library; this one is written for iOS, as SwiftUI's own views are.

Which library to take depends on the project:

| Project | Library |
| :--- | :--- |
| Compose Multiplatform | Pantrix UI, `com.pantrixui:…` |
| Android alone, with Jetpack Compose | Pantrix UI Android, `com.pantrixui.android:…` |
| iOS alone, with SwiftUI | Pantrix UI iOS, this package |

It has 108 components: 88 in `PantrixComponents`, buttons, forms, text fields, containers and scaffolds, navigation, what
opens over a screen, dates and data, and 20 charts in `PantrixCharts`, a product of its own. Within 1.x an app that compiles
with one version compiles with every later one: [CONTRIBUTING.md](./CONTRIBUTING.md#compatibility) says what is promised.
[The changelog](./CHANGELOG.md) has what each version brought, and [the design](./docs/SWIFTUI_LIBRARY.md), in Turkish, why
the library is as it is.

## Getting started

An app takes the package straight from this repository, with Xcode 27.3 or newer:

```swift
dependencies: [
    .package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.1.0")
]
```

In Xcode: **File → Add Package Dependencies…**, with the same address.

## Modules

| Module | What it holds |
| :--- | :--- |
| `PantrixFoundation` | The theme, the presets and the tokens, accessibility, the adaptive window, languages, the platform's services |
| `PantrixComponents` | The components |
| `PantrixCharts` | The charts, for an app that draws any |
| `PantrixTesting` | Helpers for an app's tests |

The library runs on iOS 18 and newer, on the iPhone, the iPad and the folding iPhone.

## Guides

How one part of an app is done with the library, from the problem to the test:

| About | Guides |
| :--- | :--- |
| Tests and tools | [Testing a screen](./docs/guides/testing.md), [The accessibility tree](./docs/guides/accessibility-tree.md), [Previews](./docs/guides/previews.md), [Diagnostics](./docs/guides/diagnostics.md), [Lint](./docs/guides/lint.md), [Coding assistants](./docs/guides/ai.md) |
| The window | [Adaptive layouts](./docs/guides/adaptive.md), [Adaptive rules](./docs/guides/adaptive-rules.md), [Recipes for whole screens](./docs/guides/adaptive-usage.md), [Where a list ends](./docs/guides/scroll-padding.md), [The system's bars](./docs/guides/system-bars.md) |
| Text and language | [Typography](./docs/guides/typography.md), [Languages and words](./docs/guides/language.md), [The order of text](./docs/guides/text-order.md), [Dates and times](./docs/guides/date-time.md), [Numbers and amounts](./docs/guides/number-format.md) |
| Input and what opens | [Fields for numbers](./docs/guides/number-keyboard.md), [Putting the keyboard away](./docs/guides/keyboard-dismissal.md), [Keyboard shortcuts](./docs/guides/keyboard-shortcuts.md), [What opens over a screen](./docs/guides/modal.md) |
| The system's services | [The clipboard](./docs/guides/clipboard.md), [Files](./docs/guides/files.md), [Sharing](./docs/guides/sharing.md), [Exporting a chart](./docs/guides/chart-export.md), [Analytics](./docs/guides/analytics.md) |

## Coding assistants

The package writes itself for coding assistants, out of the sources of the version you take: an index, a page for each
component with examples that compile, the API, the guides, and a skill with the library's rules.
[The guide](./docs/guides/ai.md) says how an assistant is given them. The skill, into a project:

```bash
swift run --package-path .build/checkouts/pantrix-ui-ios/ai pantrix-documents skill .claude/skills
```

An MCP server, in [`ai/mcp`](./ai/mcp/README.md), answers an assistant's questions out of the same documents. For Claude
Code:

```bash
swift build -c release --package-path .build/checkouts/pantrix-ui-ios/ai/mcp
claude mcp add pantrix-ui-ios -- "$PWD/.build/checkouts/pantrix-ui-ios/ai/mcp/.build/release/pantrix-mcp"
```

## Building and checking

Xcode 27.3 or newer. One command runs everything a change has to pass:

```bash
./pantrix check
```

| What | Command |
| :--- | :--- |
| Everything: format, lint, public content, the documents, the builds, the tests, the public API, parity | `./pantrix check` |
| What needs no build: format, lint, public content, the documents | `./pantrix check --read-only` |
| The tests, or one suite of them | `./pantrix test`, `./pantrix test HostedViewTests` |
| Every component's picture against the one that is kept, and keeping the ones that changed | `./pantrix screenshots`, `./pantrix screenshots --record` |
| The library pressed from outside: fingers, a pointer, keys, and VoiceOver as it is heard | `./pantrix uitest --device "iPad mini (A20 Pro)"` |
| What the largest screens cost the main thread, built as an app ships | `./pantrix speed` |
| Writing the files the way swift-format does | `./pantrix format` |
| The public API, and its dumps anew for a change that is meant | `./pantrix api`, `./pantrix api --update` |
| The lines the tests run through and the size of each module | `./pantrix measure` |
| Parity with the Compose Multiplatform library | `./pantrix parity` |
| The guides and the files at the root: their two languages, their links, the library's names in them | `./pantrix docs` |
| The library for coding assistants, into `ai/generated` | `./pantrix ai` |
| A release: its version in the files, an empty app that takes the package from GitHub, its notes | `./pantrix release prepare 1.1.0`, `./pantrix release try 1.1.0`, `./pantrix release notes 1.1.0` |
| The tools' own tests, and those of the documents and the server for assistants | `swift test --package-path Tools`, `swift test --package-path ai`, `swift test --package-path ai/mcp` |

The tests run on an iPhone 18 Pro Max simulator; `--device "iPhone 17"` takes another.

## Rules for your own app

`pantrix-lint` reads an app's sources for three mistakes the compiler lets pass:

| Rule | What it finds | Weight |
| :--- | :--- | :--- |
| `UntaggedControl` | A control with no `tagKey`: neither a test nor the analytics tell it from another. A chart, a list's row or a card counts once it is given what a press does | Warning |
| `ImageWithoutDescription` | A `PantrixImage` that does not say what it shows: an `accessibilityLabel`, or `nil` where it is decoration | Warning |
| `FixedSide` | A side that does not turn with the language: `leftAnchor`, a text aligned `.left`, the symbol `chevron.left` | Error |

It is a package of its own in `Tools/`, so nothing of it reaches your app. Run it out of the checkout the Swift Package
Manager already has, `.build/checkouts/pantrix-ui-ios` for a package:

```bash
swift run -c release --package-path .build/checkouts/pantrix-ui-ios/Tools pantrix-lint Sources
```

`--strict` makes every finding an error, and `--help` lists the rest. A finding is let off on its line, with its reason:

```swift
label.textAlignment = .left  // lint:allow FixedSide: Code is written from the left in every language.
```

## Running the demo

Open `Demo/PantrixDemo.xcodeproj` and run the `PantrixDemo` scheme on a simulator. For a device, put your team into
`Demo/Config/Local.xcconfig`, which git ignores:

```
DEVELOPMENT_TEAM = <your team's identifier>
```

[`Samples/PantrixAnalytics`](./Samples/PantrixAnalytics) is a small app of its own, with its own project: it connects the
library's events to an analytics product, and tests each decision that takes.

## Versions

The library has numbers of its own. Each release says which release of the Compose Multiplatform library it follows the API
of.

| pantrix-ui-ios | Pantrix UI (Compose Multiplatform) |
| :--- | :--- |
| 1.1.0 | 1.1.0 |
| 1.0.2 | 1.0.0 |
| 1.0.1 | 1.0.0 |
| 1.0.0 | 1.0.0 |

## Contributing

[CONTRIBUTING.md](./CONTRIBUTING.md) says how a change comes in and what it carries, [SECURITY.md](./SECURITY.md) how a
vulnerability is reported, and [the code of conduct](./CODE_OF_CONDUCT.md) how we treat one another.

## Licence

[Apache License 2.0](./LICENSE).
