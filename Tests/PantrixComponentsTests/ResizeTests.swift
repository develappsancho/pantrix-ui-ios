import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

/// What a screen remembers, a text half written or a place scrolled to, stays as its window grows and shrinks: a device
/// is turned, opened or shares its screen.
struct ResizeTests {
    private static let phone = CGSize(width: 402, height: 874)
    private static let widths: [CGFloat] = [700, 900, 1210, 1700]

    /// Something that remembers how often it was pressed.
    private struct Counter: View {
        @State private var count = 0

        var body: some View { PantrixButton("\(count)", tagKey: "count") { count += 1 } }
    }

    /// Tells how wide the window is that the theme gives.
    private struct WindowWidth: View {
        @Environment(\.pantrixWindow) private var window
        let tell: (CGFloat) -> Void

        var body: some View { Color.clear.onChange(of: window.size.width, initial: true) { tell(window.size.width) } }
    }

    /// Presses the counter in a window as wide as a phone, and looks at it in wider ones and in the first again.
    private func check(_ name: String, @ViewBuilder _ content: @escaping () -> some View) async throws {
        let told = Box(CGFloat(0))
        let stage = try await Stage(size: Self.phone) {
            content().frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background { WindowWidth { told.value = $0 } }
        }
        func counter() -> String { stage.tags.first { $0.hasSuffix("Button_count") } ?? "" }
        try await stage.activate(counter())
        #expect(try stage.element(counter()).label == "1", "\(name)")
        for (step, width) in (Self.widths + [Self.phone.width]).enumerated() {
            // Another height each time as well: that is how the theme hears of a window that no scene resizes.
            await stage.view.resize(to: CGSize(width: width, height: 800 + CGFloat(step)))
            try await stage.view.settle { told.value == width }
            #expect(try stage.element(counter()).label == "1", "\(name), \(width) wide")
        }
    }

    @Test func `a scaffold keeps what is in it`() async throws {
        try await check("Scaffold") {
            PantrixScaffold {
                Counter()
            } navigation: { placement in
                PantrixText("\(placement)")
            }
        }
        try await check("Page") {
            PantrixPageScaffold("Orders", titlePlacement: .adaptive, largeTitle: true, width: .centered, tagKey: "page")
            {
                Counter()
            }
        }
        try await check("Page that stands still") {
            PantrixPageScaffold("Orders", titlePlacement: .adaptive, largeTitle: true, scroll: .none) { Counter() }
        }
        try await check("Showcase") {
            PantrixShowcaseScaffold { _ in
                Counter()
            } showcase: {
                PantrixText("Welcome")
            }
        }
        try await check("Sidebar") {
            PantrixSidebar(groups: [], selected: .constant(nil), expanded: .constant([])) { _ in Counter() }
        }
        try await check("Content width") { Counter().maxContentWidth(alignment: .center) }
        try await check("Tabletop") {
            PantrixTabletopLayout { _ in
                Counter()
            } controls: { _ in
                PantrixText("Play")
            }
        }
    }

    @Test func `panes keep what is in them, however many there is room for`() async throws {
        let list = PantrixListDetailState()
        try await check("List") {
            PantrixListDetailScaffold(state: list) { _ in
                Counter()
            } detail: { key, _ in
                PantrixText(key)
            }
        }
        let opened = PantrixListDetailState(initialSelectedKey: "one")
        try await check("Detail") {
            PantrixListDetailScaffold(state: opened) { _ in
                PantrixText("List")
            } detail: { _, _ in
                Counter()
            }
        }
        for presentation in PantrixSupportingPanePresentation.allCases {
            let state = PantrixSupportingPaneState()
            try await check("Main, \(presentation)") {
                PantrixSupportingPaneScaffold(state: state, presentation: presentation) { _ in
                    Counter()
                } supporting: { _ in
                    PantrixText("Comments")
                }
            }
        }
    }
}
