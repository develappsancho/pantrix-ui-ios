import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The theme's colours: `theme.colors`. A component asks for a colour by its job, not by its name: the main action is
/// `primary`, an error `danger`, a card's ground `surface`. The theme says which colour that job is; going from the
/// light theme to the dark changes the component's colour, and not its code.
///
/// The examples of the roles, the grounds and the lines read their colours from `theme.colors` and write no colour
/// code: they change with the theme when it is switched from light to dark in "Settings". The palette does not look at
/// the theme: its scales are the same in both.
///
/// - **Six roles.** `primary` is the brand's role: the main action, and what is selected. `success`, `info`, `warning`
///   and `danger` convey a status; `neutral` is the role with no hue of its own, for what should not draw the eye.
/// - **A role's four colours.** Each role is a `PantrixColor`: `color` is the role at full strength and `container` the
///   role softened; `onColor` and `onContainer` are the colours of the text and icons drawn on them.
/// - **Two grounds.** `background` is the app's backdrop; `surface` is the ground of a raised or grouped area: a card,
///   a sheet, a dialog, a menu.
/// - **Text colours.** On the grounds the main text is written in `textPrimary`, supporting text in `textSecondary` and
///   the text of what cannot be used in `textDisabled`. `textInverse` is the text on a fill of the theme's opposite
///   tone.
/// - **Edges and lines.** `border` is a box's soft edge, `borderHover` that edge under a pointer, `borderStrong` the
///   mark of a control that is nothing but its mark, and `divider` the line between items.
/// - **Disabled, focus, scrim.** `disabledContainer` and `disabledContent` are the fill of a control that cannot be
///   used and what is drawn on it; `focusRing` is the ring around what has keyboard focus, and `scrim` the dimming laid
///   behind a modal.
/// - **Content colour.** A fill tells everything inside it which colour is written on it: text and icons that are given
///   no colour take it. `contentColor(for:)` finds a fill's pair in the theme.
/// - **Chart colours.** `chart` holds the colours a chart tells its series apart by, in the order they are handed out.
///   They are no role: they do not say what a series is, only tell it from the others.
/// - **Palette.** `PantrixPalette` gives each of eighteen colours in eleven steps. The roles pick their steps from it;
///   components read the roles, not the palette.
/// - **Your own colours.** `PantrixColors` is a value: `PantrixColors.light` and `PantrixColors.dark` are the two
///   ready-made sets, a copy changes a single role of a set, and `PantrixTheme(colors:)` gives the set to the theme.
enum ColorsSamples: DemoSamples {
    static let api = [
        "PantrixColors", "PantrixColor", "PantrixColors.roles", "PantrixColors.contentColor",
        "PantrixColors.chartColor",
        "EnvironmentValues.pantrixContentColor", "PantrixPalette", "PantrixColorScale"
    ]

    static let examples = [
        DemoExample("Six roles") { ColorsRolesSample() },
        DemoExample("Grounds and text colours") { ColorsGroundsAndTextSample() },
        DemoExample("Edges and lines") { ColorsBordersAndDividersSample() },
        DemoExample("Disabled, focus ring and scrim") { ColorsDisabledFocusAndScrimSample() },
        DemoExample("The content colour a fill provides") { ColorsContentColorSample() },
        DemoExample("Chart colours") { ColorsChartSample() },
        DemoExample("The palette's scales") { ColorsPaletteSample() },
        DemoExample("A role of your own, built from the palette") { ColorsOwnRoleSample() },
        DemoExample("A theme that changes the brand's colour") { ColorsOwnBrandSample() },
        DemoExample("Your own component's content colour") { ColorsOwnComponentContentSample() },
        DemoExample("Pantrix's two sets") { ColorsTwoSetsSample() }
    ]
}

/// Each row is a role, and each box one of that role's fills. First, `color` is the role at full strength: a solid
/// button's fill. After it, `container` is the role softened: the fill of a soft button or of a tinted area. The two
/// lines inside a box are written in the colour that reads on that fill: `onColor` on `color`, `onContainer` on
/// `container`.
///
/// None of the colours is written here: all of them are read from `theme.colors`. Switch the theme to dark in
/// "Settings": the same six roles come back, in the colours that read on a dark ground.
private struct ColorsRolesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        let roles = [
            ("primary", colors.primary), ("success", colors.success), ("info", colors.info),
            ("warning", colors.warning), ("danger", colors.danger), ("neutral", colors.neutral)
        ]
        ForEach(roles, id: \.0) { name, role in
            HStack(spacing: theme.spacing.sm) {
                PantrixText(name).frame(width: 72, alignment: .leading)
                ColorSwatch(name: "color", fill: role.color, ink: role.onColor, inkName: "onColor")
                ColorSwatch(name: "container", fill: role.container, ink: role.onContainer, inkName: "onContainer")
            }
        }
    }
}

/// The theme has two grounds. `background` is the app's backdrop, behind everything. `surface` is the ground of a
/// raised or grouped area: a card, a sheet, a dialog, a menu. Text is written in the same colours on both: the main
/// text in `textPrimary`, supporting text in `textSecondary`, the text of what cannot be used in `textDisabled`. What
/// is not text, such as an icon nothing else gives a colour, is drawn in `onSurface`.
///
/// The box below is a fill of the theme's opposite tone: the text on it is `textInverse`, white in the light theme and
/// all but black in the dark. A tooltip is drawn this way: its fill is `onSurface`, its text `textInverse`.
private struct ColorsGroundsAndTextSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.sm) {
            ForEach([("background", colors.background), ("surface", colors.surface)], id: \.0) { name, ground in
                PantrixSurface(color: ground, border: colors.border) {
                    VStack(alignment: .leading, spacing: theme.spacing.xs) {
                        PantrixText(name, style: theme.typography.callout)
                        PantrixText("textPrimary", color: colors.textPrimary)
                        PantrixText("textSecondary", color: colors.textSecondary)
                        PantrixText("textDisabled", color: colors.textDisabled)
                        HStack(spacing: theme.spacing.xs) {
                            PantrixIcon(.star, tint: colors.onSurface)
                            PantrixText("onSurface")
                        }
                    }
                    .padding(theme.spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        ColorSwatch(
            name: "textInverse",
            fill: colors.onSurface,
            ink: colors.textInverse,
            inkName: String(localized: "on the onSurface fill")
        )
    }
}

/// `border` is the edge of a box: a text field's, a chip's. It is soft by design: stronger than `divider` and far
/// quieter than text. `borderHover` is that edge under a pointer, a notch stronger. `borderStrong` is the mark of a
/// control that is nothing but its mark: a checkbox's box, a radio button's ring, a switch that is off. It is at 3:1
/// against what it stands on (WCAG 1.4.11), so that the control is seen before it is chosen. The empty box of the
/// checkbox below is drawn in it.
///
/// `border` is below that 3:1. A product that has to meet it for the edges of its fields gives its theme a stronger
/// colour here.
///
/// `divider` is the line between items or sections, lighter than `border`: it separates, and is no control's edge. A
/// `PantrixHorizontalDivider` that is given no colour is drawn in it on the theme's grounds.
private struct ColorsBordersAndDividersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isChecked = false

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.sm) {
            ForEach(
                [("border", colors.border), ("borderHover", colors.borderHover), ("borderStrong", colors.borderStrong)],
                id: \.0
            ) { name, edge in
                PantrixSurface(border: edge) {
                    PantrixAutoText(name).padding(theme.spacing.md)
                }
            }
        }
        PantrixCheckbox(
            checked: $isChecked,
            label: String(localized: "The empty box's edge: borderStrong"),
            tagKey: "border_strong"
        )
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Profile"))
            PantrixHorizontalDivider()
            PantrixText(String(localized: "Security"))
            PantrixHorizontalDivider()
            PantrixText(String(localized: "The lines between: divider"), color: colors.textSecondary)
        }
    }
}

/// The fill of a control that cannot be used is `disabledContainer`, and the text and icon on it are `disabledContent`:
/// the disabled button beside the box is drawn in those two. Disabled text that stands on no fill is `textDisabled`: a
/// disabled checkbox's label.
///
/// `focusRing` is the colour of the ring around the component that has keyboard focus. The edge of the box here is
/// drawn in that colour and at the ring's width (`theme.platform.focusRingWidth`). `scrim` is the dimming laid over the
/// app behind a modal, a dialog or a sheet: the text of the last box lies under it.
private struct ColorsDisabledFocusAndScrimSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.sm) {
            ColorSwatch(
                name: "disabledContainer",
                fill: colors.disabledContainer,
                ink: colors.disabledContent,
                inkName: "disabledContent"
            )
            PantrixButton(String(localized: "Disabled button"), tagKey: "disabled_button") {}.disabled(true)
        }
        PantrixCheckbox(
            checked: .constant(false),
            label: String(localized: "Disabled label: textDisabled"),
            tagKey: "disabled_label"
        )
        .disabled(true)
        HStack(spacing: theme.spacing.sm) {
            PantrixText("focusRing")
                .padding(theme.spacing.md)
                .overlay {
                    theme.shapes.md.strokeBorder(colors.focusRing, lineWidth: theme.platform.focusRingWidth)
                }
            PantrixText(String(localized: "Text under the scrim"))
                .padding(theme.spacing.md)
                .overlay { theme.shapes.md.fill(colors.scrim) }
        }
    }
}

/// A fill tells everything inside it which colour is written on it. Filled with a role's colour, a `PantrixSurface`
/// provides the one the theme pairs with it as the content colour: `onColor` for `color`, `onContainer` for
/// `container`. The icon, the text and the line in the first two boxes were given no colour; all three took that one.
/// The line is thirty per cent of it.
///
/// The theme's own grounds provide no content colour. The third box is filled with `surface`: each component in it is
/// drawn in its own default, the text in `textPrimary`, the icon in `onSurface`, the line in `divider`.
///
/// The fill of the last box is in none of the theme's roles. The theme cannot know what reads on it: the content colour
/// is the caller's to give, with `contentColor`.
private struct ColorsContentColorSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixSurface(color: colors.primary.color) { FillContent(name: "primary.color") }
        PantrixSurface(color: colors.success.container) { FillContent(name: "success.container") }
        PantrixSurface(color: colors.surface, border: colors.divider) { FillContent(name: "surface") }
        PantrixSurface(color: theme.ownColor.color, contentColor: theme.ownColor.onColor) {
            FillContent(name: String(localized: "A colour the theme does not have"))
        }
    }
}

/// `chart` holds the colours a chart hands out to its series: the first series takes the first, the second the second.
/// With more series than colours, `chartColor(_:)` starts again at the first. The default sets have ten.
///
/// Three things decided them. Each stands out on both of the theme's grounds as far as a line or a bar needs to be
/// seen: at least 3:1. The light set and the dark set carry the same hues in the same order: when the theme turns, a
/// series changes its shade and not its colour. And the order was built so that two colours next to each other stay
/// apart for an eye that does not tell red from green, or blue from yellow; that is why some steps are one lighter or
/// one darker than their neighbour's.
///
/// Even so, colour alone does not carry ten series, to any eye: a chart of many series marks them by more than colour.
/// For your own brand's colours, a copy of the set with its `chart` changed is enough.
private struct ColorsChartSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.xs) {
            ForEach(Array(theme.colors.chart.enumerated()), id: \.offset) { place, color in
                VStack(spacing: theme.spacing.xs) {
                    theme.shapes.sm.fill(color).frame(height: 40)
                    PantrixText(theme.strings.number(place + 1), style: theme.typography.caption)
                }
            }
        }
    }
}

/// `PantrixPalette` holds the raw scales the theme's colours are picked from: eighteen colours, each in eleven steps,
/// 50, 100, 200 and on by hundreds to 900, then 950. `PantrixPalette.all` gives them all, with their names.
///
/// In the default themes a role's `color` is its scale's 600 or 700 in the light theme and its 400 in the dark; its
/// `container` is the 100 in the light theme and the 900 in the dark, the 800 for `neutral`. There the `primary` role
/// is from the `blue` scale, `success` from `green`, `info` from `cyan`, `warning` from `amber` and `danger` from
/// `red`; the `neutral` role, the grounds, the text and the lines are from `slate`. The whites of the light theme are
/// no step of any scale: `surface`, `textInverse` and the roles' `onColor`.
///
/// A component does not read the palette: it reads the roles. The palette is for picking steps when a theme's roles are
/// built.
private struct ColorsPaletteSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.xs) {
            ForEach(Array(PantrixPalette.all), id: \.key) { name, scale in
                HStack(spacing: 0) {
                    PantrixText(name, style: theme.typography.footnote).frame(width: 64, alignment: .leading)
                    ForEach(Array(scale.shades.enumerated()), id: \.offset) { $1.frame(height: 24) }
                }
            }
        }
    }
}

/// When a colour is needed that is in none of the theme's six roles, a role is built from the palette: a
/// `PantrixColor`, with its four colours. Here it is from the `violet` scale, at the steps of the theme's own roles:
/// 600 with white on it in the light theme, 400 with 950 on it in the dark. That way the colour stands out from the
/// ground in both themes, and the text on it reads. `theme.isDark` says which of the two it is.
///
/// A role built this way is used as the theme's roles are: `buttonColors(_:)` makes a button's colours from it. The
/// "app's own colour" examples on the other pages are in this purple.
private struct ColorsOwnRoleSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var own: PantrixColor {
        let violet = PantrixPalette.violet
        return theme.isDark
            ? PantrixColor(
                color: violet.shade400,
                onColor: violet.shade950,
                container: violet.shade900,
                onContainer: violet.shade100
            )
            : PantrixColor(
                color: violet.shade600,
                onColor: .white,
                container: violet.shade100,
                onContainer: violet.shade900
            )
    }

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            ColorSwatch(name: "color", fill: own.color, ink: own.onColor, inkName: "onColor")
            ColorSwatch(name: "container", fill: own.container, ink: own.onContainer, inkName: "onContainer")
        }
        PantrixButton(
            String(localized: "Join the campaign"),
            colors: own.buttonColors(.solid),
            tagKey: "own_solid"
        ) {}
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(
                String(localized: "Details"),
                variant: .soft,
                colors: own.buttonColors(.soft),
                tagKey: "own_soft"
            ) {}
            PantrixButton(
                String(localized: "Cancel"),
                variant: .outline,
                colors: own.buttonColors(.outline),
                tagKey: "own_outline"
            ) {}
        }
    }
}

/// The brand's colour is the `primary` role, and the theme gives it. `PantrixColors` is a value, so a copy of it
/// changes a single role; `PantrixTheme(colors:)` gives the new set to what is inside it. The buttons, the checkbox and
/// the switch here were given no colour: they read `primary` and are drawn in the purple the theme gives.
///
/// For the whole app the same is done in the outermost theme. `focusRing` is a colour of its own: it does not change
/// when `primary` does, and is given as well where that is wanted.
private struct ColorsOwnBrandSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasAgreed = true
    @State private var isNotified = true

    private var colors: PantrixColors {
        var colors = theme.colors
        colors.primary = theme.ownColor
        return colors
    }

    var body: some View {
        PantrixTheme(colors: colors) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                HStack(spacing: theme.spacing.sm) {
                    PantrixButton(String(localized: "Save"), tagKey: "brand_save") {}
                    PantrixButton(String(localized: "Preview"), variant: .soft, tagKey: "brand_preview") {}
                    PantrixButton(String(localized: "Cancel"), variant: .outline, tagKey: "brand_cancel") {}
                }
                PantrixCheckbox(
                    checked: $hasAgreed,
                    label: String(localized: "I accept the terms"),
                    tagKey: "brand_agree"
                )
                PantrixSwitchButton(
                    checked: $isNotified,
                    label: String(localized: "Send notifications"),
                    tagKey: "brand_notify"
                )
            }
        }
    }
}

/// The app's own component finds its content colour from the theme too. `Pill` takes a fill and asks with
/// `contentColor(on:usual:otherwise:)` for the colour of what it draws on it: the colour paired with the fill where it
/// is a role's (what `contentColor(for:)` finds), `textPrimary` where it is the theme's ground, and the component's own
/// default where the theme does not know the colour. The `pantrixContentColor` of the environment gives that colour to
/// what is inside: the text and the icon were given no colour, and both took it.
///
/// The line underneath asks `contentColor(for:)` directly: on success's fill it gives `onColor`.
private struct ColorsOwnComponentContentSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.sm) {
            Pill(text: String(localized: "Saved"), fill: colors.success.color)
            Pill(text: String(localized: "Draft"), fill: colors.warning.container)
            Pill(text: String(localized: "On the ground"), fill: colors.surface)
        }
        let isPaired = colors.contentColor(for: colors.success.color) == colors.success.onColor
        PantrixText(
            isPaired
                ? String(localized: "Is contentColor(for: success.color) onColor: yes")
                : String(localized: "Is contentColor(for: success.color) onColor: no"),
            style: theme.typography.footnote,
            color: colors.textSecondary
        )
    }
}

/// Pantrix's own two sets, `PantrixColors.light` and `PantrixColors.dark`, whatever the app's brand: an app builds its
/// own set from a copy of them. Here two sections take the two sets; each draws its ground with its own `surface`.
private struct ColorsTwoSetsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach([false, true], id: \.self) { isDark in
                PantrixTheme(darkTheme: isDark, colors: isDark ? .dark : .light) { ColorSetPart(isDark: isDark) }
            }
        }
    }
}

private struct ColorSetPart: View {
    @Environment(\.pantrixTheme) private var theme
    let isDark: Bool

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(isDark ? "PantrixColors.dark" : "PantrixColors.light")
                PantrixButton(String(localized: "Continue"), tagKey: isDark ? "dark_set" : "light_set") {}
            }
            .padding(theme.spacing.md)
        }
    }
}

/// A small pill that takes its own fill: it asks the theme for the colour of what stands on it, and tells it what is
/// inside.
private struct Pill: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    let fill: Color

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.xs) {
            PantrixIcon(.check, size: 16)
            PantrixText(text, style: theme.typography.footnote)
        }
        .environment(
            \.pantrixContentColor,
            colors.contentColor(on: fill, usual: colors.surface, otherwise: colors.textPrimary)
        )
        .padding(.horizontal, theme.spacing.md)
        .padding(.vertical, theme.spacing.xs)
        .background(fill, in: theme.shapes.full)
        .overlay { theme.shapes.full.strokeBorder(colors.divider) }
    }
}

/// A box filled with a colour, with the colour's name on it and the name of what that is written in.
private struct ColorSwatch: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let fill: Color
    let ink: Color
    let inkName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(name, color: ink)
            PantrixText(inkName, style: theme.typography.caption, color: ink)
        }
        .padding(theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fill, in: theme.shapes.md)
    }
}

/// An icon, a text and a line that were given no colour: all three are drawn in the one the fill they stand on tells.
private struct FillContent: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: theme.spacing.sm) {
                PantrixIcon(.star)
                PantrixText(name)
            }
            PantrixHorizontalDivider()
            PantrixText(
                String(localized: "This text, this icon and this line were given no colour."),
                style: theme.typography.footnote
            )
        }
        .padding(theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension PantrixColorScale {
    /// The eleven steps of a scale, from light to dark.
    fileprivate var shades: [Color] {
        [
            shade50, shade100, shade200, shade300, shade400, shade500, shade600, shade700, shade800, shade900, shade950
        ]
    }
}
