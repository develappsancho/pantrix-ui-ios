import SwiftUI

/// The demo: a page for each of the library's components and foundations, in Turkish and English.
///
/// The pages come once the components are written; until then the app shows which stage the library is in.
@main
struct PantrixDemoApp: App {
    var body: some Scene {
        WindowGroup {
            StageView()
        }
    }
}

/// What the app shows until its first page is written.
private struct StageView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Pantrix UI")
                .font(.largeTitle.bold())
            Text("The library is being written.")
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding()
    }
}
