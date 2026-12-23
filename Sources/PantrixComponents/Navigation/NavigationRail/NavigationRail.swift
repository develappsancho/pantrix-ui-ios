import PantrixFoundation
import SwiftUI

/// The column at the start of a medium window with the app's main destinations, in place of the bar along the bottom of
/// a narrow one.
///
/// ```swift
/// PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "main") {
///     PantrixIconButton(.plus, accessibilityLabel: String(localized: "New order")) { create() }
/// }
/// ```
public struct PantrixNavigationRail<Header: View>: View {
    private var around = Surroundings()
    @Binding private var selected: String?
    private let items: [PantrixNavigationItem]
    private let labelStyle: PantrixTextStyle?
    private let style: PantrixNavigationRailStyle?
    private let colors: PantrixNavigationColors?
    private let tagKey: String?
    private let header: Header

    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown, or nil while none of them is.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This rail's own changes to the theme's `PantrixNavigationRailStyle`.
    ///   - colors: The rail's own colours, in place of the theme's.
    ///   - tagKey: The rail's automation key: it is `NavigationRail_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    ///   - header: What stands over the destinations: a button that makes something new, a logo.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String?>,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationRailStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        assert(Set(items.map(\.key)).count == items.count, "No two destinations have one key")
        self.items = items
        _selected = selected
        self.labelStyle = labelStyle
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.header = header()
    }

    /// Makes a rail one of whose destinations is always shown.
    ///
    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This rail's own changes to the theme's `PantrixNavigationRailStyle`.
    ///   - colors: The rail's own colours, in place of the theme's.
    ///   - tagKey: The rail's automation key: it is `NavigationRail_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    ///   - header: What stands over the destinations.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String>,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationRailStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        self.init(
            items: items,
            selected: Binding<String?>(choice: selected),
            labelStyle: labelStyle,
            style: style,
            colors: colors,
            tagKey: tagKey,
            header: header
        )
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixNavigationRailStyle.self, override: style)
        let paint = NavigationPaint(colors, hasPill: resolved.indicator == .pill, in: theme.colors)
        let tag = around.tag("NavigationRail", tagKey)
        VStack(spacing: 0) {
            if Header.self != EmptyView.self {
                header.environment(\.pantrixContentColor, paint.slots).padding(.bottom, resolved.headerGap)
            }
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: resolved.itemSpacing) { destinations(resolved, paint, tag) }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.vertical, resolved.verticalPadding)
        .frame(width: resolved.width)
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if resolved.divider == true {
                paint.divider.frame(width: hairline).ignoresSafeArea(edges: .vertical).accessibilityHidden(true)
            }
        }
        .background(paint.container)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
        .pantrixTestTag(tag)
    }

    private func destinations(
        _ style: PantrixNavigationRailStyle,
        _ paint: NavigationPaint,
        _ tag: String?
    ) -> some View {
        let theme = around.theme
        let look = DestinationLook(
            pillSize: CGSize(width: style.indicatorWidth ?? 0, height: style.indicatorHeight ?? 0),
            iconSize: theme.iconSize(style.iconSize ?? .large),
            labelGap: style.labelGap ?? 0,
            minHeight: style.itemMinHeight ?? 0,
            paint: paint,
            labelStyle: labelStyle ?? theme.typography.footnote
        )
        return ForEach(items) { item in
            NavigationDestination(
                item: item,
                isCurrent: item.key == selected,
                look: look,
                tag: around.partTag("Item", item.tagKey ?? item.key, at: 0, in: tag)
            ) {
                around.track(
                    "NavigationRail",
                    "select",
                    tag: tag,
                    props: ["destination": item.key, "reselected": "\(item.key == selected)"]
                )
                selected = item.key
            }
        }
    }
}
