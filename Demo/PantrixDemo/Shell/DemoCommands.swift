import PantrixComponents
import PantrixFoundation
import SwiftUI

extension View {
    /// Every page and what the app can do, a few letters away: ⌘K opens them.
    func demoCommands() -> some View { modifier(DemoCommands()) }
}

private struct DemoCommands: ViewModifier {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoNavigator.self) private var navigator
    @Environment(DemoSettings.self) private var settings

    func body(content: Content) -> some View {
        @Bindable var navigator = navigator
        content
            .onShortcut(PantrixShortcut("k", command: true), title: String(localized: "Go to a page")) {
                navigator.isShowingCommands = true
            }
            .pantrixCommandPalette(
                visible: $navigator.isShowingCommands,
                commands: places + looks + pages,
                tagKey: "demo"
            ) { run($0.key) }
    }

    private var places: [PantrixCommand] {
        DemoSection.allCases.map {
            PantrixCommand(key: "go-\($0.route.key)", label: $0.title, group: String(localized: "Sections"))
        }
    }

    private var looks: [PantrixCommand] {
        let group = String(localized: "Appearance")
        return [
            PantrixCommand(
                key: "switch-theme",
                label: theme.isDark
                    ? String(localized: "Switch to the light theme") : String(localized: "Switch to the dark theme"),
                group: group,
                keywords: ["tema", "theme", "koyu", "dark", "açık", "light"]
            ),
            PantrixCommand(
                key: "switch-language",
                label: settings.language.other.title,
                group: group,
                keywords: ["dil", "language"]
            )
        ]
    }

    private var pages: [PantrixCommand] {
        DemoPage.allCases.map { PantrixCommand(key: $0.key, label: $0.title, group: $0.category.title) }
    }

    private func run(_ key: String) {
        switch key {
        case "switch-theme": settings.appearance = theme.isDark ? .light : .dark
        case "switch-language": settings.language = settings.language.other
        default:
            let route = key.hasPrefix("go-") ? String(key.dropFirst(3)) : key
            DemoRoute(key: route).map(navigator.go)
        }
    }
}
