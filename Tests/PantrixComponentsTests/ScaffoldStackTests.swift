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

    /// The places of an app, each with a stack of its own that comes as it is first chosen.
    @Observable
    final class Places {
        var open = 0
        /// The room each page was told is taken at its foot, time after time.
        var told: [Int: [CGFloat]] = [:]
        /// What stands between the scaffold and the stacks, and hides from it that one has come.
        var isInAReader = false
    }

    private struct Shop: View {
        let places: Places

        var body: some View {
            PantrixTheme {
                PantrixScaffold {
                    if places.isInAReader { GeometryReader { _ in stacks } } else { stacks }
                } navigation: { _ in
                    Color.red.frame(height: 60)
                }
            }
        }

        private var stacks: some View {
            ZStack {
                ForEach(0...places.open, id: \.self) { place in
                    NavigationStack {
                        ScrollView { Color.blue.frame(height: 2000) }
                            .toolbar(.hidden, for: .navigationBar)
                            .onGeometryChange(for: CGFloat.self, of: \.safeAreaInsets.bottom) {
                                places.told[place, default: []].append($0)
                            }
                    }
                    .opacity(place == places.open ? 1 : 0)
                }
            }
        }
    }

    /// One that draws its own pages asks the scaffold for nothing.
    @Test(arguments: [false, true])
    func `a stack that comes later ends over the bar too`(isInAReader: Bool) async throws {
        let places = Places()
        places.isInAReader = isInAReader
        let view = try await HostedView { Shop(places: places) }
        await view.settle()
        let bottom = try #require(places.told[0]?.last)
        #expect(bottom >= 60)
        for place in 1...2 {
            places.open = place
            try await view.settle { places.told[place]?.last == bottom }
        }
    }

    /// A page that covers the whole app, its bar too: a first run, a sign-in.
    @Test func `a stack over the scaffold has none of its bar's room`() async throws {
        let told = Told()
        let view = try await HostedView {
            PantrixTheme {
                ZStack {
                    PantrixScaffold {
                        NavigationStack {
                            Color.blue.toolbar(.hidden, for: .navigationBar)
                                .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets) { told.root = $0 }
                        }
                    } navigation: { _ in
                        Color.red.frame(height: 60)
                    }
                    NavigationStack {
                        Color.green.toolbar(.hidden, for: .navigationBar)
                            .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets) { told.pushed = $0 }
                    }
                }
            }
        }
        try await view.settle { told.root.bottom >= 60 }
        await view.settle()
        #expect(told.pushed.bottom == told.root.bottom - 60)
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

    /// The column has no room for a button's words: what stands in a bar is told that it has gone there.
    @Test func `a bar's buttons are told that they stand in the column`() async throws {
        let told = Heard<String>()
        let bar = PantrixWindowVerticalBar(
            bounds: CGRect(x: 338, y: 0, width: 64, height: 600),
            barBounds: CGRect(x: 338, y: 60, width: 64, height: 500)
        )
        for bar in [nil, bar] {
            let window = PantrixWindow(size: CGSize(width: 402, height: 600), verticalBar: bar)
            let view = try await HostedView {
                PantrixTheme {
                    PantrixWindowFrame(window) {
                        PantrixScaffold {
                            Probe { told.append("content \($0.pantrixBarUpright)") }
                        } topBar: {
                            PantrixTopBar("Orders") {
                                Probe { told.append("icon \($0.pantrixBarUpright)") }.frame(width: 44, height: 44)
                            } actions: {
                                Probe { told.append("actions \($0.pantrixBarUpright)") }.frame(width: 44, height: 44)
                            }
                        }
                        .frame(width: 402, height: 600)
                    }
                }
            }
            let isUpright = bar != nil
            try await view.settle {
                told.all.contains("actions \(isUpright)") && told.all.contains("icon \(isUpright)")
            }
        }
        #expect(!told.all.contains("content true"))
    }

    /// The swipe from the edge is the stack's own: what is asked here is whether it may begin.
    @Test func `a page with a way back is swiped back, and no other`() async throws {
        func swipes(_ path: [Page], isKept: Bool = false, item: String? = nil) async throws -> Bool {
            let view = try await HostedView {
                PantrixTheme { Swiped(path: path, isKept: isKept, detail: .init(initialSelectedKey: item)) }
            }
            try await view.settle { view.stacks.first?.viewControllers.count == path.count + 1 }
            await view.settle()
            try await view.settle { view.stacks.first?.transitionCoordinator == nil }
            let gesture = try #require(view.stacks.first?.interactivePopGestureRecognizer)
            return try #require(gesture.delegate).gestureRecognizerShouldBegin?(gesture) ?? true
        }
        #expect(try await !swipes([]))
        #expect(try await swipes([.withBack]))
        #expect(try await !swipes([.withBack], isKept: true))
        #expect(try await !swipes([.withBack, .withoutBack]))
        #expect(try await swipes([.withoutBack, .withBack]))
        // Of two panes in one place, the one on top is swiped back to the other, and not the page both are on.
        #expect(try await swipes([.list]))
        #expect(try await !swipes([.list], item: "a"))
    }

    private enum Page { case withBack, withoutBack, list }

    private struct Swiped: View {
        @State var path: [Page]
        let isKept: Bool
        let detail: PantrixListDetailState

        var body: some View {
            NavigationStack(path: $path) {
                page("First", hasBack: false).navigationDestination(for: Page.self) { kind in
                    switch kind {
                    case .withBack: page("Second", hasBack: true).swipeBackDisabled(isKept)
                    case .withoutBack: page("Third", hasBack: false)
                    case .list:
                        PantrixListDetailScaffold(state: detail) { _ in
                            page("List", hasBack: true)
                        } detail: { _, _ in
                            page("Item", hasBack: true)
                        }
                        .toolbar(.hidden, for: .navigationBar)
                    }
                }
            }
        }

        private func page(_ title: String, hasBack: Bool) -> some View {
            PantrixPageScaffold(title, onBack: hasBack ? {} : nil) { PantrixText("Words") }
                .toolbar(.hidden, for: .navigationBar)
        }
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
