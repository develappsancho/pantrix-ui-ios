import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The buttons in every page's bar: the language, the theme, and the typeface with the reading direction. They are
/// tagged by the page they are on, since two pages are on the screen while one goes over the other.
struct DemoBarButtons: View {
    let page: String

    var body: some View {
        PantrixTestScope(page) {
            LanguageButton()
            ThemeButton()
            AppearanceMenu()
        }
    }
}

private struct LanguageButton: View {
    @Environment(DemoSettings.self) private var settings

    var body: some View {
        let label = String(localized: "Switch to Turkish")
        PantrixTooltip(label) {
            PantrixButton(
                settings.language.other.rawValue.uppercased(),
                variant: .text,
                size: .small,
                accessibilityLabel: label,
                tagKey: "language"
            ) { settings.language = settings.language.other }
        }
    }
}

private struct ThemeButton: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoSettings.self) private var settings

    var body: some View {
        let label =
            theme.isDark
            ? String(localized: "Switch to the light theme") : String(localized: "Switch to the dark theme")
        PantrixTooltip(label) {
            PantrixIconButton(theme.isDark ? .sun : .moon, accessibilityLabel: label, tagKey: "theme") {
                settings.appearance = theme.isDark ? .light : .dark
            }
        }
    }
}

private struct AppearanceMenu: View {
    @Environment(DemoSettings.self) private var settings
    @State private var isOpen = false

    var body: some View {
        let label = String(localized: "Typeface and direction")
        PantrixMenu(visible: $isOpen, alignment: .end, tagKey: "appearance") {
            PantrixTooltip(label) {
                PantrixIconButton(.letters, accessibilityLabel: label, tagKey: "appearance") { isOpen = true }
            }
        } content: {
            ForEach(DemoTypeface.allCases, id: \.self) { typeface in
                PantrixMenuItem(
                    typeface.title,
                    icon: settings.typeface == typeface ? .check : nil,
                    tagKey: "font_\(typeface.rawValue)"
                ) { settings.typeface = typeface }
            }
            PantrixHorizontalDivider()
            PantrixMenuItem(
                settings.isRightToLeft
                    ? String(localized: "Write left to right") : String(localized: "Write right to left"),
                tagKey: "direction"
            ) { settings.isRightToLeft.toggle() }
        }
    }
}
