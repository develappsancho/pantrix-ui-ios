import CoreGraphics
import PantrixFoundation

/// One button size's geometry for an icon button.
public struct PantrixIconButtonSizeStyle: PantrixStyle {
    /// The button's width and height, which the density scales.
    public var size: CGFloat?
    /// The icon's size, which the density does not scale.
    public var iconSize: PantrixIconSizeSpec?

    /// A style that sets what it is given of `size` and `iconSize`.
    public init(size: CGFloat? = nil, iconSize: PantrixIconSizeSpec? = nil) {
        self.size = size
        self.iconSize = iconSize
    }

    public func merged(with other: PantrixIconButtonSizeStyle?) -> PantrixIconButtonSizeStyle {
        PantrixIconButtonSizeStyle(size: other?.size ?? size, iconSize: other?.iconSize ?? iconSize)
    }

    public func scaled(by scale: CGFloat) -> PantrixIconButtonSizeStyle {
        PantrixIconButtonSizeStyle(size: size.map { $0 * scale }, iconSize: iconSize)
    }
}

/// `PantrixIconButton`'s geometry: how large the button is at each size, and how large its icon, apart from
/// `PantrixButtonStyle`, which a text button reads.
public struct PantrixIconButtonStyle: PantrixStyleKey {
    /// 24 points wide, its icon the icon size scale's `md`.
    public var extraSmall: PantrixIconButtonSizeStyle
    /// 32 points wide, its icon the scale's `lg`.
    public var small: PantrixIconButtonSizeStyle
    /// 40 points wide, its icon the scale's `xl`.
    public var medium: PantrixIconButtonSizeStyle
    /// 48 points wide, its icon 28, past the scale's largest step.
    public var large: PantrixIconButtonSizeStyle
    /// 56 points wide, its icon 32, past the scale's largest step.
    public var extraLarge: PantrixIconButtonSizeStyle

    /// A style that sets what it is given of the sizes `extraSmall`, `small`, `medium`, `large` and `extraLarge`.
    public init(
        extraSmall: PantrixIconButtonSizeStyle = PantrixIconButtonSizeStyle(),
        small: PantrixIconButtonSizeStyle = PantrixIconButtonSizeStyle(),
        medium: PantrixIconButtonSizeStyle = PantrixIconButtonSizeStyle(),
        large: PantrixIconButtonSizeStyle = PantrixIconButtonSizeStyle(),
        extraLarge: PantrixIconButtonSizeStyle = PantrixIconButtonSizeStyle()
    ) {
        self.extraSmall = extraSmall
        self.small = small
        self.medium = medium
        self.large = large
        self.extraLarge = extraLarge
    }

    public static let name = "iconButton"

    public static let preset = PantrixIconButtonStyle(
        extraSmall: .init(size: 24, iconSize: .medium),
        small: .init(size: 32, iconSize: .large),
        medium: .init(size: 40, iconSize: .extraLarge),
        large: .init(size: 48, iconSize: .fixed(28)),
        extraLarge: .init(size: 56, iconSize: .fixed(32))
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixIconButtonStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        func size(_ name: String) -> PantrixIconButtonSizeStyle {
            PantrixIconButtonSizeStyle(
                size: overrides.dimension("iconButton.size.\(name).size"),
                iconSize: overrides.iconSize("iconButton.size.\(name).iconSize")
            )
        }
        return PantrixIconButtonStyle(
            extraSmall: size("extraSmall"),
            small: size("small"),
            medium: size("medium"),
            large: size("large"),
            extraLarge: size("extraLarge")
        )
    }

    public func merged(with other: PantrixIconButtonStyle?) -> PantrixIconButtonStyle {
        PantrixIconButtonStyle(
            extraSmall: extraSmall.merged(with: other?.extraSmall),
            small: small.merged(with: other?.small),
            medium: medium.merged(with: other?.medium),
            large: large.merged(with: other?.large),
            extraLarge: extraLarge.merged(with: other?.extraLarge)
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixIconButtonStyle {
        PantrixIconButtonStyle(
            extraSmall: extraSmall.scaled(by: scale),
            small: small.scaled(by: scale),
            medium: medium.scaled(by: scale),
            large: large.scaled(by: scale),
            extraLarge: extraLarge.scaled(by: scale)
        )
    }

    /// The geometry of a size.
    subscript(size: PantrixButtonSize) -> PantrixIconButtonSizeStyle {
        switch size {
        case .extraSmall: extraSmall
        case .small: small
        case .medium: medium
        case .large: large
        case .extraLarge: extraLarge
        }
    }
}

extension PantrixButtonStyle {
    /// The sizes of this style for an icon button that stands among its text buttons: as tall as they are.
    var iconButtons: PantrixIconButtonStyle {
        func size(_ size: PantrixButtonSizeStyle) -> PantrixIconButtonSizeStyle {
            PantrixIconButtonSizeStyle(size: size.height, iconSize: size.iconSize)
        }
        return PantrixIconButtonStyle(
            extraSmall: size(extraSmall),
            small: size(small),
            medium: size(medium),
            large: size(large),
            extraLarge: size(extraLarge)
        )
    }
}
