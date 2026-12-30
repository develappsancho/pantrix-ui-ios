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

## [1.1.0] - 2026-12-30

This release follows Pantrix UI 1.1.0. An app on 1.0.2 compiles with it as it is, but for a `switch` over `PantrixHapticType`
with no `default`, which has a new value to name.

### Added

- `PantrixListItem` takes `checked`: a row that is a switch or a checkbox as a whole (`PantrixListItemControl`), turned by a
  press anywhere on it, one control to VoiceOver and in line with the rows that lead on. `controlPosition` puts the control at
  the row's end or at its start.
- `PantrixListItem` takes `supportingLeading`: a tag, a small icon or a dot before its supporting text, in the middle of the
  text's first line. Where the two have no room the text is cut.
- `PantrixDataTable` takes `rowGroup`, the `PantrixDataTableGroup` a row is in: a heading with the group's name and its count
  stands over each run of its rows, across the columns, in the table and in the list a narrow one becomes. `groupHeader` draws
  what the heading holds in place of the two, and `groupMinHeight` of `PantrixDataTableStyle` makes it lower or taller than a
  row.
- `PantrixSankeyChart` takes `labels`: what each node counts for, after its name, as the `format` of its
  `PantrixChartDataLabels` writes it, such as a share of the whole. Where the two have no room the name is cut short and the
  value kept.
- `color` of a `PantrixSankeyLink`, a flow's own colour, for its band and its row in a tooltip, in place of that of the node
  it leaves.
- `fraction` of a `PantrixStatusBlock` fills a block of a `PantrixStatusTracker` in part, and the tracker's `highlighted` draws
  a line under a range of its blocks.
- `stackGap` of `PantrixChartStyle` parts the parts of a stack of bars.
- `besideFrom` of `PantrixListDetailScaffoldStyle` is the width class the list and the detail stand side by side from:
  `.medium` for a tablet held upright.
- `headerDivider` of `PantrixSidebarStyle` leaves out the line under a `PantrixSidebar`'s header.
- `EnvironmentValues.pantrixBarUpright` tells what is given to a `PantrixTopBar` as its navigation icon and its actions that it
  stands in the system's vertical bar, the iPhone Duo's narrow column, where a button's words are cut.
- `PantrixShareSheet` hands files over, a picture among them, with a text beside them (`share(files:text:title:)`), and
  `takesFiles` says whether a sheet does. A sheet of an app's own takes none until it says so. `PantrixTestShareSheet` keeps
  them in `sharedFiles`.
- `PantrixShortcut(character: "?")` is a shortcut by the character that is typed, whichever key has it: `PantrixKeycaps` draws
  it on a cap, and `onShortcut` runs it where nothing takes the key: a field writes it, and a view's own `onKeyPress` that
  handles it has it alone.
- `keyPress` of `PantrixHapticType`, for a key of a keyboard the app draws. An app's own `switch` over the type with no
  `default` has to name it.
- `spaceKey` of `PantrixStrings`, what the space bar is called on a keycap, and the `strings` of a shortcut's `keys` and
  `written` for it: a Turkish page says "Boşluk".

### Changed

- A `PantrixCheckbox`, a `PantrixRadioButton` and a `PantrixSwitchButton` that are `readOnly` keep no room for a finger: one in
  a card that is pressed itself stands where the card puts it. One that is disabled keeps its room.
- `pantrix-lint`'s `UntaggedControl` reports a `PantrixListItem` that is given `checked` and no `tagKey`.

### Fixed

- A `scrollable` row of `PantrixTabs` that gets narrower, in a window made smaller or on a device that is folded or turned,
  keeps its selected tab in sight. It was left past the row's edge.
- A `PantrixDataTable` column with `fitsContent` has room for its header whether the rows are in its order or not, for its
  subtitle, and for its place in an order of several columns. A header was cut short where its `sortedHeaderTextStyle` is the
  narrower, or where a number came beside its arrow.
- The phrases of `timeWords` count in the `digits` of their pack. An Arabic pack given the digits 0 to 9 wrote "15 days ago"
  with Arabic's own.
- In the iPhone Duo's column the line around a `PantrixTopBar`'s buttons is behind them. It crossed the badge on a button's
  corner.
- The body of a `pantrixDialog`, a `pantrixSheet` and a `PantrixPopover` shows the whole focus ring of its first control and its
  last. The scroll cut the ring at its edge.
- A `PantrixCarousel` that starts on another slide than its first, in a place narrower than the window, stands on that slide and
  is as tall as it. It could come to rest between two.
- `PantrixFormState.reset()` takes away what is typed in a date or a time field and makes no value. Half a date stayed in the
  field and kept the form from being sent.
- A date or a time field and a text area that are disabled keep no form from being sent with half a date or a text past
  `maxLength`, which nobody can put right there.
- A view that reads `PantrixFormState.isValid` is drawn again as half a date is typed or put right, and as a text area's limit
  comes or goes: a button that waits for a right form stayed as it was.
- The error under a date or a time field of a form is that of what is typed now. From half a date to a day the field does not
  take it went on saying the first.
- VoiceOver is told a text field's name, its prefix and suffix and its error with the language's own mark between them. Arabic
  was given a Latin comma.

## [1.0.2] - 2026-12-27

### Added

- `PantrixNavigationRailStyle` has `indicatorHoldsLabel`, with which the pill goes round the icon and the label of the
  destination that is shown, and `indicatorShape` for the pill's shape.
- `PantrixFilledTextFieldStyle` has `textWeight` and `placeholderWeight` for the weights of the typed text and of the
  placeholder, and `keepsLabelRaised`, with which the label stays small over an empty field and the placeholder stands under
  it. `PantrixFilledTextFieldColors` has `outline`, for an outline at rest.
- `PantrixSheetStyle` has `horizontalPadding`, how far the title and the cross stand from the sheet's sides, and
  `closeButtonShape`, with which a side sheet's cross stands in an outlined button. `PantrixSheetColors` has `closeContainer`
  and `closeBorder` for that button.

### Fixed

- A `NavigationStack` that comes into a `PantrixScaffold` later, as another destination is chosen, ends above the bar whatever
  its pages are. One with pages of the app's own went on behind it. A stack that is drawn over the scaffold keeps none of the
  bar's room.
- A page of a `NavigationStack` inside a `PantrixWindowFrame` is told the frame's folds and its vertical bar where they are:
  `PantrixFoldsReader`, `PantrixVerticalBarReader` and `keepClearOfFolds()` took them to be measured from the corner of the
  app's window. It shows in previews, and in an app's own window it was right.
- A table, a code block or a graph that is thrown with a finger stops for good when its page is left on the way. What moved it
  stayed in memory and ran at every frame of the screen until the app was closed.
- `pantrixFileSaver` copies a file on the disk without reading it into memory, and away from the main thread. A file of
  hundreds of megabytes took as much memory and held the screen still for a moment.

## [1.0.1] - 2026-12-26

### Fixed

- `PantrixListDetailScaffold` shows the list beside the detail on a folding iPhone opened flat too, wherever both have their
  least widths. A rail and the clock's column left it a little less than the room it takes two panes from, and it showed one.

## [1.0.0] - 2026-12-25

1.0.0 is the first version of Pantrix UI iOS: the 108 components of Pantrix UI written for iOS in Swift and SwiftUI, on
Apple's frameworks alone, for the iPhone, the iPad and the folding iPhone from iOS 18 on. Its names, parameters, tokens, words
and automation tags are those of Pantrix UI 1.0.0 for Compose Multiplatform. From here on an app that compiles with one version
of 1.x compiles with every later one as it is ([CONTRIBUTING.md](./CONTRIBUTING.md#compatibility)).

### Added

- `PantrixTheme` gives everything inside it the brand's colours, type, shapes, shadows, spacing, motion, density, language
  and words, read with `@Environment(\.pantrixTheme)`. A `PantrixDesignPreset` holds a brand's look in one value, and
  `PantrixPreviewTheme` shows a screen in Xcode's previews.
- The tokens: `PantrixColors`, `PantrixPalette`, `PantrixTypography` in Plus Jakarta Sans, `PantrixShapes`, `PantrixShadows`,
  `PantrixSpacing`, `PantrixElevation`, `PantrixIconSizes`, `PantrixMotion`, `PantrixOpacity` and `PantrixDensity`.
- `PantrixStrings` has the library's words in English, Turkish and Arabic, and writes numbers, dates, times, file sizes and
  lists as each language does. `PantrixLocale` folds, searches and orders texts by a language's own letters.
- `PantrixDate`, `PantrixTime`, `PantrixTimePoint` and `PantrixTimeRange` count days and moments, and `PantrixClock` gives a
  screen its now.
- `PantrixWindow` says how wide, how tall and how folded a window is; `PantrixWindowReader`, `PantrixFoldsReader`,
  `PantrixVerticalBarReader` and `keepClearOfFolds()` lay a screen out by it, the folding iPhone included.
- `PantrixVector` is an icon as a shape, and has 60 of them: `PantrixIcon(.check)`. An app adds its own in the words an
  SVG draws them with: `PantrixVector("compass", lines: ["M3.5 12a8.5 8.5 0 1 1 17 0"])`.
- The elements and the choices: `PantrixButton`, `PantrixIconButton`, `PantrixButtonGroup`, `PantrixLink`, `PantrixCheckbox`,
  `PantrixTriStateCheckbox`, `PantrixRadioButton`, `PantrixRadioGroup`, `PantrixSwitchButton`, `PantrixSegmentButton`,
  `PantrixChip`, `PantrixChoiceChip`, `PantrixBadge`, `PantrixBadgedBox`, `PantrixAvatar`, `PantrixIcon`, `PantrixImage`,
  `PantrixText`, `PantrixAutoText`, `PantrixDivider`, `PantrixVerticalDivider`, `PantrixKeycaps`, `PantrixSpinner`,
  `PantrixProgressCircle`, `PantrixSkeleton`, `PantrixSkeletonText`, `PantrixFileDrop`, `PantrixFileItem` and
  `PantrixSurface`.
- The text fields: `PantrixTextField`, `PantrixSecureTextField`, `PantrixTextArea` and `PantrixAutoResizeTextField`, and the
  four of them as a filled box, `PantrixFilledTextField`, `PantrixFilledSecureTextField`, `PantrixFilledTextArea` and
  `PantrixFilledAutoResizeTextField`. A `PantrixInputTransformation` says what is typed into one and a
  `PantrixOutputTransformation` how it is shown, and `pantrixTextFieldColors(_:)` colours every field of a screen.
- The containers: `PantrixCard`, `PantrixCardSkeleton`, `PantrixAccordion`, `PantrixAlert`, `PantrixEmptyState`,
  `PantrixTabs`, `PantrixToolbar`, `PantrixStatusBar`, and `PantrixTopBar`, whose title is large until the page scrolls where
  it is given a `PantrixTopBarState`. A bar with too little room folds what is least needed into its menu.
- The frames of an app's screens: `PantrixScaffold`, `PantrixPageScaffold`, `PantrixLazyPageScaffold`,
  `PantrixListDetailScaffold`, `PantrixSupportingPaneScaffold`, `PantrixShowcaseScaffold`, `PantrixTwoPane` and
  `PantrixTabletopLayout`. Each lays itself out for a phone, an iPad and a folding iPhone, and keeps what it holds clear of a
  fold.
- The navigation: `PantrixNavigationBar`, `PantrixNavigationRail`, `PantrixSidebar`, which becomes a rail where there is little
  room, and `PantrixBreadcrumb`. `PantrixNavigationLabels` says which destinations write their name: all of them, the one that
  is shown, or none.
- The dates and the times: `PantrixDatePicker` chooses a day or a range of days on a calendar and `PantrixTimePicker` a time in
  columns. `PantrixDateTextField` and `PantrixTimeTextField`, and both as a filled box, `PantrixDateFilledTextField` and
  `PantrixTimeFilledTextField`, are typed into in the language's own
  order, and open the same pickers in a popover, a sheet or a dialog.
- `PantrixElasticDatePicker` chooses a range of time that moves with the clock, as a dashboard is filtered by: the last 15
  minutes, this week, or from one moment to another. It has the ranges used lately and refreshes by itself where it is asked to.
- The data components of a list: `PantrixTag`, `PantrixListItem`, `PantrixPagination`, `PantrixPageSize`, `PantrixPageJump`
  and `PantrixCarousel`.
- `PantrixTreeView` and `PantrixLazyTreeView` show nested rows that open, are chosen or checked, and are filtered. The lazy
  one takes a `PantrixTreeSource`, and shows a tree of a hundred thousand rows as fast as a short one.
- `PantrixDataTable` shows records in columns that are ordered, resized, pinned and scrolled sideways, with rows that are
  chosen and opened, and becomes a list of records where there is no room for a table.
- `PantrixCodeBlock` shows code to be read and copied, with marks on its lines; `PantrixJsonView` a JSON text that folds and is
  searched; and `PantrixDiffView` what changed between two texts, side by side or in one column.
- `PantrixCodeEditor` is where code is written: a `PantrixCodeHighlighter` colours it, and it numbers its lines, closes
  brackets, indents, finds and replaces, marks what a check found, and has a row of keys on a phone's keyboard.
- `PantrixGraph` lays out nodes and the links between them, as a tree or in layers, on a ground that is dragged and looked at
  closer. `PantrixGraphZoom` has its buttons for a screen's own toolbar.
- `PantrixCharts` is a product of its own, for an app that draws charts. `PantrixChart` draws lines, areas, bars, ranges,
  waterfalls and candles over one another, and `PantrixLineChart`, `PantrixAreaChart`, `PantrixBarChart`,
  `PantrixRangeChart`, `PantrixWaterfallChart` and `PantrixCandlestickChart` one of them in a call. Places are names, numbers
  or moments, which are marked by the screen's clock; there is a second axis, lines and bands to read by, stacks and labels.
- The other charts: `PantrixScatterChart`, `PantrixPieChart`, `PantrixRadarChart`, `PantrixPolarChart`, `PantrixHeatmap`,
  `PantrixTreemap`, `PantrixFunnelChart`, `PantrixSankeyChart`, `PantrixGanttChart`, `PantrixGauge`, `PantrixMeterGroup`,
  `PantrixSparkline` and `PantrixStatusTracker`.
- A chart is pointed at with a finger, a pointer and the keys, and a screen reader goes through its places. A
  `PantrixChartState` holds what is pointed at and what the legend has taken out, and may be shared by two charts.
- `PantrixChartZoom` looks closer at a chart with two fingers, a trackpad, the keys, buttons or a navigator under it, and
  `PantrixChartExport` hands it over as a PNG, an SVG or a PDF. A line of a hundred thousand points is drawn through as many
  as it has room for.
- What opens over a screen: `pantrixDialog`, `pantrixModal`, `pantrixSheet` and `pantrixCommandPalette` on any view, and
  `PantrixPopover`, `PantrixMenu` and `PantrixTooltip` beside a control. They stand over a sheet of the system's as well.
  `PantrixOverlayWindow` tells an overlay of an app's own where it is shown and where its folds are.
- `PantrixSelect` and `PantrixMultiSelect` choose out of a list that can be searched.
- `PantrixSnackbarState.show(_:)` shows a message and gives back whether its action was pressed, wherever a screen reads
  `pantrixSnackbars`.
- `PantrixDiagnosticsInspector` lists what the checks found on the running screen, and shows where.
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
- `pantrix-lint`, a command in `Tools/`, reads an app's sources for controls without a `tagKey`, pictures that do not say
  what they show and sides that do not turn with the language.
- `pantrix-documents`, a command in `ai/`, writes the library for coding assistants out of its own sources: `llms.txt`, a page
  for each component with its examples and its API, the guides, the library as data, and a skill with its rules.
- `pantrix-mcp`, a server in `ai/mcp`, answers a coding assistant's questions out of the same documents, over the Model Context
  Protocol.
- The guides in `docs/guides` say how one part of an app is done with the library, in English and in Turkish.
