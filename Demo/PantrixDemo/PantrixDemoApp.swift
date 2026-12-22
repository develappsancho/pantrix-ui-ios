import SwiftUI

/// The demo: a page for each of the library's components and foundations, in Turkish and English.
///
/// The pages come with the components; until then the app shows the foundation they stand on.
@main
struct PantrixDemoApp: App {
    var body: some Scene {
        WindowGroup {
            FoundationPage()
        }
    }
}
