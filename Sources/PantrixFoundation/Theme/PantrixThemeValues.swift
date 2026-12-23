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
    /// What a theme comes to.
    struct Values: Sendable {
        var colors = PantrixColors.light
        var typography = PantrixTypography.standard
        var density = PantrixDensity.comfortable
        var shapes = PantrixShapes()
        var motion = PantrixMotion()
        var iconSizes = PantrixIconSizes()
        var shadows = PantrixShadows()
        var elevation = PantrixElevation()
        var locale = PantrixLocale.english
        var strings = PantrixStrings.english
        var componentOverrides = PantrixComponentTokenOverrides.none
        var styles = PantrixStyles.none
        var testTagPolicy = PantrixTestTagPolicy.stable
        var analytics: any PantrixAnalytics = PantrixNoAnalytics()
        var haptics: any PantrixHaptics = PantrixNoHaptics()
        var diagnostics: any PantrixDiagnostics = PantrixNoDiagnostics()

        /// What the theme was given before the density scaled it: a theme inside this one scales it by its own, and not
        /// twice.
        var spacing = PantrixSpacing()
        var layouts = PantrixLayouts()
        var platform = PantrixPlatform()
        var preset: (any PantrixDesignPreset)?
    }

    /// The values in one place, which every view that reads the theme points at. There are hundreds of them, and a view
    /// that held them itself would copy them all each time it is made.
    private final class Storage: Sendable {
        let values: Values

        init(_ values: Values) { self.values = values }
    }

    private let storage: Storage

    init(_ values: Values = Values()) { storage = Storage(values) }

    /// Pantrix's own theme.
    static let standard = PantrixThemeValues()

    var values: Values { storage.values }

    /// The colour roles.
    public var colors: PantrixColors { storage.values.colors }
    /// The type scale.
    public var typography: PantrixTypography { storage.values.typography }
    /// The interface density.
    public var density: PantrixDensity { storage.values.density }
    /// The brand's corners.
    public var shapes: PantrixShapes { storage.values.shapes }
    /// The durations and the curves things move with.
    public var motion: PantrixMotion { storage.values.motion }
    /// The icon size scale.
    public var iconSizes: PantrixIconSizes { storage.values.iconSizes }
    /// The shadow scale.
    public var shadows: PantrixShadows { storage.values.shadows }
    /// The elevation scale.
    public var elevation: PantrixElevation { storage.values.elevation }
    /// The language the components speak.
    public var locale: PantrixLocale { storage.values.locale }
    /// The components' own words.
    public var strings: PantrixStrings { storage.values.strings }
    /// The brand's changes to the components' styles.
    public var componentOverrides: PantrixComponentTokenOverrides { storage.values.componentOverrides }
    /// The theme's and the enclosing views' changes to the components' styles.
    public var styles: PantrixStyles { storage.values.styles }
    /// Whether the components carry their automation tags.
    public var testTagPolicy: PantrixTestTagPolicy { storage.values.testTagPolicy }
    /// Where the components tell what a person did with them.
    public var analytics: any PantrixAnalytics { storage.values.analytics }
    /// What plays the components' haptics.
    public var haptics: any PantrixHaptics { storage.values.haptics }
    /// What takes the findings of the checks of the running screen.
    public var diagnostics: any PantrixDiagnostics { storage.values.diagnostics }

    /// The spacing scale, at the theme's density.
    public var spacing: PantrixSpacing { storage.values.spacing.scaled(by: density.scale) }

    /// iOS's conventions the components follow, at the theme's density.
    public var platform: PantrixPlatform { storage.values.platform.scaled(by: density) }

    /// Whether the theme is a dark one.
    public var isDark: Bool { colors.isDark }

    /// The page's grid in a window, at the theme's density.
    ///
    /// - Parameter window: The window, `@Environment(\.pantrixWindow)`.
    public func layout(for window: PantrixWindow) -> PantrixLayout {
        storage.values.layouts.forWidth(window.widthClass).scaled(by: density.scale)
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
    @Entry public internal(set) var pantrixTheme = PantrixThemeValues.standard

    /// The theme around, or nil outside one.
    @Entry var pantrixThemeAround: PantrixThemeValues?
}

extension PantrixThemeValues.Values {
    /// Whether two themes come to the same, so that the views that read one need not be drawn again for the other.
    func isSame(as other: Self) -> Bool {
        colors == other.colors && typography == other.typography && density == other.density
            && shapes == other.shapes && motion == other.motion && iconSizes == other.iconSizes
            && shadows == other.shadows && elevation == other.elevation && locale == other.locale
            && strings == other.strings && componentOverrides == other.componentOverrides && styles == other.styles
            && testTagPolicy == other.testTagPolicy && spacing == other.spacing && layouts == other.layouts
            && platform == other.platform && isOne(analytics, other.analytics) && isOne(haptics, other.haptics)
            && isOne(diagnostics, other.diagnostics) && isOne(preset, other.preset)
    }

    /// Whether two services are one: the same object, equal values, or two of a type that holds nothing.
    private func isOne(_ first: Any?, _ second: Any?) -> Bool {
        guard let first, let second else { return first == nil && second == nil }
        guard type(of: first) == type(of: second) else { return false }
        if type(of: first) is AnyClass { return first as AnyObject === second as AnyObject }
        if let first = first as? AnyHashable { return first == second as? AnyHashable }
        func size<Value>(of value: Value) -> Int { MemoryLayout<Value>.size }
        return size(of: first) == 0
    }
}
