import PantrixFoundation
import SwiftUI

/// One choice of a `PantrixSegmentButton`.
public struct PantrixSegmentOption<Value: Hashable> {
    /// What the control's selection is once the segment is chosen.
    public let value: Value
    /// The visible text, and the segment's name for a screen reader.
    public let label: String
    /// What is drawn before the label, in the label's colour, or nil for none. A screen reader passes it by.
    public let icon: PantrixVector?
    /// Whether the segment can be chosen. The arrow keys pass by one that cannot.
    public let enabled: Bool
    /// The segment's automation key: the segment is `Segment_<tagKey>` inside the tag of its control.
    public let tagKey: String?
    let leading: AnyView?
    let trailing: AnyView?

    /// - Parameters:
    ///   - value: What the control's selection is once the segment is chosen.
    ///   - label: The visible text, and the segment's name for a screen reader.
    ///   - icon: What is drawn before the label, or nil for nothing.
    ///   - enabled: Whether the segment can be chosen.
    ///   - tagKey: The segment's automation key, or nil for its place in the control.
    public init(
        value: Value,
        label: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        tagKey: String? = nil
    ) {
        self.value = value
        self.label = label
        self.icon = icon
        self.enabled = enabled
        self.tagKey = tagKey
        leading = nil
        trailing = nil
    }

    /// Makes a choice with something of an app's own beside its label, drawn in the label's colour and type.
    ///
    /// - Parameters:
    ///   - value: What the control's selection is once the segment is chosen.
    ///   - label: The visible text, and the segment's name for a screen reader.
    ///   - icon: What is drawn before the label where there is no `leading`, or nil for nothing.
    ///   - enabled: Whether the segment can be chosen.
    ///   - tagKey: The segment's automation key, or nil for its place in the control.
    ///   - leading: What stands before the label in place of the icon, no larger than it: a coloured dot.
    ///   - trailing: What follows the label: how many there are of what the segment shows.
    public init(
        value: Value,
        label: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        tagKey: String? = nil,
        @ViewBuilder leading: () -> some View = { EmptyView() },
        @ViewBuilder trailing: () -> some View
    ) {
        self.value = value
        self.label = label
        self.icon = icon
        self.enabled = enabled
        self.tagKey = tagKey
        let (first, last) = (leading(), trailing())
        self.leading = first is EmptyView ? nil : AnyView(first)
        self.trailing = AnyView(last)
    }
}

/// A segment button: a small set of choices side by side in one control, one of them chosen.
///
/// A choice changes what is on the screen around it at once: a list's order, a chart's span, a map's layer. A pill
/// slides to it. A screen reader hears a group of buttons, one of them selected, and the arrow keys of a keyboard move
/// the choice.
///
/// ```swift
/// PantrixSegmentButton(
///     options: [
///         .init(value: Sort.newest, label: String(localized: "Newest"), tagKey: "newest"),
///         .init(value: .oldest, label: String(localized: "Oldest"), tagKey: "oldest")
///     ],
///     selected: $sort,
///     tagKey: "sort"
/// )
/// ```
public struct PantrixSegmentButton<Value: Hashable>: View {
    private var around = Surroundings()
    @FocusState private var focused: Int?
    private let options: [PantrixSegmentOption<Value>]
    private let selected: Value?
    private let onSelect: (Value) -> Void
    private let fullWidth: Bool
    private let style: PantrixSegmentButtonStyle?
    private let colors: PantrixSegmentButtonColors?
    private let labelStyle: PantrixTextStyle?
    private let accessibilityLabel: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - options: The choices, in order. None draws nothing.
    ///   - selected: The value of the chosen segment. A value no option has chooses none, and no pill is drawn.
    ///   - fullWidth: Whether the segments share the width the control is given evenly, or are as wide as their labels.
    ///   - style: This control's own changes to the theme's `PantrixSegmentButtonStyle`.
    ///   - colors: The control's own colours, in place of the theme's.
    ///   - labelStyle: The type the labels are set in: the style's role unless given.
    ///   - accessibilityLabel: What the choice is, for a screen reader: "Sort by".
    ///   - tagKey: The control's automation key: it is `SegmentButton_<tagKey>`, and its segments are named inside it.
    public init(
        options: [PantrixSegmentOption<Value>],
        selected: Binding<Value>,
        fullWidth: Bool = true,
        style: PantrixSegmentButtonStyle? = nil,
        colors: PantrixSegmentButtonColors? = nil,
        labelStyle: PantrixTextStyle? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelect = { selected.wrappedValue = $0 }
        self.fullWidth = fullWidth
        self.style = style
        self.colors = colors
        self.labelStyle = labelStyle
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    /// Makes a control that may have none of its segments chosen.
    ///
    /// - Parameters:
    ///   - options: The choices, in order. None draws nothing.
    ///   - selected: The value of the chosen segment, or nil for none.
    ///   - fullWidth: Whether the segments share the width the control is given evenly, or are as wide as their labels.
    ///   - style: This control's own changes to the theme's `PantrixSegmentButtonStyle`.
    ///   - colors: The control's own colours, in place of the theme's.
    ///   - labelStyle: The type the labels are set in: the style's role unless given.
    ///   - accessibilityLabel: What the choice is, for a screen reader: "Sort by".
    ///   - tagKey: The control's automation key: it is `SegmentButton_<tagKey>`, and its segments are named inside it.
    public init(
        options: [PantrixSegmentOption<Value>],
        selected: Binding<Value?>,
        fullWidth: Bool = true,
        style: PantrixSegmentButtonStyle? = nil,
        colors: PantrixSegmentButtonColors? = nil,
        labelStyle: PantrixTextStyle? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelect = { selected.wrappedValue = $0 }
        self.fullWidth = fullWidth
        self.style = style
        self.colors = colors
        self.labelStyle = labelStyle
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    public var body: some View {
        if !options.isEmpty { control }
    }

    private var control: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixSegmentButtonStyle.self, override: style)
        let paint = SegmentPaint(colors, in: theme.colors)
        let padding = resolved.trackPadding ?? 0
        let track = theme.shape(resolved.shape ?? .medium)
        let pill = track.inner(by: padding)
        let chosen = options.firstIndex { $0.value == selected }
        let tag = around.tag("SegmentButton", tagKey)
        return SegmentsLayout(
            isEqual: fullWidth,
            height: max(0, (resolved.height ?? 0) - padding * 2),
            gap: resolved.segmentGap ?? 0
        ) {
            ForEach(options.indices, id: \.self) { index in
                segment(at: index, chosen: chosen, paint: paint, style: resolved, pill: pill, tag: tag)
                    .anchorPreference(key: ChosenPlace.self, value: .bounds) { index == chosen ? $0 : nil }
            }
        }
        .backgroundPreferenceValue(ChosenPlace.self) { place in
            GeometryReader { room in
                if let place {
                    let frame = room[place]
                    pill.fill(paint.pill)
                        .pantrixShadow(resolved.pillShadow.map(theme.shadow) ?? .none, in: pill)
                        .frame(width: frame.width, height: frame.height)
                        .padding(.leading, leading(of: frame, in: room.size.width))
                        .animation(theme.motion.animation(theme.motion.fast), value: chosen)
                }
            }
        }
        .padding(padding)
        .background(around.isEnabled ? paint.track : theme.colors.disabledContainer)
        .clipShape(track)
        .edge(paint.border, width: resolved.borderWidth ?? 0, in: track)
        .minTouchTarget(theme.platform.minTouchTarget)
        .arrowKeys(among: $focused, count: options.count) {
            options[$0].enabled
        } select: {
            select($0, tag: tag)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityLabel ?? "")
        .checkContrast("SegmentButton") { [isEnabled = around.isEnabled] in
            guard isEnabled else { return [] }
            return [
                .init("selectedContent on pill", paint.selected, on: paint.pill, need: .text),
                .init("unselectedContent on track", paint.unselected, on: paint.track, need: .text)
            ]
        }
        .pantrixTestTag(tag)
    }

    @Environment(\.layoutDirection) private var direction

    /// Where the pill starts: a frame is measured from the left in every language.
    private func leading(of frame: CGRect, in width: CGFloat) -> CGFloat {
        direction == .rightToLeft ? width - frame.maxX : frame.minX
    }

    private func segment(
        at index: Int,
        chosen: Int?,
        paint: SegmentPaint,
        style: PantrixSegmentButtonStyle,
        pill: PantrixShape,
        tag: String?
    ) -> some View {
        let theme = around.theme
        let option = options[index]
        let isChosen = index == chosen
        let isActive = around.isEnabled && option.enabled
        let ink = !isActive ? theme.colors.disabledContent : isChosen ? paint.selected : paint.unselected
        let type =
            labelStyle
            ?? theme.typography[style.labelRole ?? .label].merged(with: PantrixTextStyle(weight: style.labelWeight))
        // The ring is drawn inside the segment, on the pill or on the track: the theme's on the theme's own two fills,
        // and on a fill of the caller's what the segment is written in.
        let isTheThemes =
            isChosen ? paint.pill == theme.colors.surface : paint.track == theme.colors.neutral.container
        return Button {
            guard !isChosen else { return }
            select(index, tag: tag)
        } label: {
            SegmentLabel(option: option, style: style, type: type, ink: ink)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .padding(.horizontal, style.segmentPadding ?? 0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    // None on the chosen segment: pressing the choice again does nothing, and a cover would say it did.
                    .background { if !isChosen { PressCover(state: state, ink: ink, shape: pill) } }
                    .focusRing(
                        state.isFocused,
                        shape: pill,
                        color: isTheThemes ? theme.colors.focusRing : ink,
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
                    .contentShape(.rect)
            }
        )
        .focused($focused, equals: index)
        .disabled(!option.enabled)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .checkName("SegmentButton", name: option.label)
        .pantrixTestTag(around.partTag("Segment", option.tagKey, at: index, in: tag))
    }

    private func select(_ index: Int, tag: String?) {
        let option = options[index]
        around.theme.haptics.perform(.selection)
        around.track("SegmentButton", "select", tag: tag, props: ["segment": option.tagKey ?? "\(index)"])
        onSelect(option.value)
    }
}

/// Where the chosen segment stands.
private struct ChosenPlace: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
}

private struct SegmentLabel<Value: Hashable>: View {
    @Environment(\.pantrixTheme) private var theme
    let option: PantrixSegmentOption<Value>
    let style: PantrixSegmentButtonStyle
    let type: PantrixTextStyle
    let ink: Color

    var body: some View {
        let iconSize = theme.iconSize(style.iconSize ?? .medium)
        HStack(spacing: style.iconGap) {
            if let leading = option.leading {
                leading.frame(maxWidth: iconSize, maxHeight: iconSize)
            } else if let icon = option.icon {
                PantrixIcon(icon, size: iconSize, tint: ink)
            }
            PantrixText(option.label, style: type, color: ink, maxLines: 1, role: .label)
            // It takes its room before the label, which is cut where the segment is narrow.
            option.trailing?.layoutPriority(1)
        }
        .environment(\.pantrixContentColor, ink)
        .environment(\.pantrixTextStyle, type)
    }
}

/// Puts segments side by side, all as tall as the tallest.
private struct SegmentsLayout: Layout {
    let isEqual: Bool
    /// The least the segments are tall.
    let height: CGFloat
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widths = widths(of: subviews, in: proposal.width)
        return CGSize(
            width: widths.reduce(gap * CGFloat(max(0, subviews.count - 1)), +),
            height: tallest(of: subviews, widths: widths)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var start = bounds.minX
        for (subview, width) in zip(subviews, widths(of: subviews, in: bounds.width)) {
            subview.place(
                at: CGPoint(x: start, y: bounds.minY),
                proposal: ProposedViewSize(width: width, height: bounds.height)
            )
            start += width + gap
        }
    }

    private func widths(of subviews: Subviews, in width: CGFloat?) -> [CGFloat] {
        let gaps = gap * CGFloat(max(0, subviews.count - 1))
        let natural = subviews.map { $0.sizeThatFits(.unspecified).width }
        return fairWidths(natural, room: max(0, (width ?? .infinity) - gaps), equal: isEqual)
    }

    private func tallest(of subviews: Subviews, widths: [CGFloat]) -> CGFloat {
        zip(subviews, widths).reduce(height) { tallest, segment in
            max(tallest, segment.0.sizeThatFits(ProposedViewSize(width: segment.1, height: nil)).height)
        }
    }
}
