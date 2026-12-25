# Theming

How a screen reads the theme's values, how a brand gives its look in one place, and how a part of a screen looks
different. The pages `colors`, `typography`, `spacing`, `icon-sizes`, `shapes`, `elevation`, `motion`, `density`,
`component-styles` and `theme-inside-another` have every example.

Contents: Reading the theme · Colours · Type · A brand's preset · Light and dark · Component styles ·
A part in another theme · Mistakes

## Reading the theme

A view reads the nearest theme from the environment, `@Environment(\.pantrixTheme) private var theme`:

| Value | What it holds |
| :--- | :--- |
| `theme.colors` | The colour roles: `primary.color`, `surface`, `textSecondary`, `divider`… |
| `theme.typography` | The type scale: `title`, `body`, `caption`… and by role, `typography[.body]` |
| `theme.spacing` | Gaps and paddings in points: `none` 0, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `xxl` 32, scaled by the density |
| `theme.iconSizes` | Icon sizes: `xs` 12, `sm` 14, `md` 16, `lg` 20, `xl` 24, which the density does not scale |
| `theme.shapes` | Corners: `xs` 2, `sm` 4, `md` 8, `lg` 12, `xl` 16, and `none` and `full`. Each is a `PantrixShape`, SwiftUI's `Shape`: `.clipShape(theme.shapes.md)` |
| `theme.elevation`, `theme.shadows` | How far a surface stands off: `none` 0, `sm` 1, `md` 2, `lg` 4, `xl` 8; the shadows `xs` to `xl` for `.pantrixShadow(_:in:)` |
| `theme.motion` | `fast` 0.1, `normal` 0.2 and `slow` 0.35 seconds, the easings, and `duration(_:)`, which is 0 under Reduce Motion |
| `theme.density` | `.compact` (0.85), `.comfortable` (1, the default) or `.spacious` (1.15); `density.scale` for a measure of the app's own |
| `theme.platform` | iOS's conventions: `minTouchTarget` 44, `focusRingWidth`, `focusRingReach` |
| `theme.layout(for: window)` | The page's margin, gutter, columns and widest content ([layout.md](layout.md)) |
| `theme.locale`, `theme.strings` | The language and the components' own words ([platform.md](platform.md)) |
| `theme.isDark` | Whether the theme's background is a dark one |
| `theme.style(PantrixButtonStyle.self)` | A component's style as it holds at that place |

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct SummaryCard: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let detail: String

    var body: some View {
        PantrixSurface(shape: theme.shapes.lg, border: theme.colors.border) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText(title, style: theme.typography.title)
                PantrixText(detail, color: theme.colors.textSecondary)
            }
            .padding(theme.spacing.lg)
        }
    }
}
```

## Colours

A view asks for a colour by its job. The light and the dark theme change the colour and not the code.

- **Six roles.** `primary` is the brand's: the main action, what is selected. `success`, `info`, `warning` and `danger`
  say a status; `neutral` draws no eye. Each is a `PantrixColor`: `color` at full strength and `container` softened,
  with `onColor` and `onContainer` for what is written on them.
- **Grounds and text.** `background` is the app's backdrop, `surface` the ground of a card, a sheet, a menu. Text is
  `textPrimary`, `textSecondary`, `textDisabled`, and `textInverse` on a fill of the opposite tone. An icon on a ground
  is `onSurface`.
- **Lines.** `border` is a box's soft edge, `borderStrong` the mark of a control that is only its mark, `divider` the
  line between items, `focusRing` the ring of the keyboard's focus, `scrim` what lies behind a modal.
- **On a fill.** `PantrixSurface(color: theme.colors.primary.container) { … }` tells what is inside it which colour is
  written there: a text and an icon given no colour take it. For a fill of the app's own it is
  `.environment(\.pantrixContentColor, theme.colors.contentColor(for: fill))`. `contentColor(for:)` is nil on the two
  grounds and for a colour the theme does not have: say the colour then, `PantrixSurface(color:contentColor:)`.
- **One role changed.** `PantrixColors` is a value: copy a set, change it, and give it to a theme,
  `PantrixTheme(colors: …)`. `PantrixColors.light` and `PantrixColors.dark` are Pantrix's own.
- **The palette.** `PantrixPalette` has eighteen colours (`blue`, `teal`…) in eleven steps, `shade50` to `shade950`. A
  preset builds its roles from it; a screen reads the roles, never the palette.
- **Charts** take `theme.colors.chart` in its order; `chartColor(_:)` begins again past the last.

## Type

| Style | Size / line, weight | For |
| :--- | :--- | :--- |
| `display`, `headline`, `title` | 36/42 and 28/34 bold, 22/28 semibold | The page's title, a section's, a card's or a dialog's |
| `callout`, `body` | 18/26, 16/24 medium | A lead paragraph; paragraphs and what is typed |
| `label` | 14/20 medium | A control's label, and a text that is given no style |
| `footnote`, `caption` | 12/16, 11/14 medium | Supporting text; a time, a counter |
| `code` | 14/20 medium, monospaced | Identifiers, values, code |

- **A text given no style** takes the one around it: `label` from the theme, `body` in a card, a dialog and a popover.
  `.pantrixTextStyle(theme.typography.body)` sets it for a part.
- **A change of one thing** is merged: `theme.typography.body.merged(with: PantrixTextStyle(weight: .semibold))`.
- **Dynamic Type** scales the size, the line and the spacing of every style. Give a text room to grow, and no fixed
  height round it.
- **A style is a look, not a role.** VoiceOver takes a text for a heading by `role: .heading(level: 2)`.
- **An app's typeface** keeps the scale and changes the face: `PantrixTypography(typeface: .brand)`
  ([setup.md](setup.md)), or `PantrixTypography(family:headingFamily:codeFamily:)`, whose families are `.system`,
  `.monospaced` and `.typeface(_:)`.

## A brand's preset

A `PantrixDesignPreset` holds a brand's colours, light and dark, its type, its corners and its changes to the
components. `colors(dark:)` and `name` are asked for; the rest is Pantrix's own unless it is written.

```swift
import PantrixFoundation
import SwiftUI

struct Harbor: PantrixDesignPreset {
    let name = "Harbor"

    func colors(dark: Bool) -> PantrixColors {
        let teal = PantrixPalette.teal
        var colors = dark ? PantrixColors.dark : .light
        colors.primary =
            dark
            ? PantrixColor(
                color: teal.shade400,
                onColor: teal.shade950,
                container: teal.shade900,
                onContainer: teal.shade100
            )
            : PantrixColor(
                color: teal.shade700,
                onColor: .white,
                container: teal.shade100,
                onContainer: teal.shade900
            )
        // The ring round the keyboard's focus is a colour of its own, and blue unless it is changed too.
        colors.focusRing = dark ? teal.shade400 : teal.shade600
        return colors
    }

    /// Pantrix's scale in San Francisco. A typeface of the brand's own is `PantrixTypography(typeface: …)`.
    func typography() -> PantrixTypography { PantrixTypography(family: .system) }

    func shapes() -> PantrixShapes { PantrixShapes(md: .rounded(4), lg: .rounded(6), xl: .rounded(8)) }

    func componentOverrides() -> PantrixComponentTokenOverrides {
        PantrixComponentTokenOverrides(
            shapes: ["button.shape": .full],
            dimensions: ["button.size.medium.height": 44],
            flags: ["switch.thumbAlwaysLight": true]
        )
    }
}
```

- `PantrixTheme(preset: Harbor()) { … }` at the app's root draws with it. A colour written as a number, a brand's own
  red, belongs in the preset and in no screen.
- Its methods are on no actor. What they read of the app's own, such as its typeface, is `nonisolated static let` in a
  project whose types are on the main actor by default ([setup.md](setup.md)).
- **Paths** are the style's `name` and its field, as `brandOverride` in the component's `…Style.swift` reads them. A path
  no style reads changes nothing and says nothing: look it up. A weight and a type role have no path, and an icon's size
  there is a number of points; the theme's `styles` set all three.
- A preset does not hold the spacing, the density or the widths a layout changes at: they are parameters of
  `PantrixTheme`.
- Outside a view the brand's colours are `Harbor().colors(dark: false)`.

## Light and dark

- **The device decides** unless the theme is told: `PantrixTheme(preset: Harbor(), darkTheme: isDark)`. Nil is the
  device's. The outermost theme takes the status bar and the keyboard along ([setup.md](setup.md)).
- **`colors` alone does not switch.** A theme given one set of `colors` has that set in light and in dark. A look with
  both is a preset, or `colors` chosen by the same value `darkTheme` is given.
- **An image in two versions** is chosen by `theme.isDark`, or stands in the asset catalogue with a dark variant: the
  theme sets `\.colorScheme` for what is inside it.

## Component styles

A component's measures and form are its style, `PantrixButtonStyle`, `PantrixCardStyle`, `PantrixTextFieldStyle`…, and its
colours its `…Colors`. Every field may be left out, and a style names only what it changes. What wins, from the last:

| Said by | Holds for |
| :--- | :--- |
| The component's own `style:` | That one |
| `.pantrixStyles(…)` round a part, the innermost first | What is inside |
| `PantrixTheme(styles:)` | Everything in the theme |
| The preset's `componentOverrides()`, or `PantrixTheme(componentOverrides:)` | Everything in the theme |
| The style's own `preset` | Everywhere |

The density comes after all of them: a height an app gives is scaled by it too.

```swift
import PantrixComponents
import PantrixFoundation
import SwiftUI

struct StyledApp: View {
    /// The whole app: small corners and bold labels on its buttons, and tabs marked as wide as their words.
    private static let styles = PantrixStyles(
        PantrixButtonStyle(shape: .small, medium: PantrixButtonSizeStyle(labelWeight: .bold)),
        PantrixTabsStyle(indicatorWidth: .content)
    )

    var body: some View {
        PantrixTheme(styles: Self.styles) {
            VStack {
                PantrixButton(String(localized: "Save"), tagKey: "save") {}
                // One part: cards without a shadow. The buttons in it are the app's still.
                OfferCards().pantrixStyles(PantrixCardStyle(elevation: 0))
                // One button.
                PantrixButton(
                    String(localized: "Buy"),
                    style: PantrixButtonStyle(shape: .full),
                    colors: .init(container: PantrixPalette.violet.shade600, content: .white),
                    tagKey: "buy"
                ) {}
            }
        }
    }
}
```

- **Shapes and icon sizes** are steps of the theme's scales, `.small` or `.large`, or a value off them, `.fixed(…)`:
  a `PantrixShapeSpec` and a `PantrixIconSizeSpec`. `theme.shape(_:)` and `theme.iconSize(_:)` read them.
- **A style's type** is a step of the type scale, a `PantrixTypeRole`, and a weight: `labelRole` and `labelWeight`.
- **A component of the app's own** stands in the same order with a `PantrixStyleKey`: its `name`, its `preset`,
  `merged(with:)` and `scaled(by:)`. The page `component-styles` has one whole.

## A part in another theme

A `PantrixTheme` inside another changes what it is given and takes the rest from the one around:

| Written | The part |
| :--- | :--- |
| `PantrixTheme(darkTheme: true) { … }` | Dark on a light screen, in the brand's dark colours |
| `PantrixTheme(density: .compact) { … }` | A dense table or toolbar. The touch target stays 44 points |
| `PantrixTheme(locale: .arabic) { … }` | Speaks Arabic and reads from right to left |
| `PantrixTheme(preset: Partner()) { … }` | In another brand's look, as dark as the theme around |
| `PantrixTheme(colors: tinted) { … }` | In a set of its own |

- **A theme draws no ground.** A dark part's ground is the `PantrixSurface` or the card inside it.
- **A theme is no layout.** What is in it is laid out by the stack the theme stands in.
- **It is given whole.** `styles` and `componentOverrides` of an inner theme take the place of the outer ones. To add to
  the styles, use `.pantrixStyles(…)`.
- **A section changes by a theme,** never by writing `\.colorScheme`, `.tint` or `.font` round Pantrix's components: they
  read the theme and not these.

## Mistakes

- `Color(red:green:blue:)`, `Color.blue`, `.font(.title)` or `.padding(16)` in a screen, where the theme has the value.
- A status by its colour alone. Give it a word or an icon with its name as well.
- A text on a role's fill in another role's colour, or in `textPrimary`: `color` goes with `onColor`, and `container`
  with `onContainer`.
- `.clipShape(.rect(cornerRadius: 12))` on a card of the app's own: `theme.shapes.lg` follows the brand.
- A style built in `body` out of numbers for one component after another: give it once, to the theme.
- Two outermost themes side by side, one for each tab: neither knows what is open over the other. One stands at the
  root.
