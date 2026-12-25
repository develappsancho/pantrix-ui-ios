import PantrixFoundation
import SwiftUI

/// How a `PantrixCard` stands off what it sits on.
public enum PantrixCardVariant: CaseIterable, Hashable, Sendable {
    /// On the surface colour, which sets the card apart by itself, with the shadow its style has.
    case elevated
    /// Tinted, in the neutral role's `container`: for a card on a surface that is already raised.
    case filled
    /// Edged by a hairline: for dense lists of cards.
    case outlined
}

/// A container for one subject: a header, a body and actions on a surface of their own, with media from edge to edge
/// above them.
///
/// Given an `action` the whole card is one button, which a screen reader reads as one, by the card's words or its
/// `accessibilityLabel`. A card is as large as what it holds; a `Spacer` in it takes the rest of a height it is given.
///
/// ```swift
/// PantrixCard {
///     PantrixText(String(localized: "Your order is on its way."))
/// } header: {
///     PantrixText(String(localized: "Order 1042"), style: theme.typography.title, role: .heading(level: 2))
/// } footer: {
///     PantrixButton(String(localized: "Track"), variant: .text) { track() }
/// }
/// ```
public struct PantrixCard<Content: View, Header: View, Media: View, Footer: View>: View {
    private var around = Surroundings()
    private let variant: PantrixCardVariant
    private let style: PantrixCardStyle?
    private let shape: PantrixShape?
    private let colors: PantrixCardColors?
    private let contentPadding: EdgeInsets?
    private let accessibilityLabel: String?
    private let tagKey: String?
    private let action: (() -> Void)?
    private let content: Content
    private let header: Header
    private let media: Media
    private let footer: Footer

    /// - Parameters:
    ///   - variant: How the card stands off what it sits on: its fill, its shadow and its edge.
    ///   - style: This card's own changes to the theme's `PantrixCardStyle`.
    ///   - shape: The card's corners: its style's unless given.
    ///   - colors: The card's own colours, in place of its variant's.
    ///   - contentPadding: The room round the header, the body and the footer: the theme's `lg` unless given. The media
    ///     has none.
    ///   - accessibilityLabel: What a screen reader says for the card. For one with an `action`, name what it opens.
    ///   - tagKey: The card's automation key: it is `Card_<tagKey>`. Without one it has no tag.
    ///   - action: What a press on the card does, or nil for one that is no button.
    ///   - content: The card's body, one thing under another. The card is as wide as what it holds: something in it
    ///     that fills the width has the card fill it too. A text in it is set in the theme's `body`.
    ///   - header: What stands above the body: usually the card's title.
    ///   - media: What stands from edge to edge above all of it: a picture.
    ///   - footer: The card's actions, side by side at its trailing edge, the main one last.
    public init(
        variant: PantrixCardVariant = .elevated,
        style: PantrixCardStyle? = nil,
        shape: PantrixShape? = nil,
        colors: PantrixCardColors? = nil,
        contentPadding: EdgeInsets? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header = { EmptyView() },
        @ViewBuilder media: () -> Media = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.variant = variant
        self.style = style
        self.shape = shape
        self.colors = colors
        self.contentPadding = contentPadding
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
        self.action = action
        self.content = content()
        self.header = header()
        self.media = media()
        self.footer = footer()
    }

    public var body: some View {
        let resolved = around.theme.style(PantrixCardStyle.self, override: style)
        let outline = shape ?? around.theme.shape(resolved.shape ?? .large)
        let paint = CardPaint(colors, variant, hasHairline: resolved.hairline == true, in: around.colors)
        let tag = around.tag("Card", tagKey)
        pressed(outline, paint, tag)
            .cardSurface(variant, resolved, outline, paint)
            .modifier(AccessibilityName(accessibilityLabel))
            .checkName("Card", name: accessibilityLabel)
            .checkContrast("Card") { [paint, isEnabled = around.isEnabled || action == nil] in
                guard isEnabled, let content = paint.content else { return [] }
                return [.init("content on container", content, on: paint.container, need: .text)]
            }
            .pantrixTestTag(tag)
    }

    @ViewBuilder
    private func pressed(_ outline: PantrixShape, _ paint: CardPaint, _ tag: String?) -> some View {
        if let action {
            // A card with an action it cannot run says so in the colour of what it holds.
            let ink = around.isEnabled ? paint.content : around.colors.disabledContent
            Button {
                around.track("Card", "click", tag: tag, props: ["variant": eventWord(variant)])
                action()
            } label: {
                parts.written(in: ink, on: paint.container, around.colors)
            }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .overlay {
                            PressCover(state: state, ink: ink ?? around.colors.onSurface, shape: .rectangle)
                        }
                        .contentShape(.rect)
                        .focusRing(
                            state.isFocused,
                            shape: outline,
                            color: around.ring,
                            width: around.theme.platform.focusRingWidth
                        )
                }
            )
        } else {
            // A tag on what is no element would stand in for the tags of what is in it.
            parts.written(in: paint.content, on: paint.container, around.colors).accessibilityElement(
                children: .contain
            )
        }
    }

    private var parts: some View {
        let spacing = around.theme.spacing
        let room = contentPadding ?? EdgeInsets(spacing.lg)
        return HuggingColumn {
            media
            HuggingColumn(spacing: spacing.sm) {
                header
                content.environment(\.pantrixTextStyle, around.theme.typography.body)
                if Footer.self != EmptyView.self {
                    HStack(spacing: spacing.sm) { footer }.columnAlignment(.trailing)
                }
            }
            .padding(room)
        }
    }
}

extension EdgeInsets {
    /// The same room at every edge.
    init(_ room: CGFloat) { self.init(top: room, leading: room, bottom: room, trailing: room) }
}

extension View {
    /// Draws a card's fill, its edge and its shadow under what it holds.
    func cardSurface(
        _ variant: PantrixCardVariant,
        _ style: PantrixCardStyle,
        _ outline: PantrixShape,
        _ paint: CardPaint
    ) -> some View {
        modifier(CardSurface(variant: variant, style: style, outline: outline, paint: paint))
    }
}

private struct CardSurface: ViewModifier {
    let variant: PantrixCardVariant
    let style: PantrixCardStyle
    let outline: PantrixShape
    let paint: CardPaint
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let page = variant == .filled ? nil : style.shadow.map(theme.shadow)
        let depth = variant == .elevated && page == nil ? style.elevation ?? 0 : 0
        content
            .background(paint.container)
            .clipShape(outline)
            .edge(paint.border, width: hairline, in: outline)
            .pantrixShadow(.elevation(depth), in: outline)
            .pantrixShadow(page ?? .none, in: outline)
    }
}
