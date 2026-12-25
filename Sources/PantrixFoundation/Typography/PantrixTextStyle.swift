import SwiftUI

/// All that a text is set in: its family, weight, size, the height of its lines, the space between its letters and its
/// colour.
///
/// SwiftUI's `Font` has no line height and no spacing, and cannot be asked what it is. What a style leaves out, it
/// takes from the one around it: `PantrixTextStyle(weight: .semibold)` makes the text heavier and keeps its size.
public struct PantrixTextStyle: Hashable, Sendable {
    /// The family the text is set in.
    public var family: PantrixFontFamily?
    /// How heavy the letters are.
    public var weight: Font.Weight?
    /// The size of the letters, in points, before the reader's own type size makes it larger or smaller.
    public var size: CGFloat?
    /// The height of each line, in points, which follows the reader's type size as the letters do.
    public var lineHeight: CGFloat?
    /// The space added between the letters, in points, or taken from it where it is negative.
    public var letterSpacing: CGFloat?
    /// Whether the letters are slanted.
    public var isItalic: Bool?
    /// The colour of the letters.
    public var color: Color?

    /// - Parameters:
    ///   - family: The family the text is set in.
    ///   - weight: How heavy the letters are.
    ///   - size: The size of the letters.
    ///   - lineHeight: The height of each line.
    ///   - letterSpacing: The space added between the letters.
    ///   - isItalic: Whether the letters are slanted.
    ///   - color: The colour of the letters.
    public init(
        family: PantrixFontFamily? = nil,
        weight: Font.Weight? = nil,
        size: CGFloat? = nil,
        lineHeight: CGFloat? = nil,
        letterSpacing: CGFloat? = nil,
        isItalic: Bool? = nil,
        color: Color? = nil
    ) {
        self.family = family
        self.weight = weight
        self.size = size
        self.lineHeight = lineHeight
        self.letterSpacing = letterSpacing
        self.isItalic = isItalic
        self.color = color
    }

    /// This style with everything another one sets taken from that one.
    ///
    /// - Parameter other: The style on top, or nil for none.
    public func merged(with other: PantrixTextStyle?) -> PantrixTextStyle {
        guard let other else { return self }
        return PantrixTextStyle(
            family: other.family ?? family,
            weight: other.weight ?? weight,
            size: other.size ?? size,
            lineHeight: other.lineHeight ?? lineHeight,
            letterSpacing: other.letterSpacing ?? letterSpacing,
            isItalic: other.isItalic ?? isItalic,
            color: other.color ?? color
        )
    }

    /// The style's font at the size a reader has chosen, for a part of an `AttributedString`, which takes a font and no
    /// style: an order number set in the family of `code` in the middle of a sentence.
    ///
    /// The height of the lines and the space between the letters stay those of the text around.
    ///
    /// - Parameter typeSize: How large the reader has set the text of the device, as SwiftUI's `dynamicTypeSize` tells
    ///   it.
    public func font(for typeSize: DynamicTypeSize) -> Font { resolved(for: typeSize).font }

    /// The style's type with nothing left out, at the size a reader has chosen.
    package func resolved(for typeSize: DynamicTypeSize) -> ResolvedTextStyle {
        let scale = typeSize.scale
        let size = (size ?? 17) * scale
        let family = family ?? .system
        let weight = weight ?? .regular
        let isItalic = isItalic ?? false
        let measured = family.uiFont(size: size, weight: weight, isItalic: isItalic)
        let natural = measured.lineHeight
        return ResolvedTextStyle(
            font: family.font(size: size, weight: weight, isItalic: isItalic),
            size: size,
            lineHeight: lineHeight.map { $0 * scale } ?? natural,
            naturalLineHeight: natural,
            letterSpacing: (letterSpacing ?? 0) * scale,
            baseline: measured.ascender - natural / 2
        )
    }

    /// The font UIKit measures the style's text in, at the size a reader has chosen.
    package func uiFont(for typeSize: DynamicTypeSize) -> UIFont {
        (family ?? .system).uiFont(
            size: (size ?? 17) * typeSize.scale,
            weight: weight ?? .regular,
            isItalic: isItalic ?? false
        )
    }
}

/// A text style at a reader's type size, ready to be drawn.
package struct ResolvedTextStyle: Hashable, Sendable {
    package let font: Font
    package let size: CGFloat
    package let lineHeight: CGFloat
    /// The height the font gives a line by itself.
    package let naturalLineHeight: CGFloat
    package let letterSpacing: CGFloat
    /// How far under the middle of a line its letters stand: what sets a mark beside a text on the text's first line.
    package let baseline: CGFloat

    /// What stands between two lines, for them to be as far from each other as the style says. It is under nought where
    /// the style's lines are lower than the font's own, as a large heading's are.
    package var lineSpacing: CGFloat { lineHeight - naturalLineHeight }
}

extension DynamicTypeSize {
    /// How much larger or smaller than usual a text is drawn: the system's own curve for body text, for every size, so
    /// that a scale keeps its proportions.
    package var scale: CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(self))
        return UIFontMetrics(forTextStyle: .body).scaledValue(for: 100, compatibleWith: traits) / 100
    }
}

extension View {
    /// Sets the texts in the view in a style: its font, the height of its lines, the space between its letters, and its
    /// colour where it has one. It follows the reader's type size.
    ///
    /// SwiftUI's own `Text` is set by it too: `Text("Total").pantrixTextStyle(theme.typography.title)`.
    ///
    /// - Parameter style: The style, over the one around it.
    public func pantrixTextStyle(_ style: PantrixTextStyle) -> some View { modifier(TextStyleModifier(style: style)) }
}

private struct TextStyleModifier: ViewModifier {
    let style: PantrixTextStyle
    @Environment(\.pantrixTextStyle) private var around
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        let merged = around.merged(with: style)
        let resolved = merged.resolved(for: typeSize)
        content
            .font(resolved.font)
            .tracking(resolved.letterSpacing)
            .modifier(LineHeight(style: resolved))
            .foregroundStyle(merged.color.map(AnyShapeStyle.init) ?? AnyShapeStyle(.foreground))
            .environment(\.pantrixTextStyle, merged)
    }
}

/// Sets the lines as far from each other as a style says. A text starts at the top of its first line's letters and ends
/// under its last's, as the font has them: one line is as tall whatever the style says of lines.
private struct LineHeight: ViewModifier {
    let style: ResolvedTextStyle

    func body(content: Content) -> some View {
        let space = style.lineSpacing
        if #available(iOS 26, *), space < 0 {
            // SwiftUI puts lines closer together than the font has them only when it is told their height, as a share
            // of the type's size here, so that a text that is set smaller to fit takes its lines along. It takes the
            // room off the first line and the last as well, which get it back.
            content.lineHeight(.multiple(factor: style.lineHeight / style.size)).padding(.vertical, -space / 2)
        } else {
            // Before iOS 26 lines that are to stand closer keep the font's own height.
            content.lineSpacing(max(0, space))
        }
    }
}

extension EnvironmentValues {
    /// The style a text is set in where it is given none, for everything inside whatever sets it.
    ///
    /// The theme starts it at its scale's `label`, the base text. A part of a screen that reads in another role sets
    /// that one: `.environment(\.pantrixTextStyle, theme.typography.body)`.
    @Entry public var pantrixTextStyle = PantrixTextStyle()
}
