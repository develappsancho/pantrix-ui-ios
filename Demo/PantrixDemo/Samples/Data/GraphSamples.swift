import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Nodes and the links between them, as cards: a document's structure, a team, the steps of a job. The graph finds the
/// cards' places itself; the ground is dragged and zoomed.
///
/// - **Layout.** Where no node has two links coming to it, the graph is a tree: each parent across from the middle of
///   its children, each subtree as close to the one before it as their outlines allow. Where one has, it is laid out in
///   layers, in the order that crosses the fewest links. A link that closes a circle is drawn backwards, in dashes, and
///   the diagnostics report it.
/// - **Direction.** `.startToEnd` goes from the start to the end (right to left in Arabic), `.topToBottom` from the top
///   down.
/// - **Card.** The frame is the graph's, the inside the app's: `@Environment(\.pantrixGraphCard)` says in it whether
///   the card is chosen, focused or open. A card given a size is laid out without being made, and made only while it is
///   in view; one without is as large as its content, and is made and measured wherever it stands.
/// - **Choosing and closing.** The chosen card and the open ones are the app's (`selectedKey`, `expanded`).
///   `PantrixGraphFoldButton` closes a card and opens it; `PantrixGraph.expandedToLevel(_:_:level:)` gives the cards
///   that are open down to a level. The cards glide to their new places; the card that was pressed stays where it is on
///   the screen.
/// - **Moving.** A drag moves the ground, and so do a trackpad and a wheel; two fingers, a trackpad's pinch, or a
///   wheel with Control or Command held, zoom. `PantrixGraphState` zooms, fits and brings a card into view;
///   `PantrixGraphZoom` puts the same buttons where the screen wants them.
/// - **Keyboard and VoiceOver.** With a keyboard attached the arrows go from card to card the way the graph goes,
///   Return chooses, + and − zoom, 0 fits. VoiceOver reads a card by its name, its place among its siblings and its
///   level, in the tree's order.
/// - **Automation.** With `tagKey` the graph is `Graph_<tagKey>`, and its cards `Graph_<tagKey>.Node_<key>`.
enum GraphSamples: DemoSamples {
    static let api = [
        "PantrixGraph", "PantrixGraphNode", "PantrixGraphLink", "PantrixGraphDirection", "PantrixGraphGround",
        "PantrixGraphLinkShape", "PantrixGraphStyle", "PantrixGraphColors", "PantrixGraphState",
        "EnvironmentValues.pantrixGraphCard", "PantrixGraphCard", "PantrixGraphFoldButton", "PantrixGraphZoom",
        "PantrixGraphPanning", "PantrixGraph.expandedToLevel"
    ]

    static let examples = [
        DemoExample("A document's structure") { GraphDocumentSample() },
        DemoExample("From the top down, with buttons of its own") { GraphTeamSample() },
        DemoExample("Layers and arrows") { GraphPipelineSample() },
        DemoExample("Thousands of cards") { GraphLargeSample() },
        DemoExample("Its own colours, and cards that are measured") { GraphOwnLookSample() }
    ]
}

/// An order's structure, each object and array a card: its name and its count in its head, its values of one line in
/// its rows. An object or an array inside it is a card of its own, linked to it by its key or its index. The chosen
/// card's head is filled; the level buttons open the cards with `expandedToLevel`, and a card's chevron closes it.
private struct GraphDocumentSample: View {
    @State private var chosen = "customer"
    @State private var open = PantrixGraph.expandedToLevel(DocumentCard.nodes, DocumentCard.links, level: 3)

    var body: some View {
        PantrixButtonGroup(
            buttons: [
                levelButton("1", level: 1, tagKey: "level_1"),
                levelButton("2", level: 2, tagKey: "level_2"),
                levelButton("3", level: 3, tagKey: "level_3"),
                levelButton(String(localized: "All"), level: .max, tagKey: "level_all")
            ],
            size: .small,
            tagKey: "order_levels"
        )
        PantrixGraph(
            nodes: DocumentCard.nodes,
            links: DocumentCard.links,
            selectedKey: chosen,
            expanded: $open,
            tagKey: "order",
            onSelect: { chosen = $0 }
        ) { node in
            if let card = DocumentCard.order.first(where: { $0.key == node.key }) { DocumentCardView(card: card) }
        }
        .frame(height: 420)
    }

    private func levelButton(_ text: String, level: Int, tagKey: String) -> PantrixGroupButton {
        PantrixGroupButton(text, tagKey: tagKey) {
            open = PantrixGraph.expandedToLevel(DocumentCard.nodes, DocumentCard.links, level: level)
        }
    }
}

/// What a card of the order shows: its head, filled while the card is chosen, and a row for each of its values.
private struct DocumentCardView: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixGraphCard) private var graphCard
    let card: DocumentCard

    var body: some View {
        let isChosen = graphCard?.selected == true
        let (colors, code) = (theme.colors, theme.typography.code)
        let head = isChosen ? colors.primary.onContainer : colors.textPrimary
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                PantrixText(card.title, style: code, color: head, maxLines: 1)
                PantrixText(card.count, style: code, color: isChosen ? head : colors.textSecondary, maxLines: 1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                PantrixGraphFoldButton()
            }
            .padding(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 4))
            .frame(height: DocumentCard.headHeight)
            .background(isChosen ? colors.primary.container : .clear)
            ForEach(Array(card.rows), id: \.key) { key, value in
                HStack(spacing: 0) {
                    PantrixText("\(key): ", style: code, color: colors.primary.color, maxLines: 1).layoutPriority(1)
                    PantrixText(value, style: code, maxLines: 1)
                }
                .padding(.horizontal, 10)
                .frame(height: DocumentCard.rowHeight)
            }
        }
    }
}

/// A card of an order: its key and its automation key, its title, its count and its rows.
private struct DocumentCard {
    static let headHeight: CGFloat = 32
    static let rowHeight: CGFloat = 24

    let key: String
    var tagKey: String?
    let title: String
    let count: String
    var rows: KeyValuePairs<String, String> = [:]

    static let order = [
        DocumentCard(
            key: "$",
            tagKey: "root",
            title: "order.json",
            count: "{11}",
            rows: [
                "id": "\"ord_8842\"",
                "status": "\"shipped\"",
                "createdAt": "\"2026-10-28T14:32:00Z\"",
                "total": "129.90",
                "currency": "\"EUR\"",
                "paid": "true",
                "coupon": "null"
            ]
        ),
        DocumentCard(
            key: "customer",
            title: "customer",
            count: "{4}",
            rows: ["name": "\"Elif Yılmaz\"", "email": "\"elif@example.com\""]
        ),
        DocumentCard(key: "theme", title: "theme", count: "{1}", rows: ["accent": "\"#0F766E\""]),
        DocumentCard(key: "items", title: "items", count: "[2]"),
        DocumentCard(
            key: "items0",
            tagKey: "item_0",
            title: "items[0]",
            count: "{4}",
            rows: ["sku": "\"TS-001\"", "qty": "2", "price": "39.95"]
        ),
        DocumentCard(
            key: "items1",
            tagKey: "item_1",
            title: "items[1]",
            count: "{4}",
            rows: ["sku": "\"MG-014\"", "qty": "1", "price": "50.00"]
        ),
        DocumentCard(
            key: "shipping",
            title: "shipping",
            count: "{3}",
            rows: ["method": "\"express\"", "eta": "\"2026-11-04\""]
        ),
        DocumentCard(
            key: "address",
            title: "address",
            count: "{2}",
            rows: ["city": "\"İzmir\"", "country": "\"TR\""]
        )
    ]

    static let nodes = order.map { card in
        let rows = card.rows.isEmpty ? 0 : CGFloat(card.rows.count) * rowHeight + 6
        return PantrixGraphNode(
            key: card.key,
            label: "\(card.title), \(card.count)",
            size: CGSize(width: 200, height: headHeight + rows),
            tagKey: card.tagKey
        )
    }

    static let links = [
        PantrixGraphLink(from: "$", to: "customer", label: "customer"),
        PantrixGraphLink(from: "$", to: "theme", label: "theme"),
        PantrixGraphLink(from: "$", to: "items", label: "items"),
        PantrixGraphLink(from: "$", to: "shipping", label: "shipping"),
        PantrixGraphLink(from: "items", to: "items0", label: "[0]"),
        PantrixGraphLink(from: "items", to: "items1", label: "[1]"),
        PantrixGraphLink(from: "shipping", to: "address", label: "address")
    ]
}

/// A team from the top down, as on a phone's narrow screen; the zoom buttons stand in the screen's own toolbar, not in
/// the graph's corner: `PantrixGraphState` zooms in, zooms out, goes back to 100% and fits.
private struct GraphTeamSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var graph = PantrixGraphState(initialZoom: 0.8, zoomRange: 0.5...1.5)

    var body: some View {
        let strings = theme.strings
        FlowRow(spacing: theme.spacing.xs) {
            PantrixIconButton(
                .zoomOut,
                accessibilityLabel: String(localized: "Zoom out"),
                size: .small,
                tagKey: "team_out",
                action: graph.zoomOut
            )
            .disabled(!graph.canZoomOut)
            PantrixText(strings.percent(graph.zoom)).padding(.horizontal, theme.spacing.xs)
            PantrixIconButton(
                .zoomIn,
                accessibilityLabel: String(localized: "Zoom in"),
                size: .small,
                tagKey: "team_in",
                action: graph.zoomIn
            )
            .disabled(!graph.canZoomIn)
            PantrixButton(strings.percent(1), variant: .text, size: .small, tagKey: "team_actual") { graph.zoomTo(1) }
            PantrixIconButton(
                .fitScreen,
                accessibilityLabel: String(localized: "Fit"),
                size: .small,
                tagKey: "team_fit",
                action: graph.fit
            )
            PantrixText(
                strings.range(
                    strings.percent(graph.zoomRange.lowerBound),
                    strings.percent(graph.zoomRange.upperBound)
                ),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
        PantrixGraph(
            nodes: Person.team.map {
                PantrixGraphNode(key: $0.id, label: $0.name, size: CGSize(width: 132, height: 52))
            },
            links: Person.team.compactMap { person in
                person.lead.map { PantrixGraphLink(from: $0, to: person.id) }
            },
            state: graph,
            direction: .topToBottom,
            zoomButtons: false,
            tagKey: "team"
        ) { node in
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(node.label, style: theme.typography.label, maxLines: 1)
                PantrixText(
                    Person.team.first { $0.id == node.key }?.role ?? "",
                    style: theme.typography.caption,
                    color: theme.colors.textSecondary,
                    maxLines: 1
                )
            }
            .padding(EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10))
        }
        .frame(height: 360)
    }
}

/// One of a team: their automation key, their name, what they do and the key of their lead.
private struct Person {
    let id: String
    let name: String
    let role: String
    var lead: String?

    static var team: [Person] {
        [
            Person(id: "lead", name: "Deniz", role: String(localized: "Product lead")),
            Person(id: "design", name: "Ece", role: String(localized: "Design"), lead: "lead"),
            Person(id: "mobile", name: "Kerem", role: String(localized: "Mobile"), lead: "lead"),
            Person(id: "web", name: "Mert", role: String(localized: "Web"), lead: "lead"),
            Person(id: "ui", name: "Selin", role: String(localized: "Interface"), lead: "design"),
            Person(id: "research", name: "Bora", role: String(localized: "Research"), lead: "design"),
            Person(id: "android", name: "Aslı", role: "Android", lead: "mobile"),
            Person(id: "ios", name: "Can", role: "iOS", lead: "mobile"),
            Person(id: "frontend", name: "Defne", role: String(localized: "Front end"), lead: "web")
        ]
    }
}

/// A release's steps: some steps have links from two steps, so the graph is laid out in layers, its links with heads at
/// their ends; the link from the build to the signing passes through the tests' layer. The links' shape is chosen; the
/// zoom buttons are the `PantrixGraphZoom` over the graph. How a link that closes a circle is drawn is on the
/// "Diagnostics" page.
private struct GraphPipelineSample: View {
    @State private var graph = PantrixGraphState()
    @State private var shape = PantrixGraphLinkShape.curve

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .curve, label: String(localized: "Curve"), tagKey: "curve"),
                PantrixSegmentOption(value: .elbow, label: String(localized: "Elbow"), tagKey: "elbow"),
                PantrixSegmentOption(value: .straight, label: String(localized: "Straight"), tagKey: "straight")
            ],
            selected: $shape,
            fullWidth: false,
            tagKey: "shape"
        )
        PantrixGraphZoom(graph, tagKey: "pipeline")
        PantrixGraph(
            nodes: releaseSteps,
            links: [
                PantrixGraphLink(from: "code", to: "build"),
                PantrixGraphLink(from: "build", to: "unit"),
                PantrixGraphLink(from: "build", to: "ui"),
                PantrixGraphLink(from: "unit", to: "sign"),
                PantrixGraphLink(from: "ui", to: "sign"),
                PantrixGraphLink(from: "build", to: "sign", label: String(localized: "package")),
                PantrixGraphLink(from: "sign", to: "release")
            ],
            state: graph,
            zoomButtons: false,
            style: PantrixGraphStyle(layerGap: 56, linkShape: shape, arrowSize: 7),
            tagKey: "pipeline"
        ) { node in
            PantrixText(node.label, maxLines: 1).padding(10)
        }
        .frame(height: 320)
    }

    private var releaseSteps: [PantrixGraphNode] {
        [
            ("code", String(localized: "Code")),
            ("build", String(localized: "Build")),
            ("unit", String(localized: "Unit tests")),
            ("ui", String(localized: "UI tests")),
            ("sign", String(localized: "Signing")),
            ("release", String(localized: "Release"))
        ]
        .map { PantrixGraphNode(key: $0, label: $1, size: CGSize(width: 128, height: 40)) }
    }
}

/// Fifteen hundred cards: only those in view and at its edges are made, and the layout is worked out away from the main
/// thread. The graph is fitted as it opens; the button chooses a card at random and brings it into view.
///
/// This graph stands in a page that scrolls: with `panning: .twoFingers` one finger that lands on it scrolls the page,
/// and two fingers move the graph. A trackpad, a wheel and the keys still move it alone.
private struct GraphLargeSample: View {
    @State private var tree = LargeTree(count: 1500)
    @State private var graph = PantrixGraphState()
    @State private var chosen: String?

    var body: some View {
        PantrixButton(
            String(localized: "Go to a card at random"),
            variant: .outline,
            size: .small,
            tagKey: "random"
        ) {
            chosen = tree.nodes.randomElement()?.key
        }
        PantrixGraph(
            nodes: tree.nodes,
            links: tree.links,
            state: graph,
            selectedKey: chosen,
            panning: .twoFingers,
            tagKey: "large",
            onSelect: { chosen = $0 }
        ) { node in
            PantrixText(node.label, maxLines: 1).padding(EdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10))
        }
        .frame(height: 360)
        .onAppear { graph.fit() }
        .onChange(of: chosen) { if let chosen { graph.bringIntoView(chosen) } }
    }
}

/// A tree of so many cards, each with three children.
private struct LargeTree {
    let nodes: [PantrixGraphNode]
    let links: [PantrixGraphLink]

    init(count: Int) {
        nodes = (0..<count).map { place in
            let label = String(localized: "Card \(String(place))")
            return PantrixGraphNode(key: "k\(place)", label: label, size: CGSize(width: 96, height: 32))
        }
        links = (1..<count).map { PantrixGraphLink(from: "k\(($0 - 1) / 3)", to: "k\($0)") }
    }
}

/// A graph with colours of its own, a plain ground and links at right angles; its cards are given no size, and each is
/// measured as large as its content. A card makes its own button that closes it with `toggle()`: closed, it writes how
/// many children it has, and while the keys are on it, it puts a mark at its side.
private struct GraphOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set = ["pantrix", "foundation", "components"]

    var body: some View {
        let info = theme.colors.info
        PantrixGraph(
            nodes: LibraryModule.all.map { PantrixGraphNode(key: $0.id, label: $0.name) },
            links: LibraryModule.all.compactMap { module in
                module.parent.map { PantrixGraphLink(from: $0, to: module.id) }
            },
            expanded: $open,
            ground: .plain,
            style: PantrixGraphStyle(layerGap: 48, linkShape: .elbow),
            colors: PantrixGraphColors(
                ground: info.container,
                node: theme.colors.surface,
                border: info.color,
                link: info.color,
                linkLabel: info.onContainer
            ),
            tagKey: "modules"
        ) { node in
            ModuleCard(node: node, children: LibraryModule.all.count { $0.parent == node.key })
        }
        .frame(height: 300)
    }
}

/// What a module's card shows: its name, and where it has children a button that closes it and opens it.
private struct ModuleCard: View {
    @Environment(\.pantrixGraphCard) private var card
    let node: PantrixGraphNode
    let children: Int

    var body: some View {
        HStack(spacing: 0) {
            PantrixText(card?.focused == true ? "▸ \(node.label)" : node.label)
            if let card, card.hasChildren {
                PantrixButton(
                    card.expanded ? String(localized: "Close") : String(localized: "Open (\(children))"),
                    variant: .text,
                    size: .extraSmall,
                    tagKey: "toggle_\(node.key)",
                    action: card.toggle
                )
            }
        }
        .padding(8)
    }
}

/// A module of a library, with the module it is part of.
private struct LibraryModule {
    let id: String
    var parent: String?

    var name: String { id.prefix(1).uppercased() + id.dropFirst() }

    static let all = [
        LibraryModule(id: "pantrix"),
        LibraryModule(id: "foundation", parent: "pantrix"),
        LibraryModule(id: "components", parent: "pantrix"),
        LibraryModule(id: "testing", parent: "pantrix"),
        LibraryModule(id: "theme", parent: "foundation"),
        LibraryModule(id: "tokens", parent: "foundation"),
        LibraryModule(id: "a11y", parent: "foundation"),
        LibraryModule(id: "elements", parent: "components"),
        LibraryModule(id: "data", parent: "components"),
        LibraryModule(id: "chart", parent: "components")
    ]
}
