import SwiftUI

/// The theme in effect: the colours, the type, the sizes and the words a view draws itself with.
///
/// ```swift
/// @Environment(\.pantrixTheme) private var theme
///
/// Text(total).pantrixTextStyle(theme.typography.title).padding(theme.spacing.lg)
/// ```
///
/// Outside a `PantrixTheme` it is Pantrix's own light one, in English.
public struct PantrixThemeValues: Sendable {
    /// The colour roles.
    public internal(set) var colors = PantrixColors.light
    /// The type scale.
    public internal(set) var typography = PantrixTypography.standard
    /// The interface density.
    public internal(set) var density = PantrixDensity.comfortable
    /// The brand's corners.
    public internal(set) var shapes = PantrixShapes()
    /// The durations and the curves things move with.
    public internal(set) var motion = PantrixMotion()
    /// The icon size scale.
    public internal(set) var iconSizes = PantrixIconSizes()
    /// The shadow scale.
    public internal(set) var shadows = PantrixShadows()
    /// The elevation scale.
    public internal(set) var elevation = PantrixElevation()
    /// The language the components speak.
    public internal(set) var locale = PantrixLocale.english
    /// The components' own words.
    public internal(set) var strings = PantrixStrings.english
    /// The brand's changes to the components' styles.
    public internal(set) var componentOverrides = PantrixComponentTokenOverrides.none
    /// The theme's and the enclosing views' changes to the components' styles.
    public internal(set) var styles = PantrixStyles.none
    /// Whether the components carry their automation tags.
    public internal(set) var testTagPolicy = PantrixTestTagPolicy.stable
    /// Where the components tell what a person did with them.
    public internal(set) var analytics: any PantrixAnalytics = PantrixNoAnalytics()
    /// What plays the components' haptics.
    public internal(set) var haptics: any PantrixHaptics = PantrixNoHaptics()
    /// What takes the findings of the checks of the running screen.
    public internal(set) var diagnostics: any PantrixDiagnostics = PantrixNoDiagnostics()

    /// What the theme was given before the density scaled it: a theme inside this one scales it by its own, and not
    /// twice.
    var spacingAsGiven = PantrixSpacing()
    var layoutsAsGiven = PantrixLayouts()
    var platformAsGiven = PantrixPlatform()
    var preset: (any PantrixDesignPreset)?

    init() {}

    /// The spacing scale, at the theme's density.
    public var spacing: PantrixSpacing { spacingAsGiven.scaled(by: density.scale) }

    /// iOS's conventions the components follow, at the theme's density.
    public var platform: PantrixPlatform { platformAsGiven.scaled(by: density) }

    /// Whether the theme is a dark one.
    public var isDark: Bool { colors.isDark }

    /// The page's grid in a window, at the theme's density.
    ///
    /// - Parameter window: The window, `@Environment(\.pantrixWindow)`.
    public func layout(for window: PantrixWindow) -> PantrixLayout {
        layoutsAsGiven.forWidth(window.widthClass).scaled(by: density.scale)
    }

    /// A component's style in effect: its preset, with the brand's, the theme's and the screen's changes on top, at the
    /// theme's density.
    ///
    /// - Parameters:
    ///   - key: The style's type.
    ///   - override: What one component changes over all of them, or nil.
    public func style<Style: PantrixStyleKey>(_ key: Style.Type, override: Style? = nil) -> Style {
        let own = override.map { styles + PantrixStyles($0) } ?? styles
        return key.resolve(componentOverrides: componentOverrides, styles: own, density: density)
    }

    /// The shape a style asks for, on the brand's scale.
    ///
    /// - Parameter spec: What the style asks for.
    public func shape(_ spec: PantrixShapeSpec) -> PantrixShape { spec.resolve(on: shapes) }

    /// The icon size a style asks for, on the theme's scale.
    ///
    /// - Parameter spec: What the style asks for.
    public func iconSize(_ spec: PantrixIconSizeSpec) -> CGFloat { spec.resolve(on: iconSizes) }

    /// The shadow a style asks for, on the theme's scale.
    ///
    /// - Parameter spec: What the style asks for.
    public func shadow(_ spec: PantrixShadowSpec) -> PantrixShadow { spec.resolve(on: shadows) }
}

extension EnvironmentValues {
    /// The theme in effect.
    @Entry public internal(set) var pantrixTheme = PantrixThemeValues()

    /// The theme around, or nil outside one.
    @Entry var pantrixThemeAround: PantrixThemeValues?
}
