import PantrixFoundation
import SwiftUI

/// The demo: a page for each of the library's components and foundations, in Turkish and English.
///
/// The components' own pages come once all of them are written; until then each group of them has one.
@main
struct PantrixDemoApp: App {
    @State private var settings = DemoSettings()

    var body: some Scene {
        WindowGroup {
            PantrixTheme(
                darkTheme: settings.isDark,
                density: settings.density,
                locale: settings.locale,
                diagnostics: .log
            ) {
                TabView {
                    Tab("Elements", systemImage: "square.on.circle") {
                        PantrixTestScope("Elements") { ElementsPage() }
                    }
                    Tab("Fields", systemImage: "character.cursor.ibeam") {
                        PantrixTestScope("Fields") { FieldsPage() }
                    }
                    Tab("Containers", systemImage: "rectangle.3.group") {
                        PantrixTestScope("Containers") { ContainersPage() }
                    }
                    Tab("Overlays", systemImage: "square.on.square") {
                        PantrixTestScope("Overlays") { OverlaysPage() }
                    }
                    Tab("Foundation", systemImage: "square.3.layers.3d") {
                        PantrixTestScope("Foundation") { FoundationPage() }
                    }
                }
            }
            .environment(settings)
        }
    }
}
