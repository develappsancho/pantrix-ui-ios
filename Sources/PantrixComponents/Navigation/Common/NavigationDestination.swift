import PantrixFoundation
import SwiftUI

/// A destination of a bar or a rail: where it leads, and how it is shown.
public struct PantrixNavigationItem: Hashable, Sendable, Identifiable {
    /// What the bar's `selected` holds for this destination, the same in every language.
    public let key: String
    /// The destination's name.
    public let label: String
    /// Its icon.
    public let icon: PantrixVector
    /// Its icon while it is shown, or nil for the same one.
    public let selectedIcon: PantrixVector?
    /// A count or a dot on the icon, or nil for none.
    public let badge: PantrixItemBadge?
    /// Whether it can be chosen.
    public let enabled: Bool
    /// Its automation key, where it is not `key`: it is `Item_<tagKey>` inside the tag of a bar that has a key.
    public let tagKey: String?

    /// The destination's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: What the bar's `selected` holds for this destination.
    ///   - label: The destination's name.
    ///   - icon: Its icon.
    ///   - selectedIcon: Its icon while it is shown, or nil for the same one.
    ///   - badge: A count or a dot on the icon, or nil for none.
    ///   - enabled: Whether it can be chosen.
    ///   - tagKey: Its automation key, where it is not `key`.
    public init(
        key: String,
        label: String,
        icon: PantrixVector,
        selectedIcon: PantrixVector? = nil,
        badge: PantrixItemBadge? = nil,
        enabled: Bool = true,
        tagKey: String? = nil
    ) {
        self.key = key
        self.label = label
        self.icon = icon
        self.selectedIcon = selectedIcon
        self.badge = badge
        self.enabled = enabled
        self.tagKey = tagKey
    }
}

/// What the destinations of a bar or a rail are drawn with.
struct DestinationLook {
    var pillSize: CGSize
    var pillShape = PantrixShape.capsule
    /// Whether the pill goes round the icon and the label.
    var pillHoldsLabel = false
    var iconSize: CGFloat
    var labelGap: CGFloat
    var minHeight: CGFloat
    /// The line under the current destination's label, or nil for none.
    var underline: CGSize?
    /// Whether a badge has its room beside the icon, for a bar that ends where its icons do.
    var hasRoomForBadge = false
    let paint: NavigationPaint
    let labelStyle: PantrixTextStyle
}

/// One destination: its icon over its label, or its icon alone with its name in a tooltip.
struct NavigationDestination: View {
    let item: PantrixNavigationItem
    let isCurrent: Bool
    let look: DestinationLook
    let tag: String?
    var labels = PantrixNavigationLabels.always
    var tooltipSide = PantrixPopoverSide.top
    /// The least it is wide, or nil for one that fills its place.
    var minWidth: CGFloat?
    let select: () -> Void
    @Environment(\.pantrixTheme) private var theme

    private var paint: DestinationPaint { look.paint.destination(isCurrent: isCurrent, isEnabled: item.enabled) }

    var body: some View {
        Button(action: select) { EmptyView() }
            .buttonStyle(PressStyle { _, state in drawn(state) })
            .accessibilityElement(children: .ignore)
            // The name first, and what the badge on the icon says after it.
            .accessibilityLabel(theme.strings.listed(item.label, item.badge?.accessibilityLabel))
            .accessibilityAddTraits(isCurrent ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { if item.enabled { select() } }
            .disabled(!item.enabled)
            .modifier(TooltipModifier(text: item.label, side: tooltipSide, isEnabled: !labels.writes(isCurrent)))
            .checkName("NavigationItem", name: item.label)
            .checkContrast("NavigationItem") {
                [paint, item, ground = look.paint.container, writes = labels.writes(isCurrent), look] in
                guard item.enabled else { return [] }
                let under = look.pillHoldsLabel ? paint.pill ?? ground : ground
                return [.init("icon on its fill", paint.icon, on: paint.pill ?? ground, need: .mark)]
                    + (writes ? [.init("label on container", paint.label, on: under, need: .text)] : [])
            }
            .pantrixTestTag(tag)
    }

    private func drawn(_ state: PressState) -> some View {
        let shown: CGFloat = labels.writes(isCurrent) ? 1 : 0
        return IconOverLabel(gap: look.labelGap, shown: shown) {
            icon(state)
            if labels != .never {
                VStack(spacing: theme.spacing.xs) {
                    PantrixText(item.label, style: look.labelStyle, color: paint.label, maxLines: 1, role: .label)
                        .padding(.horizontal, theme.spacing.xs)
                    if let line = look.underline {
                        Capsule().fill(isCurrent ? paint.label : .clear).frame(width: line.width, height: line.height)
                    }
                }
                .opacity(shown)
            }
        }
        .animation(theme.motion.animation(theme.motion.normal), value: shown)
        .modifier(PillRound(isDrawn: look.pillHoldsLabel, size: look.pillSize) { pill(state) })
        .frame(
            minWidth: minWidth,
            maxWidth: minWidth == nil ? .infinity : nil,
            minHeight: max(look.minHeight, theme.platform.minTouchTarget)
        )
        .contentShape(.rect)
    }

    private func pill(_ state: PressState) -> some View {
        // A round one is SwiftUI's own capsule, whose ends are a little fuller.
        (look.pillShape.isCapsule ? AnyShape(.capsule) : AnyShape(look.pillShape))
            .fill(paint.pill ?? .clear)
            .overlay { PressCover(state: state, ink: paint.icon, shape: look.pillShape) }
            .focusRing(
                state.isFocused,
                shape: look.pillShape,
                color: look.paint.ring,
                width: theme.platform.focusRingWidth
            )
    }

    private func icon(_ state: PressState) -> some View {
        ZStack {
            if !look.pillHoldsLabel {
                pill(state).frame(width: look.pillSize.width, height: look.pillSize.height)
            }
            BadgedIcon(hasRoom: look.hasRoomForBadge) {
                PantrixIcon(
                    isCurrent ? item.selectedIcon ?? item.icon : item.icon,
                    size: look.iconSize,
                    tint: paint.icon
                )
                if let badge = item.badge { ItemBadgeMark(badge: badge) }
            }
        }
    }
}

/// The pill round a destination, at least as large as its style says.
private struct PillRound<Pill: View>: ViewModifier {
    let isDrawn: Bool
    let size: CGSize
    @ViewBuilder let pill: Pill

    func body(content: Content) -> some View {
        content
            .frame(minWidth: isDrawn ? size.width : nil, minHeight: isDrawn ? size.height : nil)
            .background { if isDrawn { pill } }
    }
}

/// An icon over its label, both in the middle of the room they are given. As much of the label as is shown moves the
/// icon up from the middle; the room is the whole label's all the while.
private struct IconOverLabel: Layout {
    let gap: CGFloat
    /// How much of the label is shown, from 0 to 1.
    var shown: CGFloat

    var animatableData: CGFloat {
        get { shown }
        set { shown = newValue }
    }

    private func sizes(_ subviews: Subviews, _ width: CGFloat?) -> (icon: CGSize, label: CGSize) {
        let room = ProposedViewSize(width: width, height: nil)
        return (subviews[0].sizeThatFits(room), subviews.count > 1 ? subviews[1].sizeThatFits(room) : .zero)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let (icon, label) = sizes(subviews, proposal.width)
        return CGSize(
            width: max(icon.width, label.width),
            height: icon.height + (subviews.count > 1 ? gap + label.height : 0)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (icon, label) = sizes(subviews, bounds.width)
        let under = subviews.count > 1 ? gap + label.height : 0
        let top = bounds.midY - (icon.height + under * shown) / 2
        subviews[0].place(at: CGPoint(x: bounds.midX, y: top), anchor: .top, proposal: ProposedViewSize(icon))
        guard subviews.count > 1 else { return }
        subviews[1].place(
            at: CGPoint(x: bounds.midX, y: top + icon.height + gap),
            anchor: .top,
            proposal: ProposedViewSize(label)
        )
    }
}

/// An icon with a badge on its top trailing corner, level with the icon's top.
private struct BadgedIcon: Layout {
    /// Whether the badge's room is the icon's as well, on both sides, so that the icon stays in the middle.
    let hasRoom: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let icon = subviews[0].sizeThatFits(.unspecified)
        guard hasRoom, subviews.count > 1 else { return icon }
        let badge = subviews[1].sizeThatFits(.unspecified)
        let reach = icon.width / 2 - inset(badge) + badge.width
        return CGSize(width: max(icon.width, reach * 2), height: icon.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let icon = subviews[0].sizeThatFits(.unspecified)
        subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: .unspecified)
        guard subviews.count > 1 else { return }
        let badge = subviews[1].sizeThatFits(.unspecified)
        subviews[1].place(
            at: CGPoint(x: bounds.midX + icon.width / 2 - inset(badge), y: bounds.midY - icon.height / 2),
            proposal: .unspecified
        )
    }

    /// The badge's rounded end stands on the icon's corner.
    private func inset(_ badge: CGSize) -> CGFloat { min(badge.width, badge.height) / 2 }
}

extension Binding where Value == String? {
    /// A choice that is never empty, as one that may be: what clears it is left out.
    init(choice: Binding<String>) {
        self.init(get: { choice.wrappedValue }, set: { if let key = $0 { choice.wrappedValue = key } })
    }
}
