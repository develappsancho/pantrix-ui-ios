import PantrixFoundation
import SwiftUI

/// The colours of the handle between two panes, where they are not the theme's.
public struct PantrixPaneHandleColors: Hashable, Sendable {
    /// The bar at rest: the theme's `textSecondary` at 40 %.
    public var bar: Color?
    /// The bar under a pointer and while it is dragged: the theme's `textSecondary`.
    public var hoveredBar: Color?
    /// The bar while it has the keyboard's focus: the theme's `focusRing`.
    public var focusedBar: Color?

    /// Colours that set what they are given of `bar`, `hoveredBar` and `focusedBar`.
    public init(bar: Color? = nil, hoveredBar: Color? = nil, focusedBar: Color? = nil) {
        self.bar = bar
        self.hoveredBar = hoveredBar
        self.focusedBar = focusedBar
    }
}

/// How the handle between two panes is drawn, and how wide the strip is that it is caught by.
struct PaneHandleLook: Equatable {
    var width: CGFloat
    var height: CGFloat
    var target: CGFloat
    var colors: PantrixPaneHandleColors?
}

/// The handle in the gap between two panes, by which one of them is made wider and narrower.
struct PaneHandle: View {
    let span: PaneWidth
    /// How long the split is.
    let room: CGFloat
    /// Whether the pane that is resized stands before the handle.
    let growsTowardsEnd: Bool
    /// Whether the panes stand one above the other.
    var isStacked = false
    /// What a screen reader calls the handle.
    let name: String
    let look: PaneHandleLook
    let tag: String?
    let onWidth: (CGFloat) -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction
    /// How wide the pane was as the drag began.
    @State private var from: CGFloat?
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    private var ink: Color {
        let quiet = theme.colors.textSecondary
        if isFocused { return look.colors?.focusedBar ?? theme.colors.focusRing }
        return isHovered || from != nil
            ? look.colors?.hoveredBar ?? quiet : look.colors?.bar ?? quiet.opacity(0.4)
    }

    var body: some View {
        Capsule()
            .fill(ink)
            .frame(maxWidth: isStacked ? look.height : look.width, maxHeight: isStacked ? look.width : look.height)
            .frame(maxWidth: isStacked ? .infinity : look.target, maxHeight: isStacked ? look.target : .infinity)
            .contentShape(.rect)
            .hoverEffect(.automatic)
            .onHover { isHovered = $0 }
            .gesture(drag)
            .focusable()
            .focused($isFocused)
            .focusEffectDisabled()
            .onKeyPress(keys: [.leftArrow, .rightArrow, .upArrow, .downArrow, .home, .end], phases: [.down, .repeat]) {
                heard($0.key) ? .handled : .ignored
            }
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityValue(theme.strings.percent(Double(span.width / max(room, 1))))
            .accessibilityAdjustableAction { set(span.width + ($0 == .increment ? step : -step)) }
            .pantrixTestTag(tag)
    }

    private let step: CGFloat = 16

    private var drag: some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .global)
            .onChanged { drag in
                let start = from ?? span.width
                if from == nil { from = start }
                let moved = isStacked ? drag.translation.height : drag.translation.width
                set(start + (isForward ? moved : -moved))
            }
            .onEnded { _ in from = nil }
    }

    /// Whether the pane grows as a finger goes to the right, or down.
    private var isForward: Bool { isStacked ? growsTowardsEnd : growsTowardsEnd != (direction == .rightToLeft) }

    private func set(_ width: CGFloat) { onWidth(min(max(width, span.least), span.most)) }

    private func heard(_ key: KeyEquivalent) -> Bool {
        let (wider, narrower): (KeyEquivalent, KeyEquivalent) =
            isStacked ? (.downArrow, .upArrow) : (.rightArrow, .leftArrow)
        switch key {
        case wider: set(span.width + (isForward ? step : -step))
        case narrower: set(span.width - (isForward ? step : -step))
        case .home: set(span.least)
        case .end: set(span.most)
        default: return false
        }
        return true
    }
}
