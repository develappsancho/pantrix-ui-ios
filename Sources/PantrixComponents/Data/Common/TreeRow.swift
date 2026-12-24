import PantrixFoundation
import SwiftUI

/// Everything a row of a tree is drawn and pressed by: one object all of a tree's rows point at.
@MainActor
final class TreeScene {
    let shape: any TreeShape
    let style: PantrixTreeViewStyle
    let paint: TreeViewPaint
    let selection: PantrixTreeSelection
    /// Whether a press on a row chooses it or checks it, and the twisty is the press that opens it.
    let chooses: Bool
    let selected: Set<String>
    let checks: TreeChecks?
    let loading: Set<String>
    let guides: Bool
    let iconSize: CGFloat
    let tag: String?
    let trailing: ((PantrixTreeNode) -> AnyView)?
    let rowAction: ((PantrixTreeNode) -> PantrixTreeRowAction?)?
    let acts: TreeActs

    init(
        shape: any TreeShape,
        options: TreeOptions,
        style: PantrixTreeViewStyle,
        paint: TreeViewPaint,
        checks: TreeChecks?,
        iconSize: CGFloat,
        tag: String?,
        acts: TreeActs
    ) {
        self.shape = shape
        self.style = style
        self.paint = paint
        self.checks = checks
        self.iconSize = iconSize
        self.tag = tag
        self.acts = acts
        selection = options.selection
        chooses = options.selection != .none && options.selected != nil
        selected = options.selected?.wrappedValue ?? []
        loading = options.loading
        guides = options.guides
        trailing = options.trailing
        rowAction = options.rowAction
    }

    func isOpen(_ node: PantrixTreeNode) -> Bool { shape.open.contains(node.key) }

    /// Whether a node is the chosen row of a tree that chooses one.
    func isChosen(_ node: PantrixTreeNode) -> Bool {
        selection == .single && node.enabled && selected.contains(node.key)
    }

    /// What a press on a node's row does, or nil where it does nothing: a leaf of a tree that does not choose.
    func press(_ node: PantrixTreeNode) -> (() -> Void)? {
        if chooses { return node.enabled ? { [acts] in acts.choose(node) } : nil }
        return node.hasChildren ? { [acts] in acts.toggle(node) } : nil
    }

    func action(of node: PantrixTreeNode) -> PantrixTreeRowAction? { node.enabled ? rowAction?(node) : nil }
}

/// What a press on a tree asks of its caller.
struct TreeActs {
    let choose: (PantrixTreeNode) -> Void
    let toggle: (PantrixTreeNode) -> Void
    let run: (PantrixTreeRowAction, PantrixTreeNode) -> Void
}

/// A row of a tree: at its depth's indent its twisty, its checkbox where the tree has them, its icon, its label, what
/// stands at its end and what the tree draws there. Its fill spans the tree whatever its depth.
struct TreeRow: View {
    let row: TreeRowAt
    let scene: TreeScene
    /// Whether the keyboard's keys are on the row, and shown to be.
    let isWalked: Bool
    @Environment(\.pantrixTheme) private var theme

    private var node: PantrixTreeNode { row.node }

    var body: some View {
        let (style, paint) = (scene.style, scene.paint)
        let isChosen = scene.isChosen(node)
        let ink = !node.enabled ? paint.disabled : isChosen ? paint.selectedContent : paint.content
        let quiet = !node.enabled ? paint.disabled : isChosen ? paint.selectedContent : paint.quiet
        let padding = style.horizontalPadding ?? 0
        let start = padding + (style.indent ?? 0) * CGFloat(row.depth)
        let press = scene.press(node)
        let shape = theme.shape(style.shape ?? .small)
        HStack(spacing: style.gap) {
            twisty(quiet)
            if scene.selection == .checkbox {
                CheckboxBox(
                    state: scene.checks?.state(of: node.key) ?? .off,
                    paint: CheckboxPaint(nil, in: theme.colors, isEnabled: node.enabled, isInError: false),
                    style: theme.style(PantrixCheckboxStyle.self),
                    isFocused: false
                )
            }
            if let icon = node.icon { PantrixIcon(icon, size: scene.iconSize, tint: ink) }
            label(ink, isChosen: isChosen).frame(maxWidth: .infinity, alignment: .leading)
            if let end = node.trailing {
                PantrixText(end, style: theme.typography.footnote, color: quiet, maxLines: 1).layoutPriority(1)
            }
            if let trailing = scene.trailing { trailing(node).layoutPriority(1) }
            if scene.action(of: node) != nil { Color.clear.frame(width: scene.iconSize, height: scene.iconSize) }
        }
        .padding(.leading, start)
        .padding(.trailing, padding)
        .frame(minHeight: max(style.rowHeight ?? 0, theme.platform.minTouchTarget))
        .allowsHitTesting(false)
        .modifier(SilentPress(press: press, fill: isChosen ? paint.selectedContainer : nil, ink: ink, shape: shape))
        .background { if scene.guides, row.depth > 0 { guides(padding) } }
        .overlay(alignment: .leading) { if scene.chooses, node.hasChildren { twistyRoom(start) } }
        .focusRing(
            isWalked,
            shape: shape,
            color: isChosen ? ink : paint.ring,
            width: theme.platform.focusRingWidth,
            inset: true
        )
        .accessibilityElement(children: .combine)
        .accessibilityValue(said)
        .accessibilityAddTraits(press == nil ? [] : .isButton)
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .modifier(TreeRowActions(node: node, scene: scene, press: press))
        .overlay(alignment: .trailing) {
            if let action = scene.action(of: node) { button(action, padding, quiet) }
        }
        .pantrixTestTag(scene.tag.map { "\($0).\(pantrixTestTagOf("Node", tagKey: node.tagKey ?? node.key))" })
    }

    /// Whether the row is chosen, or its checkbox checked.
    private var isPicked: Bool {
        scene.selection == .checkbox ? scene.checks?.state(of: node.key) == .on : scene.isChosen(node)
    }

    /// What a screen reader is told of a row besides its label: for a branch whether it is open and how many children a
    /// closed one has, and how deep the row stands.
    private var said: String {
        let strings = theme.strings
        let isOpen = scene.isOpen(node)
        let count = node.childCount ?? scene.shape.childCount(of: node)
        return strings.listed(
            node.hasChildren ? (isOpen ? strings.expanded : strings.collapsed) : nil,
            node.hasChildren && !isOpen && count > 0 ? strings.itemCount(count) : nil,
            strings.level(row.depth + 1)
        )
    }

    // MARK: What the row shows

    /// A chevron that points along the row while its branch is closed and turns to point down as it opens, a spinner
    /// while its children load, and nothing on a leaf.
    private func twisty(_ ink: Color) -> some View {
        ZStack {
            if scene.loading.contains(node.key) {
                PantrixSpinner(size: scene.iconSize, color: ink)
            } else if node.hasChildren {
                let isOpen = scene.isOpen(node)
                PantrixIcon(.chevronForward, size: scene.iconSize, tint: ink)
                    .turnedDown(isOpen)
                    .animation(theme.motion.animation(theme.motion.normal), value: isOpen)
            }
        }
        .frame(width: scene.iconSize, height: scene.iconSize)
        .accessibilityHidden(true)
    }

    /// The label in the node's own styles where it has them, with what a filter found marked over them. On the chosen
    /// row and on one that cannot be chosen those styles keep all but their colours, and the label is written in the
    /// row's ink.
    private func label(_ ink: Color, isChosen: Bool) -> some View {
        var text = node.styledLabel ?? AttributedString(node.label)
        if isChosen || !node.enabled {
            // A stretch on a fill of its own keeps its colour, which is the one that reads on that fill.
            for run in text.runs where run.backgroundColor == nil { text[run.range].foregroundColor = nil }
        }
        for place in scene.shape.found[node.key] ?? [] {
            let start = text.index(text.startIndex, offsetByCharacters: place.lowerBound)
            let range = start..<text.index(start, offsetByCharacters: place.count)
            // A row that cannot be chosen is faint all through: its letters keep its colour, on a faint mark.
            text[range].backgroundColor = node.enabled ? scene.paint.match : scene.paint.match.disabledOnAFill
            if node.enabled, let ink = scene.paint.onMatch { text[range].foregroundColor = ink }
        }
        return PantrixText(
            text,
            style: theme.typography[scene.style.labelRole ?? .body],
            color: ink,
            maxLines: 1,
            role: .label
        )
    }

    /// The line of every branch the row stands in, which run on through the rows under it as one line.
    private func guides(_ padding: CGFloat) -> some View {
        let width = scene.style.guideWidth ?? 0
        return ZStack(alignment: .leading) {
            ForEach(0..<row.depth, id: \.self) { depth in
                scene.paint.guide.frame(width: width)
                    .padding(
                        .leading,
                        padding + (scene.style.indent ?? 0) * CGFloat(depth) + (scene.iconSize - width) / 2
                    )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    // MARK: What is pressed in it

    /// Where the tree chooses, a press of its own that opens and closes a branch: on the row's start, all its height,
    /// up to its twisty and half a gap past it. The twisty is drawn small, and that is room for a finger.
    private func twistyRoom(_ start: CGFloat) -> some View {
        Color.clear.contentShape(.rect)
            .frame(width: start + scene.iconSize + (scene.style.gap ?? 0) / 2)
            .onTapGesture { scene.acts.toggle(node) }
            .accessibilityHidden(true)
    }

    /// The button of the row's action, which is pressed in as much as a finger needs round the icon, reaching into the
    /// row's end. A screen reader is offered it among the row's actions.
    private func button(_ action: PantrixTreeRowAction, _ padding: CGFloat, _ ink: Color) -> some View {
        let gap = scene.style.gap ?? 0
        let lit = scene.iconSize + gap * 2
        let reach = max(theme.platform.minTouchTarget, lit)
        return Button {
            scene.acts.run(action, node)
        } label: {
            PantrixIcon(action.icon, size: scene.iconSize, tint: ink)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .frame(width: lit, height: lit)
                    .overlay { PressCover(state: state, ink: ink, shape: .capsule) }
                    .padding(.trailing, max(0, padding - gap))
                    .frame(width: reach, height: reach, alignment: .trailing)
                    .contentShape(.rect)
            }
        )
        .accessibilityHidden(true)
        .pantrixTestTag(scene.tag.map { "\($0).\(pantrixTestTagOf("Action", tagKey: node.tagKey ?? node.key))" })
    }
}

/// What a screen reader can do with a row: press it, open or close its branch, and run its action.
private struct TreeRowActions: ViewModifier {
    let node: PantrixTreeNode
    let scene: TreeScene
    let press: (() -> Void)?
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content
            .accessibilityAction { press?() }
            .accessibilityActions {
                if scene.chooses, node.hasChildren {
                    Button(scene.isOpen(node) ? theme.strings.collapsed : theme.strings.expanded) {
                        scene.acts.toggle(node)
                    }
                }
                if let action = scene.action(of: node) {
                    Button(action.label) { scene.acts.run(action, node) }
                }
            }
    }
}
