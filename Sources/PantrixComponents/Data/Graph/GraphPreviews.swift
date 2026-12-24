#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Graph") { PreviewFrame { GraphSample(direction: .startToEnd) } }

    #Preview("Graph from the top down, dark") { PreviewFrame(dark: true) { GraphSample(direction: .topToBottom) } }

    private struct GraphSample: View {
        let direction: PantrixGraphDirection
        @State private var chosen = "order"
        @State private var open: Set<String> = ["order", "items"]

        var body: some View {
            PantrixGraph(
                nodes: ["order", "customer", "items", "first", "second"].map { PantrixGraphNode(key: $0, label: $0) },
                links: [
                    PantrixGraphLink(from: "order", to: "customer"),
                    PantrixGraphLink(from: "order", to: "items", label: "items"),
                    PantrixGraphLink(from: "items", to: "first", label: "[0]"),
                    PantrixGraphLink(from: "items", to: "second", label: "[1]")
                ],
                direction: direction,
                selectedKey: chosen,
                expanded: $open,
                onSelect: { chosen = $0 }
            ) { node in
                HStack {
                    PantrixText(node.label)
                    PantrixGraphFoldButton()
                }
                .padding(.leading, 8)
            }
            .frame(height: 320)
        }
    }
#endif
