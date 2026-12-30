import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A sankey chart: what flows from where to where, and how much. Nodes stand in columns, and between them lie the flows
/// as bands, each as wide as what flows: where the visitors of a site come from and what they go on to, what a budget
/// is made of and what it is spent on, where the energy of a plant ends up.
///
/// The chart is given its `nodes` and the `links` between them, each link by the keys of its two nodes. The columns
/// come from the links: a node nothing flows into stands in the first, every other a column past the last of the nodes
/// that flow into it, and a node nothing flows out of in the last, as `align` has it unless told. In a column the nodes
/// are put in the order that keeps their flows from crossing where that can be helped, or the order they are given in
/// where `order` says so. A flow that goes past a column has room of its own among the nodes there, and passes beside
/// them, and each node stands as level with what it is tied to as its column lets it be. A node is as tall as the
/// greater of what flows into it and what flows out of it; one that no link names has no place in the chart.
///
/// Two links between the same two nodes are one flow, of what they come to together. The links have to lead one way: a
/// link from a node to itself, links that lead back to where they started, and a link that names a node the chart does
/// not have are the caller's mistakes, and the chart stops at them.
///
/// ```swift
/// PantrixSankeyChart(
///     nodes: [
///         PantrixSankeyNode("search", "Search"), PantrixSankeyNode("signup", "Sign-up"),
///         PantrixSankeyNode("left", "Left")
///     ],
///     links: [
///         PantrixSankeyLink(from: "search", to: "signup", value: 420),
///         PantrixSankeyLink(from: "search", to: "left", value: 580)
///     ],
///     accessibilityLabel: "Where the visitors from search go",
///     tagKey: "visitors"
/// )
/// .frame(height: 260)
/// ```
///
/// A pointer over a node points at it; a finger does by a tap, and a tap on the node it points at lets go of it. With
/// the keyboard the chart is one stop: an arrow goes to the nearest node the way it points, Home and End to the first
/// node and the last, and Escape lets go. The node is ringed, its flows are drawn stronger and the others fainter. A
/// press, Return or the space bar on it calls `onSelect`. A pointer or a finger on a flow, off the nodes, points at the
/// flow, and the tooltip names its two nodes, the way it flows, with how much flows. The keys leave the flows to the
/// nodes' tooltips.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each node with what it counts for and, after it, each
/// of its flows: where it comes from or goes to, and how much.
///
/// The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says. In a language
/// read from the right the first column stands at the right.
public struct PantrixSankeyChart: View {
    private let nodes: [PantrixSankeyNode]
    private let links: [PantrixSankeyLink]
    private let align: PantrixSankeyAlign
    private let order: PantrixSankeyOrder
    private let names: Bool
    private let labels: PantrixChartDataLabels?
    private let given: ChartGiven

    /// - Parameters:
    ///   - nodes: The nodes. Their keys tell them apart.
    ///   - links: What flows between the nodes: each from one node to another, by their keys.
    ///   - align: Which column each node stands in, of those it could stand in.
    ///   - order: The order the nodes of a column stand in: the one that keeps the flows from crossing, or as given.
    ///   - names: Whether each node's name is written beside it, where it has room.
    ///   - tooltip: What is shown for the node that is pointed at: its name and what it counts for, and under them each
    ///     flow into it and out of it, with the node at its other end. Its `format` writes the values; `shared` and
    ///     `crosshair` are not read. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader points at: the chart's own where none is given. A node is pointed at by a selection
    ///     whose `x` is its key, and a flow by one whose `x` is the key of the node it reaches and whose `series` is
    ///     that of the node it leaves.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its nodes.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`. A node is `nodeWidth` wide, two nodes of
    ///     a column are a `nodeGap` apart, and a node's corners are as round as `barRadius` says.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - labels: What each node counts for, written after its name, as its `format` says or short in the theme's
    ///     language: a `format` that divides by the whole writes each node's share of it. Where the two have no room
    ///     together the name is cut short and the value kept; without `names` the value stands alone. Nil writes no
    ///     value beside the nodes, and the tooltip and a screen reader have it either way.
    ///   - tagKey: The chart's automation key: the chart is `Sankey_<tagKey>`, and inside it are its nodes and flows
    ///     together `Plot`, a node `Node_<number>`, counted from one, column by column and in each from the top down,
    ///     and the tooltip `Tooltip`.
    ///   - onSelect: Called with the node that is pressed: its key is its `series` and its `x`, its name its `name` and
    ///     its `label`, and its `value` what it counts for; and with the flow that is pressed: the key of the node it
    ///     leaves is its `series` and of the node it reaches its `x`, its `name` the two nodes' names, and its `value`
    ///     how much flows.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        nodes: [PantrixSankeyNode],
        links: [PantrixSankeyLink],
        align: PantrixSankeyAlign = .justify,
        order: PantrixSankeyOrder = .untangled,
        names: Bool = true,
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        labels: PantrixChartDataLabels? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        self.nodes = nodes
        self.links = links
        self.align = align
        self.order = order
        self.names = names
        self.labels = labels
        given = ChartGiven(
            component: "Sankey",
            part: "node",
            tooltip: tooltip,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            let parts = SankeyParts(
                model: SankeyModel(nodes, links, align, order),
                look: site.look,
                strings: site.strings,
                format: given.tooltip?.format,
                writesNames: names,
                labels: labels,
                isRightToLeft: site.isRightToLeft
            )
            site.tiles(
                parts,
                label: site.strings.saidOfChart(nodes.map(\.name)),
                frame: MarksFrame(export: given.export, empty: given.empty)
            )
        }
    }
}
