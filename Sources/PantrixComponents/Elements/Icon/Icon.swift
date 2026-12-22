import PantrixFoundation
import SwiftUI

/// An icon in one colour: the one it is given, or else the content colour of where it sits, such as a button's label
/// colour, or else the theme's `onSurface`.
///
/// ```swift
/// PantrixIcon(.warning, accessibilityLabel: String(localized: "Needs attention"), tint: theme.colors.warning.color)
/// ```
public struct PantrixIcon: View {
    private enum Picture {
        case vector(PantrixVector)
        case image(Image)
    }

    private var around = Surroundings()
    private let picture: Picture
    private let accessibilityLabel: String?
    private let size: CGFloat?
    private let tint: Color?
    private let tagKey: String?

    /// - Parameters:
    ///   - icon: The icon's picture, such as `.check`.
    ///   - accessibilityLabel: What a screen reader calls the icon, or nil where a label beside it already says what it
    ///     means, which hides it from them.
    ///   - size: The icon's width and height: the theme's `PantrixIconStyle` unless given.
    ///   - tint: The icon's colour, or nil for the content colour of where it sits.
    ///   - tagKey: The icon's automation key: the icon is `Icon_<tagKey>`. Without one it has no tag.
    public init(
        _ icon: PantrixVector,
        accessibilityLabel: String? = nil,
        size: CGFloat? = nil,
        tint: Color? = nil,
        tagKey: String? = nil
    ) {
        picture = .vector(icon)
        self.accessibilityLabel = accessibilityLabel
        self.size = size
        self.tint = tint
        self.tagKey = tagKey
    }

    /// Makes an icon of an app's own picture or a symbol of Apple's, `Image(systemName: "bolt")`. It is tinted whole,
    /// so a shape of one colour on a clear ground. A picture in its own colours is a `PantrixImage`.
    ///
    /// - Parameters:
    ///   - image: The icon's picture.
    ///   - accessibilityLabel: What a screen reader calls the icon, or nil where a label beside it already says what it
    ///     means, which hides it from them.
    ///   - size: The icon's width and height, whatever the picture's own: the theme's `PantrixIconStyle` unless given.
    ///   - tint: The icon's colour, or nil for the content colour of where it sits.
    ///   - tagKey: The icon's automation key: the icon is `Icon_<tagKey>`. Without one it has no tag.
    public init(
        _ image: Image,
        accessibilityLabel: String? = nil,
        size: CGFloat? = nil,
        tint: Color? = nil,
        tagKey: String? = nil
    ) {
        picture = .image(image)
        self.accessibilityLabel = accessibilityLabel
        self.size = size
        self.tint = tint
        self.tagKey = tagKey
    }

    public var body: some View {
        let side = size ?? around.theme.iconSize(around.theme.style(PantrixIconStyle.self).size ?? .extraLarge)
        let color = tint ?? around.contentColor ?? around.colors.onSurface
        drawn(in: color)
            .frame(width: side, height: side)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "")
            .accessibilityAddTraits(.isImage)
            .accessibilityHidden(accessibilityLabel == nil)
            .checkName("Icon", name: accessibilityLabel)
            .pantrixTestTag(around.tag("Icon", tagKey))
    }

    @ViewBuilder
    private func drawn(in color: Color) -> some View {
        switch picture {
        case .vector(let icon): icon.fill(color)
        case .image(let image): image.renderingMode(.template).resizable().scaledToFit().foregroundStyle(color)
        }
    }
}
