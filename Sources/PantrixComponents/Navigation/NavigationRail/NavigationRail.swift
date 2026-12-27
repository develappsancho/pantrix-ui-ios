import PantrixFoundation
import SwiftUI

/// The column at the start of a medium window with the app's main destinations, in place of the bar along the bottom of
/// a narrow one.
///
/// The arrows of a keyboard take the focus from one destination to the next, and Home and End to the first and the
/// last. None of them chooses one.
///
/// ```swift
/// PantrixNavigationRail(items: destinations, selected: $destination, tagKey: "main") {
///     PantrixIconButton(.plus, accessibilityLabel: String(localized: "New order")) { create() }
/// } footer: {
///     PantrixAvatar(accessibilityLabel: person.name, initials: person.name)
/// }
/// ```
public struct PantrixNavigationRail<Header: View, Footer: View>: View {
    private var around = Surroundings()
    /// The destination that has the keyboard's focus.
    @FocusState private var focused: String?
    @Binding private var selected: String?
    private let items: [PantrixNavigationItem]
    private let labelStyle: PantrixTextStyle?
    private let style: PantrixNavigationRailStyle?
    private let colors: PantrixNavigationColors?
    private let alignment: VerticalAlignment
    private let labels: PantrixNavigationLabels
    private let tagKey: String?
    private let header: Header
    private let footer: Footer

    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown, or nil while none of them is.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This rail's own changes to the theme's `PantrixNavigationRailStyle`.
    ///   - colors: The rail's own colours, in place of the theme's.
    ///   - alignment: Where the destinations stand in the room the header and the footer leave: at its top, or in its
    ///     middle or at its bottom, nearer the hand that holds a tablet. Ones that do not fit scroll.
    ///   - labels: Which destinations write their name under their icon: every one unless told. A name that is not
    ///     written is in a tooltip.
    ///   - tagKey: The rail's automation key: it is `NavigationRail_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    ///   - header: What stands over the destinations: a button that makes something new, a logo.
    ///   - footer: What stands at the rail's bottom, for what is not a destination: the app's settings, the person who
    ///     is signed in.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String?>,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationRailStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        alignment: VerticalAlignment = .top,
        labels: PantrixNavigationLabels = .always,
        tagKey: String? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        assert(Set(items.map(\.key)).count == items.count, "No two destinations have one key")
        self.items = items
        _selected = selected
        self.labelStyle = labelStyle
        self.style = style
        self.colors = colors
        self.alignment = alignment
        self.labels = labels
        self.tagKey = tagKey
        self.header = header()
        self.footer = footer()
    }

    /// Makes a rail one of whose destinations is always shown.
    ///
    /// - Parameters:
    ///   - items: The destinations, in order.
    ///   - selected: The key of the destination that is shown.
    ///   - labelStyle: What the names are set in: the theme's `footnote` unless given.
    ///   - style: This rail's own changes to the theme's `PantrixNavigationRailStyle`.
    ///   - colors: The rail's own colours, in place of the theme's.
    ///   - alignment: Where the destinations stand in the room the header and the footer leave: at its top, or in its
    ///     middle or at its bottom, nearer the hand that holds a tablet. Ones that do not fit scroll.
    ///   - labels: Which destinations write their name under their icon: every one unless told. A name that is not
    ///     written is in a tooltip.
    ///   - tagKey: The rail's automation key: it is `NavigationRail_<tagKey>`, and its destinations `Item_<key>` inside
    ///     it.
    ///   - header: What stands over the destinations.
    ///   - footer: What stands at the rail's bottom.
    public init(
        items: [PantrixNavigationItem],
        selected: Binding<String>,
        labelStyle: PantrixTextStyle? = nil,
        style: PantrixNavigationRailStyle? = nil,
        colors: PantrixNavigationColors? = nil,
        alignment: VerticalAlignment = .top,
        labels: PantrixNavigationLabels = .always,
        tagKey: String? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.init(
            items: items,
            selected: Binding<String?>(choice: selected),
            labelStyle: labelStyle,
            style: style,
            colors: colors,
            alignment: alignment,
            labels: labels,
            tagKey: tagKey,
            header: header,
            footer: footer
        )
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixNavigationRailStyle.self, override: style)
        let paint = NavigationPaint(
            colors,
            hasPill: resolved.indicator == .pill,
            holdsLabel: resolved.indicatorHoldsLabel == true,
            in: theme.colors
        )
        let tag = around.tag("NavigationRail", tagKey)
        VStack(spacing: 0) {
            if Header.self != EmptyView.self {
                header.environment(\.pantrixContentColor, paint.slots).padding(.bottom, resolved.headerGap)
            }
            // They stand where the alignment says while they fit in the room, and scroll in it where they do not.
            GeometryReader { room in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: resolved.itemSpacing) { destinations(resolved, paint, tag) }
                        .frame(
                            maxWidth: .infinity,
                            minHeight: room.size.height,
                            alignment: Alignment(horizontal: .center, vertical: alignment)
                        )
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            if Footer.self != EmptyView.self {
                footer.environment(\.pantrixContentColor, paint.slots).padding(.top, resolved.headerGap)
            }
        }
        .padding(.vertical, resolved.verticalPadding)
        .frame(width: resolved.width)
        .clearOfWindowControls(.top)
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if resolved.divider == true {
                paint.divider.frame(width: hairline).ignoresSafeArea(edges: .vertical).accessibilityHidden(true)
            }
        }
        .background(paint.container)
        .walkedByArrows($focused, among: items.map(\.key), along: .vertical)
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
            pillShape: theme.shape(style.indicatorShape ?? .full),
            pillHoldsLabel: style.indicatorHoldsLabel == true,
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
                tag: around.partTag("Item", item.tagKey ?? item.key, at: 0, in: tag),
                labels: labels,
                // Beside the rail and over the page: over the icon it would cover the destination before.
                tooltipSide: .end
            ) {
                around.track(
                    "NavigationRail",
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
