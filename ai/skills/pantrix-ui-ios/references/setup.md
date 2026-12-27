# Setting up an app

How an iOS app takes Pantrix UI iOS in: the package and its products, the theme at the app's root, the status bar, the
app's own typeface, what `Info.plist` holds, and the rules an app's sources are read for.

Contents: The smallest app · The package · Which product · The theme at the root · The status bar · The app's typeface ·
Info.plist and languages · pantrix-lint · Mistakes

## The smallest app

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

@main
struct OrdersApp: App {
    var body: some Scene {
        WindowGroup {
            PantrixTheme { StartScreen() }
        }
    }
}

struct StartScreen: View {
    @State private var isSaved = false

    var body: some View {
        // The scaffold paints the theme's background to the edges of the window. A theme paints nothing.
        PantrixScaffold {
            PantrixButton(isSaved ? String(localized: "Saved") : String(localized: "Save"), tagKey: "save") {
                isSaved = true
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
```

## The package

The app runs on iOS 18 or newer. The library is built from source with the app, which takes Xcode 27.3 or newer.

- **In Xcode:** File → Add Package Dependencies…, with `https://github.com/develappsancho/pantrix-ui-ios`, and the
  products below added to the app's target, `PantrixTesting` to its test target alone.
- **In a `Package.swift`,** for an app whose screens are in packages of their own:

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Orders",
    defaultLocalization: "en",
    platforms: [.iOS(.v18)],
    products: [.library(name: "Orders", targets: ["Orders"])],
    dependencies: [
        .package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.0.2")
    ],
    targets: [
        .target(
            name: "Orders",
            dependencies: [
                .product(name: "PantrixFoundation", package: "pantrix-ui-ios"),
                .product(name: "PantrixComponents", package: "pantrix-ui-ios")
            ]
        ),
        .testTarget(
            name: "OrdersTests",
            dependencies: ["Orders", .product(name: "PantrixTesting", package: "pantrix-ui-ios")]
        )
    ]
)
```

`1.0.0` is the first release. Until it is out, an app takes a checkout, `.package(path: "../pantrix-ui-ios")`, or
`.package(url: …, branch: "main")`.

## Which product

| Product | Holds | Who links and imports it |
| :--- | :--- | :--- |
| `PantrixFoundation` | `PantrixTheme`, the tokens, the window, languages, dates, icons, the platform's services | Every target that draws a screen |
| `PantrixComponents` | The components: `PantrixButton`, `PantrixScaffold`, `.pantrixDialog`… | Every target that draws a screen |
| `PantrixCharts` | The charts | A target that draws charts, and no other |
| `PantrixTesting` | The test theme, what stands in for the services, the tags | Test targets alone ([testing.md](testing.md)) |

`PantrixComponents` does not hand `PantrixFoundation` on: a file that names `PantrixTheme`, `\.pantrixTheme`, a
`PantrixVector` or a style's value imports both. The library depends on no other package.

## The theme at the root

Everything Pantrix draws stands inside a `PantrixTheme`. It goes round the content of the `WindowGroup`, once: each
window of the app then has a theme of its own, which reads that window.

- **With no parameter** it is Pantrix's own look, light or dark as the device is, in the app's language.
- **A brand's look** is a preset, `PantrixTheme(preset: Harbor())` ([theming.md](theming.md)).
- **Read by itself:** the window and its folds, light and dark, Reduce Motion, Increase Contrast, the language and the
  reading direction. The services (haptics, files, sharing) are the device's. Nothing is set up for them.
- **A choice of the person's** is kept by the app and given to the theme:

```swift
import PantrixFoundation
import SwiftUI

/// The app's own theme, once round everything a window shows.
struct AppTheme<Content: View>: View {
    @AppStorage("appearance") private var appearance = Appearance.system
    @ViewBuilder let content: Content

    var body: some View {
        PantrixTheme(preset: Harbor(), darkTheme: appearance.isDark) { content }
    }
}

enum Appearance: String, CaseIterable {
    case system, light, dark

    /// Nil leaves it to the device.
    var isDark: Bool? {
        switch self {
        case .system: nil
        case .light: false
        case .dark: true
        }
    }
}
```

A `.sheet` or a `fullScreenCover` of SwiftUI's takes the theme along. A `UIHostingController` that UIKit code makes
starts anew: its root view gets the app's theme too.

## The status bar

The status bar's text, the keyboard and the system's own sheets follow the appearance of the window. The outermost
`PantrixTheme` sets it from `darkTheme`, or from the `colors` it is given:

| The outermost theme | What the system draws |
| :--- | :--- |
| No `darkTheme` | As the device is, and so is the theme |
| `darkTheme: true` or `false`, or `colors:` | The same as the theme |
| A preset that is always dark, and no `darkTheme` | As the device is: dark text on the app's dark ground. Give `darkTheme: true` too |
| `followSystemBars: false` | What the app says with `.preferredColorScheme`, written round the theme |

Nothing is written for the safe area: the fills of `PantrixTopBar`, `PantrixNavigationBar`, `PantrixNavigationRail`,
`PantrixSidebar` and `PantrixScaffold` run behind the status bar and the home indicator, and what they hold stays
clear of them ([layout.md](layout.md)).

## The app's typeface

Pantrix's typeface, Plus Jakarta Sans, comes with `PantrixFoundation`. An app's own is named by its files:

```swift
import PantrixFoundation
import SwiftUI

extension PantrixTypeface {
    /// The brand's typeface, from files in the app's target.
    nonisolated static let brand = PantrixTypeface(fonts: [
        PantrixFont(resource: file("Brand-Medium"), weight: .medium),
        PantrixFont(resource: file("Brand-SemiBold"), weight: .semibold),
        PantrixFont(resource: file("Brand-Bold"), weight: .bold)
    ])

    nonisolated private static func file(_ name: String) -> URL {
        guard let file = Bundle.main.url(forResource: name, withExtension: "ttf") else {
            preconditionFailure("\(name).ttf is not in the app")
        }
        return file
    }
}
```

`PantrixTheme(typography: PantrixTypography(typeface: .brand))` draws in it; in a preset it is what `typography()`
gives.

- **No `UIAppFonts`** in `Info.plist` and no call at launch: a file is registered where a text is first drawn in it.
- **Weights.** The type scale is set in medium, semibold and bold. A weight the typeface does not have is drawn in the
  nearest one it has. A variable font is one file, given once for each weight.
- **In a package** the files are in `Bundle.module`, not in `Bundle.main`.
- **A letter the fonts lack** is drawn in the system's font: a Latin typeface needs no Arabic one beside it.
- **Code** is set in the system's monospaced font unless `codeTypeface` is given.

## Info.plist and languages

The library asks for no key: not for its fonts or the app's, not for the file picker and the photos, for saving,
sharing, haptics or the clipboard. Reading what another app copied makes iOS itself ask the person. What an app sets for
its own sake:

| Key | Why it matters to a layout |
| :--- | :--- |
| `UILaunchScreen` | Xcode's template has it. Without one iOS draws the app in a smaller window with black bars |
| `UISupportedInterfaceOrientations~ipad` with all four, and no `UIRequiresFullScreen` | The iPad app can stand in a window of any size |
| `UIApplicationSupportsMultipleScenes` in `UIApplicationSceneManifest` | The app may have more than one window |

**Languages.** A theme speaks the app's language, one of those its project lists. Pantrix has its own words in English,
Turkish and Arabic, and speaks English elsewhere until it is given `strings` ([platform.md](platform.md)). An app whose
project lists English alone speaks English on a Turkish phone, and so does Pantrix in it.

## pantrix-lint

A command in the package's `Tools` folder reads an app's sources for three of the rules of [SKILL.md](../SKILL.md). It
runs on a Mac, and nothing of it reaches the app.

| Rule | What it finds | Weight |
| :--- | :--- | :--- |
| `UntaggedControl` | A control with neither a `tagKey` nor a form's `field`. A card, a chip, a list's row, a tag and a chart count once they are given what a press does | Warning |
| `ImageWithoutDescription` | A `PantrixImage` with no `accessibilityLabel`, not even `nil`, and an icon or an image whose label is blank | Warning |
| `FixedSide` | `leftAnchor`, `rightAnchor`, a UIKit text aligned `.left`, a symbol such as `chevron.left` | Error |

For a package it is run out of the checkout the Swift Package Manager has. For an Xcode project the first line puts
the checkouts into the project's folder, which git then ignores:

```bash
swift run -c release --package-path .build/checkouts/pantrix-ui-ios/Tools pantrix-lint Sources

xcodebuild -resolvePackageDependencies -project Orders.xcodeproj -clonedSourcePackagesDirPath SourcePackages
swift run -c release --package-path SourcePackages/checkouts/pantrix-ui-ios/Tools pantrix-lint Orders
```

- **Options:** `--strict` makes every finding an error, `--without <rule>` leaves a rule out, `--exclude <pattern>` leaves
  paths out, and `--control <name>` holds a control of the app's own to a `tagKey` as well.
- **It ends** with 1 where there is an error, with 2 where it was called wrongly, and with 0 otherwise: warnings alone
  do not stop a build. Folders whose name ends in `Tests` and code in a `#Preview` are not read.
- **A finding is let off** on its line, or on the line above it, with the reason:
  `// lint:allow FixedSide: Code is written from the left in every language.`

## Mistakes

- **No theme around.** Outside a `PantrixTheme` a component is drawn in Pantrix's light theme, in English, and knows no
  window: `\.pantrixWindow` has no size and is `compact`.
- **The theme on a screen instead of the root.** What stands outside it, the frame and the other screens, is not in it.
- **A window in the theme.** `PantrixTheme(window:)` is for previews and tests: on the outermost theme it fixes the size.
- **`PantrixTesting` in the app's target.** It belongs to test targets.
