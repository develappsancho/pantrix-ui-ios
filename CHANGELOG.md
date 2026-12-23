# Changelog

Türkçesi: [CHANGELOG.tr.md](./CHANGELOG.tr.md)

What changed in Pantrix UI iOS, for someone who uses the library.

- **Format:** this file follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the versions follow
  [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
- **Versions:** the library has numbers of its own. Each release says which release of Pantrix UI's Compose Multiplatform
  library it follows the API of (`README.md`, "Versions").
- **What gets a line:** [CONTRIBUTING.md](./CONTRIBUTING.md#the-changelog) says which changes get one, and how it is
  written.

## [Unreleased]

### Added

- `PantrixTheme` gives everything inside it the brand's colours, type, shapes, shadows, spacing, motion, density, language
  and words, read with `@Environment(\.pantrixTheme)`. A `PantrixDesignPreset` holds a brand's look in one value, and
  `PantrixPreviewTheme` shows a screen in Xcode's previews.
- The tokens: `PantrixColors`, `PantrixPalette`, `PantrixTypography` in Plus Jakarta Sans, `PantrixShapes`, `PantrixShadows`,
  `PantrixSpacing`, `PantrixElevation`, `PantrixIconSizes`, `PantrixMotion` and `PantrixDensity`.
- `PantrixStrings` has the library's words in English, Turkish and Arabic, and writes numbers, dates, times, file sizes and
  lists as each language does. `PantrixLocale` folds, searches and orders texts by a language's own letters.
- `PantrixDate`, `PantrixTime`, `PantrixTimePoint` and `PantrixTimeRange` count days and moments, and `PantrixClock` gives a
  screen its now.
- `PantrixWindow` says how wide, how tall and how folded a window is; `PantrixWindowReader`, `PantrixFoldsReader`,
  `PantrixVerticalBarReader` and `keepClearOfFolds()` lay a screen out by it, the folding iPhone included.
- `PantrixVector` is an icon as a shape, and has 47 of them: `PantrixIcon(.check)`.
- The first components: `PantrixButton`, `PantrixIconButton`, `PantrixButtonGroup`, `PantrixLink`, `PantrixCheckbox`,
  `PantrixTriStateCheckbox`, `PantrixRadioButton`, `PantrixRadioGroup`, `PantrixSwitchButton`, `PantrixSegmentButton`,
  `PantrixChip`, `PantrixChoiceChip`, `PantrixBadge`, `PantrixBadgedBox`, `PantrixAvatar`, `PantrixIcon`, `PantrixImage`,
  `PantrixText`, `PantrixAutoText`, `PantrixDivider`, `PantrixVerticalDivider`, `PantrixKeycaps`, `PantrixSpinner`,
  `PantrixProgressCircle`, `PantrixSkeleton`, `PantrixSkeletonText`, `PantrixFileDrop`, `PantrixFileItem` and
  `PantrixSurface`.
- The text fields: `PantrixTextField`, `PantrixSecureTextField`, `PantrixTextArea` and `PantrixAutoResizeTextField`, and the
  four of them as a filled box, `PantrixFilledTextField`, `PantrixFilledSecureTextField`, `PantrixFilledTextArea` and
  `PantrixFilledAutoResizeTextField`. A `PantrixInputTransformation` says what is typed into one and a
  `PantrixOutputTransformation` how it is shown, and `pantrixTextFieldColors(_:)` colours every field of a screen.
- `PantrixFormState` holds a form's fields and what is wrong with them. A control takes a field in place of its value, a
  `PantrixButton` given the form shows the first error and goes to it, and `PantrixRule` has the rules most forms ask for.
- `minTouchTarget(_:)`, `focusRing(_:shape:color:width:inset:)`, `PantrixPressIndication`, `PantrixModalLayer`,
  `onShortcut(_:title:enabled:onTrigger:)` and `numberKeyboard(decimal:withReturnKey:)` give an app's own controls what the
  components have.
- `PantrixClipboard`, `PantrixHaptics`, `PantrixShareSheet`, `PantrixFilePicker` and `PantrixFileSaver` stand for the
  system's services, and an app or a test can put its own in their place.
- `PantrixAnalytics` hears what a person does with the components, `PantrixTestScope` and `pantrixTestTag(_:)` name them for
  UI tests, and `PantrixDiagnostics` reports low contrast, small touch targets, missing names and doubled tags on the running
  screen.
- `PantrixTesting` has `PantrixTestTheme`, which is the same on every run, and what a test puts in place of the clipboard,
  the clock, the files, the haptics and the analytics.
