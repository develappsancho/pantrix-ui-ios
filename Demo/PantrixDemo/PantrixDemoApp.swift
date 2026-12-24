import PantrixFoundation
import SwiftUI

/// The demo: a page for each of the library's components and foundations, in Turkish and English.
///
/// The components' own pages come once all of them are written; until then each group of them has one.
@main
struct PantrixDemoApp: App {
    @State private var settings = DemoSettings()
    /// The page that was open last, or the one a launch asks for: `-page dates`.
    @AppStorage("page") private var page = "elements"

    var body: some Scene {
        WindowGroup {
            PantrixTheme(
                darkTheme: settings.isDark,
                density: settings.density,
                locale: settings.locale,
                diagnostics: .log
            ) {
                TabView(selection: $page) {
                    Tab("Elements", systemImage: "square.on.circle", value: "elements") {
                        PantrixTestScope("Elements") { ElementsPage() }
                    }
                    Tab("Fields", systemImage: "character.cursor.ibeam", value: "fields") {
                        PantrixTestScope("Fields") { FieldsPage() }
                    }
                    Tab("Containers", systemImage: "rectangle.3.group", value: "containers") {
                        PantrixTestScope("Containers") { ContainersPage() }
                    }
                    Tab("Overlays", systemImage: "square.on.square", value: "overlays") {
                        PantrixTestScope("Overlays") { OverlaysPage() }
                    }
                    Tab("Dates", systemImage: "calendar", value: "dates") {
                        PantrixTestScope("Dates") { DatesPage() }
                    }
                    Tab("Data", systemImage: "tablecells", value: "data") {
                        PantrixTestScope("Data") { DataPage() }
                    }
                    Tab("Charts", systemImage: "chart.xyaxis.line", value: "charts") {
                        PantrixTestScope("Charts") { ChartsPage() }
                    }
                    Tab("Foundation", systemImage: "square.3.layers.3d", value: "foundation") {
                        PantrixTestScope("Foundation") { FoundationPage() }
                    }
                }
            }
            .environment(settings)
        }
    }
}
