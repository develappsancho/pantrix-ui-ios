import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's theme: Pantrix's, with the appearance, the typeface, the density and the reading direction of the
/// settings.
struct DemoTheme<Content: View>: View {
    @Environment(DemoSettings.self) private var settings
    @ViewBuilder let content: Content

    /// The language of the components' own words. Laid out from the right it is the same language, written the other
    /// way round: no language of the world, but the one to look at a mirrored component in.
    private var locale: PantrixLocale {
        let locale = settings.language.locale
        return settings.isRightToLeft ? PantrixLocale(locale.languageTag, layoutDirection: .rightToLeft) : locale
    }

    var body: some View {
        PantrixTheme(
            darkTheme: settings.appearance.isDark,
            typography: settings.typeface.typography,
            density: settings.density,
            locale: locale,
            diagnostics: settings.hasDiagnostics ? settings.findings : nil
        ) { content }
    }
}

extension PantrixTypeface {
    /// Poppins, from the app's own files.
    nonisolated static let poppins = PantrixTypeface(
        fonts: [("Regular", Font.Weight.regular), ("Medium", .medium), ("SemiBold", .semibold), ("Bold", .bold)]
            .compactMap { name, weight in
                Bundle.main.url(forResource: "Poppins-\(name)", withExtension: "ttf").map {
                    PantrixFont(resource: $0, weight: weight)
                }
            }
    )
}

/// The app's own colour in the examples: a purple that is in none of the theme's roles. Given to a component's
/// `colors`, it shows what those change; a role of the theme's would not tell whether it came from there or from the
/// component.
struct OwnColors {
    /// The purple as it reads on the ground it is on.
    static func color(isDark: Bool) -> PantrixColor {
        let violet = PantrixPalette.violet
        return isDark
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
}

extension PantrixThemeValues {
    /// The app's own purple, dark or light as the theme is.
    var ownColor: PantrixColor { OwnColors.color(isDark: isDark) }
}
