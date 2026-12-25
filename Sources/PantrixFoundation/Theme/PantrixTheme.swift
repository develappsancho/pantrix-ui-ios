import SwiftUI

/// Everything inside it is drawn in a theme: put it round an app's content, once.
///
/// ```swift
/// WindowGroup {
///     PantrixTheme { ContentView() }
/// }
/// ```
///
/// What it is not given is Pantrix's own, light or dark as the system is, in the app's language where Pantrix has its
/// words and in English elsewhere. A theme inside another takes from that one whatever it is not given:
/// `PantrixTheme(density: .compact)` round one part of a screen makes that part denser and changes nothing else.
///
/// A view reads it with `@Environment(\.pantrixTheme)`.
public struct PantrixTheme<Content: View>: View {
    @Environment(\.pantrixThemeAround) private var around
    @State private var kept = KeptTheme()
    @Environment(\.pantrixWindowRoot) private var root
    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.locale) private var systemLocale
    @Environment(\.accessibilityReduceMotion) private var systemReducesMotion
    @Environment(\.colorSchemeContrast) private var systemContrast

    private let preset: (any PantrixDesignPreset)?
    private let darkTheme: Bool?
    private let given: Given
    private let window: PantrixWindow?
    private let breakpoints: PantrixBreakpoints?
    private let followSystemBars: Bool
    private let content: Content

    /// What a theme is given, each part nil where it is not.
    private struct Given {
        var colors: PantrixColors?
        var typography: PantrixTypography?
        var density: PantrixDensity?
        var shapes: PantrixShapes?
        var motion: PantrixMotion?
        var spacing: PantrixSpacing?
        var elevation: PantrixElevation?
        var platform: PantrixPlatform?
        var layouts: PantrixLayouts?
        var componentOverrides: PantrixComponentTokenOverrides?
        var styles: PantrixStyles?
        var locale: PantrixLocale?
        var strings: PantrixStrings?
        var testTagPolicy: PantrixTestTagPolicy?
        var analytics: (any PantrixAnalytics)?
        var haptics: (any PantrixHaptics)?
        var diagnostics: (any PantrixDiagnostics)?
        var iconSizes: PantrixIconSizes?
        var shadows: PantrixShadows?
    }

    /// Each part that is not given is the enclosing theme's, and outside one the preset's or Pantrix's own.
    ///
    /// - Parameters:
    ///   - preset: The brand's look: its colours, type, corners and changes to the components.
    ///   - darkTheme: Whether the theme is dark: as the theme around, or as the system, unless given. An app that lets
    ///     its reader choose gives it, and what the system draws in the window follows.
    ///   - colors: The colour roles, whatever the theme's tone.
    ///   - typography: The type scale.
    ///   - density: How much air the interface has.
    ///   - shapes: The brand's corners.
    ///   - motion: The durations and the curves. Unless given, nothing moves while the system asks for less motion.
    ///   - spacing: The spacing scale, before the density scales it.
    ///   - elevation: The elevation scale.
    ///   - platform: iOS's conventions the components follow: the touch target and the focus ring.
    ///   - window: The window the content is told it is in: the one it is drawn in unless given.
    ///   - breakpoints: The widths and the heights the window's classes start at, for the content and for what opens
    ///     over it: those of the window around, or `standard` ones, unless given.
    ///   - layouts: The page's grid at each width of the window.
    ///   - componentOverrides: The brand's changes to the components' styles, by path.
    ///   - styles: Changes to the components' styles.
    ///   - locale: The language the components speak and lay out in: the app's unless given.
    ///   - strings: The components' own words: Pantrix's pack for the language unless given.
    ///   - testTagPolicy: Whether the components carry their automation tags.
    ///   - analytics: Where the components tell what a person did with them: nowhere unless given.
    ///   - haptics: What plays the components' haptics: the device's own unless given.
    ///   - diagnostics: What takes the findings of the checks of the running screen: nothing is looked for unless
    ///     given.
    ///   - followSystemBars: Whether the status bar, the keyboard and the system's own sheets are as dark as the
    ///     outermost theme, where that is given `darkTheme` or `colors`. It asks SwiftUI for it with
    ///     `preferredColorScheme`, whose outermost call is the one that counts: a screen's own is not heard under the
    ///     theme.
    ///   - iconSizes: The icon size scale.
    ///   - shadows: The shadow scale.
    ///   - content: What is drawn in the theme.
    public init(
        preset: (any PantrixDesignPreset)? = nil,
        darkTheme: Bool? = nil,
        colors: PantrixColors? = nil,
        typography: PantrixTypography? = nil,
        density: PantrixDensity? = nil,
        shapes: PantrixShapes? = nil,
        motion: PantrixMotion? = nil,
        spacing: PantrixSpacing? = nil,
        elevation: PantrixElevation? = nil,
        platform: PantrixPlatform? = nil,
        window: PantrixWindow? = nil,
        breakpoints: PantrixBreakpoints? = nil,
        layouts: PantrixLayouts? = nil,
        componentOverrides: PantrixComponentTokenOverrides? = nil,
        styles: PantrixStyles? = nil,
        locale: PantrixLocale? = nil,
        strings: PantrixStrings? = nil,
        testTagPolicy: PantrixTestTagPolicy? = nil,
        analytics: (any PantrixAnalytics)? = nil,
        haptics: (any PantrixHaptics)? = nil,
        diagnostics: (any PantrixDiagnostics)? = nil,
        followSystemBars: Bool = true,
        iconSizes: PantrixIconSizes? = nil,
        shadows: PantrixShadows? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.preset = preset
        self.darkTheme = darkTheme
        self.window = window
        self.breakpoints = breakpoints
        self.followSystemBars = followSystemBars
        given = Given(
            colors: colors,
            typography: typography,
            density: density,
            shapes: shapes,
            motion: motion,
            spacing: spacing,
            elevation: elevation,
            platform: platform,
            layouts: layouts,
            componentOverrides: componentOverrides,
            styles: styles,
            locale: locale,
            strings: strings,
            testTagPolicy: testTagPolicy,
            analytics: analytics,
            haptics: haptics,
            diagnostics: diagnostics,
            iconSizes: iconSizes,
            shadows: shadows
        )
        self.content = content()
    }

    public var body: some View {
        let theme = kept.taking(theme)
        let themed =
            content
            .environment(\.pantrixTheme, theme)
            .environment(\.pantrixThemeAround, theme)
            .environment(\.pantrixTextStyle, theme.typography.label)
            .environment(\.layoutDirection, theme.locale.layoutDirection)
            // What the system draws in the content, a text's caret and its menus, is as dark as the theme.
            .environment(\.colorScheme, theme.isDark ? .dark : .light)
            .tint(theme.colors.primary.color)
        if around == nil || root == nil {
            // The outermost theme stands for the window its content is drawn in.
            WindowTheme(window: window, breakpoints: breakpoints) { themed.modifier(ThemeChecks(theme: theme)) }
                .preferredColorScheme(barScheme(of: theme))
        } else {
            themed
                .modifier(GivenWindow(window: window, breakpoints: breakpoints))
                .modifier(ThemeChecks(theme: theme))
        }
    }

    /// How dark the system's own bars are asked to be: as the theme, where the app chose how dark that is. Where it did
    /// not, the theme follows the device, and so do the bars.
    private func barScheme(of theme: PantrixThemeValues) -> ColorScheme? {
        guard followSystemBars, darkTheme != nil || given.colors != nil else { return nil }
        return theme.isDark ? .dark : .light
    }

    /// The theme this one comes to: what it is given over what the theme around has, over the preset's and Pantrix's
    /// own.
    private var theme: PantrixThemeValues.Values {
        var theme = around?.values ?? PantrixThemeValues.Values()
        let look = preset ?? around?.values.preset
        let isDark = darkTheme ?? around?.isDark ?? (systemScheme == .dark)
        theme.preset = look
        theme.colors = given.colors ?? colors(isDark: isDark, look: look)
        theme.typography = given.typography ?? preset?.typography() ?? theme.typography
        theme.shapes = given.shapes ?? preset?.shapes() ?? theme.shapes
        theme.componentOverrides = given.componentOverrides ?? preset?.componentOverrides() ?? theme.componentOverrides
        theme.density = given.density ?? theme.density
        theme.motion = given.motion ?? around?.motion ?? PantrixMotion(reduceMotion: systemReducesMotion)
        theme.spacing = given.spacing ?? theme.spacing
        theme.elevation = given.elevation ?? theme.elevation
        theme.platform =
            given.platform ?? around?.values.platform ?? .of(highContrast: systemContrast == .increased)
        theme.layouts = given.layouts ?? theme.layouts
        theme.styles = given.styles ?? theme.styles
        theme.testTagPolicy = given.testTagPolicy ?? theme.testTagPolicy
        theme.analytics = given.analytics ?? theme.analytics
        theme.haptics = given.haptics ?? around?.haptics ?? .system
        theme.diagnostics = given.diagnostics ?? theme.diagnostics
        theme.iconSizes = given.iconSizes ?? theme.iconSizes
        theme.shadows = given.shadows ?? theme.shadows
        let locale = given.locale ?? around?.locale ?? PantrixLocale(systemLocale)
        // The words around are kept where the language is: a pack of an app's own is not another language's.
        let kept = around.flatMap { $0.locale == locale ? $0.strings : nil }
        theme.strings = given.strings ?? kept ?? .forLocale(locale)
        theme.locale = locale
        return theme
    }

    private func colors(isDark: Bool, look: (any PantrixDesignPreset)?) -> PantrixColors {
        // A theme that names a preset takes its colours; another keeps the ones around while they are of the same tone.
        if preset == nil, let around, around.isDark == isDark { return around.colors }
        return look?.colors(dark: isDark) ?? (isDark ? .dark : .light)
    }
}

/// The theme that was given to the content last. One that comes to the same is that one: a theme that is drawn again
/// for its content's sake draws none of the views that read it.
final class KeptTheme {
    private var last: PantrixThemeValues?

    func taking(_ values: PantrixThemeValues.Values) -> PantrixThemeValues {
        if let last, last.values.isSame(as: values) { return last }
        let next = PantrixThemeValues(values)
        last = next
        return next
    }
}

/// Reads the window for a theme that has none around it, and offers the system's own services over it.
private struct WindowTheme<Content: View>: View {
    @State private var root = PantrixWindowRoot()
    @Environment(\.pantrixFilePicker) private var filePicker
    @Environment(\.pantrixFileSaver) private var fileSaver
    @Environment(\.pantrixShareSheet) private var shareSheet
    let window: PantrixWindow?
    let breakpoints: PantrixBreakpoints?
    @ViewBuilder let content: Content

    var body: some View {
        let window = (window ?? root.reading).classed(by: breakpoints)
        content
            .environment(\.pantrixWindowRoot, root)
            .environment(\.pantrixWindow, window)
            .environment(\.windowAround, window)
            .environment(\.pantrixFilePicker, filePicker ?? SystemFilePicker(root: root))
            .environment(\.pantrixFileSaver, fileSaver ?? SystemFileSaver(root: root))
            .environment(\.pantrixShareSheet, shareSheet ?? SystemShareSheet(root: root))
            .readingTheWindow(into: root)
    }
}

/// Tells the content of a theme inside another the window that theme was given, or the one around in classes of its
/// own.
private struct GivenWindow: ViewModifier {
    let window: PantrixWindow?
    let breakpoints: PantrixBreakpoints?
    @Environment(\.pantrixWindow) private var around
    @Environment(\.windowAround) private var windowAround

    func body(content: Content) -> some View {
        content
            .environment(\.pantrixWindow, (window ?? around).classed(by: breakpoints))
            // What opens over the content stands in the whole window, whose classes are the content's.
            .environment(\.windowAround, windowAround?.classed(by: breakpoints))
    }
}

extension PantrixWindow {
    /// The same window in other classes, or as it is where none are given.
    fileprivate func classed(by breakpoints: PantrixBreakpoints?) -> PantrixWindow {
        var window = self
        window.breakpoints = breakpoints ?? window.breakpoints
        return window
    }
}

/// Measures the theme's own colours, and looks whether it has words in its language, while the diagnostics are on.
private struct ThemeChecks: ViewModifier {
    let theme: PantrixThemeValues
    @Environment(\.pantrixTestScope) private var screen

    func body(content: Content) -> some View {
        content.background {
            if theme.diagnostics.isOn {
                Color.clear
                    .suspecting((theme.colors.suspicions(screen: screen) + wordless).map(\.ofNoPlace))
                    .environment(\.pantrixTheme, theme)
            }
        }
    }

    private var wordless: [Suspicion] {
        let language = theme.locale.language
        guard language != "en", theme.strings == .english else { return [] }
        return [
            Suspicion(
                key: "noStringsForLanguage \(language)",
                lasting: .zero,
                finding: PantrixFinding(
                    check: .noStringsForLanguage,
                    screen: screen,
                    message:
                        "The theme's language, \(language), has no strings of its own, and the components speak "
                        + "English in it. Give the theme strings in that language: PantrixTheme(strings: …).",
                    values: ["language": language]
                )
            )
        ]
    }
}
