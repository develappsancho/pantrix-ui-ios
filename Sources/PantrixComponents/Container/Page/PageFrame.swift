import PantrixFoundation
import SwiftUI

/// What a page was given.
struct PageParts {
    let title: String
    let subtitle: String?
    let onBack: (() -> Void)?
    let actions: [PantrixPageAction]
    let onAction: (String) -> Void
    let titlePlacement: PantrixPageTitlePlacement
    let largeTitle: Bool
    let width: PantrixPageWidth
    let style: PantrixPageScaffoldStyle?
    let titleStyle: PantrixTextStyle?
    let subtitleStyle: PantrixTextStyle?
    let colors: PantrixPageScaffoldColors?
    let tagKey: String?
    var trailing: (() -> AnyView)?
    var header: (() -> AnyView)?
    var stickyHeader: (() -> AnyView)?
    var overline: (() -> AnyView)?
    var heading: (() -> AnyView)?

    var hasActions: Bool { !actions.isEmpty || trailing != nil }
}

/// The room a page has for what it holds, and what stands over that.
struct PageRoom {
    let margin: CGFloat
    let vertical: CGFloat
    let gap: CGFloat
    let width: PantrixPageWidth
    let widest: CGFloat?
    let head: Color?
    let tagKey: String?
    /// What the page's bar hears its scroll by, where its title collapses.
    let bar: PantrixTopBarState?
    let heading: AnyView?
    let header: AnyView?

    var isUnderAHeading: Bool { heading != nil || header != nil }
}

/// A page: its bar, the header that stays, and what it holds, by the page's own width.
struct PageFrame<Body: View>: View {
    let parts: PageParts
    @ViewBuilder let content: (PageRoom) -> Body
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @State private var bar = PantrixTopBarState()
    @State private var isScrolled = false

    init(parts: PageParts, @ViewBuilder content: @escaping (PageRoom) -> Body) {
        assert(Set(parts.actions.map(\.key)).count == parts.actions.count, "No two actions of a page have one key")
        self.parts = parts
        self.content = content
    }

    var body: some View {
        let theme = around.theme
        let tag = around.tag("PageScaffold", parts.tagKey)
        let style = theme.style(PantrixPageScaffoldStyle.self, override: parts.style)
        let margin = style.horizontalPadding ?? theme.layout(for: window).margin
        let widest = style.maxContentWidth ?? theme.layout(for: window).maxContentWidth
        GeometryReader { place in
            let room = place.size.width + place.safeAreaInsets.leading + place.safeAreaInsets.trailing
            let widthClass = window.breakpoints.widthClass(of: room)
            let isInContent =
                parts.titlePlacement == .content || (parts.titlePlacement == .adaptive && widthClass >= .expanded)
            let collapses = parts.largeTitle && !isInContent
            VStack(spacing: 0) {
                if !isInContent {
                    PageBar(
                        parts: parts,
                        style: style,
                        margin: margin,
                        state: collapses ? bar : nil,
                        isScrolled: isScrolled && parts.stickyHeader == nil,
                        form: widthClass == .compact ? .icon : .labelled,
                        room: room,
                        tag: tag
                    )
                    .zIndex(2)
                }
                if let sticky = parts.stickyHeader {
                    VStack(alignment: .leading, spacing: 0) { sticky() }
                        .scoped(by: parts.tagKey)
                        .pageWidth(parts.width, widest)
                        .padding(.horizontal, margin)
                        .overlay(alignment: .bottom) {
                            if isScrolled {
                                theme.colors.divider.frame(height: hairline).accessibilityHidden(true)
                            }
                        }
                        .background(isInContent ? parts.colors?.head ?? theme.colors.background : theme.colors.surface)
                        // Under the title's band, which is over the content while it is open.
                        .offset(y: collapses ? bar.collapseRange * (1 - bar.collapsedFraction) : 0)
                        .zIndex(1)
                }
                content(
                    PageRoom(
                        margin: margin,
                        vertical: style.verticalPadding ?? 0,
                        gap: style.sectionGap ?? 0,
                        width: parts.width,
                        widest: widest,
                        head: parts.colors?.head,
                        tagKey: parts.tagKey,
                        bar: collapses ? bar : nil,
                        heading: isInContent
                            ? AnyView(PageHeading(parts: parts, style: style, room: room - 2 * margin, tag: tag))
                            : parts.overline.map { AnyView($0().scoped(by: parts.tagKey)) },
                        header: parts.header.map { AnyView($0().scoped(by: parts.tagKey)) }
                    )
                )
                .environment(\.handsBarButtonsOver, false)
                .onScrollGeometryChange(for: Bool.self) {
                    $0.contentOffset.y + $0.contentInsets.top > 0.5
                } action: { _, now in
                    isScrolled = now
                }
            }
        }
        .background(theme.colors.background)
        .accessibilityElement(children: .contain)
        .modifier(PaneTitle(title: parts.title))
        .checkName("PageScaffold", name: parts.title)
        .pantrixTestTag(tag)
        .screenShown("PageScaffold", tag: tag, tagKey: parts.tagKey)
        .askingForStackRoom()
        .swipesBack(parts.onBack != nil)
    }
}

/// The page's bar.
private struct PageBar: View {
    let parts: PageParts
    let style: PantrixPageScaffoldStyle
    let margin: CGFloat
    let state: PantrixTopBarState?
    let isScrolled: Bool
    let form: PageActionForm
    let room: CGFloat
    let tag: String?
    /// How much of the bar's start the buttons take that iPadOS closes and resizes the window with.
    @State private var controls: CGFloat = 0

    var body: some View {
        PantrixTopBar(
            parts.title,
            subtitle: parts.subtitle,
            scrolled: isScrolled,
            state: state,
            // The bar's title starts where the page's content does.
            style: PantrixTopBarStyle(titleInset: margin).merged(with: style.topBar),
            tagKey: parts.tagKey
        ) {
            PageBackButton(parts: parts)
        } actions: {
            PageActionRow(parts: parts, form: form, gap: style.actionGap ?? 0, room: room - controls, tag: tag)
        }
        .showing(icon: parts.onBack != nil, actions: parts.hasActions)
        .onGeometryChange(for: CGFloat.self) {
            windowControls(in: $0).width
        } action: {
            controls = $0
        }
    }
}

private struct PageBackButton: View {
    let parts: PageParts

    var body: some View {
        if let onBack = parts.onBack {
            PantrixBackButton(tagKey: parts.tagKey.map { derivedTagKey($0, part: "back") }, action: onBack)
        }
    }
}

/// The page's title over what it holds.
private struct PageHeading: View {
    let parts: PageParts
    let style: PantrixPageScaffoldStyle
    let room: CGFloat
    let tag: String?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let gap = style.actionGap ?? 0
        HStack(alignment: (style.headingActionsAlignment ?? .center).vertical, spacing: gap) {
            HStack(spacing: gap) {
                PageBackButton(parts: parts)
                VStack(alignment: .leading, spacing: style.headingGap ?? 0) {
                    if let overline = parts.overline { overline().scoped(by: parts.tagKey) }
                    if let heading = parts.heading { heading().scoped(by: parts.tagKey) } else { words }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if parts.hasActions {
                PageActionRow(parts: parts, form: .labelled, isInHeading: true, gap: gap, room: room, tag: tag)
                    // They have their share of the width before the title has the rest.
                    .layoutPriority(1)
            }
        }
    }

    @ViewBuilder
    private var words: some View {
        PantrixText(parts.title, style: parts.titleStyle ?? theme.typography.headline, role: .heading(level: 1))
        if let subtitle = parts.subtitle {
            PantrixText(
                subtitle,
                style: parts.subtitleStyle ?? theme.typography.body,
                color: parts.subtitleStyle?.color ?? theme.colors.textSecondary
            )
            .frame(maxWidth: style.subtitleMaxWidth, alignment: .leading)
        }
    }
}

extension View {
    /// Makes what a page holds as wide as the page has it.
    @ViewBuilder
    func pageWidth(_ width: PantrixPageWidth, _ widest: CGFloat?) -> some View {
        let isCentered = width == .centered
        frame(maxWidth: width == .full ? .infinity : widest ?? .infinity, alignment: .topLeading)
            .frame(maxWidth: .infinity, alignment: isCentered ? .top : .topLeading)
    }
}
