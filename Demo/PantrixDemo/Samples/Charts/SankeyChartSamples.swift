import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows what flows from where to where, and how much. The nodes stand in columns; between them lie bands
/// as wide as what flows: where the visitors of a site come from and what they go on to, what a budget is made of and
/// what it is spent on.
///
/// - **Nodes and links.** The chart takes its nodes (`PantrixSankeyNode`) and the links between them
///   (`PantrixSankeyLink`); a link names its two nodes by their keys. Links between the same two nodes are one flow.
/// - **Columns.** The columns come from the links: a node nothing flows into stands in the first column, the others a
///   column past the last of those that flow into them, and a node nothing flows out of in the last. `align` chooses
///   where a node that could stand in more than one column stands: `.justify`, `.start`, `.end`, `.center`. The nodes
///   of a column are put in the order that keeps their flows from crossing as far as it can; `order: .given` leaves
///   them in the order they were given.
/// - **Size.** A node is as tall as the greater of what flows into it and what flows out of it; a band is as wide as
///   what flows. A node's width and the room between two nodes of a column are `PantrixChartStyle`'s `nodeWidth` and
///   `nodeGap`.
/// - **Values and shares.** `labels: PantrixChartDataLabels()` writes what each node counts for after its name; its
///   `format` can make a share of it. Where the two have no room together the name is cut short and the value stays.
/// - **A flow's colour.** A flow is in the colour of the node it leaves; the `color` of a `PantrixSankeyLink` sets it
///   apart from the others, its band and its row in the tooltip.
/// - **The node pointed at.** The node that is tapped, or that an iPad's pointer is over, is ringed, its flows stand
///   out and the others fade. The tooltip writes the node and each of its flows, with the name of the node at its other
///   end; a second tap on the node lets go of it. With a keyboard attached the arrows go to the nearest node the way
///   they point.
/// - **The flow pointed at.** Where the pointer or a finger is on a flow, the flow stands out, the others fade, and the
///   tooltip writes its two nodes the way it flows ("Search → Signed up"). The keyboard stays on the nodes.
/// - **What is refused.** A link from a node to itself, links that lead back to where they started, and a link that
///   names a node the chart does not have are refused.
/// - **VoiceOver.** First the chart's `accessibilityLabel`, then each node, column by column: what it counts for, and
///   each of its flows with where it comes from or goes to.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** The chart is tagged `Sankey_<tagKey>`, a node `Sankey_<tagKey>.Node_<number>`. A press on a node
///   is reported as a `select` event with the node's key, and a press on a flow with the keys of its two nodes
///   (`source>target`).
enum SankeyChartSamples: DemoSamples {
    static let api = [
        "PantrixSankeyChart", "PantrixSankeyNode", "PantrixSankeyLink", "PantrixSankeyAlign", "PantrixSankeyOrder"
    ]

    static let examples = [
        DemoExample("Where visitors come from and where they go") { SankeyChartPlainSample() },
        DemoExample("Income and spending") { SankeyChartBudgetSample() },
        DemoExample("Shares, and those who left") { SankeyChartSharesSample() },
        DemoExample("Pressing a node") { SankeyChartPressSample() },
        DemoExample("Column alignment and order") { SankeyChartAlignSample() },
        DemoExample("Your own sizes") { SankeyChartOwnSizesSample() },
        DemoExample("Export") { SankeyChartExportedSample() }
    ]
}

/// A week of a site's visitors: where they come from, what they do on the site, and how they end up.
private enum VisitorFlow {
    static var nodes: [PantrixSankeyNode] {
        [
            PantrixSankeyNode("search", String(localized: "Search")),
            PantrixSankeyNode("social", String(localized: "Social")),
            PantrixSankeyNode("direct", String(localized: "Direct")),
            PantrixSankeyNode("signup", String(localized: "Signed up")),
            PantrixSankeyNode("browse", String(localized: "Browsed")),
            PantrixSankeyNode("paid", String(localized: "Paid")),
            PantrixSankeyNode("free", String(localized: "Stayed free")),
            PantrixSankeyNode("left", String(localized: "Left"))
        ]
    }

    static let links = [
        PantrixSankeyLink(from: "search", to: "signup", value: 300),
        PantrixSankeyLink(from: "search", to: "browse", value: 200),
        PantrixSankeyLink(from: "social", to: "signup", value: 100),
        PantrixSankeyLink(from: "social", to: "browse", value: 200),
        PantrixSankeyLink(from: "direct", to: "signup", value: 120),
        PantrixSankeyLink(from: "direct", to: "browse", value: 80),
        PantrixSankeyLink(from: "signup", to: "paid", value: 220),
        PantrixSankeyLink(from: "signup", to: "free", value: 300),
        PantrixSankeyLink(from: "browse", to: "free", value: 180),
        PantrixSankeyLink(from: "browse", to: "left", value: 300)
    ]
}

/// A month's income and where it is spent, in lira.
private enum MonthlyBudget {
    static var nodes: [PantrixSankeyNode] {
        [
            PantrixSankeyNode("salary", String(localized: "Salary")),
            PantrixSankeyNode("extra", String(localized: "Extra income")),
            PantrixSankeyNode("rent", String(localized: "Rent")),
            PantrixSankeyNode("food", String(localized: "Food")),
            PantrixSankeyNode("bills", String(localized: "Bills")),
            PantrixSankeyNode("saved", String(localized: "Savings"))
        ]
    }

    static let links = [
        PantrixSankeyLink(from: "salary", to: "rent", value: 28_000),
        PantrixSankeyLink(from: "salary", to: "food", value: 16_000),
        PantrixSankeyLink(from: "salary", to: "bills", value: 9_000),
        PantrixSankeyLink(from: "salary", to: "saved", value: 12_000),
        PantrixSankeyLink(from: "extra", to: "saved", value: 8_000),
        PantrixSankeyLink(from: "extra", to: "food", value: 4_000)
    ]
}

/// Three columns: the sources visitors come from, what they do on the site, and how they end up. The chart works the
/// columns out from the links itself, and puts the nodes of a column in an order that keeps their flows from crossing.
///
/// Tap a node, or move an iPad's pointer over it: the node's flows grow stronger and the tooltip writes each of them
/// with the node at its other end. On a flow, that flow alone grows stronger and the tooltip writes it with its two
/// nodes.
private struct SankeyChartPlainSample: View {
    var body: some View {
        PantrixSankeyChart(
            nodes: VisitorFlow.nodes,
            links: VisitorFlow.links,
            accessibilityLabel: String(
                localized: "The sources visitors come from, what they do on the site, and how they end up"
            ),
            tagKey: "plain"
        )
        .frame(height: 280)
    }
}

/// Two columns: a month's income and where it is spent. The tooltip's values are written short (the `format` of
/// `PantrixChartTooltip`). Turn the switch: the nodes' names go away (`names: false`) and the names stay in the tooltip
/// and for VoiceOver alone.
private struct SankeyChartBudgetSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isNamed = true

    var body: some View {
        PantrixSwitchButton(checked: $isNamed, label: String(localized: "Node names"), tagKey: "sankey_names")
        PantrixSankeyChart(
            nodes: MonthlyBudget.nodes,
            links: MonthlyBudget.links,
            names: isNamed,
            tooltip: PantrixChartTooltip(format: { String(localized: "\(theme.strings.compact($0)) TL") }),
            accessibilityLabel: String(localized: "A month's income and where it is spent"),
            tagKey: "budget"
        )
    }
}

/// Each node's share is written after its name (`labels`): the `format` divides what the node counts for by the week's
/// thousand visitors. A name that has no room is cut short, and the share stays. The flow to those who left is not in
/// the colour of the node it leaves but in one of its own, grey (the `color` of a `PantrixSankeyLink`); tap it: its row
/// in the tooltip is in that colour too.
private struct SankeyChartSharesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixSankeyChart(
            nodes: VisitorFlow.nodes,
            links: VisitorFlow.links.map { link in
                var link = link
                if link.to == "left" { link.color = theme.colors.textDisabled }
                return link
            },
            accessibilityLabel: String(
                localized: "The sources visitors come from, what they do on the site, and how they end up"
            ),
            labels: PantrixChartDataLabels(format: { strings.percent($0 / 1000) }),
            tagKey: "shares"
        )
        .frame(height: 280)
    }
}

/// A press hands over the node: its key in `series`, its name in `name`, what it counts for in `value`. A press on a
/// flow hands over the flow: the key of the node it leaves in `series`, that of the node it reaches in `x`. Press a
/// node, or a flow between two columns: the card's "Last event" line writes what was pressed.
private struct SankeyChartPressSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixSankeyChart(
            nodes: VisitorFlow.nodes,
            links: VisitorFlow.links,
            accessibilityLabel: String(
                localized: "The sources visitors come from, what they do on the site, and how they end up"
            ),
            tagKey: "press",
            onSelect: { log(String(localized: "\($0.name): \($0.text) visitors")) }
        )
        .frame(height: 280)
    }
}

/// Column alignment (`align`). Those from ads flow straight to a payment, and some of those from search leave at once:
/// these two nodes could stand in more than one column. "Justify" puts a node nothing flows out of in the last column,
/// "Start" as early as it can be, "End" a node nothing flows into as late as it can be, and "Centre" a column before
/// the first node it flows into. Turn the switch: the nodes stand in a column in the order they were given (`order:
/// .given`).
private struct SankeyChartAlignSample: View {
    @State private var align = PantrixSankeyAlign.justify
    @State private var isGiven = false

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .justify, label: String(localized: "Justify"), tagKey: "justify"),
                PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
                PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end"),
                PantrixSegmentOption(value: .center, label: String(localized: "Centre"), tagKey: "center")
            ],
            selected: $align,
            fullWidth: false,
            tagKey: "sankey_align"
        )
        PantrixSwitchButton(checked: $isGiven, label: String(localized: "In the given order"), tagKey: "sankey_given")
        PantrixSankeyChart(
            nodes: CampaignFlow.nodes,
            links: CampaignFlow.links,
            align: align,
            order: isGiven ? .given : .untangled,
            accessibilityLabel: String(localized: "Where visitors come from and where they end up"),
            tagKey: "align"
        )
        .frame(height: 260)
    }
}

/// Where visitors come from and how they end up: some leave at once, some pay straight away. The last column's nodes
/// are out of order: left as they are given, their flows cross.
private enum CampaignFlow {
    static var nodes: [PantrixSankeyNode] {
        [
            PantrixSankeyNode("search", String(localized: "Search")),
            PantrixSankeyNode("ads", String(localized: "Ads")),
            PantrixSankeyNode("signup", String(localized: "Signed up")),
            PantrixSankeyNode("browse", String(localized: "Browsed")),
            PantrixSankeyNode("left", String(localized: "Left")),
            PantrixSankeyNode("paid", String(localized: "Paid")),
            PantrixSankeyNode("bounce", String(localized: "Left at once"))
        ]
    }

    static let links = [
        PantrixSankeyLink(from: "search", to: "signup", value: 300),
        PantrixSankeyLink(from: "search", to: "browse", value: 200),
        PantrixSankeyLink(from: "search", to: "bounce", value: 100),
        PantrixSankeyLink(from: "ads", to: "paid", value: 60),
        PantrixSankeyLink(from: "signup", to: "paid", value: 120),
        PantrixSankeyLink(from: "signup", to: "left", value: 180),
        PantrixSankeyLink(from: "browse", to: "left", value: 200)
    ]
}

/// The nodes' own sizes: wider nodes (`nodeWidth`) and more room between the nodes of a column (`nodeGap`). A field
/// that is not given stays the theme's.
private struct SankeyChartOwnSizesSample: View {
    var body: some View {
        PantrixSankeyChart(
            nodes: MonthlyBudget.nodes,
            links: MonthlyBudget.links,
            accessibilityLabel: String(localized: "A month's income and where it is spent"),
            style: PantrixChartStyle(nodeWidth: 24, nodeGap: 16),
            tagKey: "own_sizes"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the nodes, the flows and the names; a flow or a node that is pointed at does not stand out in it.
private struct SankeyChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixSankeyChart(
            nodes: VisitorFlow.nodes,
            links: VisitorFlow.links,
            export: PantrixChartExport(fileName: String(localized: "visitors")) { file = $0 },
            accessibilityLabel: String(
                localized: "The sources visitors come from, what they do on the site, and how they end up"
            ),
            tagKey: "exported"
        )
        .frame(height: 280)
        ExportedFile(file: file, tagKey: "exported")
    }
}
