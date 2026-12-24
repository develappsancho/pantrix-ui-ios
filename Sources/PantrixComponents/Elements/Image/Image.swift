import PantrixFoundation
import SwiftUI

/// A picture in its own colours, scaled to the room it is given.
///
/// ```swift
/// PantrixImage(Image("cover"), accessibilityLabel: book.title, contentMode: .fill).frame(height: 180)
/// ```
public struct PantrixImage: View {
    private var around = Surroundings()
    private enum Picture {
        case image(Image)
        case vector(PantrixVector)
    }

    private let picture: Picture
    private let accessibilityLabel: String?
    private let tint: Color?
    private let alignment: SwiftUI.Alignment
    private let contentMode: ContentMode
    private let alpha: Double
    private let interpolation: Image.Interpolation
    private let tagKey: String?

    /// - Parameters:
    ///   - image: The picture. A system symbol is drawn in the content colour of where it stands, but for the parts
    ///     that have a colour of their own.
    ///   - accessibilityLabel: What the picture shows, for a screen reader, or nil for one that is decoration, which
    ///     hides it from them.
    ///   - tint: A colour the whole picture is drawn in, or nil for its own colours.
    ///   - alignment: Where the picture stands in its room, or which part of it is seen where it fills it.
    ///   - contentMode: Whether the whole picture is seen, or it fills its room and is cut at its edges: give one that
    ///     fills its room both a width and a height.
    ///   - alpha: How much of what is under it the picture covers.
    ///   - interpolation: How smooth the picture is drawn at another size than its own.
    ///   - tagKey: The picture's automation key: it is `Image_<tagKey>`. Without one it has no tag.
    public init(
        _ image: Image,
        accessibilityLabel: String? = nil,
        tint: Color? = nil,
        alignment: SwiftUI.Alignment = .center,
        contentMode: ContentMode = .fit,
        alpha: Double = 1,
        interpolation: Image.Interpolation = .low,
        tagKey: String? = nil
    ) {
        picture = .image(image)
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.alignment = alignment
        self.contentMode = contentMode
        self.alpha = alpha
        self.interpolation = interpolation
        self.tagKey = tagKey
    }

    /// Makes a picture of a drawing, which is as sharp at any size.
    ///
    /// - Parameters:
    ///   - vector: The drawing.
    ///   - accessibilityLabel: What the picture shows, for a screen reader, or nil for one that is decoration, which
    ///     hides it from them.
    ///   - tint: What the drawing is drawn in: the content colour of where it stands unless given.
    ///   - alignment: Where the picture stands in its room, or which part of it is seen where it fills it.
    ///   - contentMode: Whether the whole picture is seen, or it fills its room and is cut at its edges: give one that
    ///     fills its room both a width and a height.
    ///   - alpha: How much of what is under it the picture covers.
    ///   - tagKey: The picture's automation key: it is `Image_<tagKey>`. Without one it has no tag.
    public init(
        _ vector: PantrixVector,
        accessibilityLabel: String? = nil,
        tint: Color? = nil,
        alignment: SwiftUI.Alignment = .center,
        contentMode: ContentMode = .fit,
        alpha: Double = 1,
        tagKey: String? = nil
    ) {
        picture = .vector(vector)
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.alignment = alignment
        self.contentMode = contentMode
        self.alpha = alpha
        interpolation = .low
        self.tagKey = tagKey
    }

    public var body: some View {
        placed
            .opacity(alpha)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "")
            .accessibilityAddTraits(.isImage)
            .accessibilityHidden(accessibilityLabel == nil)
            .checkName("Image", name: accessibilityLabel)
            .pantrixTestTag(around.tag("Image", tagKey))
    }

    /// What is drawn in one colour: a drawing, and of a system symbol the parts that have no colour of their own.
    private var ink: Color { tint ?? around.contentColor ?? around.colors.textPrimary }

    @ViewBuilder
    private var placed: some View {
        switch contentMode {
        case .fill: Color.clear.overlay(alignment: alignment) { drawn.scaledToFill() }.clipped()
        case .fit where alignment == .center: drawn.scaledToFit()
        case .fit: drawn.scaledToFit().frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
        }
    }

    @ViewBuilder
    private var drawn: some View {
        switch picture {
        case .image(let image):
            image.renderingMode(tint == nil ? .original : .template).interpolation(interpolation).resizable()
                .foregroundStyle(ink)
        case .vector(let vector):
            vector.fill(ink).aspectRatio(1, contentMode: .fit)
        }
    }
}
