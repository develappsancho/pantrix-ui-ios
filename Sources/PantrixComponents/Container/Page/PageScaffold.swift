import PantrixFoundation
import SwiftUI

/// A page of an app: its title with the way back and the page's actions, and what it holds under them.
///
/// The title stands in a bar at the top, or over the content where `titlePlacement` says so. Actions there is no room
/// for go into a menu, the last given first. The page scrolls what it holds and keeps the theme's margins round it;
/// with `scroll` as `.none` it stands still, for a list or a table that scrolls by itself. For many rows there is
/// `PantrixLazyPageScaffold`.
///
/// ```swift
/// PantrixPageScaffold(
///     String(localized: "Orders"),
///     onBack: { dismiss() },
///     actions: [.init(key: "new", label: String(localized: "New order"), icon: .plus, primary: true)],
///     onAction: { _ in isAdding = true },
///     tagKey: "orders"
/// ) {
///     OrderTotals()
/// }
/// ```
public struct PantrixPageScaffold<Content: View>: View {
    private let parts: PageParts
    private let scroll: PantrixPageScroll
    private let content: Content

    /// - Parameters:
    ///   - title: The page's name, which a screen reader says as the page comes.
    ///   - subtitle: A line under it, or nil for none.
    ///   - onBack: Goes back, or nil for a page with no way back. In a `NavigationStack` whose own bar is hidden a
    ///     swipe from the edge goes back from a page that has it, without asking it: see `swipeBackDisabled(_:)`.
    ///   - actions: What can be done on the page, the most important first.
    ///   - onAction: Runs the action whose key it is given.
    ///   - titlePlacement: Where the title stands.
    ///   - largeTitle: Whether a title in the bar is in a large type under it until the page scrolls.
    ///   - width: How wide what the page holds is.
    ///   - scroll: Whether the page scrolls it.
    ///   - style: This page's own changes to the theme's `PantrixPageScaffoldStyle`.
    ///   - titleStyle: What a title over the content is set in: the theme's `headline` unless given.
    ///   - subtitleStyle: What the line under that title is set in: the theme's `body` unless given.
    ///   - colors: The page's own colours, in place of the theme's.
    ///   - tagKey: The page's automation key: it is `PageScaffold_<tagKey>`, its actions `Action_<key>` inside it, and
    ///     what the page holds is tagged after it.
    ///   - content: What the page holds.
    ///   - trailing: What stands after the actions.
    ///   - header: What stands over the content and scrolls with it.
    ///   - stickyHeader: What stands under the bar and stays as the page scrolls: a search field, a row of tabs.
    ///   - overline: What stands over the title in the content: a `PantrixBreadcrumb`.
    ///   - heading: What stands in the content in place of the title and its line.
    public init(
        _ title: String,
        subtitle: String? = nil,
        onBack: (() -> Void)? = nil,
        actions: [PantrixPageAction] = [],
        onAction: @escaping (_ key: String) -> Void = { _ in },
        titlePlacement: PantrixPageTitlePlacement = .bar,
        largeTitle: Bool = false,
        width: PantrixPageWidth = .full,
        scroll: PantrixPageScroll = .page,
        style: PantrixPageScaffoldStyle? = nil,
        titleStyle: PantrixTextStyle? = nil,
        subtitleStyle: PantrixTextStyle? = nil,
        colors: PantrixPageScaffoldColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: @escaping () -> some View = { EmptyView() },
        @ViewBuilder header: @escaping () -> some View = { EmptyView() },
        @ViewBuilder stickyHeader: @escaping () -> some View = { EmptyView() },
        @ViewBuilder overline: @escaping () -> some View = { EmptyView() },
        @ViewBuilder heading: @escaping () -> some View = { EmptyView() }
    ) {
        parts = PageParts(
            title: title,
            subtitle: subtitle,
            onBack: onBack,
            actions: actions,
            onAction: onAction,
            titlePlacement: titlePlacement,
            largeTitle: largeTitle,
            width: width,
            style: style,
            titleStyle: titleStyle,
            subtitleStyle: subtitleStyle,
            colors: colors,
            tagKey: tagKey,
            trailing: slot(trailing),
            header: slot(header),
            stickyHeader: slot(stickyHeader),
            overline: slot(overline),
            heading: slot(heading)
        )
        self.scroll = scroll
        self.content = content()
    }

    public var body: some View {
        PageFrame(parts: parts) { room in
            if scroll == .page {
                ScrollingPage(room: room, content: content)
            } else {
                StillPage(room: room, content: content)
            }
        }
    }
}

/// A `PantrixPageScaffold` that makes its rows only as they come into view, for a page of many.
///
/// ```swift
/// PantrixLazyPageScaffold(String(localized: "Orders"), tagKey: "orders") {
///     ForEach(orders) { OrderRow(order: $0) }
/// }
/// ```
public struct PantrixLazyPageScaffold<Content: View>: View {
    private let parts: PageParts
    private let spacing: CGFloat
    private let pinnedViews: PinnedScrollableViews
    private let content: Content

    /// - Parameters:
    ///   - title: The page's name, which a screen reader says as the page comes.
    ///   - subtitle: A line under it, or nil for none.
    ///   - onBack: Goes back, or nil for a page with no way back. In a `NavigationStack` whose own bar is hidden a
    ///     swipe from the edge goes back from a page that has it, without asking it: see `swipeBackDisabled(_:)`.
    ///   - actions: What can be done on the page, the most important first.
    ///   - onAction: Runs the action whose key it is given.
    ///   - titlePlacement: Where the title stands.
    ///   - largeTitle: Whether a title in the bar is in a large type under it until the page scrolls.
    ///   - width: How wide what the page holds is.
    ///   - spacing: The room between two rows.
    ///   - pinnedViews: Which headers and footers of the content's sections stay in view as their rows scroll.
    ///   - style: This page's own changes to the theme's `PantrixPageScaffoldStyle`.
    ///   - titleStyle: What a title over the content is set in: the theme's `headline` unless given.
    ///   - subtitleStyle: What the line under that title is set in: the theme's `body` unless given.
    ///   - colors: The page's own colours, in place of the theme's.
    ///   - tagKey: The page's automation key: it is `PageScaffold_<tagKey>`, its actions `Action_<key>` inside it, and
    ///     what the page holds is tagged after it.
    ///   - content: The page's rows.
    ///   - trailing: What stands after the actions.
    ///   - header: What stands over the rows and scrolls with them.
    ///   - stickyHeader: What stands under the bar and stays as the page scrolls.
    ///   - overline: What stands over the title in the content.
    ///   - heading: What stands in the content in place of the title and its line.
    public init(
        _ title: String,
        subtitle: String? = nil,
        onBack: (() -> Void)? = nil,
        actions: [PantrixPageAction] = [],
        onAction: @escaping (_ key: String) -> Void = { _ in },
        titlePlacement: PantrixPageTitlePlacement = .bar,
        largeTitle: Bool = false,
        width: PantrixPageWidth = .full,
        spacing: CGFloat = 0,
        pinnedViews: PinnedScrollableViews = [],
        style: PantrixPageScaffoldStyle? = nil,
        titleStyle: PantrixTextStyle? = nil,
        subtitleStyle: PantrixTextStyle? = nil,
        colors: PantrixPageScaffoldColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: @escaping () -> some View = { EmptyView() },
        @ViewBuilder header: @escaping () -> some View = { EmptyView() },
        @ViewBuilder stickyHeader: @escaping () -> some View = { EmptyView() },
        @ViewBuilder overline: @escaping () -> some View = { EmptyView() },
        @ViewBuilder heading: @escaping () -> some View = { EmptyView() }
    ) {
        parts = PageParts(
            title: title,
            subtitle: subtitle,
            onBack: onBack,
            actions: actions,
            onAction: onAction,
            titlePlacement: titlePlacement,
            largeTitle: largeTitle,
            width: width,
            style: style,
            titleStyle: titleStyle,
            subtitleStyle: subtitleStyle,
            colors: colors,
            tagKey: tagKey,
            trailing: slot(trailing),
            header: slot(header),
            stickyHeader: slot(stickyHeader),
            overline: slot(overline),
            heading: slot(heading)
        )
        self.spacing = spacing
        self.pinnedViews = pinnedViews
        self.content = content()
    }

    public var body: some View {
        PageFrame(parts: parts) { room in
            ScrollingPage(
                room: room,
                content: LazyVStack(alignment: .leading, spacing: spacing, pinnedViews: pinnedViews) { content }
            )
        }
    }
}

/// What a page holds, scrolled by the page.
private struct ScrollingPage<Content: View>: View {
    let room: PageRoom
    let content: Content

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: room.gap) {
                room.heading
                room.header
                VStack(alignment: .leading, spacing: 0) { content }.scoped(by: room.tagKey)
            }
            .pageWidth(room.width, room.widest)
            .padding(.horizontal, room.margin)
            .padding(.vertical, room.vertical)
        }
        .scrollBounceBehavior(.basedOnSize)
        .topBarScroll(ifGiven: room.bar)
    }
}

/// What a page that stands still holds: it is as tall as the room, and what scrolls in it runs to the page's edges.
private struct StillPage<Content: View>: View {
    let room: PageRoom
    let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if room.isUnderAHeading {
                VStack(alignment: .leading, spacing: room.gap) {
                    room.heading
                    room.header
                }
                .pageWidth(room.width, room.widest)
                .padding(.horizontal, room.margin)
                .padding(.top, room.vertical)
                .background(room.head ?? .clear)
            }
            VStack(alignment: .leading, spacing: 0) { content }
                .scoped(by: room.tagKey)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .safeAreaPadding(.horizontal, room.margin)
                .safeAreaPadding(.top, room.isUnderAHeading ? room.gap : room.vertical)
                .safeAreaPadding(.bottom, room.vertical)
                .pageWidth(room.width, room.widest)
                .topBarScroll(ifGiven: room.bar)
        }
    }
}
