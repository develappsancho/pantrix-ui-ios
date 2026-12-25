import PantrixFoundation
import SwiftUI

/// Which way a `PantrixNavigationBar` runs.
public enum PantrixNavigationBarOrientation: CaseIterable, Hashable, Sendable {
    /// Along the bottom of the window.
    case horizontal
    /// Upright, as a capsule in the column a folding iPhone's outer screen keeps for bars.
    case vertical
}

/// The bar along the bottom of a window as narrow as a phone, with three to five of the app's main destinations.
///
/// Its fill runs behind the home indicator. Choosing the destination that is shown asks for it again, which is where an
/// app goes back to that destination's top.
///
/// The arrows of a keyboard take the focus from one destination to the next, and Home and End to the first and the
/// last. None of them chooses one.
///
/// ```swift
/// PantrixNavigationBar(
///     items: [
///         .init(key: "home", label: String(localized: "Home"), icon: .inbox),
///         .init(key: "search", label: String(localized: "Search"), icon: .search)
///     ],
///     selected: $destination,
///     tagKey: "main"
/// )
/// ```
public struct PantrixNavigationBar: View {
    private var around = Surroundings()
    /// The destination that has the keyboard's focus.
    @FocusState private var focused: String?
    @Binding private var selected: String?
    private let items: [PantrixNavigationItem]
    private let orientation: PantrixNavigationBarOrientation
    private let givenLabels: PantrixNavigationLabels?
    private let labelStyle: PantrixTextStyle?
    private let style: PantrixNavigationBarStyle?
    private let colors: PantrixNavigationColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown, or nil while none of them is.
    ///   - orientation: Which way the bar runs.
    ///   - labels: Which destinations write their name under their icon: along the bottom every one and upright none,
    ///     unless given. A name that is not written is in a tooltip.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This bar's own changes to the theme's `PantrixNavigationBarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - tagKey: The bar's automation key: it is `NavigationBar_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String?>,
        orientation: PantrixNavigationBarOrientation = .horizontal,
        labels: PantrixNavigationLabels? = nil,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationBarStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        tagKey: String? = nil
    ) {
        assert(Set(items.map(\.key)).count == items.count, "No two destinations have one key")
        self.items = items
        _selected = selected
        self.orientation = orientation
        givenLabels = labels
        self.labelStyle = labelStyle
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    /// Makes a bar one of whose destinations is always shown.
    ///
    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown.
    ///   - orientation: Which way the bar runs.
    ///   - labels: Which destinations write their name under their icon.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This bar's own changes to the theme's `PantrixNavigationBarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - tagKey: The bar's automation key: it is `NavigationBar_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String>,
        orientation: PantrixNavigationBarOrientation = .horizontal,
        labels: PantrixNavigationLabels? = nil,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationBarStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        tagKey: String? = nil
    ) {
        self.init(
            items: items,
            selected: Binding<String?>(choice: selected),
            orientation: orientation,
            labels: labels,
            labelStyle: labelStyle,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixNavigationBarStyle.self, override: style)
        let paint = NavigationPaint(colors, hasPill: resolved.indicator == .pill, in: theme.colors)
        let tag = around.tag("NavigationBar", tagKey)
        Group {
            if orientation == .horizontal {
                HStack(spacing: 0) { destinations(resolved, paint, tag) }
                    .overlay(alignment: .top) {
                        if resolved.divider == true {
                            paint.divider.frame(height: hairline).accessibilityHidden(true)
                        }
                    }
                    // Behind the home indicator as well.
                    .background(paint.container)
            } else {
                upright(resolved, paint, tag)
            }
        }
        .walkedByArrows($focused, among: items.map(\.key), along: orientation == .horizontal ? .horizontal : .vertical)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
        .pantrixTestTag(tag)
    }

    private var labels: PantrixNavigationLabels { givenLabels ?? (orientation == .horizontal ? .always : .never) }

    private var hasLabels: Bool { labels != .never }

    private func upright(
        _ style: PantrixNavigationBarStyle,
        _ paint: NavigationPaint,
        _ tag: String?
    ) -> some View {
        let spacing = around.theme.spacing
        // Without labels a destination is as tall as a finger needs, which leaves room round its pill. With them it is
        // as tall as what it holds, and the capsule keeps that room itself.
        return VStack(spacing: hasLabels ? spacing.sm : 0) { destinations(style, paint, tag) }
            .padding(.horizontal, spacing.xs)
            .padding(.vertical, hasLabels ? spacing.md : spacing.xs)
            .background(paint.container, in: .capsule)
            .edge(style.divider == true ? paint.divider : nil, width: hairline, in: .capsule)
    }

    private func destinations(
        _ style: PantrixNavigationBarStyle,
        _ paint: NavigationPaint,
        _ tag: String?
    ) -> some View {
        let isUpright = orientation == .vertical
        let theme = around.theme
        let look = DestinationLook(
            pillSize: CGSize(
                width: (isUpright ? style.uprightIndicatorWidth : style.indicatorWidth) ?? 0,
                height: style.indicatorHeight ?? 0
            ),
            iconSize: theme.iconSize(style.iconSize ?? .large),
            labelGap: style.labelGap ?? 0,
            minHeight: isUpright ? 0 : style.height ?? 0,
            underline: style.indicator == .underline
                ? CGSize(width: style.underlineWidth ?? 24, height: style.underlineThickness ?? 3) : nil,
            hasRoomForBadge: isUpright,
            paint: paint,
            labelStyle: labelStyle ?? theme.typography.footnote
        )
        return ForEach(items) { item in
            NavigationDestination(
                item: item,
                isCurrent: item.key == selected,
                look: look,
                tag: around.partTag("Item", item.tagKey ?? item.key, at: 0, in: tag),
                labels: labels,
                tooltipSide: isUpright ? .start : .top,
                minWidth: isUpright ? style.uprightIndicatorWidth : nil
            ) {
                around.track(
                    "NavigationBar",
                    "select",
                    tag: tag,
                    props: ["destination": item.key, "reselected": "\(item.key == selected)"]
                )
                selected = item.key
            }
            .focused($focused, equals: item.key)
        }
    }
}
