import PantrixFoundation
import SwiftUI

/// Nodes and the links between them, laid out by the graph itself, on a ground that is moved and looked at closer by
/// hand: a document's structure, an organisation, what depends on what.
///
///     PantrixGraph(nodes: cards, links: links, selectedKey: chosen, expanded: $open, onSelect: { chosen = $0 }) { node
///     in HStack { PantrixText(node.label) Spacer() PantrixGraphFoldButton() } }
///
/// Each node is a card, and what is in the card is the caller's. A node that has a `size` is made only while it is in
/// view, which a graph of thousands of cards needs; one without is as large as its content asks to be. Where no node
/// has two links coming to it the graph is a tree, each parent across from the middle of its children; where one has,
/// the nodes are laid out in layers, in the order that crosses the fewest links. A link that closes a circle is drawn
/// backwards, in dashes, and lays nothing out.
///
/// Which card is chosen and which are open are the caller's. While the open cards change, the others glide to their new
/// places, and the card the change came from stays where it is on the screen. A drag moves the ground, two fingers look
/// closer, and its `state` does the same for a screen's own buttons.
///
/// With a keyboard the graph is one stop: the arrow that points the way the graph goes goes on to a card's first child,
/// opening a closed one first, the one that points back closes an open one that can be closed and otherwise goes to its
/// parent, and the two across go to the cards beside it. Plus and minus look closer and further off, and nought fits
/// the graph to its view. To a screen reader each card is its node's label, whether it is chosen, open or closed, its
/// place among its siblings and its level.
public struct PantrixGraph<Content: View>: View {
    private let nodes: [PantrixGraphNode]
    private let links: [PantrixGraphLink]
    private let given: PantrixGraphState?
    private let direction: PantrixGraphDirection
    private let selectedKey: String?
    private let expanded: Binding<Set<String>>?
    private let ground: PantrixGraphGround
    private let zoomButtons: Bool
    private let style: PantrixGraphStyle?
    private let colors: PantrixGraphColors?
    private let panning: PantrixGraphPanning
    private let tagKey: String?
    private let onSelect: ((String) -> Void)?
    private let content: (PantrixGraphNode) -> Content
    private var around = Surroundings()
    @State private var own = PantrixGraphState()
    @State private var kept = GraphKept()
    /// What each card without a size of its own was measured as, by its key.
    @State private var measured: [String: CGSize] = [:]
    @State private var view = CGSize.zero
    /// How tall the graph's own zoom buttons are.
    @State private var buttons: CGFloat = 0
    /// The card the keys are on, or were last.
    @State private var walked: String?
    /// The card the last change of what is open came from.
    @State private var anchor: String?
    @State private var keys = KeysHeld()
    @FocusState private var holdsTheKeys: Bool
    @Environment(\.layoutDirection) private var reading
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    /// - Parameters:
    ///   - nodes: The graph's nodes. No two have one key.
    ///   - links: The links between them, by the nodes' keys.
    ///   - state: Where the graph is moved to and how close it is looked at.
    ///   - direction: Which way the graph goes from a node to its children.
    ///   - selectedKey: The key of the chosen card, or nil for none.
    ///   - expanded: The keys of the open cards, or nil for a graph that does not close: every card open.
    ///   - ground: What the ground shows behind the cards.
    ///   - zoomButtons: Whether the graph's own zoom buttons stand in its lower corner.
    ///   - style: This graph's own changes to the theme's `PantrixGraphStyle`.
    ///   - colors: The graph's own colours, in place of the theme's.
    ///   - panning: What moves the graph by touch: one finger, or, in a page that scrolls, two.
    ///   - tagKey: The graph's automation key: it is `Graph_<tagKey>` and a card in it `Graph_<tagKey>.Node_<key>`, by
    ///     its node's own tag key where it has one.
    ///   - onSelect: Runs with the key of the card a press or a key chose. Without it no card is chosen.
    ///   - content: What a card shows for its node, inside the frame the graph gives it.
    public init(
        nodes: [PantrixGraphNode],
        links: [PantrixGraphLink],
        state: PantrixGraphState? = nil,
        direction: PantrixGraphDirection = .startToEnd,
        selectedKey: String? = nil,
        expanded: Binding<Set<String>>? = nil,
        ground: PantrixGraphGround = .dots,
        zoomButtons: Bool = true,
        style: PantrixGraphStyle? = nil,
        colors: PantrixGraphColors? = nil,
        panning: PantrixGraphPanning = .oneFinger,
        tagKey: String? = nil,
        onSelect: ((_ key: String) -> Void)? = nil,
        @ViewBuilder content: @escaping (PantrixGraphNode) -> Content
    ) {
        self.nodes = nodes
        self.links = links
        given = state
        self.direction = direction
        self.selectedKey = selectedKey
        self.expanded = expanded
        self.ground = ground
        self.zoomButtons = zoomButtons
        self.style = style
        self.colors = colors
        self.panning = panning
        self.tagKey = tagKey
        self.onSelect = onSelect
        self.content = content
    }

    /// The keys of the nodes to open for a graph to show its nodes down to so many links from its roots: nought shows
    /// the roots alone, one opens them, and a level past the deepest node opens them all.
    ///
    /// - Parameters:
    ///   - nodes: The graph's nodes, as it is given them.
    ///   - links: Its links, as it is given them.
    ///   - level: How many layers after the roots are to be shown.
    public static func expandedToLevel(_ nodes: [PantrixGraphNode], _ links: [PantrixGraphLink], level: Int) -> Set<
        String
    >
    where Content == EmptyView { graphKeys(of: nodes, links, toLevel: level) }

    private var state: PantrixGraphState { given ?? own }

    public var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixGraphStyle.self, override: style)
        let paint = GraphPaint(colors, in: theme.colors)
        let tag = around.tag("Graph", tagKey)
        let shape = kept.shape(nodes, links, expanded: expanded?.wrappedValue)
        let labelType = theme.typography[style.labelRole ?? .caption]
        let room = room(shape, style, CodeType(labelType, for: typeSize))
        let sizes = sizes(of: shape)
        let plan = sizes.flatMap { kept.plan(shape, room, $0) }
        let padding = style.contentPadding ?? 0
        let foot = zoomButtons ? buttons + (style.zoomPadding ?? 0) : 0
        ZStack(alignment: .topLeading) {
            GraphBackdrop(state: state, style: style, paint: paint, ground: ground, direction: direction)
            Color.clear.overlay(alignment: .topLeading) {
                if sizes == nil {
                    unmeasured(shape, style, paint, tag)
                } else {
                    onTheGround(style, paint, tag, room, labelType)
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .modifier(AsLargeAsTheGround(state: state, ground: plan?.size ?? .zero, padding: padding, foot: foot))
        .background(paint.ground)
        .contentShape(.rect)
        .gesture(GraphPan(state: state, panning: panning))
        .gesture(GraphPinch(state: state))
        .clipped()
        .overlay(alignment: .bottomTrailing) { if zoomButtons { corner(style, paint) } }
        .onGeometryChange(for: CGSize.self, of: \.size) { view = $0 }
        .onChange(of: kept.count, initial: true) { lay(plan, padding, foot) }
        .onChange(of: view) { state.pan == nil ? lay(plan, padding, foot) : state.resized(to: view, foot: foot) }
        .onChange(of: foot) { state.resized(to: view, foot: foot) }
        .task(id: kept.wanted) { await kept.layOutWanted() }
        .takesKeys(!shape.reading.isEmpty, holds: $holdsTheKeys, keys: $keys) { pressed($0, tag) }
        .accessibilityElement(children: .contain)
        .accessibilityScrollAction { readOn(from: $0) }
        .checkContrast("Graph") { paint.pairs }
        .checkGraphCycles("Graph", cycles: shape.cycles)
        .pantrixTestTag(tag)
    }

    /// Hands the state the layout as it is now.
    private func lay(_ plan: GraphPlan?, _ padding: CGFloat, _ foot: CGFloat) {
        guard let plan else { return }
        let motion = around.theme.motion
        state.seconds = reducesMotion ? 0 : motion.normal
        state.laidOut(
            plan,
            in: view,
            padding: padding,
            foot: foot,
            isFromTheRight: reading == .rightToLeft,
            anchor: anchor ?? selectedKey
        )
        anchor = nil
    }

    /// The style's gaps, and from the start to the end the room the labels of the links that come to each layer need.
    private func room(_ shape: GraphShape, _ style: PantrixGraphStyle, _ type: CodeType) -> GraphRoom {
        let gap = style.layerGap ?? 0
        var room = GraphRoom(
            direction: direction,
            layerGap: gap,
            siblingGap: style.siblingGap ?? 0,
            isFromTheRight: reading == .rightToLeft
        )
        guard direction == .startToEnd, links.contains(where: { $0.label != nil }) else { return room }
        room.labelGaps = Array(repeating: 0, count: shape.layerCount)
        for link in shape.shownLinks {
            guard let label = links[link].label else { continue }
            // A link that closes a circle comes to its card from the other side: its label stands in the gap after it.
            let layer = shape.layer[shape.to[link]] + (shape.isBack[link] ? 1 : 0)
            guard room.labelGaps.indices.contains(layer) else { continue }
            let need = kept.width(of: label, in: type) + labelAlong * 1.5 + labelRoom * 2
            room.labelGaps[layer] = min(max(room.labelGaps[layer], need), gap * 3)
        }
        return room
    }

    /// The size of each shown card, or nil where one is not measured yet.
    private func sizes(of shape: GraphShape) -> [Int: CGSize]? {
        var sizes: [Int: CGSize] = [:]
        for node in shape.reading {
            guard let size = nodes[node].size ?? measured[nodes[node].key] else { return nil }
            sizes[node] = size
        }
        return sizes
    }

    // MARK: What is drawn

    /// The cards that have no size of their own, made out of sight to be measured before the graph is first laid out.
    private func unmeasured(_ shape: GraphShape, _ style: PantrixGraphStyle, _ paint: GraphPaint, _ tag: String?)
        -> some View
    {
        ZStack {
            ForEach(shape.reading.filter { nodes[$0].size == nil }, id: \.self) { node in
                card(node, shape, style, paint, tag)
            }
        }
        .hidden()
        .accessibilityHidden(true)
    }

    /// The labels and the cards near the view, on the ground: the ground alone is moved and grown as it is dragged.
    private func onTheGround(
        _ style: PantrixGraphStyle,
        _ paint: GraphPaint,
        _ tag: String?,
        _ room: GraphRoom,
        _ labelType: PantrixTextStyle
    ) -> some View {
        let motion = state.motion
        let near = state.near
        return ZStack(alignment: .topLeading) {
            if let plan = motion.plan {
                ForEach(plan.links(in: near).filter { plan.shape.links[$0].label != nil }, id: \.self) { link in
                    label(link, plan, room, paint, labelType)
                }
                ForEach(shown(plan, near), id: \.self) { key in
                    if let node = plan.shape.places[key], let place = motion.card(node) {
                        card(node, plan.shape, style, paint, tag)
                            .frame(width: place.box.width, height: place.box.height, alignment: .topLeading)
                            .offset(x: place.box.minX, y: place.box.minY)
                            .opacity(place.opacity)
                    }
                }
            }
        }
        .modifier(OnTheGround(state: state))
    }

    /// The cards near the view, and the one the keys are on.
    private func shown(_ plan: GraphPlan, _ near: CGRect) -> [String] {
        // A card without a size of its own is made wherever it stands, so that it is measured as it changes.
        let shown = plan.shape.reading.filter { node in
            let card = plan.shape.nodes[node]
            return card.size == nil || card.key == walked || plan.boxes[node]?.intersects(near) == true
        }
        return shown.map { plan.shape.nodes[$0].key }
    }

    @ViewBuilder
    private func card(_ node: Int, _ shape: GraphShape, _ style: PantrixGraphStyle, _ paint: GraphPaint, _ tag: String?)
        -> some View
    {
        let card = shape.nodes[node]
        let view = GraphCardView(
            node: card,
            card: PantrixGraphCard(
                selected: card.key == selectedKey,
                focused: keys.isShown && card.key == walked,
                expanded: shape.isOpen[node],
                hasChildren: shape.hasChildren[node],
                folds: expanded != nil,
                turn: { toggle(card.key, tag) }
            ),
            said: said(node, shape),
            order: shape.readingIndex[node] ?? 0,
            style: style,
            paint: paint,
            tag: tag.map { "\($0).\(pantrixTestTagOf("Node", tagKey: card.tagKey ?? card.key))" },
            choose: onSelect == nil ? nil : { choose(card.key, tag, byPress: true) },
            content: { AnyView(content(card).environment(\.layoutDirection, reading)) }
        )
        if card.size == nil {
            view.fixedSize().onGeometryChange(for: CGSize.self, of: \.size) { measured[card.key] = $0 }
        } else {
            view
        }
    }

    /// A link's label, written on a patch of the ground beside the card the link comes to, and over the link.
    @ViewBuilder
    private func label(
        _ link: Int,
        _ plan: GraphPlan,
        _ room: GraphRoom,
        _ paint: GraphPaint,
        _ type: PantrixTextStyle
    ) -> some View {
        let isBack = plan.shape.isBack[link]
        let isFromTheRight = room.isFromTheRight
        let layer = plan.shape.layer[plan.shape.to[link]] + (isBack ? 1 : 0)
        let isAcross = direction == .startToEnd
        let most = isAcross ? room.gap(before: layer) - labelAlong * 1.5 : plan.boxes[plan.shape.to[link]]?.width ?? 0
        if let text = plan.shape.links[link].label, let way = state.motion.way(link), let end = way.points.last {
            // Before its card, or after it where the link closes a circle; over the link, or beside it from the top
            // down.
            let isOnTheLeft = isAcross ? isFromTheRight == isBack : isFromTheRight
            let isUnder = !isAcross && isBack
            let (x, y): (CGFloat, CGFloat) = isAcross ? (labelAlong, labelOver) : (labelOver, labelOver)
            let width = min(kept.width(of: text, in: CodeType(type, for: typeSize)) + labelRoom * 2, max(0, most))
            PantrixText(text, style: type, color: paint.linkLabel, maxLines: 1)
                .padding(.horizontal, labelRoom)
                .frame(width: width)
                .background(paint.ground, in: RoundedRectangle(cornerRadius: labelRoom))
                .fixedSize()
                .frame(
                    width: 0,
                    height: 0,
                    alignment: Alignment(
                        horizontal: isOnTheLeft ? .trailing : .leading,
                        vertical: isUnder ? .top : .bottom
                    )
                )
                .offset(x: end.x + (isOnTheLeft ? -x : x), y: end.y + (isUnder ? y : -y))
                .opacity(way.opacity)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// The graph's own zoom buttons, on a card of their own.
    private func corner(_ style: PantrixGraphStyle, _ paint: GraphPaint) -> some View {
        let shape = around.theme.shape(style.shape ?? .medium)
        // The cards are read first, each lower than the one before it: the buttons come after the last of them.
        return PantrixGraphZoom(state, button: 32, tagKey: tagKey)
            .accessibilitySortPriority(-Double(nodes.count))
            .padding(cornerRoom)
            .background(paint.node, in: shape)
            .edge(paint.border, width: style.borderWidth ?? 0, in: shape)
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { buttons = $0 }
            .padding(style.zoomPadding ?? 0)
    }

    /// What a screen reader is told of a card besides its label: whether it is open where the graph folds, its place
    /// among its siblings, and its level.
    private func said(_ node: Int, _ shape: GraphShape) -> String {
        let strings = around.theme.strings
        let state = shape.isOpen[node] ? strings.expanded : strings.collapsed
        return strings.listed(
            expanded != nil && shape.hasChildren[node] ? state : nil,
            strings.itemPosition(shape.position[node] + 1, count: shape.siblings[node]),
            strings.level(shape.layer[node] + 1)
        )
    }

    // MARK: What happens

    private func report(_ action: String, _ props: [String: String], _ tag: String?) {
        around.track("Graph", action, tag: tag, props: props)
    }

    private func choose(_ key: String, _ tag: String?, byPress: Bool) {
        if byPress {
            // The keys go on from the card that was pressed.
            if !holdsTheKeys { keys = KeysHeld(isByPress: true) }
            walked = key
            holdsTheKeys = true
        }
        guard let onSelect, key != selectedKey else { return }
        report("select", ["node": key], tag)
        onSelect(key)
    }

    private func toggle(_ key: String, _ tag: String?) {
        guard let expanded else { return }
        let isClosing = expanded.wrappedValue.contains(key)
        report(isClosing ? "collapse" : "expand", ["node": key], tag)
        anchor = key
        expanded.wrappedValue =
            isClosing ? expanded.wrappedValue.subtracting([key]) : expanded.wrappedValue.union([key])
    }

    /// The arrows go from card to card, Home and End to the first and the last a reader reaches; Return and Space
    /// choose the card; plus and minus look closer and further off, and nought fits the graph to its view.
    private func pressed(_ press: KeyPress, _ tag: String?) -> Bool {
        guard press.modifiers.isDisjoint(with: [.command, .control, .option]), let plan = state.motion.plan else {
            return false
        }
        let shape = plan.shape
        let start = [walked, selectedKey].compactMap(\.self).compactMap { shape.places[$0] }.first(where: shape.isShown)
        guard let active = start ?? shape.reading.first else { return false }
        walked = shape.nodes[active].key
        switch press.characters {
        case "+", "=", "-", "0":
            let way = press.characters == "-" ? "out" : press.characters == "0" ? "fit" : "in"
            if way == "in" { state.zoomIn() } else if way == "out" { state.zoomOut() } else { state.fit() }
            report("zoom", ["to": way], tag)
            return true
        default: break
        }
        if press.key == .return || press.key == .space {
            choose(shape.nodes[active].key, tag, byPress: false)
            return onSelect != nil
        }
        let step = step(for: press.key)
        let canTurn = expanded != nil && shape.hasChildren[active]
        if canTurn, step == .onward && !shape.isOpen[active] || step == .back && shape.isOpen[active] {
            toggle(shape.nodes[active].key, tag)
            return true
        }
        let to: Int?
        if let step {
            to = plan.step(step, from: active)
        } else {
            to = press.key == .home ? shape.reading.first : press.key == .end ? shape.reading.last : nil
        }
        guard let to else { return step != nil }
        walked = shape.nodes[to].key
        if let box = plan.boxes[to] { state.show(box) }
        return true
    }

    /// Which step an arrow takes: the one that points the way the graph goes goes on, and the two across it go to the
    /// cards beside.
    private func step(for key: KeyEquivalent) -> GraphPlan.Step? {
        let (forward, backward): (KeyEquivalent, KeyEquivalent) =
            reading == .rightToLeft ? (.leftArrow, .rightArrow) : (.rightArrow, .leftArrow)
        let isAcross = direction == .startToEnd
        switch key {
        case forward: return isAcross ? .onward : .after
        case backward: return isAcross ? .back : .before
        case .downArrow: return isAcross ? .after : .onward
        case .upArrow: return isAcross ? .before : .back
        default: return nil
        }
    }

    /// Brings a screen reader the card after the last wholly in view, or before the first, as a list scrolls on.
    private func readOn(from edge: Edge) {
        guard let plan = state.motion.plan else { return }
        let view = state.shownGround
        let inView = plan.shape.reading.indices.filter { plan.boxes[plan.shape.reading[$0]].map(view.contains) == true }
        let isForward = edge == .bottom || edge == .trailing
        guard let at = isForward ? inView.last.map({ $0 + 1 }) : inView.first.map({ $0 - 1 }),
            plan.shape.reading.indices.contains(at), let box = plan.boxes[plan.shape.reading[at]]
        else { return }
        state.show(box)
    }
}

/// The room at each side of a link's label on its patch of ground, and how round that is.
private let labelRoom: CGFloat = 3
/// How far a label stands from the card its link comes to, and over the link.
private let labelAlong: CGFloat = 8
private let labelOver: CGFloat = 6
/// The room round the graph's own zoom buttons on their card.
private let cornerRoom: CGFloat = 4

/// The keys of the nodes that stand fewer than so many layers down and have others after them.
private func graphKeys(of nodes: [PantrixGraphNode], _ links: [PantrixGraphLink], toLevel level: Int) -> Set<String> {
    let shape = GraphShape(nodes, links, expanded: nil)
    return Set(shape.reading.filter { shape.layer[$0] < level && shape.hasChildren[$0] }.map { nodes[$0].key })
}

/// Fills the room a graph is given, and in a room without a bound is as large as its cards. It alone reads how close
/// the graph is looked at: a pinch works nothing else out again.
private struct AsLargeAsTheGround: ViewModifier {
    let state: PantrixGraphState
    let ground: CGSize
    let padding: CGFloat
    let foot: CGFloat

    func body(content: Content) -> some View {
        content.frame(
            idealWidth: ground.width * state.zoom + padding * 2,
            maxWidth: .infinity,
            idealHeight: ground.height * state.zoom + padding * 2 + foot,
            maxHeight: .infinity
        )
    }
}

/// Moves and grows the ground as the state has it. It alone reads where the ground is: a drag makes no card again.
private struct OnTheGround: ViewModifier {
    let state: PantrixGraphState

    func body(content: Content) -> some View {
        content
            .scaleEffect(state.zoom, anchor: .topLeading)
            .offset(x: state.pan?.x ?? 0, y: state.pan?.y ?? 0)
            .opacity(state.pan == nil ? 0 : 1)
    }
}

/// What a graph worked out of its nodes and links, kept while nothing of them changes: its shape, its layout, and how
/// wide its labels are.
@Observable
@MainActor
private final class GraphKept {
    /// How many layouts there have been: what the state is handed the next one for.
    private(set) var count = 0
    @ObservationIgnored private var shape: (expanded: Set<String>?, value: GraphShape)?
    @ObservationIgnored private var plan: (room: GraphRoom, sizes: [Int: CGSize], value: GraphPlan)?
    /// A large layout that is to be worked out away from the main actor.
    private(set) var wanted: Wanted?
    @ObservationIgnored private var widths: [String: CGFloat] = [:]
    @ObservationIgnored private var type: CodeType?

    struct Wanted: Equatable, Sendable {
        let shape: GraphShape
        let room: GraphRoom
        let sizes: [Int: CGSize]
        let time: Int

        static func == (one: Wanted, other: Wanted) -> Bool { one.time == other.time }
    }

    func shape(_ nodes: [PantrixGraphNode], _ links: [PantrixGraphLink], expanded: Set<String>?) -> GraphShape {
        if let shape, shape.expanded == expanded, shape.value.nodes == nodes, shape.value.links == links {
            return shape.value
        }
        let made = GraphShape(nodes, links, expanded: expanded)
        shape = (expanded, made)
        plan = nil
        return made
    }

    /// The layout: worked out at once for a graph of a few hundred shown cards, and away from the main actor for a
    /// larger one, while the one before it stays shown.
    func plan(_ shape: GraphShape, _ room: GraphRoom, _ sizes: [Int: CGSize]) -> GraphPlan? {
        if let plan, plan.room == room, plan.sizes == sizes { return plan.value }
        guard shape.reading.count <= 500 else {
            if wanted?.room != room || wanted?.sizes != sizes || wanted?.shape.reading != shape.reading {
                let next = Wanted(shape: shape, room: room, sizes: sizes, time: (wanted?.time ?? 0) + 1)
                // Not in the middle of drawing the graph, which reads it.
                Task { self.wanted = next }
            }
            return nil
        }
        let made = GraphPlan(shape, room, sizes: sizes)
        plan = (room, sizes, made)
        Task { self.count += 1 }
        return made
    }

    func layOutWanted() async {
        guard let wanted else { return }
        let work = Task.detached(priority: .userInitiated) {
            GraphPlan(wanted.shape, wanted.room, sizes: wanted.sizes)
        }
        let made = await work.value
        guard !Task.isCancelled, self.wanted == wanted else { return }
        plan = (wanted.room, wanted.sizes, made)
        count += 1
    }

    /// How wide a label is, measured once.
    func width(of label: String, in type: CodeType) -> CGFloat {
        if self.type != type {
            self.type = type
            widths = [:]
        }
        if let width = widths[label] { return width }
        let width = type.width(of: label)
        widths[label] = width
        return width
    }
}
