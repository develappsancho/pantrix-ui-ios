import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

/// Where the content of a scaffold may stand when a navigation stack is between them.
@MainActor
struct ScaffoldStackTests {
    /// The room a page is told is taken at its foot and at its top.
    @Observable
    final class Told {
        var root = EdgeInsets()
        var pushed = EdgeInsets()
    }

    private struct App: View {
        let told: Told
        let isInAStack: Bool
        @State var path: [Int]

        var body: some View {
            PantrixTheme {
                PantrixScaffold {
                    if isInAStack {
                        NavigationStack(path: $path) {
                            page { told.root = $0 }.navigationDestination(for: Int.self) { _ in
                                page { told.pushed = $0 }
                            }
                        }
                    } else {
                        page { told.root = $0 }
                    }
                } navigation: { _ in
                    Color.red.frame(height: 60)
                }
            }
        }

        private func page(_ tell: @escaping (EdgeInsets) -> Void) -> some View {
            ScrollView { Color.blue.frame(height: 2000) }
                .toolbar(.hidden, for: .navigationBar)
                .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets) { tell($0) }
        }
    }

    @Test func `a page in a navigation stack ends over the scaffold's bar`() async throws {
        let alone = Told()
        _ = try await HostedView { App(told: alone, isInAStack: false, path: []) }
        #expect(alone.root.bottom >= 60)
        let stacked = Told()
        let view = try await HostedView { App(told: stacked, isInAStack: true, path: []) }
        await view.settle()
        #expect(stacked.root.bottom == alone.root.bottom)
        let pushed = Told()
        let second = try await HostedView { App(told: pushed, isInAStack: true, path: [1]) }
        try await second.settle { pushed.pushed.bottom > 0 }
        #expect(pushed.pushed.bottom == alone.root.bottom)
    }

    /// Beside a folding iPhone's outer screen the bar's buttons stand in the system's column: those of the page that is
    /// open, and not of the one under it.
    @Test func `the column has the buttons of the page on top`() async throws {
        let size = CGSize(width: 402, height: 600)
        let bar = PantrixWindowVerticalBar(
            bounds: CGRect(x: 338, y: 0, width: 64, height: 600),
            barBounds: CGRect(x: 338, y: 60, width: 64, height: 500)
        )
        func has(_ tag: String, after path: [Int]) async throws -> Bool {
            let view = try await HostedView {
                PantrixTheme {
                    PantrixWindowFrame(PantrixWindow(size: size, verticalBar: bar)) {
                        Pages(path: path).frame(width: size.width, height: size.height)
                    }
                }
            }
            try await view.settle { (try? view.element(tagged: "IconButton_search")) != nil }
            await view.settle()
            return (try? view.element(tagged: tag)) != nil
        }
        #expect(try await !has("IconButton_back", after: []))
        #expect(try await has("IconButton_back", after: [1]))
    }

    /// A list, and a page that is pushed over it and has a way back.
    private struct Pages: View {
        @State var path: [Int]

        var body: some View {
            PantrixScaffold {
                NavigationStack(path: $path) {
                    page(hasBack: false).navigationDestination(for: Int.self) { _ in page(hasBack: true) }
                }
            } navigation: { placement in
                PantrixText("\(placement)", tagKey: "navigation")
            }
        }

        private func page(hasBack: Bool) -> some View {
            VStack(spacing: 0) {
                PantrixTopBar("Page") {
                    if hasBack { PantrixBackButton(tagKey: "back") {} }
                } actions: {
                    PantrixIconButton(.search, accessibilityLabel: "Search", tagKey: "search") {}
                }
                Spacer()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
