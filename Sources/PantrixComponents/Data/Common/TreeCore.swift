import PantrixFoundation
import SwiftUI

/// What a tree is told besides its nodes.
struct TreeOptions {
    let component: String
    let expanded: Binding<Set<String>>
    let selection: PantrixTreeSelection
    let selected: Binding<Set<String>>?
    let loading: Set<String>
    let guides: Bool
    let style: PantrixTreeViewStyle?
    let colors: PantrixTreeViewColors?
    let tagKey: String?
    let rowAction: ((PantrixTreeNode) -> PantrixTreeRowAction?)?
    let trailing: ((PantrixTreeNode) -> AnyView)?
}

/// Draws a tree of nodes as a filter and its open branches show it, and keeps what the reader closed of what the filter
/// opened while the filter is the same.
struct NodeTree: View {
    let nodes: [PantrixTreeNode]
    let filter: String
    @Kept var options: TreeOptions
    /// What moves a tree that scrolls, or nil for one that is as tall as its rows.
    let state: PantrixTreeViewState?
    @State private var kept = TreeShapeKept()
    @State private var closed: Set<String> = []
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let shape = kept.shape(
            nodes,
            expanded: options.expanded.wrappedValue,
            filter: filter,
            closed: closed,
            locale: theme.locale
        )
        TreeCore(
            shape: shape,
            options: options,
            nodes: nodes,
            state: state,
            closed: $closed
        )
        .onChange(of: filter) { closed = [] }
    }
}

/// The rows of a tree one under another, walked by a keyboard's keys as one stop: all of them, or where the tree
/// scrolls the ones in view.
struct TreeCore: View {
    let shape: any TreeShape
    @Kept var options: TreeOptions
    /// Every node of the tree, where the tree knows them: what a checkbox stands for.
    let nodes: [PantrixTreeNode]
    let state: PantrixTreeViewState?
    @Binding var closed: Set<String>
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    /// The row the keys are on, or were last.
    @State private var walked: String?
    @State private var keys = KeysHeld()
    @State private var rowHeight: CGFloat?
    @FocusState private var holdsTheKeys: Bool

    init(
        shape: any TreeShape,
        options: TreeOptions,
        nodes: [PantrixTreeNode],
        state: PantrixTreeViewState?,
        closed: Binding<Set<String>>
    ) {
        self.shape = shape
        self.options = options
        self.nodes = nodes
        self.state = state
        _closed = closed
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixTreeViewStyle.self, override: options.style)
        let paint = TreeViewPaint(options.colors, around: around.written, in: theme.colors)
        let tag = around.tag(options.component, options.tagKey)
        let scene = TreeScene(
            shape: shape,
            options: options,
            style: style,
            paint: paint,
            checks: options.selection == .checkbox
                ? TreeChecks(nodes, given: options.selected?.wrappedValue ?? []) : nil,
            iconSize: theme.iconSize(style.iconSize ?? .large),
            tag: tag,
            acts: TreeActs(
                choose: { choose($0, tag) },
                toggle: {
                    takeKeys(at: $0.key)
                    setOpen([$0.key], !shape.open.contains($0.key), tag)
                },
                run: { action, node in
                    report("action", node.key, tag)
                    action.action()
                }
            )
        )
        rows(scene)
            .background(paint.container ?? .clear)
            .takesKeys(shape.count > 0, holds: $holdsTheKeys, keys: $keys) { pressed($0, scene, tag) }
            .accessibilityElement(children: .contain)
            .checkContrast(options.component) { paint.pairs }
            .pantrixTestTag(tag)
    }

    @ViewBuilder
    private func rows(_ scene: TreeScene) -> some View {
        let motion = around.theme.motion
        let stop = keys.isShown ? shape.stop(after: walked, chosen: scene.selected) : nil
        if let state {
            // Only the rows in view are made, and one is known by its place where there are too many to tell apart by
            // key at each change.
            ScrollViewReader { scroll in
                ScrollView(.vertical) {
                    LazyVStack(spacing: 0) {
                        if shape.count <= Self.mostMoved {
                            ForEach((0..<shape.count).map { shape.row(at: $0) }, id: \.node.key) { row in
                                TreeRow(row: row, scene: scene, isWalked: row.node.key == stop)
                                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { rowHeight = $0 }
                            }
                        } else {
                            ForEach(0..<shape.count, id: \.self) { index in
                                let row = shape.row(at: index)
                                TreeRow(row: row, scene: scene, isWalked: row.node.key == stop)
                                    .onGeometryChange(for: CGFloat.self, of: \.size.height) { rowHeight = $0 }
                            }
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                // As tall as its rows, up to the room it has.
                .frame(maxHeight: rowHeight.map { $0 * CGFloat(shape.count) } ?? .infinity)
                // A branch that opens for a row that is asked for opens at once: rows on their way are not yet where
                // the scroll looks for them.
                .animation(state.wanted == nil ? motion.animation(motion.normal) : nil, value: shape.open)
                .onChange(of: state.wanted, initial: true) { reveal(state, scroll) }
                .onChange(of: shape.count) { reveal(state, scroll) }
            }
        } else {
            VStack(spacing: 0) {
                ForEach((0..<shape.count).map { shape.row(at: $0) }, id: \.node.key) { row in
                    TreeRow(row: row, scene: scene, isWalked: row.node.key == stop)
                        .transition(.opacity)
                }
            }
            .animation(motion.animation(motion.normal), value: shape.open)
        }
    }

    /// The most rows a tree that scrolls knows by their keys, so that they move as branches open and close.
    private static let mostMoved = 2000

    /// Brings the row that is asked for into view, once the tree shows it.
    private func reveal(_ state: PantrixTreeViewState, _ scroll: ScrollViewProxy) {
        guard let key = state.wanted?.key, let index = shape.index(of: key) else { return }
        // No further than it has to go: a row above comes to the top, and one below to the foot.
        if shape.count <= Self.mostMoved { scroll.scrollTo(key) } else { scroll.scrollTo(index) }
        state.wanted = nil
    }

    // MARK: What happens

    private func report(_ action: String, _ key: String, _ tag: String?) {
        around.track(options.component, action, tag: tag, props: ["node": key])
    }

    /// The keys go on from the row that was pressed.
    private func takeKeys(at key: String) {
        if !holdsTheKeys { keys = KeysHeld(isByPress: true) }
        walked = key
        holdsTheKeys = true
    }

    private func choose(_ node: PantrixTreeNode, _ tag: String?) {
        guard let selected = options.selected else { return }
        takeKeys(at: node.key)
        if options.selection == .checkbox {
            let checks = TreeChecks(nodes, given: selected.wrappedValue)
            report(checks.checked.contains(node.key) ? "uncheck" : "check", node.key, tag)
            selected.wrappedValue = checks.toggled(node)
        } else if !selected.wrappedValue.contains(node.key) {
            report("select", node.key, tag)
            selected.wrappedValue = [node.key]
        }
    }

    /// Opens some branches, or closes them, and reports each that changes.
    ///
    /// A branch that a filter opened closes for the reader alone while the filter is the same. The caller is asked for
    /// the rest.
    private func setOpen(_ wanted: [String], _ isOpen: Bool, _ tag: String?) {
        let changing = wanted.filter { shape.open.contains($0) != isOpen }
        changing.forEach { report(isOpen ? "expand" : "collapse", $0, tag) }
        let expanded = options.expanded.wrappedValue
        if isOpen {
            closed.subtract(changing)
            let more = changing.filter { !shape.forced.contains($0) && !expanded.contains($0) }
            if !more.isEmpty { options.expanded.wrappedValue = expanded.union(more) }
        } else {
            closed.formUnion(changing.filter(shape.forced.contains))
            if changing.contains(where: expanded.contains) {
                options.expanded.wrappedValue = expanded.subtracting(changing)
            }
        }
    }

    private func pressed(_ press: KeyPress, _ scene: TreeScene, _ tag: String?) -> Bool {
        guard let at = shape.stop(after: walked, chosen: scene.selected), let index = shape.index(of: at) else {
            return false
        }
        let node = shape.row(at: index).node
        walked = at
        if press.key == .return, press.modifiers.contains(.shift), let action = scene.action(of: node) {
            scene.acts.run(action, node)
            return true
        }
        if press.key == .return || press.key == .space {
            scene.press(node)?()
            return true
        }
        let isRightToLeft = direction == .rightToLeft
        let letter = press.modifiers.isDisjoint(with: [.command, .control, .option]) ? press.characters.first : nil
        guard
            let move = shape.move(for: press.key, at: at, isRightToLeft: isRightToLeft)
                ?? letter.flatMap({ shape.typed($0, at: at, around.theme.locale) })
        else { return false }
        switch move {
        case .go(let key):
            walked = key
            state?.scrollToKey(key)
        case .open(let keys): setOpen(keys, true, tag)
        case .close(let key): setOpen([key], false, tag)
        }
        return true
    }
}
