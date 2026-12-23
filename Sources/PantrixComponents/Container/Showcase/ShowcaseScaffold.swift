import PantrixFoundation
import SwiftUI

/// A screen with a form on one side and something to show on the other: signing in, signing up, a first run.
///
/// The showcase is there from as wide as `showcaseFrom` on, and the form has the window to itself below that. In a
/// window as wide as a large one both stand in a card. A device folded like a book has one on each half. The form
/// scrolls where it does not fit, and stays clear of the keyboard.
///
/// What the slots of the form's side hold is told whether the showcase is shown, for a logo that stands in the header
/// only where there is no showcase to have it.
///
/// ```swift
/// PantrixShowcaseScaffold(title: String(localized: "Sign in"), tagKey: "signIn") { _ in
///     SignInForm()
/// } showcase: {
///     Welcome()
/// } header: { showcaseShown in
///     if !showcaseShown { Logo() }
/// }
/// ```
public struct PantrixShowcaseScaffold<
    Content: View,
    Showcase: View,
    ShowcaseBackground: View,
    TopBar: View,
    Header: View,
    Footer: View,
    BottomBar: View,
    Backdrop: View
>: View {
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @Environment(\.layoutDirection) private var direction
    private let title: String?
    private let showcaseSide: PantrixShowcaseSide
    private let showcaseFrom: PantrixWindowWidthClass
    private let frame: PantrixShowcaseFrame
    private let formLayout: PantrixShowcaseFormLayout
    private let scrim: PantrixShowcaseScrim
    private let colors: PantrixShowcaseScaffoldColors?
    private let style: PantrixShowcaseScaffoldStyle?
    private let tagKey: String?
    private let content: (Bool) -> Content
    private let showcase: Showcase
    private let showcaseBackground: ShowcaseBackground
    private let topBar: (Bool) -> TopBar
    private let header: (Bool) -> Header
    private let footer: (Bool) -> Footer
    private let bottomBar: (Bool) -> BottomBar
    private let backdrop: Backdrop

    /// - Parameters:
    ///   - title: The screen's name, which a screen reader says as it comes, or nil for none.
    ///   - showcaseSide: Which side the showcase stands on.
    ///   - showcaseFrom: From how wide a scaffold on the showcase is shown.
    ///   - frame: Whether the scaffold stands in a card where the window is wide.
    ///   - formLayout: Where the form's parts stand down its side.
    ///   - scrim: What is laid over the showcase's background.
    ///   - colors: The scaffold's own colours, in place of the theme's.
    ///   - style: This scaffold's own changes to the theme's `PantrixShowcaseScaffoldStyle`.
    ///   - tagKey: The scaffold's automation key: it is `ShowcaseScaffold_<tagKey>`, its sides `Pane_form` and
    ///     `Pane_showcase` and its bars `Bar_top` and `Bar_bottom` inside it, and what it holds is tagged after it.
    ///   - content: The form.
    ///   - showcase: What there is to show.
    ///   - showcaseBackground: What is behind it, to the showcase's edges: a picture.
    ///   - topBar: What stands in a row over the form: a way back, a choice of language.
    ///   - header: What stands above the form.
    ///   - footer: What stands under it.
    ///   - bottomBar: What stands in a row at the foot of the form's side.
    ///   - backdrop: What is behind the card.
    public init(
        title: String? = nil,
        showcaseSide: PantrixShowcaseSide = .start,
        showcaseFrom: PantrixWindowWidthClass = .expanded,
        frame: PantrixShowcaseFrame = .adaptive,
        formLayout: PantrixShowcaseFormLayout = .centered,
        scrim: PantrixShowcaseScrim = .none,
        colors: PantrixShowcaseScaffoldColors? = nil,
        style: PantrixShowcaseScaffoldStyle? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping (_ showcaseShown: Bool) -> Content,
        @ViewBuilder showcase: () -> Showcase = { EmptyView() },
        @ViewBuilder showcaseBackground: () -> ShowcaseBackground = { EmptyView() },
        @ViewBuilder topBar: @escaping (_ showcaseShown: Bool) -> TopBar = emptySlot,
        @ViewBuilder header: @escaping (_ showcaseShown: Bool) -> Header = emptySlot,
        @ViewBuilder footer: @escaping (_ showcaseShown: Bool) -> Footer = emptySlot,
        @ViewBuilder bottomBar: @escaping (_ showcaseShown: Bool) -> BottomBar = emptySlot,
        @ViewBuilder backdrop: () -> Backdrop = { EmptyView() }
    ) {
        self.title = title
        self.showcaseSide = showcaseSide
        self.showcaseFrom = showcaseFrom
        self.frame = frame
        self.formLayout = formLayout
        self.scrim = scrim
        self.colors = colors
        self.style = style
        self.tagKey = tagKey
        self.content = content
        self.showcase = showcase()
        self.showcaseBackground = showcaseBackground()
        self.topBar = topBar
        self.header = header
        self.footer = footer
        self.bottomBar = bottomBar
        self.backdrop = backdrop()
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixShowcaseScaffoldStyle.self, override: style)
        let paint = ShowcasePaint(colors, in: theme.colors)
        let tag = around.tag("ShowcaseScaffold", tagKey)
        PantrixFoldsReader { folds in
            GeometryReader { place in
                let width = place.size.width + place.safeAreaInsets.leading + place.safeAreaInsets.trailing
                let widthClass = window.breakpoints.widthClass(of: width)
                let fold = folds.first(where: \.isSeparating)
                let isBook = fold?.orientation == .vertical
                let isShown =
                    Showcase.self != EmptyView.self && fold?.orientation != .horizontal
                    && (isBook || widthClass >= showcaseFrom)
                let isCard = frame == .adaptive && fold == nil && widthClass >= .large
                ShowcaseSides(
                    share: resolved.showcaseShare ?? 0.5,
                    isShowcaseFirst: showcaseSide == .start,
                    strip: PaneStretch.strip(
                        of: folds,
                        isSideBySide: true,
                        length: place.size.width,
                        direction: direction
                    ),
                    fills: isShown || !isCard
                ) {
                    form(resolved, isShown: isShown, fills: isShown || !isCard, tag: tag)
                    if isShown { shown(resolved, paint, tag: tag) }
                }
                .modifier(ShowcaseCard(isCard: isCard, isShown: isShown, style: resolved, paint: paint))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { if isCard { backdrop.scoped(by: tagKey).ignoresSafeArea() } }
                .background(isCard ? paint.backdrop : paint.form)
            }
        }
        .accessibilityElement(children: .contain)
        .modifier(PaneTitle(title: title))
        .pantrixTestTag(tag)
        .screenShown("ShowcaseScaffold", tag: tag, tagKey: tagKey)
    }

    // MARK: The showcase

    @ViewBuilder
    private func shown(_ style: PantrixShowcaseScaffoldStyle, _ paint: ShowcasePaint, tag: String?) -> some View {
        let inset = style.showcaseInset ?? 0
        let isPanel = inset > 0
        let shape = isPanel ? around.theme.shape(style.showcaseShape ?? .large) : unbounded
        ZStack(alignment: .topLeading) { showcase }
            .scoped(by: tagKey)
            .padding(style.showcasePadding ?? 0)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                ZStack {
                    paint.showcase
                    showcaseBackground.scoped(by: tagKey).frame(maxWidth: .infinity, maxHeight: .infinity)
                    shade(paint.scrim)
                }
                .ignoresSafeArea()
            }
            .environment(\.pantrixContentColor, paint.showcaseContent)
            .clipShape(shape)
            .padding(inset)
            .accessibilityElement(children: .contain)
            .accessibilitySortPriority(1)
            .pantrixTestTag(around.partTag("Pane", "showcase", at: 0, in: tag))
    }

    @ViewBuilder
    private func shade(_ color: Color) -> some View {
        switch scrim {
        case .none: EmptyView()
        case .bottom:
            LinearGradient(
                stops: [
                    .init(color: color.opacity(0), location: 0), .init(color: color.opacity(0), location: 0.4),
                    .init(color: color, location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .full: color
        }
    }

    // MARK: The form

    private func form(_ style: PantrixShowcaseScaffoldStyle, isShown: Bool, fills: Bool, tag: String?) -> some View {
        ShowcaseForm(
            style: style,
            layout: formLayout,
            hasHeader: Header.self != EmptyView.self,
            hasFooter: Footer.self != EmptyView.self,
            hasLines: !isShown,
            fills: fills
        ) {
            if TopBar.self != EmptyView.self {
                HStack(spacing: around.theme.spacing.sm) { topBar(isShown).scoped(by: tagKey) }
            }
        } bottomBar: {
            if BottomBar.self != EmptyView.self {
                HStack(spacing: around.theme.spacing.sm) { bottomBar(isShown).scoped(by: tagKey) }
            }
        } parts: {
            if Header.self != EmptyView.self { part(style) { header(isShown) } }
            part(style) { content(isShown) }
            if Footer.self != EmptyView.self { part(style) { footer(isShown) } }
        }
        .barTags(
            top: around.partTag("Bar", "top", at: 0, in: tag),
            bottom: around.partTag("Bar", "bottom", at: 0, in: tag)
        )
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(2)
        .pantrixTestTag(around.partTag("Pane", "form", at: 0, in: tag))
    }

    private func part(_ style: PantrixShowcaseScaffoldStyle, @ViewBuilder _ slot: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) { slot().scoped(by: tagKey) }
            .frame(maxWidth: style.formMaxWidth, alignment: .leading)
    }
}

/// A shape that clips nothing: what is in it may run to the window's edges.
private var unbounded: PantrixShape { PantrixShape.rectangle.inset(by: -10000) }

/// Draws the two sides as a card, or to the edges.
private struct ShowcaseCard: ViewModifier {
    let isCard: Bool
    let isShown: Bool
    let style: PantrixShowcaseScaffoldStyle
    let paint: ShowcasePaint
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let shape = isCard ? theme.shape(style.cardShape ?? .large) : unbounded
        let formWidth = (style.formMaxWidth ?? 0) + 2 * (style.formPadding ?? 0)
        content
            .frame(
                maxWidth: isCard ? isShown ? style.cardMaxWidth : formWidth : .infinity,
                maxHeight: isCard && isShown ? style.cardMaxHeight : nil
            )
            .background { if isCard { paint.form } }
            .clipShape(shape)
            .pantrixShadow(.elevation(isCard ? style.cardElevation ?? 0 : 0), in: shape)
            .padding(isCard ? style.cardMargin ?? 0 : 0)
    }
}

/// Shares the width between the form, which comes first, and the showcase, where there is one.
private struct ShowcaseSides: Layout {
    let share: CGFloat
    let isShowcaseFirst: Bool
    /// The fold's strip, from the leading edge, which the two stand either side of.
    let strip: PaneStretch?
    /// Whether the sides are as tall as the room. The form alone in a card is as tall as what it holds.
    let fills: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let room = proposal.replacingUnspecifiedDimensions(by: .zero)
        guard !fills, let form = subviews.first else { return room }
        return form.sizeThatFits(proposal)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let form = subviews.first else { return }
        guard subviews.count > 1 else {
            return form.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
        let first = isShowcaseFirst ? share : 1 - share
        let pair = PanePair(length: bounds.width, first: bounds.width * first, gap: 0, strip: strip)
        for (view, side) in [
            (form, isShowcaseFirst ? pair.second : pair.first),
            (subviews[1], isShowcaseFirst ? pair.first : pair.second)
        ] {
            view.place(
                at: CGPoint(x: bounds.minX + side.start, y: bounds.minY),
                proposal: ProposedViewSize(width: side.length, height: bounds.height)
            )
        }
    }
}
