import PantrixFoundation
import SwiftUI

/// The bar at the top of a screen: the screen's title, with a navigation icon before it and actions after it.
///
/// Its fill runs behind the status bar. Given a `state` its title collapses as the content under it scrolls.
///
/// On the outer screen of an iPhone Duo a scaffold's bar hands its buttons over to the narrow column the system keeps
/// for bars. The column has no room for a button's words: `EnvironmentValues.pantrixBarUpright` tells the buttons that
/// they stand in it.
///
/// ```swift
/// PantrixTopBar(String(localized: "Order 1042"), scrolled: isScrolled, tagKey: "order") {
///     PantrixBackButton { dismiss() }
/// } actions: {
///     PantrixIconButton(.share, accessibilityLabel: String(localized: "Share")) { share() }
/// }
/// ```
public struct PantrixTopBar<Title: View, NavigationIcon: View, Actions: View>: View {
    private var around = Surroundings()
    @Environment(\.handsBarButtonsOver) private var handsOver
    @Environment(\.dynamicTypeSize) private var typeSize
    private let words: TopBarWords?
    private let title: Title
    private let scrolled: Bool
    private let state: PantrixTopBarState?
    private let style: PantrixTopBarStyle?
    private let colors: PantrixTopBarColors?
    private let tagKey: String?
    private let navigationIcon: NavigationIcon
    private let actions: Actions
    /// Whether there is something in the two slots, which what stands in them may decide as it is drawn.
    private var hasIcon = NavigationIcon.self != EmptyView.self
    private var hasActions = Actions.self != EmptyView.self

    /// Makes the bar with something of the app's own in its title's place: a logo, a search that opens a command
    /// palette, a picker of the workspace.
    ///
    /// - Parameters:
    ///   - scrolled: Whether a line is drawn along the bar's bottom edge, to part it from what is under it.
    ///   - style: This bar's own changes to the theme's `PantrixTopBarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - tagKey: The bar's automation key: it is `TopBar_<tagKey>`. Without one it has no tag.
    ///   - title: What stands in the title's place.
    ///   - navigationIcon: What stands before the title: a `PantrixBackButton`, or a button that opens a menu.
    ///   - actions: What stands after the title, side by side: icon buttons, the most used first.
    public init(
        scrolled: Bool = false,
        style: PantrixTopBarStyle? = nil,
        colors: PantrixTopBarColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder title: () -> Title,
        @ViewBuilder navigationIcon: () -> NavigationIcon = { EmptyView() },
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        words = nil
        state = nil
        self.title = title()
        self.scrolled = scrolled
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.navigationIcon = navigationIcon()
        self.actions = actions()
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixTopBarStyle.self, override: style)
        let paint = TopBarPaint(colors, in: theme.colors)
        let tag = around.tag("TopBar", tagKey)
        TopBarRow(style: resolved, hasIcon: hasIcon && !handsOver, hasActions: hasActions && !handsOver) {
            // A view each, whatever is in it.
            HStack(spacing: 0) { if !handsOver { icon } }
            ZStack { place(resolved, paint) }
            HStack(spacing: 0) { if !handsOver { actions } }
        }
        .clearOfWindowControls(.leading)
        .environment(\.pantrixContentColor, paint.slots)
        .overlay(alignment: .bottom) {
            if scrolled { paint.divider.frame(height: hairline).accessibilityHidden(true) }
        }
        // Behind the status bar as well.
        .background(paint.container)
        .overlay {
            if let state, let words {
                GeometryReader { row in
                    TitleBand(
                        words: words,
                        style: resolved,
                        paint: paint,
                        state: state,
                        tag: tag.map { "\($0).Title_large" }
                    )
                    // Under the bar's row, over the content.
                    .offset(y: row.size.height)
                }
            }
        }
        .zIndex(1)
        .preference(key: HandedButtons.self, value: handsOver && (hasIcon || hasActions) ? upright(paint) : nil)
        .accessibilityElement(children: .contain)
        .checkContrast("TopBar") { [words] in
            guard let words else { return [] }
            return [.init("title on container", paint.title, on: paint.container, need: .text)]
                + (words.subtitle == nil
                    ? [] : [.init("subtitle on container", paint.subtitle, on: paint.container, need: .text)])
        }
        .pantrixTestTag(tag)
    }

    /// This bar, told whether there is something in its slots: for a bar whose slots hold what may be nothing.
    func showing(icon: Bool, actions: Bool) -> Self {
        var bar = self
        bar.hasIcon = icon
        bar.hasActions = actions
        return bar
    }

    private var icon: some View { navigationIcon.environment(\.topBarCallStyle, style) }

    @ViewBuilder
    private func place(_ style: PantrixTopBarStyle, _ paint: TopBarPaint) -> some View {
        if let words {
            VStack(alignment: style.titleAlignment == .center ? .center : .leading, spacing: 0) {
                PantrixText(
                    words.title,
                    style: words.titleStyle ?? around.theme.typography.title,
                    color: words.titleStyle?.color ?? paint.title,
                    maxLines: 1,
                    role: .heading(level: 1)
                )
                subtitle(words, paint)
            }
            .padding(.vertical, titleRoom)
            .opacity(state?.rowTitleOpacity ?? 1)
            .accessibilityHidden(state?.isBandRead ?? false)
        } else {
            title.environment(\.pantrixContentColor, paint.title).padding(.vertical, titleRoom)
        }
    }

    @ViewBuilder
    private func subtitle(_ words: TopBarWords, _ paint: TopBarPaint) -> some View {
        if let subtitle = words.subtitle {
            PantrixText(
                subtitle,
                style: words.subtitleStyle ?? around.theme.typography.footnote,
                color: words.subtitleStyle?.color ?? paint.subtitle,
                maxLines: 1
            )
        }
    }

    /// The bar's buttons upright, in the column the system keeps for bars: the navigation icon in a capsule of the
    /// bar's fill, and the actions one above another in another under it.
    private func upright(_ paint: TopBarPaint) -> AnyView {
        let spacing = around.theme.spacing
        func capsule(_ slot: some View, holding content: some View) -> some View {
            // None for a slot that gives nothing now.
            Group(subviews: slot) { parts in
                if !parts.isEmpty {
                    // The line is behind what the capsule holds: a badge stands out over its button's corner.
                    content.padding(spacing.xs)
                        .background { Color.clear.edge(paint.divider, width: hairline, in: .capsule) }
                        .background(paint.container, in: .capsule)
                }
            }
        }
        return AnyView(
            VStack(spacing: spacing.sm) {
                if hasIcon { capsule(navigationIcon, holding: icon) }
                if hasActions {
                    capsule(actions, holding: VStack(spacing: 0) { actions })
                }
            }
            .environment(\.pantrixBarUpright, true)
            .environment(\.pantrixContentColor, paint.slots)
        )
    }
}

extension PantrixTopBar where Title == EmptyView {
    /// Makes the bar with the screen's name in it.
    ///
    /// - Parameters:
    ///   - title: The screen's name, on one line.
    ///   - subtitle: A line under it in a smaller type, a count or a state, or nil for none.
    ///   - titleStyle: What the title is set in, in the row: the theme's `title` unless given.
    ///   - subtitleStyle: What the subtitle is set in: the theme's `footnote` unless given.
    ///   - scrolled: Whether a line is drawn along the bar's bottom edge, to part it from what is scrolled under it.
    ///   - state: Gives the bar a collapsing title, by the scroll of content that carries `topBarScroll(_:)`. Nil is a
    ///     bar of one height.
    ///   - style: This bar's own changes to the theme's `PantrixTopBarStyle`.
    ///   - colors: The bar's own colours, in place of the theme's.
    ///   - expandedTitleStyle: What the large title of a collapsing bar is set in: the theme's `headline` unless given.
    ///   - tagKey: The bar's automation key: it is `TopBar_<tagKey>`, and the large title of a collapsing one
    ///     `TopBar_<tagKey>.Title_large`.
    ///   - navigationIcon: What stands before the title: a `PantrixBackButton`, or a button that opens a menu.
    ///   - actions: What stands after the title, side by side: icon buttons, the most used first.
    public init(
        _ title: String,
        subtitle: String? = nil,
        titleStyle: PantrixTextStyle? = nil,
        subtitleStyle: PantrixTextStyle? = nil,
        scrolled: Bool = false,
        state: PantrixTopBarState? = nil,
        style: PantrixTopBarStyle? = nil,
        colors: PantrixTopBarColors? = nil,
        expandedTitleStyle: PantrixTextStyle? = nil,
        tagKey: String? = nil,
        @ViewBuilder navigationIcon: () -> NavigationIcon = { EmptyView() },
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        words = TopBarWords(
            title: title,
            subtitle: subtitle,
            titleStyle: titleStyle,
            subtitleStyle: subtitleStyle,
            expandedTitleStyle: expandedTitleStyle
        )
        self.title = EmptyView()
        self.scrolled = scrolled
        self.state = state
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.navigationIcon = navigationIcon()
        self.actions = actions()
    }
}

/// The least room above and below a bar's title.
private let titleRoom: CGFloat = 4

private struct TopBarWords {
    let title: String
    let subtitle: String?
    let titleStyle: PantrixTextStyle?
    let subtitleStyle: PantrixTextStyle?
    let expandedTitleStyle: PantrixTextStyle?
}

/// The large title of a collapsing bar, in a band that gives way as the content scrolls.
private struct TitleBand: View {
    let words: TopBarWords
    let style: PantrixTopBarStyle
    let paint: TopBarPaint
    let state: PantrixTopBarState
    let tag: String?
    @Environment(\.pantrixTheme) private var theme
    @State private var linesHeight: CGFloat = 0

    /// How tall the band is while it is open.
    private var open: CGFloat {
        let least = max(0, (style.expandedHeight ?? 0) - (style.height ?? 0))
        return least == 0 ? 0 : max(least, linesHeight + 2 * titleRoom)
    }

    var body: some View {
        let height = open * (1 - state.collapsedFraction)
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(
                words.title,
                style: words.expandedTitleStyle ?? theme.typography.headline,
                color: words.expandedTitleStyle?.color ?? words.titleStyle?.color ?? paint.title,
                maxLines: 1,
                role: .heading(level: 1)
            )
            if let subtitle = words.subtitle {
                PantrixText(
                    subtitle,
                    style: words.subtitleStyle ?? theme.typography.footnote,
                    color: words.subtitleStyle?.color ?? paint.subtitle,
                    maxLines: 1
                )
            }
        }
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { linesHeight = $0 }
        .opacity(state.bandTitleOpacity)
        .padding(.horizontal, (style.horizontalPadding ?? 0) + style.innerInset)
        .frame(maxWidth: .infinity, minHeight: open, alignment: .leading)
        .frame(height: height, alignment: .bottom)
        .background(paint.container)
        .clipped()
        .accessibilityElement(children: .contain)
        .pantrixTestTag(tag)
        .accessibilityHidden(!state.isBandRead)
        .onChange(of: open, initial: true) { state.collapseRange = open }
    }
}

/// The bar's row: the title at its place between what stands beside it. A slot that was given something which gives
/// nothing now, a button behind an `if`, has no width, and the title no gap to it.
private struct TopBarRow: Layout {
    let style: PantrixTopBarStyle
    let hasIcon: Bool
    let hasActions: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = sizes(subviews, width: proposal.width)
        let (start, end) = sides(sizes)
        let beside = style.titleAlignment == .center ? 2 * max(start, end) : start + end
        let padding = 2 * (style.horizontalPadding ?? 0)
        return CGSize(
            width: proposal.width ?? sizes[1].width + beside + padding,
            height: max(style.height ?? 0, sizes.map(\.height).max() ?? 0)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let room = bounds.insetBy(dx: style.horizontalPadding ?? 0, dy: 0)
        let sizes = sizes(subviews, width: bounds.width)
        let (start, end) = sides(sizes)
        func place(_ index: Int, at x: CGFloat) {
            subviews[index].place(
                at: CGPoint(x: room.minX + x, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(sizes[index])
            )
        }
        let last = max(start, room.width - end - sizes[1].width)
        let middle = (room.width - sizes[1].width) / 2
        place(0, at: 0)
        place(1, at: style.titleAlignment == .center ? min(max(middle, start), last) : start)
        place(2, at: room.width - sizes[2].width)
    }

    private func sides(_ sizes: [CGSize]) -> (CGFloat, CGFloat) {
        let gap = style.titleGap ?? 0
        func side(_ isGiven: Bool, _ width: CGFloat) -> CGFloat {
            isGiven && width > 0 ? width + gap : style.innerInset
        }
        return (side(hasIcon, sizes[0].width), side(hasActions, sizes[2].width))
    }

    private func sizes(_ subviews: Subviews, width: CGFloat?) -> [CGSize] {
        let icon = subviews[0].sizeThatFits(.unspecified)
        let actions = subviews[2].sizeThatFits(.unspecified)
        let (start, end) = sides([icon, .zero, actions])
        let room = width.map { max(0, $0 - 2 * (style.horizontalPadding ?? 0) - start - end) }
        return [icon, subviews[1].sizeThatFits(ProposedViewSize(width: room, height: nil)), actions]
    }
}

/// A button that goes back to the screen before, for a `PantrixTopBar`'s navigation icon. A screen reader calls it
/// "Back" in the theme's language.
public struct PantrixBackButton: View {
    private var around = Surroundings()
    @Environment(\.topBarCallStyle) private var style
    private let tagKey: String?
    private let action: () -> Void

    /// - Parameters:
    ///   - tagKey: The button's automation key: it is `IconButton_<tagKey>`. Without one it has no tag.
    ///   - action: Goes back to the screen before.
    public init(tagKey: String? = nil, action: @escaping () -> Void) {
        self.tagKey = tagKey
        self.action = action
    }

    public var body: some View {
        let icon = around.theme.style(PantrixTopBarStyle.self, override: style).backIcon ?? .arrow
        PantrixIconButton(
            icon == .chevron ? .chevronBack : .arrowBack,
            accessibilityLabel: around.theme.strings.back,
            colors: around.contentColor.map { PantrixButtonColors(container: .clear, content: $0) },
            tagKey: tagKey,
            action: action
        )
    }
}

extension EnvironmentValues {
    /// The style the bar around was given, for the back button in it.
    @Entry fileprivate var topBarCallStyle: PantrixTopBarStyle?

    /// Whether a bar hands its buttons over to the column the system keeps for bars: a screen's own bar does, and one
    /// among what a page or a dialog holds does not.
    @Entry var handsBarButtonsOver = false

    /// Whether a bar's navigation icon and actions stand one above another in the narrow column an iPhone Duo keeps for
    /// bars on its outer screen: there is no room for a button's words there, and it shows its icon alone.
    @Entry public var pantrixBarUpright = false
}

/// The buttons a top bar hands over to the column the system keeps for bars.
struct HandedButtons: PreferenceKey {
    static var defaultValue: AnyView? { nil }

    static func reduce(value: inout AnyView?, nextValue: () -> AnyView?) { value = nextValue() ?? value }
}
