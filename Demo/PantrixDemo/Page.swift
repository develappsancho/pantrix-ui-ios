import PantrixFoundation
import SwiftUI

/// The theme the whole demo is drawn in, as a person sets it.
@Observable
final class DemoSettings {
    var isDark: Bool?
    var density = PantrixDensity.comfortable
    var locale: PantrixLocale?
}

/// A page of the demo: its parts one under the other, under the theme's own settings.
struct Page<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(DemoSettings.self) private var settings
    private let title: LocalizedStringKey
    private let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        @Bindable var settings = settings
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.xl) {
                Text(title).pantrixTextStyle(theme.typography.display).accessibilityAddTraits(.isHeader)
                Choices(isDark: $settings.isDark, density: $settings.density, locale: $settings.locale)
                content
            }
            .pantrixTextStyle(theme.typography.label)
            .padding(theme.layout(for: window).margin)
            .maxContentWidth(alignment: .center)
        }
        .foregroundStyle(theme.colors.textPrimary)
        .background(theme.colors.background)
    }
}

/// The theme's own settings, drawn with the system's controls until the library has its own.
struct Choices: View {
    @Binding var isDark: Bool?
    @Binding var density: PantrixDensity
    @Binding var locale: PantrixLocale?

    var body: some View {
        VStack(alignment: .leading) {
            Picker("Appearance", selection: $isDark) {
                Text("System").tag(Bool?.none)
                Text("Light").tag(Bool?.some(false))
                Text("Dark").tag(Bool?.some(true))
            }
            .pantrixTestTag("Picker_appearance")
            Picker("Density", selection: $density) {
                Text("Compact").tag(PantrixDensity.compact)
                Text("Comfortable").tag(PantrixDensity.comfortable)
                Text("Spacious").tag(PantrixDensity.spacious)
            }
            .pantrixTestTag("Picker_density")
            Picker("Language", selection: $locale) {
                Text("System").tag(PantrixLocale?.none)
                ForEach([PantrixLocale.english, .turkish, .arabic], id: \.self) {
                    Text(verbatim: $0.languageTag.uppercased()).tag(Optional($0))
                }
            }
            .pantrixTestTag("Picker_language")
        }
        .pickerStyle(.segmented)
    }
}

/// A part of the page under its title.
struct Part<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    private let title: LocalizedStringKey
    private let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            Text(title).pantrixTextStyle(theme.typography.title).accessibilityAddTraits(.isHeader)
            content
        }
    }
}
