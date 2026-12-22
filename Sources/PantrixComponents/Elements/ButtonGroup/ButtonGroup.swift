import PantrixFoundation
import SwiftUI

/// One button of a `PantrixButtonGroup`: a label, with or without an icon before it, or an icon alone, which then has
/// to be told what it does.
public struct PantrixGroupButton {
    /// The label, or nil for a button that is an icon alone.
    public let text: String?
    /// What stands before the label, or the whole of a button without one.
    public let icon: PantrixVector?
    /// What a screen reader says for the button: what an icon alone does, or what is read in place of a label that does
    /// not say what the button does.
    public let accessibilityLabel: String?
    /// Whether the button can be pressed.
    public let enabled: Bool
    /// Whether the button shows a spinner in place of its icon and takes no press, while what it began is under way.
    public let loading: Bool
    /// The button's own variant, in place of the group's: the one action of a group that deletes.
    public let variant: PantrixButtonVariant?
    /// The button's own colours, in place of the group's and of its own variant's.
    public let colors: PantrixButtonColors?
    /// The button's automation key: the button is `Button_<tagKey>` or `IconButton_<tagKey>` inside the tag of its
    /// group.
    public let tagKey: String?
    /// What a press does.
    public let action: () -> Void

    /// Makes a button with a label.
    ///
    /// - Parameters:
    ///   - text: The label.
    ///   - icon: What stands before it, or nil for nothing.
    ///   - enabled: Whether the button can be pressed.
    ///   - loading: Whether the button shows a spinner in place of its icon and takes no press.
    ///   - variant: The button's own variant, in place of the group's.
    ///   - colors: The button's own colours, in place of the group's and of its own variant's.
    ///   - accessibilityLabel: What a screen reader says in place of the label, where the label does not say what the
    ///     button does, as a "+" does not.
    ///   - tagKey: The button's automation key, or nil for its place in the group.
    ///   - action: What a press does.
    public init(
        _ text: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        loading: Bool = false,
        variant: PantrixButtonVariant? = nil,
        colors: PantrixButtonColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.enabled = enabled
        self.loading = loading
        self.variant = variant
        self.colors = colors
        self.tagKey = tagKey
        self.action = action
    }

    /// Makes a button that is an icon alone.
    ///
    /// - Parameters:
    ///   - icon: The icon.
    ///   - accessibilityLabel: What the button does, "More" and not what the icon looks like.
    ///   - enabled: Whether the button can be pressed.
    ///   - variant: The button's own variant, in place of the group's.
    ///   - colors: The button's own colours, in place of the group's and of its own variant's.
    ///   - tagKey: The button's automation key, or nil for its place in the group.
    ///   - action: What a press does.
    public init(
        icon: PantrixVector,
        accessibilityLabel: String,
        enabled: Bool = true,
        variant: PantrixButtonVariant? = nil,
        colors: PantrixButtonColors? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        text = nil
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.enabled = enabled
        loading = false
        self.variant = variant
        self.colors = colors
        self.tagKey = tagKey
        self.action = action
    }
}

/// Actions that belong together: attached, as one control cut into buttons, or apart, evenly spaced.
///
/// ```swift
/// PantrixButtonGroup(
///     buttons: [
///         .init(String(localized: "Copy"), icon: .copy, tagKey: "copy") { copy() },
///         .init(icon: .moreHorizontal, accessibilityLabel: String(localized: "More"), tagKey: "more") { showMore() }
///     ],
///     tagKey: "clipboard"
/// )
/// ```
public struct PantrixButtonGroup: View {
    private var around = Surroundings()
    /// How large the first button is: the group's own ends are as round as it.
    @State private var end = CGSize.zero
    private let buttons: [PantrixGroupButton]
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let orientation: Axis
    private let attached: Bool
    private let equalWidth: Bool
    private let style: PantrixButtonGroupStyle?
    private let shape: PantrixShape?
    private let colors: PantrixButtonColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - buttons: The buttons, in order. None draws nothing.
    ///   - variant: How prominent the buttons are.
    ///   - size: The buttons' height.
    ///   - orientation: Whether the buttons stand side by side or one under another.
    ///   - attached: Whether the buttons touch, with a line between them and one edge round them all, or stand apart.
    ///   - equalWidth: Whether the buttons share the width the group is given evenly.
    ///   - style: This group's own changes to the theme's `PantrixButtonGroupStyle`.
    ///   - shape: The group's shape: its style's unless given.
    ///   - colors: The buttons' colours, in place of their variant's.
    ///   - tagKey: The group's automation key: the group is `ButtonGroup_<tagKey>`, and its buttons are named inside
    ///     it.
    public init(
        buttons: [PantrixGroupButton],
        variant: PantrixButtonVariant = .outline,
        size: PantrixButtonSize = .medium,
        orientation: Axis = .horizontal,
        attached: Bool = true,
        equalWidth: Bool = false,
        style: PantrixButtonGroupStyle? = nil,
        shape: PantrixShape? = nil,
        colors: PantrixButtonColors? = nil,
        tagKey: String? = nil
    ) {
        self.buttons = buttons
        self.variant = variant
        self.size = size
        self.orientation = orientation
        self.attached = attached
        self.equalWidth = equalWidth
        self.style = style
        self.shape = shape
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        if !buttons.isEmpty { group }
    }

    private var group: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixButtonGroupStyle.self, override: style)
        let outline = shape ?? theme.shape(resolved.shape ?? .medium)
        let own = colors ?? variant.colors(in: theme.colors, on: around.written)
        // Attached, the group has the one edge there is, in the colour its buttons would have drawn theirs.
        let edge = attached ? own.border.map { around.isEnabled ? $0 : theme.colors.disabledContent } : nil
        // Where the variant has no edge the line stands on the buttons' fill, and is told by what is written there.
        let line =
            edge ?? (around.isEnabled && !own.container.isClear ? own.content.asLineOnAFill : theme.colors.border)
        let tag = around.tag("ButtonGroup", tagKey)
        let touchTarget = theme.platform.minTouchTarget
        return ButtonGroupLayout(
            axis: orientation,
            isEqual: equalWidth,
            isAttached: attached,
            gap: attached ? 0 : resolved.gap ?? 0,
            least: touchTarget
        ) {
            ForEach(buttons.indices, id: \.self) { index in
                GroupedButton(
                    button: buttons[index],
                    variant: variant,
                    size: size,
                    isAttached: attached,
                    fill: attached
                        ? [.horizontal, .vertical] : equalWidth || orientation == .vertical ? .horizontal : [],
                    shape: attached
                        ? outline.part(isFirst: index == 0, isLast: index == buttons.count - 1, along: orientation)
                        : outline,
                    colors: own,
                    tag: around.partTag(
                        buttons[index].text == nil ? "IconButton" : "Button",
                        buttons[index].tagKey,
                        at: index,
                        in: tag
                    )
                )
                .overlay(alignment: orientation == .horizontal ? .leading : .top) {
                    if attached, index > 0 { divider(line, width: resolved.dividerWidth ?? 0) }
                }
                .onGeometryChange(for: CGSize.self, of: \.size) { if index == 0 { end = $0 } }
            }
        }
        // Fully round ends are as round as the end button, however long the group is the other way.
        .edge(
            edge,
            width: hairline,
            in: outline.isCapsule ? .rounded(min(end.width, end.height) / 2) : outline
        )
        // Attached, the buttons keep no room for a finger themselves: the group keeps it once, round all of them.
        // Apart, each button has its own.
        .minTouchTarget(touchTarget)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(tag)
    }

    private func divider(_ color: Color, width: CGFloat) -> some View {
        color
            .frame(width: orientation == .horizontal ? width : nil, height: orientation == .vertical ? width : nil)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

private struct GroupedButton: View {
    private var around = Surroundings()
    @FocusState private var isFocused: Bool
    private let button: PantrixGroupButton
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let isAttached: Bool
    private let fill: Axis.Set
    private let shape: PantrixShape
    private let colors: PantrixButtonColors
    private let tag: String?

    init(
        button: PantrixGroupButton,
        variant: PantrixButtonVariant,
        size: PantrixButtonSize,
        isAttached: Bool,
        fill: Axis.Set,
        shape: PantrixShape,
        colors: PantrixButtonColors,
        tag: String?
    ) {
        self.button = button
        self.variant = variant
        self.size = size
        self.isAttached = isAttached
        self.fill = fill
        self.shape = shape
        self.colors = colors
        self.tag = tag
    }

    var body: some View {
        content
            .disabled(!button.enabled)
            .focused($isFocused)
            // The focus ring is drawn round the button, over its neighbours: the one that has the focus is drawn last.
            .zIndex(isFocused ? 1 : 0)
    }

    @ViewBuilder
    private var content: some View {
        let theme = around.theme
        let touchTarget = isAttached ? 0 : theme.platform.minTouchTarget
        if let text = button.text {
            ButtonCore(
                accessibilityLabel: button.accessibilityLabel,
                variant: button.variant ?? variant,
                size: size,
                loading: button.loading,
                fill: fill,
                style: style,
                shape: shape,
                colors: painted,
                tag: tag,
                touchTarget: touchTarget,
                action: button.action
            ) { isLoading in
                ButtonLabel(text: text, size: size, style: style, isLoading: isLoading) {
                    if let icon = button.icon {
                        PantrixIcon(icon, size: theme.iconSize(style[size].iconSize ?? .medium))
                    }
                } trailing: {
                    EmptyView()
                }
            }
        } else if let icon = button.icon {
            IconButtonCore(
                accessibilityLabel: button.accessibilityLabel,
                variant: button.variant ?? variant,
                size: size,
                shape: shape,
                colors: painted,
                tag: tag,
                touchTarget: touchTarget,
                fill: fill,
                style: style.iconButtons,
                action: button.action
            ) {
                PantrixIcon(icon, size: theme.iconSize(style[size].iconSize ?? .medium))
            }
        }
    }

    /// The buttons' style. Attached, a button that shrank under a finger would come away from its neighbours.
    private var style: PantrixButtonStyle {
        let style = around.theme.style(PantrixButtonStyle.self)
        return isAttached ? style.merged(with: PantrixButtonStyle(pressedScale: 1)) : style
    }

    /// Attached, the group draws the one edge there is.
    private var painted: PantrixButtonColors {
        var own = button.colors ?? button.variant?.colors(in: around.colors, on: around.written) ?? colors
        if isAttached, colors.border != nil { own.border = nil }
        return own
    }
}

/// Puts a group's buttons side by side or one under another.
private struct ButtonGroupLayout: Layout {
    let axis: Axis
    let isEqual: Bool
    let isAttached: Bool
    let gap: CGFloat
    /// The least a button is along the group: the room a finger needs.
    let least: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = sizes(of: subviews, in: proposal.width)
        let gaps = gap * CGFloat(max(0, subviews.count - 1))
        return switch axis {
        case .horizontal:
            CGSize(width: sizes.map(\.width).reduce(gaps, +), height: sizes.map(\.height).max() ?? 0)
        case .vertical:
            CGSize(width: sizes.map(\.width).max() ?? 0, height: sizes.map(\.height).reduce(gaps, +))
        }
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var place = bounds.origin
        for (subview, size) in zip(subviews, sizes(of: subviews, in: bounds.width)) {
            subview.place(at: place, proposal: ProposedViewSize(size))
            switch axis {
            case .horizontal: place.x += size.width + gap
            case .vertical: place.y += size.height + gap
            }
        }
    }

    private func sizes(of subviews: Subviews, in width: CGFloat?) -> [CGSize] {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        switch axis {
        case .horizontal:
            let gaps = gap * CGFloat(max(0, subviews.count - 1))
            let natural = ideal.map { max($0.width, least) }
            let room = max(0, (width ?? .infinity) - gaps)
            // With no end to the room, equal buttons are all as wide as the widest.
            let widths =
                isEqual && room == .infinity
                ? natural.map { _ in natural.max() ?? 0 } : fairWidths(natural, room: room, equal: isEqual)
            let heights = zip(subviews, widths).map { subview, width in
                subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            }
            // Attached, the buttons are all as tall as the tallest: a label in large type makes its button taller, and
            // an icon alone beside it would stand short of the group's edge.
            let tallest = heights.max() ?? 0
            return zip(widths, heights).map { CGSize(width: $0, height: isAttached ? tallest : $1) }
        case .vertical:
            let widest = min(ideal.map(\.width).max() ?? 0, width ?? .infinity)
            let across = isEqual ? width.map { $0 == .infinity ? widest : $0 } ?? widest : widest
            return subviews.map { subview in
                let height = subview.sizeThatFits(ProposedViewSize(width: across, height: nil)).height
                return CGSize(width: across, height: max(height, least))
            }
        }
    }
}
