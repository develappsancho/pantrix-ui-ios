import PantrixFoundation
import SwiftUI

/// The buttons that look at a `PantrixGraph` from further off, closer, and at all of it, with how close it is looked at
/// between them, for a screen's own toolbar.
///
///     PantrixGraphZoom(graph, tagKey: "document")
///     PantrixGraph(nodes: cards, links: links, state: graph, zoomButtons: false) { Card($0) }
///
/// A graph draws the same row in a corner of its own unless its call turns that off.
public struct PantrixGraphZoom: View {
    private let state: PantrixGraphState
    private let tagKey: String?
    /// How large each button is laid out where the row stands on the graph, or nil for as large as it is.
    private var button: CGFloat?
    private var around = Surroundings()
    /// The room between the buttons, and the least width of the percentage, which keeps the row still as it changes.
    private static let gap: CGFloat = 2
    private static let leastPercent: CGFloat = 40

    /// - Parameters:
    ///   - state: The state of the graph the buttons move.
    ///   - tagKey: The row's automation key: it is `GraphZoom_<tagKey>`, and its buttons `IconButton_zoom_out`,
    ///     `IconButton_zoom_in` and `IconButton_fit` in the scope `<tagKey>`.
    public init(_ state: PantrixGraphState, tagKey: String? = nil) {
        self.state = state
        self.tagKey = tagKey
    }

    init(_ state: PantrixGraphState, button: CGFloat, tagKey: String?) {
        self.init(state, tagKey: tagKey)
        self.button = button
    }

    public var body: some View {
        let (theme, strings) = (around.theme, around.theme.strings)
        HStack(spacing: Self.gap) {
            step(.zoomOut, strings.zoomOut, "zoom_out", state.zoomOut).disabled(!state.canZoomOut)
            PantrixText(
                strings.percent(state.zoom),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                textAlign: .center,
                maxLines: 1
            )
            .frame(minWidth: Self.leastPercent)
            step(.zoomIn, strings.zoomIn, "zoom_in", state.zoomIn).disabled(!state.canZoomIn)
            step(.fitScreen, strings.fitToView, "fit", state.fit)
        }
        .environment(\.pantrixTestScope, tagKey ?? around.scope)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("GraphZoom", tagKey))
    }

    private func step(_ icon: PantrixVector, _ name: String, _ key: String, _ action: @escaping () -> Void) -> some View
    {
        let target = around.theme.platform.minTouchTarget
        return PantrixIconButton(icon, accessibilityLabel: name, size: .small, tagKey: key, action: action)
            .padding(button.map { min(0, ($0 - target) / 2) } ?? 0)
    }
}
