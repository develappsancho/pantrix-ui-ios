import PantrixFoundation
import SwiftUI

/// A `PantrixCard` whose content has not arrived: the card's own surface, with bars where its header, its body and its
/// actions will be, as tall as what they stand for.
public struct PantrixCardSkeleton: View {
    private var around = Surroundings()
    private let variant: PantrixCardVariant
    private let style: PantrixCardStyle?
    private let shape: PantrixShape?
    private let colors: PantrixCardColors?
    private let skeletonColors: PantrixSkeletonColors?
    private let contentPadding: EdgeInsets?
    private let showHeader: Bool
    private let lines: Int
    private let footerButtons: Int
    private let mediaHeight: CGFloat?
    private let accessibilityLabel: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - variant: The variant of the card it stands for.
    ///   - style: This skeleton's own changes to the theme's `PantrixCardStyle`.
    ///   - shape: The card's corners: its style's unless given.
    ///   - colors: The colours of the card it stands for, where that has its own.
    ///   - skeletonColors: The bars' own colours, in place of the theme's.
    ///   - contentPadding: The room round the bars, as round a card's content.
    ///   - showHeader: Whether a bar stands for the header, a line of the theme's title.
    ///   - lines: How many lines of text the bars stand for, in the theme's `body`.
    ///   - footerButtons: How many buttons the footer's bars stand for.
    ///   - mediaHeight: How tall the card's media will be, or nil for a card without any.
    ///   - accessibilityLabel: What a screen reader says for the whole of it: the theme's word for loading unless
    ///     given. Blank inside something that says so already.
    ///   - tagKey: The skeleton's automation key: it is `CardSkeleton_<tagKey>`. Without one it has no tag.
    public init(
        variant: PantrixCardVariant = .elevated,
        style: PantrixCardStyle? = nil,
        shape: PantrixShape? = nil,
        colors: PantrixCardColors? = nil,
        skeletonColors: PantrixSkeletonColors? = nil,
        contentPadding: EdgeInsets? = nil,
        showHeader: Bool = true,
        lines: Int = 3,
        footerButtons: Int = 0,
        mediaHeight: CGFloat? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        self.variant = variant
        self.style = style
        self.shape = shape
        self.colors = colors
        self.skeletonColors = skeletonColors
        self.contentPadding = contentPadding
        self.showHeader = showHeader
        self.lines = lines
        self.footerButtons = footerButtons
        self.mediaHeight = mediaHeight
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let spacing = theme.spacing
        let resolved = theme.style(PantrixCardStyle.self, override: style)
        let outline = shape ?? theme.shape(resolved.shape ?? .large)
        let name = accessibilityLabel ?? theme.strings.loading
        VStack(alignment: .leading, spacing: 0) {
            if let mediaHeight {
                PantrixSkeleton(shape: .rectangle, colors: skeletonColors).frame(height: mediaHeight)
            }
            HuggingColumn(spacing: spacing.sm) {
                if showHeader {
                    room(theme.typography.title, lines: 1) {
                        PantrixSkeleton(colors: skeletonColors).frame(height: spacing.lg).shareOfTheWidth(0.5)
                    }
                }
                if lines > 0 {
                    room(theme.typography.body, lines: lines) {
                        PantrixSkeletonText(lines: lines, colors: skeletonColors)
                    }
                }
                if footerButtons > 0 {
                    HStack(spacing: spacing.sm) { ForEach(0..<footerButtons, id: \.self) { _ in button } }
                        .columnAlignment(.trailing)
                }
            }
            .padding(contentPadding ?? EdgeInsets(spacing.lg))
        }
        .cardSurface(
            variant,
            resolved,
            outline,
            CardPaint(colors, variant, hasHairline: resolved.hairline == true, in: around.colors)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityHidden(name.isBlank)
        .checkName("CardSkeleton", name: name)
        .pantrixTestTag(around.tag("CardSkeleton", tagKey))
    }

    /// The bars in the room of the lines they stand for.
    private func room(_ type: PantrixTextStyle, lines: Int, @ViewBuilder _ bars: () -> some View) -> some View {
        // A space on each line, so that each is laid out as a line of text is.
        PantrixText(Array(repeating: " ", count: lines).joined(separator: "\n"), style: type, role: .decorative)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .leading) { bars() }
    }

    private var button: some View {
        let style = around.theme.style(PantrixButtonStyle.self)
        return PantrixSkeleton(shape: around.theme.shape(style.shape ?? .medium), colors: skeletonColors)
            .frame(width: buttonWidth, height: style[.medium].height)
            .frame(minHeight: around.theme.platform.minTouchTarget)
    }
}

/// How wide a button of a card's is, about: a word of a middling length.
private let buttonWidth: CGFloat = 88
