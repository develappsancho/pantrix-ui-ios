import SwiftUI

/// The app the library's tests run in: an empty window.
///
/// A test without an app has no scene, and SwiftUI builds no accessibility tree for it: nothing could be found by its
/// tag.
@main
struct PantrixTestHostApp: App {
    var body: some Scene {
        WindowGroup {
            Color.clear
        }
    }
}
