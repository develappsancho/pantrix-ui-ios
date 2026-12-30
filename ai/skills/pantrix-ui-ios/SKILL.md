---
name: pantrix-ui-ios
description: Builds iOS screens in SwiftUI with Pantrix UI iOS, a design system on Apple's frameworks alone. Finds the component a screen needs, its parameters and examples that compile, and keeps to the library's rules for the theme, automation tags, images, layout direction, windows and tests. Covers setting up an app, theming and a brand's preset, layouts that follow the window on iPhone, iPad and the folding iPhone, forms, overlays, charts, languages and the system's services, accessibility, and tests. Use when writing, reviewing or testing Swift code that imports PantrixFoundation, PantrixComponents, PantrixCharts or PantrixTesting, or uses PantrixTheme or a Pantrix… view in an iOS app.
---

# Pantrix UI iOS

Pantrix UI iOS is a design system for iOS apps in SwiftUI, for iOS 18 and newer: its components, their names, its tokens
and its automation tags are those of Pantrix UI's Compose Multiplatform library, written for iOS on Apple's frameworks
alone.

An app takes the package `https://github.com/develappsancho/pantrix-ui-ios` and imports what it uses: `PantrixFoundation`
(the theme, the window, the services), `PantrixComponents`, and `PantrixCharts` where it draws charts. Its tests import
`PantrixTesting`.

## Where to look things up

Every name, parameter and example of the library is in its documents; nothing about it needs to be guessed.

- **By the MCP server,** where the assistant has `pantrix-ui-ios` among its servers: `search_components` finds a component
  by what it is for, `get_component` gives its page, `get_component_metadata` its parameters in their order, `get_api` any
  declaration, and `get_documentation_page` a guide or a reference.
- **As documents.** The package writes them out of its own sources, for the version the app has:

  ```bash
  swift run --package-path <checkout>/ai pantrix-documents write <folder>
  ```

  `llms.txt` is their index, `pages/<key>.md` a component with its examples and its API, `api/<module>.md` a module's
  whole API, `guides/<key>.md` how a part of an app is done, and `llms-full.txt` all of them in one file.
- **In the checkout.** For a package it is `.build/checkouts/pantrix-ui-ios`; for an app it is under
  `SourcePackages/checkouts/` in Xcode's derived data. `Sources/` has each component in a folder of its own, with its
  documentation, and `Demo/PantrixDemo/Samples/` has examples of every one.
- **In this skill.** `references/components.md` lists every component with its module, what it is for, the words it is
  also known by, and what its automation tags start with. The references below say how the parts fit.

## Core rules

1. **Pantrix's views.** Write `PantrixButton`, `PantrixText`, `PantrixTextField`…, not SwiftUI's `Button`, `Text`,
   `TextField`, where Pantrix has one, and put the whole app in one `PantrixTheme`. SwiftUI's own layout (`VStack`,
   `Grid`, `ScrollView`) and navigation (`NavigationStack`) stay as they are.
2. **Text through Pantrix.** Text is drawn by `PantrixText` and typed into Pantrix's fields. SwiftUI's `Text`,
   `TextField`, `SecureField` and `TextEditor` miss the theme's type, its colours and what VoiceOver is told.
3. **Values from the theme.** Read it with `@Environment(\.pantrixTheme) private var theme`: colours from `theme.colors`,
   type from `theme.typography`, gaps from `theme.spacing`, icon sizes from `theme.iconSizes`, corners from `theme.shapes`.
   No `Color(red:green:blue:)`, no `.font(.system(size:))` and no bare number of points in a screen. A component's own
   look changes through its `style` and `colors`.
4. **Every control a `tagKey`.** A button, a field, a switch or a select gets one, the same in every language:
   `tagKey: "save"` makes a button `Button_save`, and inside `PantrixTestScope("Checkout")` it is `Checkout.Button_save`.
   A field that belongs to a form takes the form field's name instead. A tag is never built from visible text.
5. **An image says what it shows** in its `accessibilityLabel`, or is given `nil` where it is decoration; a label is never
   empty. An icon button's `accessibilityLabel` names its action.
6. **Leading and trailing, not left and right.** `.leading`, `.trailing` and `HStack`, never `leftAnchor` or
   `NSTextAlignment.left`, so that a screen turns round in a language read from right to left.
7. **Parameters from the documents.** Look a component's parameters up before calling it, and give them in the order they
   are declared: Swift takes no other. Never call one with a parameter the documents do not list.
8. **Words from the app's String Catalog.** What an app shows is `String(localized: "Save")`. Pantrix's components say
   their own words ("Close", "Loading") in the theme's language by themselves.
9. **Windows, not devices.** A layout reads the window it is drawn in, `@Environment(\.pantrixWindow) private var window`,
   not `UIDevice` or the screen's size: an iPad's half in Split View and the folding iPhone's two screens are windows of
   their own sizes. `PantrixListDetailScaffold`, `PantrixSupportingPaneScaffold` and `PantrixTwoPane` arrange their panes
   by the window and its folds.
10. **A binding for a value and its change.** A component takes `selected: $country` or `visible: $isOpen`, and the screen
    holds the state. An overlay stays in the view and is shown by its binding.
11. **Tests on Pantrix's helpers.** A test draws the screen in `PantrixTestTheme`, which is the same on every machine, and
    finds a component by its tag, in a unit test and in a UI test alike.

## SwiftUI's names, Pantrix's components

| SwiftUI | Pantrix |
| :--- | :--- |
| `.tint`, `Color.accentColor`, `.primary`, `.secondary` | `theme.colors.primary.color`, `theme.colors.textPrimary`, `theme.colors.textSecondary` |
| `TabView` at the root, `NavigationSplitView` as an app's frame | `PantrixScaffold` with its `navigation`: a `PantrixNavigationBar`, a `PantrixNavigationRail` or a `PantrixSidebar` by the window's width |
| A screen with a title, scrolled content and buttons at its foot | `PantrixPageScaffold`; `PantrixLazyPageScaffold` where its rows are many |
| `.navigationTitle`, `.toolbar` | `PantrixPageScaffold`'s title and `actions`, or a `PantrixTopBar` |
| A row of buttons over a pane, with a "…" menu for what does not fit | `PantrixToolbar` with `PantrixToolbarItem`s, which fold into its menu by `priority` |
| `NavigationSplitView` for a list and its detail | `PantrixListDetailScaffold` |
| `.inspector` | `PantrixSupportingPaneScaffold` |
| `Button` with `.borderedProminent`, `.bordered`, `.borderless` | `PantrixButton` with `variant: .solid`, `.soft` or `.outline`, `.text`; one that deletes is `.destructive` |
| `Button` with only an `Image` | `PantrixIconButton` |
| `Link` | `PantrixLink` |
| `Text`, `Label`, `Image(systemName:)`, `Image` | `PantrixText`, `PantrixIcon` beside a `PantrixText`, `PantrixIcon`, `PantrixImage` |
| `TextField`, `SecureField`, `TextEditor` | `PantrixTextField` or `PantrixFilledTextField`, `PantrixSecureTextField`, `PantrixTextArea` |
| `TextEditor` in a monospaced font that holds code | `PantrixCodeEditor` |
| `Toggle`, a tick beside a text | `PantrixSwitchButton`, `PantrixCheckbox` |
| `Picker` with `.segmented`, `.menu`, `.inline` | `PantrixSegmentButton`, `PantrixSelect`, `PantrixRadioGroup` |
| `DatePicker`, `MultiDatePicker` | `PantrixDatePicker`, `PantrixTimePicker`; in a form `PantrixDateTextField`, `PantrixTimeTextField` |
| `Form`, `Section` | A `PantrixFormState` with its fields, in `PantrixCard`s ([references/forms.md](references/forms.md)) |
| `List`'s rows | `PantrixListItem` in a `PantrixLazyPageScaffold` or a `LazyVStack`; a setting that is a row with a `Toggle` is one with `checked` |
| `List`'s `Section`s over a table's rows | `rowGroup` of `PantrixDataTable` |
| `Table` | `PantrixDataTable` |
| `OutlineGroup`, `DisclosureGroup` | `PantrixTreeView` or `PantrixLazyTreeView`, `PantrixAccordion` |
| `GroupBox` | `PantrixCard` |
| `.alert`, `.confirmationDialog` | `.pantrixDialog` |
| `.sheet`, `.presentationDetents` | `.pantrixSheet` with `halfOpen` |
| `.fullScreenCover` with content of the app's own | `.pantrixModal`, or `.pantrixSheet` with `fullScreen` |
| `Menu`, `.contextMenu` | `PantrixMenu` with `PantrixMenuItem`s |
| `.popover`, `.help` | `PantrixPopover`, `PantrixTooltip` |
| `ContentUnavailableView` | `PantrixEmptyState` |
| `ProgressView`, `Gauge` | `PantrixSpinner`, `PantrixProgressCircle` for a known amount; as a chart `PantrixGauge` |
| `.redacted(reason: .placeholder)` | `PantrixSkeleton`, `PantrixSkeletonText` |
| `TabView` with `.page` | `PantrixCarousel` |
| `.badge` | `PantrixBadge`, `PantrixBadgedBox`; in a bar the item's own badge |
| `Divider` | `PantrixHorizontalDivider`, `PantrixVerticalDivider` |
| `Chart` with its marks | `PantrixLineChart`, `PantrixBarChart`, `PantrixPieChart`… ([references/charts.md](references/charts.md)) |
| A toast drawn by hand | `PantrixSnackbarState`'s `show` |
| `.keyboardShortcut` | `.onShortcut`, which a list of the app's shortcuts names |
| `.fileImporter`, `.fileExporter`, `ShareLink`, `UIPasteboard` | the environment's `pantrixFilePicker`, `pantrixFileSaver`, `pantrixShareSheet`, `pantrixClipboard` |

Pantrix has no slider, no linear progress bar, no map and no colour picker. A search field is a `PantrixTextField` with a
search icon. The rest a screen draws with SwiftUI, with the theme's values and what
[references/accessibility.md](references/accessibility.md) asks of a control of the app's own.

## Building a screen

1. **Choose the components:** by what each part of the screen is for in `references/components.md`, or by SwiftUI's name in
   the table above.
2. **Read each one** before calling it: its page has its parameters, its features and examples of the same use.
3. **Write the screen** as a `View` inside the app's `PantrixTheme`: values from the theme, a `tagKey` on every control,
   the words by `String(localized:)`.
4. **Hold the state in the screen.** What is selected, what is open, which overlay is `visible`: the components change the
   binding and the screen keeps it.
5. **Lay it out by the window,** and a component by its own room: inside the app's frame a screen is a
   `PantrixPageScaffold`, and outside it, signing in, a `PantrixShowcaseScaffold`
   ([references/layout.md](references/layout.md)).
6. **Build it.** The compiler knows every name and every parameter: a call it does not take is not in the library.
7. **Test it** with `PantrixTesting` ([references/testing.md](references/testing.md)).

## Reviewing code

- Read it against the core rules in order. Three of them the package's own `pantrix-lint` finds in an app: `UntaggedControl`,
  `ImageWithoutDescription` and `FixedSide` ([references/setup.md](references/setup.md)).
- An overlay stands in the view and is shown by its binding, not by an `if` around it; a component in a form is bound by its
  `field` and takes no `tagKey`; a number or a colour written in a screen is a theme's value or a style's.
- A name the documents do not have is a mistake, whatever an older version had: the documents are written from the sources
  of the version the app takes.

## References

| Reference | Read it for |
| :--- | :--- |
| `references/components.md` | Every component by its group: its module, what it is for, its other names, its tags |
| [setup.md](references/setup.md) | The package, the theme at the app's root, the status bar, fonts, the lint of an app |
| [theming.md](references/theming.md) | Reading the theme, colours and type, a brand's preset, light and dark, component styles, a part in another theme |
| [layout.md](references/layout.md) | The app's frame and its bars, a screen's page, navigation by width, windows, panes, folds |
| [forms.md](references/forms.md) | A form's state, fields and rules, submitting, text fields, choices, dates and times |
| [overlays.md](references/overlays.md) | Which overlay a task takes, what they share, snackbars |
| [charts.md](references/charts.md) | Which chart a set of data takes, series from the app's rows, what every chart shares |
| [platform.md](references/platform.md) | Language and direction, numbers and dates, haptics, clipboard, files, sharing, shortcuts, analytics, diagnostics |
| [accessibility.md](references/accessibility.md) | What the components do by themselves, what a screen owes, a control of the app's own |
| [testing.md](references/testing.md) | Automation tags, a test in an app host, the test theme and its stand-ins, XCUITest and Maestro |
