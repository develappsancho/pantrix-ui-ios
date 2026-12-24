import PantrixFoundation
import SwiftUI

/// What a card of a `PantrixGraph` knows of itself, for what the app draws in it: `@Environment(\.pantrixGraphCard)`.
public struct PantrixGraphCard {
    /// Whether the card is the graph's chosen one, which its edge marks.
    public let selected: Bool
    /// Whether the keys are on the card.
    public let focused: Bool
    /// Whether what the card's links lead to is shown. A card the graph does not let close is always open.
    public let expanded: Bool
    /// Whether the card has links that lay nodes out after it, which closing it hides.
    public let hasChildren: Bool
    /// Whether the graph lets cards close.
    let folds: Bool
    let turn: @MainActor () -> Void

    /// Closes the card where it is open, and opens it where it is closed: changes the graph's `expanded` binding.
    /// Nothing happens on a card without children, or in a graph that does not fold.
    @MainActor
    public func toggle() { if folds, hasChildren { turn() } }
}

extension EnvironmentValues {
    /// The card of a `PantrixGraph` a view is drawn in, or nil outside one.
    @Entry public internal(set) var pantrixGraphCard: PantrixGraphCard?
}

/// The button that closes a card of a `PantrixGraph` and opens it again, for the card's head: a chevron that points on
/// along the way the graph goes while the card is closed, and down while it is open. A card without children, or in a
/// graph that does not fold, has none.
///
/// It is drawn for a finger and a pointer: the keys and a screen reader open and close the card itself.
public struct PantrixGraphFoldButton: View {
    @Environment(\.pantrixGraphCard) private var card
    @Environment(\.pantrixTheme) private var theme
    /// As large as a finger needs in a card's head.
    private let size: CGFloat = 32

    /// Makes the button of the card it stands in.
    public init() {}

    public var body: some View {
        if let card, card.hasChildren, card.folds {
            let motion = theme.motion
            PantrixIcon(.chevronForward, size: 16, tint: theme.colors.textSecondary)
                .turnedDown(card.expanded)
                .animation(motion.animation(motion.normal), value: card.expanded)
                .frame(width: size, height: size)
                .contentShape(.rect)
                .onTapGesture(perform: card.toggle)
                .accessibilityHidden(true)
        }
    }
}

/// A card of the graph: the frame the graph gives it, its fill, its edge, thicker and in the marking colour while it is
/// chosen, the ring while the keys are on it, and inside them what the app draws for its node.
///
/// To a screen reader the card is one thing: its node's label, whether it is chosen, open or closed, its place among
/// its siblings and its level, in the order a reader goes through the graph.
struct GraphCardView: View {
    let node: PantrixGraphNode
    let card: PantrixGraphCard
    /// What a screen reader is told of the card besides its label.
    let said: String
    /// Its place in the order a reader goes through the graph.
    let order: Int
    let style: PantrixGraphStyle
    let paint: GraphPaint
    let tag: String?
    let choose: (() -> Void)?
    let content: () -> AnyView
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let shape = theme.shape(style.shape ?? .medium)
        content()
            .environment(\.pantrixGraphCard, card)
            .environment(\.pantrixContentColor, paint.content)
            .frame(
                maxWidth: node.size == nil ? nil : .infinity,
                maxHeight: node.size == nil ? nil : .infinity,
                alignment: .topLeading
            )
            .background(paint.node, in: shape)
            .clipShape(shape)
            .edge(
                card.selected ? paint.selectedBorder : paint.border,
                width: (card.selected ? style.selectedBorderWidth : style.borderWidth) ?? 0,
                in: shape
            )
            .background {
                if let elevation = style.elevation, elevation > 0 {
                    shape.fill(paint.node).shadow(color: .black.opacity(0.18), radius: elevation, y: elevation / 2)
                }
            }
            .focusRing(card.focused, shape: shape, color: paint.focusRing, width: theme.platform.focusRingWidth)
            .contentShape(.rect)
            .onTapGesture { choose?() }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(node.label)
            .accessibilityValue(said)
            .accessibilityAddTraits(card.selected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { choose?() }
            .accessibilityActions {
                if card.folds, card.hasChildren {
                    Button(card.expanded ? theme.strings.collapsed : theme.strings.expanded, action: card.toggle)
                }
            }
            .accessibilitySortPriority(-Double(order))
            .pantrixTestTag(tag)
    }
}
