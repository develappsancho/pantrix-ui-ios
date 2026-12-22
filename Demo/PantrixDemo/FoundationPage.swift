import PantrixFoundation
import SwiftUI

/// What the components stand on: the theme's colours, type, shapes and icons, the window, the words and the services.
struct FoundationPage: View {
    @State private var isDark: Bool?
    @State private var density = PantrixDensity.comfortable
    @State private var locale: PantrixLocale?

    var body: some View {
        PantrixTheme(
            darkTheme: isDark,
            density: density,
            locale: locale,
            diagnostics: .log
        ) {
            PantrixTestScope("Foundation") {
                Sections(isDark: $isDark, density: $density, locale: $locale)
            }
        }
    }
}

private struct Sections: View {
    @Binding var isDark: Bool?
    @Binding var density: PantrixDensity
    @Binding var locale: PantrixLocale?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.xl) {
                Text(verbatim: "Pantrix UI").pantrixTextStyle(theme.typography.display)
                Choices(isDark: $isDark, density: $density, locale: $locale)
                Part("Window") { WindowFacts() }
                Part("Colours") { Colours() }
                Part("Type") { TypeScale() }
                Part("Icons") { Icons() }
                Part("Shapes and shadows") { Surfaces() }
                Part("Words") { Words() }
                Part("Services") { Services() }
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
private struct Choices: View {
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
private struct Part<Content: View>: View {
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

private struct Colours: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        let roles = zip(["primary", "success", "info", "warning", "danger", "neutral"], colors.roles)
        VStack(spacing: theme.spacing.xs) {
            ForEach(Array(roles), id: \.0) { name, role in
                HStack(spacing: theme.spacing.xs) {
                    Swatch(name: name, fill: role.color, content: role.onColor)
                    Swatch(name: name, fill: role.container, content: role.onContainer)
                }
            }
            HStack(spacing: 0) {
                ForEach(colors.chart.indices, id: \.self) { colors.chartColor($0).frame(height: 24) }
            }
            .clipShape(theme.shapes.md)
        }
    }
}

private struct Swatch: View {
    let name: String
    let fill: Color
    let content: Color
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        Text(verbatim: name)
            .frame(maxWidth: .infinity, minHeight: 36)
            .foregroundStyle(content)
            .background(fill, in: theme.shapes.md)
    }
}

private struct TypeScale: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            ForEach(PantrixTypeRole.allCases, id: \.self) { role in
                Text(verbatim: "\(role) ıİğŞ 0123").pantrixTextStyle(theme.typography[role])
                    .background(theme.colors.neutral.container)
            }
        }
    }
}

private struct Icons: View {
    @Environment(\.pantrixTheme) private var theme

    private let icons: [PantrixVector] = [
        PantrixIcons.check, PantrixIcons.search, PantrixIcons.chevronForward, PantrixIcons.info, PantrixIcons.copy,
        PantrixIcons.warning, PantrixIcons.calendar
    ]

    var body: some View {
        ForEach([theme.iconSizes.sm, theme.iconSizes.xl, 40], id: \.self) { size in
            HStack(spacing: theme.spacing.md) {
                ForEach(icons, id: \.self) { icon in
                    icon.fill(theme.colors.onSurface).frame(width: size, height: size)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct Surfaces: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let steps: [(PantrixShapeRole, PantrixShadowRole)] = [
            (.extraSmall, .extraSmall), (.small, .small), (.medium, .medium), (.large, .large),
            (.extraLarge, .extraLarge)
        ]
        HStack(spacing: theme.spacing.lg) {
            ForEach(steps, id: \.0) { shape, shadow in
                let outline = theme.shape(.role(shape))
                outline.fill(theme.colors.surface)
                    .frame(height: 56)
                    .pantrixShadow(theme.shadow(.role(shadow)), in: outline)
            }
        }
        .accessibilityHidden(true)
        PressableRow()
    }
}

/// A row of an app's own, pressed and focused as the library's are.
private struct PressableRow: View {
    @Environment(\.pantrixTheme) private var theme
    @FocusState private var isFocused: Bool
    @State private var presses = 0

    var body: some View {
        Button {
            presses += 1
        } label: {
            Text("Presses: \(presses) (⌘K)")
                .frame(maxWidth: .infinity)
                .minTouchTarget(theme.platform.minTouchTarget)
                .background(theme.colors.surface, in: theme.shapes.lg)
        }
        .buttonStyle(PantrixPressIndication(shape: theme.shapes.lg))
        .focused($isFocused)
        .focusRing(
            isFocused,
            shape: theme.shapes.lg,
            color: theme.colors.focusRing,
            width: theme.platform.focusRingWidth
        )
        .onShortcut(PantrixShortcut("k", command: true), title: String(localized: "Press the row")) { presses += 1 }
        .pantrixTestTag("Row_press")
    }
}

private struct WindowFacts: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let size = window.size
        let facts = [
            "\(Int(size.width)) × \(Int(size.height))", "\(window.widthClass) / \(window.heightClass)",
            "folds: \(window.posture.folds.count), book: \(window.posture.isBook), "
                + "tabletop: \(window.posture.isTabletop)",
            "panes: \(window.paneCount(maxPanes: 3)), vertical bar: \(window.verticalBar != nil)"
        ]
        Text(verbatim: facts.joined(separator: "\n")).pantrixTestTag("Text_window")
    }
}

private struct Words: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixToday { today in
            let lines = [
                strings.longDate(day: today.day, month: today.month, year: today.year),
                "\(strings.decimal(1_234_567.891))   \(strings.compact(1_250_000))   \(strings.percent(0.256))",
                strings.timeWords.ago(2, .hours, approximate: true),
                strings.list([strings.search, strings.close, strings.back])
            ]
            Text(verbatim: lines.joined(separator: "\n"))
        }
    }
}

private struct Services: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.pantrixShareSheet) private var shareSheet
    @Environment(\.pantrixFilePicker) private var picker
    @Environment(\.pantrixFileSaver) private var saver
    @State private var answer = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            Button("Play a haptic") { theme.haptics.perform(.success) }.pantrixTestTag("Button_haptic")
            Button("Copy") { run { "\(await clipboard.copyText("Pantrix UI"))" } }.pantrixTestTag("Button_copy")
            Button("Share") { run { "\(await shareSheet?.share("Pantrix UI", title: nil) ?? .failed)" } }
                .pantrixTestTag("Button_share")
            Button("Choose files") { run { names(await picker?.pick(.init(multiple: true))) } }
                .pantrixTestTag("Button_files")
            Button("Choose photos") { run { names(await picker?.pick(.init(accept: [.images]))) } }
                .pantrixTestTag("Button_photos")
            Button("Save a file") {
                let file = PantrixFile(name: "Pantrix.txt", data: Data("Pantrix UI".utf8))
                run { "\(await saver?.save(file) ?? .failed)" }
            }
            .pantrixTestTag("Button_save")
            Text(verbatim: answer).pantrixTestTag("Text_answer")
        }
    }

    private func run(_ service: @escaping () async -> String) { Task { answer = await service() } }

    private func names(_ files: [PantrixFile]?) -> String {
        (files ?? []).map { "\($0.name) \($0.size.map(theme.strings.fileSize) ?? "")" }.joined(separator: ", ")
    }
}

#Preview { FoundationPage() }
