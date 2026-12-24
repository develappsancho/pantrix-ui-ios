import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A theme inside another: where a part of the screen is to look different, that part is wrapped in a second
/// `PantrixTheme`, and only what changes is given. The inner theme takes every setting it is not given from the outer
/// one; what it is given is its own.
///
/// The examples write the theme's values at that point, line by line. A line that differs from the outer theme's ends
/// with "(changed)": what the inner theme changed, and what it took from the outer one, is read there.
///
/// - **Only what is given changes.** The density, the language and its strings, the styles and the place events are
///   reported to are the outer theme's in the inner one too.
/// - **A dark or a light part.** A theme that is not given `darkTheme` is as dark as the theme around it, and keeps
///   that theme's colours. Told to be dark inside a light theme, it takes the dark colours of the preset the outer
///   theme is built on, or Pantrix's own dark set where there is no preset.
/// - **Its own colours.** A part that is given `colors` is drawn with that set: it can be a set with a single role
///   changed.
/// - **The density is applied once.** `density` scales the spacing and the heights by the inner theme's density: not on
///   top of the outer one's, but in its place. `compact` does not make the touch target smaller.
/// - **Language and reading direction.** In a part that is given `locale`, what the components say by themselves is in
///   that language, and the reading direction is that language's.
/// - **Events.** The components of a part that is given no `analytics` report their events to the place the outer theme
///   gives.
/// - **Preset.** `PantrixTheme(preset:)` puts a part in a brand's look: the colours, the typography, the shapes and the
///   component overrides are the preset's, and the rest the outer theme's. The part is as dark as the theme around it,
///   whatever the system says.
/// - **The dark the reader chose.** `darkTheme` puts the preset in its light or its dark colours. The outermost theme
///   makes the status bar, the keyboard and the system's own controls follow it; an app that sets them itself gives it
///   `followSystemBars: false`.
/// - **A theme draws no ground.** A dark part's ground is drawn by a `PantrixSurface` or a card put inside the theme.
/// - **A theme is not a layout.** What is inside it is laid out by the layout the theme stands in: as if the theme were
///   not there.
/// - **A preview's theme.** `PantrixPreviewTheme` draws a preview in the dark or the light, in the window and at the
///   moment it is given; the app's theme goes inside it and keeps them.
enum NestedThemeSamples: DemoSamples {
    static let api = [
        "PantrixTheme", "PantrixThemeValues", "PantrixDensity", "PantrixLocale", "PantrixAnalytics", "PantrixUIEvent",
        "PantrixDesignPreset", "PantrixPreviewTheme"
    ]

    static let examples = [
        DemoExample("A part in the opposite colours") { NestedThemeOppositeColorsSample() },
        DemoExample("Events that go to the outer theme") { NestedThemeEventsSample() },
        DemoExample("A compact part: only the density changes") { NestedThemeDensePartSample() },
        DemoExample("A part in another language: the components' own texts change") {
            NestedThemeOtherLanguageSample()
        },
        DemoExample("A right-to-left part") { NestedThemeRightToLeftSample() },
        DemoExample("A part in its own colour") { NestedThemeOwnColorsSample() },
        DemoExample("A theme is not a layout") { NestedThemeNoLayoutOfItsOwnSample() },
        DemoExample("A brand's preset") { NestedThemePresetSample() },
        DemoExample("The dark the reader chose") { NestedThemeChosenDarkSample() },
        DemoExample("The theme in the environment") { NestedThemeLocalsSample() },
        DemoExample("A preview's theme") { NestedThemePreviewSample() }
    ]
}

/// A part in the opposite colours to what is around it: dark in a light theme, light in a dark one. The inner theme is
/// given only `darkTheme`; the density, the touch target and the language are the outer theme's. Look at the lines:
/// only "Colours" has changed.
///
/// A theme draws no ground. The part's ground is drawn by the `PantrixSurface` inside it: in the inner theme's
/// `surface` colour. The text, the checkbox and the lines read their colours from the inner theme too.
///
/// Turn the switch off: the part is told to be as dark as what is around it, the theme keeps the outer theme's colours,
/// and no line changes.
///
/// The section's own `theme.isDark` says whether the section is dark: an app's theme that chooses its colours itself, a
/// code editor's syntax colours, reads it and follows the dark theme around it.
private struct NestedThemeOppositeColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpposite = true

    var body: some View {
        let isDark = theme.isDark != isOpposite
        PantrixSwitchButton(
            checked: $isOpposite,
            label: String(localized: "Part in the opposite colours to the page"),
            tagKey: "opposite_colors"
        )
        PantrixTheme(darkTheme: isDark) { OppositePart(outer: theme) }
        PantrixText("PantrixTheme(darkTheme: \(isDark)) { PantrixSurface { … } }", style: theme.typography.code)
    }
}

private struct OppositePart: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isSubscribed = false
    let outer: PantrixThemeValues

    var body: some View {
        PantrixSurface {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(
                    outer.isDark
                        ? String(localized: "Light part: only the colours change")
                        : String(localized: "Dark part: only the colours change"),
                    style: theme.typography.callout
                )
                ThemeValueLines(tagKey: "dark_part", outer: outer)
                PantrixText("theme.isDark == \(theme.isDark)", style: theme.typography.code)
                PantrixCheckbox(
                    checked: $isSubscribed,
                    label: String(localized: "Subscribe to the newsletter"),
                    tagKey: "subscribe_in_dark_part"
                )
            }
            .padding(theme.spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The outer theme was given only an `analytics` that counts the components' events. The lines are written inside it:
/// the colours, the density and the language come from the app's theme, and none of them has changed.
///
/// The part inside it is a theme too, and it was given only `darkTheme`. Press "Save": the event goes from inside the
/// part's theme to the outer theme's counter. The part's theme gives no `analytics`; it takes the outer one's.
private struct NestedThemeEventsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var counter = EventCounter()

    var body: some View {
        PantrixTheme(analytics: counter) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                ThemeValueLines(tagKey: "page")
                PantrixTheme(darkTheme: !theme.isDark) {
                    PantrixSurface {
                        PantrixButton(String(localized: "Save"), tagKey: "save_in_dark_part") {}
                            .padding(theme.spacing.md)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        PantrixText(String(localized: "Events reported: \(counter.count)"), tagKey: "reported")
        if let last = counter.last {
            PantrixText(
                String(localized: "Last event: \("\(last.component) · \(last.action)")"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "last_event"
            )
        }
    }
}

/// Counts the events the components report.
@Observable
private final class EventCounter: PantrixAnalytics {
    private(set) var count = 0
    private(set) var last: PantrixUIEvent?

    func track(_ event: PantrixUIEvent) {
        count += 1
        last = event
    }
}

/// The same controls, first at the page's density and then in a `compact` part: for a compact table or a toolbar. The
/// inner theme is given only `density`. Density scales the air: the spacing and the heights. The colours and the
/// language are the outer theme's.
///
/// The density is applied once, not on top of the outer one: even while the app's density is "Spacious", the compact
/// part's spacing is the spacing of `compact`. Change the density in "Settings" and look at the lines.
///
/// The touch target stands apart: `spacious` makes it larger, `compact` does not make it smaller. The platform's value
/// is a floor; in a compact part too, the place a finger presses gets no smaller.
private struct NestedThemeDensePartSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(String(localized: "At the page's density"))
        Controls(tagKey: "page_density")
        PantrixText("compact")
        PantrixTheme(density: .compact) {
            Controls(tagKey: "compact")
            ThemeValueLines(tagKey: "dense_part", outer: theme)
        }
    }
}

/// A part in the language the app does not speak: English while the app is Turkish, Turkish while it is English. The
/// inner theme is given only `locale`: what the components say by themselves ("Loading", "Close") is in that language.
/// In the lines, the language and the component's own text have changed; the colours, the density and the rest are the
/// outer theme's.
///
/// The theme does not translate the texts the app writes itself: the names of the lines stayed in the app's language.
private struct NestedThemeOtherLanguageSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        // The part is not in the language of what is around it: its language is picked by that.
        PantrixTheme(locale: theme.locale.language == "en" ? .turkish : .english) {
            ThemeValueLines(tagKey: "language_part", outer: theme)
        }
    }
}

/// The reading direction comes from the language: the theme tells what is inside it the direction of the language it is
/// given. `PantrixLocale.arabic` is written from right to left; in this part the row starts on the right, and the
/// "First" button stands there. The row and the buttons were given no direction: a component does not look at the
/// language, it reads the direction from where the theme says it, SwiftUI's `layoutDirection`.
///
/// Because a theme is not a layout, it is the layouts inside it that read the direction: the column starts its rows
/// from the right, and the row its buttons. The line at the bottom writes the theme's language and the reading
/// direction at that point.
private struct NestedThemeRightToLeftSample: View {
    var body: some View {
        PantrixTheme(locale: .arabic) { RightToLeftPart() }
    }
}

private struct RightToLeftPart: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            HStack(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "First"), tagKey: "rtl_first") {}
                PantrixButton(String(localized: "Second"), variant: .outline, tagKey: "rtl_second") {}
            }
            PantrixText(
                String(localized: "Language: \(theme.locale.languageTag) · Direction: \("\(direction)")"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "rtl_part"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A theme that is given `colors` gives that set to what is inside it. Here the outer theme's colours are taken and
/// only the `primary` role is replaced, by the app's own purple. The buttons and the chip in the part were given no
/// colour; whatever reads `primary` gets the purple.
///
/// The density, the language and the rest are the outer theme's: the controls in the two rows differ only in their
/// colours.
private struct NestedThemeOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var colors: PantrixColors {
        var colors = theme.colors
        colors.primary = theme.ownColor
        return colors
    }

    var body: some View {
        PantrixText(String(localized: "In the page's colours"))
        Controls(tagKey: "page_colors")
        PantrixText(String(localized: "In a theme whose primary role has changed"))
        PantrixTheme(colors: colors) { Controls(tagKey: "own_colors") }
    }
}

/// What the inner theme holds is laid out by the layout the theme stands in: the theme puts no box in between. "Next"
/// and "Finish" are inside a theme, but they stand in the same `HStack` as "Back", side by side, and the `HStack` gives
/// the gaps between them.
///
/// Only the inner theme's two buttons are compact.
private struct NestedThemeNoLayoutOfItsOwnSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Back"), variant: .outline, tagKey: "row_back") {}
            PantrixTheme(density: .compact) {
                PantrixButton(String(localized: "Next"), tagKey: "row_next") {}
                PantrixButton(String(localized: "Finish"), tagKey: "row_finish") {}
            }
        }
    }
}

/// A brand's look in one place: a `PantrixDesignPreset` gives its colours (light and dark), its type, its shapes and
/// its component settings. `PantrixTheme(preset: Harbor())` puts the section in that brand; the rest, the language, the
/// density, the events, is the outer theme's. The section is as dark as what is around it: on a dark page it is drawn
/// in the brand's dark colours.
///
/// The brand's colours are read outside a theme too: `Harbor().colors(dark:)` gives the brand's set, for a widget or a
/// notification. The line underneath is its primary colour.
private struct NestedThemePresetSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixTheme(preset: Harbor()) { BrandPart(title: Harbor().name, tagKey: "preset") }
        theme.shapes.full.fill(Harbor().colors(dark: theme.isDark).primary.color).frame(height: 4)
    }
}

/// The reader chooses the dark or the light theme in the app's own setting: `darkTheme` puts the preset in its colours
/// for it. Whatever the system's mode says, the part is as dark as was chosen.
///
/// The outermost theme, at the app's root, makes what the system draws follow that choice too: the status bar, the
/// keyboard and the system's own controls. The theme here stands inside, and leaves them alone. An app that sets them
/// itself gives its outermost theme `followSystemBars: false`.
private struct NestedThemeChosenDarkSample: View {
    @State private var isDark = true

    var body: some View {
        PantrixSwitchButton(checked: $isDark, label: String(localized: "Dark theme"), tagKey: "chosen_dark")
        PantrixTheme(preset: Harbor(), darkTheme: isDark) {
            BrandPart(title: isDark ? String(localized: "Dark") : String(localized: "Light"), tagKey: "chosen")
        }
    }
}

/// All of the theme's values are one value of the environment, `pantrixTheme`: every example here reads it as `theme`.
/// What changes from one part of a screen to the next has a value of its own beside it: the text a part is set in, the
/// colour a fill tells, the window a part is in, the clock.
///
/// A theme fits the values it gives to each other and scales the spacing by the density. That is why a part is changed
/// with a theme inside another and not by writing into the environment: the button underneath stands in one that was
/// given only `shapes`.
private struct NestedThemeLocalsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTextStyle) private var base
    @Environment(\.pantrixWindow) private var window

    private var lines: [String] {
        [
            "theme.typography · body \(Int(theme.typography.body.size ?? 0)) pt",
            "theme.spacing · lg \(theme.spacing.lg.formatted()) pt",
            "theme.elevation · lg \(theme.elevation.lg.formatted()) pt",
            "theme.motion · normal \(theme.motion.normal.formatted()) s",
            "theme.density · \(theme.density)",
            "theme.locale · \(theme.locale.languageTag)",
            "theme.strings · \(theme.strings.close)",
            "pantrixTextStyle · \(Int(base.size ?? 0)) pt",
            "pantrixWindow · \(window.widthClass)"
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines, id: \.self) {
                PantrixText($0, style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
        PantrixTheme(shapes: .pill) {
            PantrixButton(String(localized: "Only its shapes are pills"), variant: .outline, tagKey: "pill_preview") {}
        }
    }
}

/// A screen's preview: `PantrixPreviewTheme` fixes the dark, the window and the clock, and the app's theme, here the
/// Harbor preset, goes inside it and keeps them. The part is dark, at noon on 24 October 2026: the same whatever device
/// draws it. A `#Preview` writes the same lines; a screenshot test draws the same state in `PantrixTestTheme`.
private struct NestedThemePreviewSample: View {
    /// Noon on 24 October 2026, wherever it is read.
    private static let clock = PantrixClock(
        now: { Date(timeIntervalSince1970: 1_792_843_200) },
        utcOffset: { _ in 0 }
    )

    var body: some View {
        PantrixPreviewTheme(dark: true, clock: Self.clock) {
            PantrixTheme(preset: Harbor()) { TodayPart() }
        }
    }
}

private struct TodayPart: View {
    @Environment(\.pantrixClock) private var clock

    var body: some View { BrandPart(title: "\(clock.today())", tagKey: "preview") }
}

/// A part of a screen in a brand's look, on its own ground.
private struct BrandPart: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let tagKey: String

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(title, style: theme.typography.title)
                Controls(tagKey: tagKey)
            }
            .padding(theme.spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A few controls that show what a theme changes: two buttons and a chip.
private struct Controls: View {
    @Environment(\.pantrixTheme) private var theme
    let tagKey: String

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Confirm"), tagKey: "confirm_\(tagKey)") {}
            PantrixButton(String(localized: "Cancel"), variant: .outline, tagKey: "cancel_\(tagKey)") {}
            PantrixChip(String(localized: "Filter"), tagKey: "filter_\(tagKey)") {}
        }
    }
}

/// The theme's values at this point, line by line. Beside those of an outer theme, a line that differs is marked
/// "(changed)": what the inner theme changed, and what it took from the outer one.
private struct ThemeValueLines: View {
    @Environment(\.pantrixTheme) private var theme
    let tagKey: String
    var outer: PantrixThemeValues?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            line(String(localized: "Colours"), "colors") {
                $0.isDark ? String(localized: "Dark") : String(localized: "Light")
            }
            line(String(localized: "Density"), "density") { "\($0.density)" }
            line(String(localized: "Spacing (spacing.md)"), "spacing") { "\($0.spacing.md.formatted()) pt" }
            line(String(localized: "Touch target"), "touch_target") { "\($0.platform.minTouchTarget.formatted()) pt" }
            line(String(localized: "Language"), "language") { $0.locale.languageTag }
            line(String(localized: "The component's own text"), "loading") { $0.strings.loading }
        }
    }

    private func line(_ name: String, _ key: String, _ value: (PantrixThemeValues) -> String) -> some View {
        let now = value(theme)
        let isChanged = outer.map { value($0) != now } ?? false
        return PantrixText(
            isChanged ? String(localized: "\(name): \(now) (changed)") : "\(name): \(now)",
            style: theme.typography.footnote,
            color: isChanged ? theme.colors.textPrimary : theme.colors.textSecondary,
            tagKey: "\(tagKey)_\(key)"
        )
    }
}

/// A brand's preset: a sea blue for its main colour, headings in Poppins, small corners, and buttons with small ones.
private nonisolated struct Harbor: PantrixDesignPreset {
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
        return colors
    }

    func typography() -> PantrixTypography {
        PantrixTypography(family: .typeface(.standard), headingFamily: .typeface(.poppins))
    }

    func shapes() -> PantrixShapes { PantrixShapes(md: .rounded(4), lg: .rounded(6), xl: .rounded(8)) }

    func componentOverrides() -> PantrixComponentTokenOverrides {
        PantrixComponentTokenOverrides(shapes: ["button.shape": .small])
    }
}
