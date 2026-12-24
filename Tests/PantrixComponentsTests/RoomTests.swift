import SwiftUI
import Testing

@testable import PantrixComponents
@testable import PantrixFoundation

/// What takes all the width there is keeps to the room it is given, and not to the window: beside a notch, or the
/// column of a folding iPhone, the two are not the same.
@MainActor
struct RoomTests {
    private static let window = CGSize(width: 874, height: 402)
    /// What stands beside the page on each side, and the page's own margin.
    private static let beside: CGFloat = 62
    private static let margin: CGFloat = 16

    /// Shows a page a moment after its window: by then the theme knows how wide the window is, as it does when a person
    /// goes from one page to another.
    private struct Late<Content: View>: View {
        @ViewBuilder let content: Content
        @State private var isShown = false

        var body: some View {
            Group { if isShown { content } else { Color.clear.frame(height: 1) } }
                .task {
                    try? await Task.sleep(for: .milliseconds(100))
                    isShown = true
                }
        }
    }

    private final class Laid { var frame = CGRect.null }

    private func check(_ name: String, @ViewBuilder _ component: @escaping () -> some View) async throws {
        let laid = Laid()
        let screen = try await HostedView(size: Self.window) {
            // The theme says how wide the window is.
            PantrixTheme {
                ScrollView {
                    VStack(alignment: .leading) {
                        Late {
                            component().onGeometryChange(for: CGRect.self) {
                                $0.frame(in: .global)
                            } action: {
                                laid.frame = $0
                            }
                        }
                    }
                    .padding(Self.margin).maxContentWidth(alignment: .center)
                }
                .safeAreaPadding(.horizontal, Self.beside)
            }
        }
        try await screen.settle { !laid.frame.isNull }
        await screen.settle()
        let room = Self.beside + Self.margin
        #expect(
            laid.frame.minX >= room - 0.5 && laid.frame.maxX <= Self.window.width - room + 0.5,
            "\(name): \(laid.frame)"
        )
    }

    @Test func `a table keeps to its room`() async throws {
        try await check("table") {
            PantrixDataTable(
                rows: ["Ada", "Grace"],
                columns: [
                    .text(key: "name", header: "Name", minWidth: 140, pin: .start) { $0 },
                    .text(key: "length", header: "Letters") { "\($0.count)" }
                ],
                rowKey: { $0 }
            )
            .frame(height: 200)
        }
    }

    @Test func `a table with everything keeps to its room`() async throws {
        try await check("table") {
            PantrixDataTable(
                rows: Array(0..<60),
                columns: [
                    .text(key: "name", header: "Name", minWidth: 140, pin: .start, resizable: true) { "Name \($0)" },
                    .text(key: "city", header: "City") { "City \($0)" },
                    .text(key: "total", header: "Total", width: 130, alignment: .trailing) { "\($0)" }
                ],
                rowKey: { "\($0)" },
                selected: .constant([]),
                expanded: .constant([]),
                expansion: .single,
                variant: .bordered,
                rowDetail: { PantrixText("\($0)") },
                toolbar: { PantrixText("Orders") }
            )
            .frame(height: 300)
        }
    }

    @Test func `a table that is a list keeps to its room`() async throws {
        try await check("table") {
            PantrixDataTable(
                rows: ["Ada"],
                columns: [.text(key: "name", header: "Name") { $0 }],
                rowKey: { $0 },
                layout: .list
            )
            .frame(height: 200)
        }
    }

    @Test func `slides keep to their room`() async throws {
        try await check("slides") {
            PantrixCarousel(pageCount: 3, currentPage: .constant(0)) { PantrixText("\($0)") }
        }
        try await check("ring of slides") {
            PantrixCarousel(
                pageCount: 5,
                currentPage: .constant(0),
                loop: true,
                style: PantrixCarouselStyle(peek: 24, controls: .always)
            ) { PantrixText("\($0)").frame(maxWidth: .infinity, minHeight: 96) }
        }
    }

    @Test func `code keeps to its room`() async throws {
        let long = String(repeating: "let value = 1  ", count: 20)
        try await check("code block") { PantrixCodeBlock(long) }
        try await check("diff") { PantrixDiffView(before: long, after: long + "2") }
        try await check("document") { PantrixJsonView(#"{"id": "\#(long)"}"#) }
        try await check("editor") {
            PantrixCodeEditor(PantrixCodeEditorState(long)).frame(height: 120)
        }
    }

    @Test func `trees and graphs keep to their room`() async throws {
        let nodes = [PantrixTreeNode(key: "a", label: String(repeating: "a long name ", count: 20))]
        try await check("tree") {
            PantrixTreeView(nodes: nodes, expanded: .constant([]))
        }
        try await check("long tree") {
            PantrixLazyTreeView(nodes: nodes, expanded: .constant([]), guides: true).frame(height: 160)
        }
        try await check("graph") {
            PantrixGraph(
                nodes: [PantrixGraphNode(key: "a", label: "a", size: CGSize(width: 2000, height: 40))],
                links: []
            ) { PantrixText($0.label) }
            .frame(height: 200)
        }
    }
}
