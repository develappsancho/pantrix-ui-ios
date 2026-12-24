# Pantrix UI iOS

Türkçesi: [README.tr.md](./README.tr.md)

Pantrix UI for iOS alone: a design system written in Swift and SwiftUI, with nothing under it but Apple's frameworks. The
components, their parameters, the tokens, the presets, the words and the automation tags are those of Pantrix UI's
Compose Multiplatform library; this one is written for iOS, as SwiftUI's own views are.

Which library to take depends on the project:

| Project | Library |
| :--- | :--- |
| Compose Multiplatform | Pantrix UI, `com.pantrixui:…` |
| Android alone, with Jetpack Compose | Pantrix UI Android, `com.pantrixui.android:…` |
| iOS alone, with SwiftUI | Pantrix UI iOS, this package |

**Status:** being written, and not released yet. `PantrixFoundation` and `PantrixTesting` are written: the theme, the
tokens, the words, the adaptive window and the services. 88 of the 108 components are too: buttons, choices, forms, chips,
badges, avatars, texts, progress, files, the text fields, the containers and scaffolds, the navigation, what opens over a
screen, the dates and times, and the data: lists, trees, tables, code and graphs. The charts come last, as a product of their
own.
[The design](./docs/SWIFTUI_LIBRARY.md), in Turkish, has the whole plan.

## Getting started

Once the first release, 1.0.0, is out, an app takes the package straight from this repository:

```swift
dependencies: [
    .package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.0.0")
]
```

In Xcode: **File → Add Package Dependencies…**, with the same address.

## Modules

| Module | What it holds |
| :--- | :--- |
| `PantrixFoundation` | The theme, the presets and the tokens, accessibility, the adaptive window, languages, the platform's services |
| `PantrixComponents` | The components |
| `PantrixTesting` | Helpers for an app's tests |

The library runs on iOS 18 and newer, on the iPhone, the iPad and the folding iPhone.

## Building and checking

Xcode 27.3 or newer. One command runs everything a change has to pass:

```bash
./pantrix check
```

| What | Command |
| :--- | :--- |
| Everything: format, lint, public content, the builds, the tests, the public API, parity | `./pantrix check` |
| What needs no build: format, lint, public content | `./pantrix check --read-only` |
| The tests, or one suite of them | `./pantrix test`, `./pantrix test HostedViewTests` |
| Every component's picture against the one that is kept, and keeping the ones that changed | `./pantrix screenshots`, `./pantrix screenshots --record` |
| Writing the files the way swift-format does | `./pantrix format` |
| The public API, and its dumps anew for a change that is meant | `./pantrix api`, `./pantrix api --update` |
| The lines the tests run through and the size of each module | `./pantrix measure` |
| Parity with the Compose Multiplatform library | `./pantrix parity` |
| The tools' own tests | `swift test --package-path Tools` |

The tests run on an iPhone 18 Pro Max simulator; `--device "iPhone 17"` takes another.

## Running the demo

Open `Demo/PantrixDemo.xcodeproj` and run the `PantrixDemo` scheme on a simulator. For a device, put your team into
`Demo/Config/Local.xcconfig`, which git ignores:

```
DEVELOPMENT_TEAM = <your team's identifier>
```

## Versions

The library has numbers of its own. Each release says which release of the Compose Multiplatform library it follows the API
of.

| pantrix-ui-ios | Pantrix UI (Compose Multiplatform) |
| :--- | :--- |
| 1.0.0 (being written) | 1.0.0 (`Parity/pin.json` has the commit that is followed today) |

## Contributing

[CONTRIBUTING.md](./CONTRIBUTING.md) says how a change comes in and what it carries, [SECURITY.md](./SECURITY.md) how a
vulnerability is reported, and [the code of conduct](./CODE_OF_CONDUCT.md) how we treat one another.

## Licence

[Apache License 2.0](./LICENSE).
