import PantrixFoundation
import SwiftUI

/// A chip: a short word in a pill that does something, stands for a value that can be taken away, or is a filter that
/// is on or off.
///
/// ```swift
/// PantrixChip(String(localized: "In stock"), selected: $inStock, tagKey: "in_stock")
/// PantrixChip(person.name, onRemove: { remove(person) }, tagKey: person.id)
/// ```
public struct PantrixChip<Leading: View, Trailing: View>: View {
    private enum Kind {
        case action((() -> Void)?, onRemove: (() -> Void)?)
        case filter(Binding<Bool>, isReadOnly: Bool)
    }

    private var around = Surroundings()
    private let label: String
    private let kind: Kind
    private let leadingIcon: PantrixVector?
    private let style: PantrixChipStyle?
    private let colors: PantrixChipColors?
    private let tagKey: String?
    private let leading: Leading
    private let trailing: Trailing

    /// Makes a chip that does something when it is pressed, or stands for a value.
    ///
    /// - Parameters:
    ///   - label: What the chip says.
    ///   - leadingIcon: What stands before the label, or nil for nothing.
    ///   - style: This chip's own changes to the theme's `PantrixChipStyle`.
    ///   - colors: The chip's own colours, in place of the theme's.
    ///   - tagKey: The chip's automation key: the chip is `Chip_<tagKey>`, and its cross `ChipRemove_<tagKey>`.
    ///   - action: What a press does, or nil for a value with nothing to press.
    ///   - onRemove: What the cross at the chip's end does, or nil for a chip without one.
    ///   - leading: What stands before the label in place of an icon: a face, a coloured dot.
    ///   - trailing: What follows the label: a count.
    public init(
        _ label: String,
        leadingIcon: PantrixVector? = nil,
        style: PantrixChipStyle? = nil,
        colors: PantrixChipColors? = nil,
        tagKey: String? = nil,
        action: (() -> Void)? = nil,
        onRemove: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.label = label
        kind = .action(action, onRemove: onRemove)
        self.leadingIcon = leadingIcon
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.leading = leading()
        self.trailing = trailing()
    }

    /// Makes a filter: a chip that is on or off, with a tick before its label while it is on.
    ///
    /// - Parameters:
    ///   - label: What the chip says.
    ///   - selected: Whether the filter is on.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press and no focus, and is not drawn as
    ///     disabled.
    ///   - leadingIcon: What stands before the label while the filter is off, or nil for nothing.
    ///   - style: This chip's own changes to the theme's `PantrixChipStyle`.
    ///   - colors: The chip's own colours, in place of the theme's.
    ///   - tagKey: The chip's automation key: the chip is `Chip_<tagKey>`. Without one it has no tag.
    ///   - leading: What stands before the label, on and off alike, no larger than the style's icon.
    ///   - trailing: What follows the label: how many there are of what the filter leaves.
    public init(
        _ label: String,
        selected: Binding<Bool>,
        readOnly: Bool = false,
        leadingIcon: PantrixVector? = nil,
        style: PantrixChipStyle? = nil,
        colors: PantrixChipColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.label = label
        kind = .filter(selected, isReadOnly: readOnly)
        self.leadingIcon = leadingIcon
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        let tag = around.tag("Chip", tagKey)
        switch kind {
        case .action(let action, let onRemove):
            ChipFrame(
                label: label,
                leadingIcon: leadingIcon,
                isSelected: false,
                style: style,
                colors: colors,
                tag: tag,
                removeTag: around.tag("ChipRemove", tagKey),
                isLeadingBound: false,
                press: action.map { action in
                    {
                        around.track("Chip", "click", tag: tag)
                        action()
                    }
                },
                remove: onRemove.map { remove in
                    {
                        around.track("Chip", "remove", tag: tag)
                        remove()
                    }
                }
            ) {
                leading
            } trailing: {
                trailing
            }
        case .filter(let selected, let isReadOnly):
            let isOn = selected.wrappedValue
            ChipFrame(
                label: label,
                // What the caller puts before the label says what the chip is, on and off alike: the fill says that it
                // is on.
                leadingIcon: isOn && Leading.self == EmptyView.self ? .check : leadingIcon,
                isSelected: isOn,
                style: style,
                colors: colors,
                tag: tag,
                isLeadingBound: true,
                press: isReadOnly
                    ? nil
                    : {
                        around.theme.haptics.perform(isOn ? .toggleOff : .toggleOn)
                        around.track("Chip", "toggle", tag: tag, props: ["selected": "\(!isOn)"])
                        selected.wrappedValue = !isOn
                    }
            ) {
                leading
            } trailing: {
                trailing
            }
            .accessibilityAddTraits(isOn ? .isSelected : [])
        }
    }
}

/// A chip that is one choice of several, of which one is chosen: a size, a time.
public struct PantrixChoiceChip<Leading: View, Trailing: View>: View {
    private var around = Surroundings()
    private let label: String
    private let selected: Bool
    private let isReadOnly: Bool
    private let leadingIcon: PantrixVector?
    private let style: PantrixChipStyle?
    private let colors: PantrixChipColors?
    private let tagKey: String?
    private let action: () -> Void
    private let leading: Leading
    private let trailing: Trailing

    /// - Parameters:
    ///   - label: What the chip says.
    ///   - selected: Whether this is the choice.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press and no focus, and is not drawn as
    ///     disabled.
    ///   - leadingIcon: What stands before the label, or nil for nothing.
    ///   - style: This chip's own changes to the theme's `PantrixChipStyle`.
    ///   - colors: The chip's own colours, in place of the theme's.
    ///   - tagKey: The chip's automation key: the chip is `Chip_<tagKey>`. Without one it has no tag.
    ///   - action: Chooses it. Pressing the choice again does nothing.
    ///   - leading: What stands before the label, no larger than the style's icon.
    ///   - trailing: What follows the label.
    public init(
        _ label: String,
        selected: Bool,
        readOnly: Bool = false,
        leadingIcon: PantrixVector? = nil,
        style: PantrixChipStyle? = nil,
        colors: PantrixChipColors? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.label = label
        self.selected = selected
        isReadOnly = readOnly
        self.leadingIcon = leadingIcon
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.action = action
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        let tag = around.tag("Chip", tagKey)
        ChipFrame(
            label: label,
            leadingIcon: leadingIcon,
            isSelected: selected,
            style: style,
            colors: colors,
            tag: tag,
            isLeadingBound: true,
            press: isReadOnly
                ? nil
                : {
                    guard !selected else { return }
                    around.theme.haptics.perform(.selection)
                    around.track("Chip", "select", tag: tag)
                    action()
                }
        ) {
            leading
        } trailing: {
            trailing
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// The pill every chip is, with what stands on it.
private struct ChipFrame<Leading: View, Trailing: View>: View {
    private var around = Surroundings()
    private let label: String
    private let leadingIcon: PantrixVector?
    private let isSelected: Bool
    private let style: PantrixChipStyle?
    private let colors: PantrixChipColors?
    private let tag: String?
    private let removeTag: String?
    private let isLeadingBound: Bool
    private let press: (() -> Void)?
    private let remove: (() -> Void)?
    private let leading: Leading
    private let trailing: Trailing

    init(
        label: String,
        leadingIcon: PantrixVector?,
        isSelected: Bool,
        style: PantrixChipStyle?,
        colors: PantrixChipColors?,
        tag: String?,
        removeTag: String? = nil,
        isLeadingBound: Bool,
        press: (() -> Void)?,
        remove: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.label = label
        self.leadingIcon = leadingIcon
        self.isSelected = isSelected
        self.style = style
        self.colors = colors
        self.tag = tag
        self.removeTag = removeTag
        self.isLeadingBound = isLeadingBound
        self.press = press
        self.remove = remove
        self.leading = leading()
        self.trailing = trailing()
    }

    var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixChipStyle.self, override: style)
        let paint = ChipPaint(colors, in: theme.colors, isSelected: isSelected, isEnabled: around.isEnabled)
        chip(resolved, paint)
            .checkName("Chip", name: label)
            .checkContrast("Chip") { [isEnabled = around.isEnabled, hasIcon = leadingIcon != nil] in
                guard isEnabled else { return [] }
                let fill = paint.container ?? .clear
                return [.init("content on container", paint.content, on: fill, need: .text)]
                    + (hasIcon ? [.init("icon on container", paint.icon, on: fill, need: .mark)] : [])
            }
            .pantrixTestTag(tag)
            // Over the chip and not in it, so that each is pressed and read by itself.
            .overlay(alignment: .trailing) { if let remove { cross(resolved, paint, remove) } }
    }

    @ViewBuilder
    private func chip(_ style: PantrixChipStyle, _ paint: ChipPaint) -> some View {
        if let press {
            Button(action: press) { content(style, paint) }
                .buttonStyle(PressStyle { label, state in look(label, style, paint, state) })
        } else {
            // A value with nothing to press is still one item.
            look(content(style, paint), style, paint, PressState()).accessibilityElement(children: .combine)
        }
    }

    private func look(
        _ label: some View,
        _ style: PantrixChipStyle,
        _ paint: ChipPaint,
        _ state: PressState
    ) -> some View {
        let theme = around.theme
        let shape = theme.shape(style.shape ?? .full)
        return
            label
            .background(paint.container ?? .clear)
            .overlay { PressCover(state: state, ink: paint.content, shape: .rectangle) }
            .clipShape(shape)
            .edge(paint.border, width: style.borderWidth ?? 0, in: shape, dash: style.borderDash)
            .focusRing(state.isFocused, shape: shape, color: around.ring, width: theme.platform.focusRingWidth)
            .modifier(Reach(reserves: style.reservesTouchTarget != false, height: style.height ?? 0))
    }

    private func content(_ style: PantrixChipStyle, _ paint: ChipPaint) -> some View {
        let theme = around.theme
        let edge = style.horizontalPadding ?? 0
        let beside = style.iconPadding ?? 0
        let iconSize = theme.iconSize(style.iconSize ?? .medium)
        let hasLeading = Leading.self != EmptyView.self
        let count = style.count(in: theme.typography)
        return HStack(spacing: 0) {
            if hasLeading {
                Slot(largest: isLeadingBound ? iconSize : nil) { ZStack { leading } }.padding(.horizontal, beside)
            } else if let leadingIcon {
                PantrixIcon(leadingIcon, size: iconSize, tint: paint.icon).padding(.horizontal, beside)
            }
            PantrixText(
                label,
                style: style.label(in: theme.typography),
                color: paint.content,
                maxLines: 1,
                role: .label
            )
            .padding(.leading, hasLeading || leadingIcon != nil ? 0 : edge)
            if Trailing.self != EmptyView.self { trailing.padding(.leading, beside).layoutPriority(1) }
        }
        // The cross has its room here, and stands over it.
        .padding(.trailing, remove == nil ? edge : beside + iconSize + beside)
        .frame(minHeight: style.height)
        .environment(\.pantrixContentColor, paint.icon)
        .environment(\.pantrixTextStyle, count)
    }

    private func cross(_ style: PantrixChipStyle, _ paint: ChipPaint, _ remove: @escaping () -> Void) -> some View {
        let theme = around.theme
        let iconSize = theme.iconSize(style.iconSize ?? .medium)
        let width = iconSize + (style.iconPadding ?? 0) * 2
        return Button(action: remove) {
            PantrixIcon(.close, size: iconSize, tint: paint.icon)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    // The cross's ring is drawn inside the chip: on the chip's fill, or on what the chip stands on
                    // where it has none.
                    .focusRing(
                        state.isFocused,
                        shape: .capsule,
                        color: paint.container == nil ? around.ring : paint.icon,
                        width: theme.platform.focusRingWidth
                    )
                    .frame(width: width, height: style.height)
                    .background { PressCover(state: state, ink: paint.icon, shape: .capsule) }
                    .frame(minHeight: theme.platform.minTouchTarget)
                    .contentShape(.rect)
            }
        )
        .accessibilityLabel(theme.strings.remove(label))
        .pantrixTestTag(removeTag)
    }
}

/// What the caller puts in a chip: as large as it is, up to a size.
///
/// A `frame(maxWidth:)` would do with a dot's own six points where the chip asks how wide it wants to be, and take all
/// it may have where the chip is drawn: the label would pay for the rest.
private struct Slot: Layout {
    let largest: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let view = subviews.first else { return .zero }
        guard let largest else { return view.sizeThatFits(proposal) }
        let size = view.sizeThatFits(.init(width: largest, height: largest))
        return CGSize(width: min(size.width, largest), height: min(size.height, largest))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let room = largest.map { ProposedViewSize(width: $0, height: $0) } ?? ProposedViewSize(bounds.size)
        subviews.first?.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: room)
    }
}

/// Gives a chip the room a finger needs, or lets a finger reach it from a little past its edge.
private struct Reach: ViewModifier {
    let reserves: Bool
    let height: CGFloat
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let least = theme.platform.minTouchTarget
        if reserves {
            content.minTouchTarget(least)
        } else {
            content.contentShape(Rectangle().inset(by: -max(0, least - height) / 2))
        }
    }
}
