import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The demo: a page for each of the library's components and foundations, in Turkish and in English. What it shows is
/// built with the library itself, its shell too.
///
/// A link opens a page, `pantrixui-ios://page/<key>`, and so does a launch, `-page <key>`.
@main
struct PantrixDemoApp: App {
    var body: some Scene {
        WindowGroup { DemoWindow() }
    }
}

/// A window of the app, with a place of its own in it.
private struct DemoWindow: View {
    @State private var navigator = DemoNavigator()
    private let settings = DemoSettings.shared

    var body: some View {
        DemoTheme {
            PantrixDiagnosticsInspector(findings: settings.findings, tagKey: "app") { DemoShell() }
        }
        .environment(settings)
        .environment(navigator)
        .onOpenURL { navigator.show(DemoRoute(link: $0)) }
        .task {
            // The arguments of a launch are among the defaults.
            if let page = UserDefaults.standard.string(forKey: "page") { navigator.show(DemoRoute(key: page)) }
        }
    }
}
