import PantrixFoundation
import SwiftUI

/// `PantrixAvatar`'s geometry.
public struct PantrixAvatarStyle: PantrixStyleKey {
    /// The avatar's width and height: 40 points unless a brand or a theme sets another.
    public var size: CGFloat?
    /// The avatar's shape: a circle unless a brand or a theme sets another.
    public var shape: PantrixShapeSpec?
    /// How large the initials are set, as a share of the avatar's size.
    public var initialsScale: CGFloat?
    /// How large the icon is, as a share of the avatar's size.
    public var iconScale: CGFloat?
    /// How thick the edge of an avatar that has one is.
    public var borderWidth: CGFloat?
    /// The initials' weight: the theme's `label` weight unless given.
    public var initialsWeight: Font.Weight?

    /// A style that sets what it is given of `size`, `shape`, `initialsScale`, `iconScale`, `borderWidth` and
    /// `initialsWeight`.
    public init(
        size: CGFloat? = nil,
        shape: PantrixShapeSpec? = nil,
        initialsScale: CGFloat? = nil,
        iconScale: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        initialsWeight: Font.Weight? = nil
    ) {
        self.size = size
        self.shape = shape
        self.initialsScale = initialsScale
        self.iconScale = iconScale
        self.borderWidth = borderWidth
        self.initialsWeight = initialsWeight
    }

    public static let name = "avatar"

    public static let preset = PantrixAvatarStyle(
        size: 40,
        shape: .full,
        initialsScale: 0.4,
        iconScale: 0.6,
        borderWidth: 1
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixAvatarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixAvatarStyle(
            size: overrides.dimension("avatar.size"),
            shape: overrides.shape("avatar.shape"),
            borderWidth: overrides.dimension("avatar.borderWidth")
        )
    }

    public func merged(with other: PantrixAvatarStyle?) -> PantrixAvatarStyle {
        PantrixAvatarStyle(
            size: other?.size ?? size,
            shape: other?.shape ?? shape,
            initialsScale: other?.initialsScale ?? initialsScale,
            iconScale: other?.iconScale ?? iconScale,
            borderWidth: other?.borderWidth ?? borderWidth,
            initialsWeight: other?.initialsWeight ?? initialsWeight
        )
    }

    /// Nothing here is air: a face is as large at any density.
    public func scaled(by scale: CGFloat) -> PantrixAvatarStyle { self }
}

/// What a `PantrixAvatar` is painted with, for one that does not take its tone's: a colour that is set is used, and one
/// that is left out stays the tone's.
public struct PantrixAvatarColors: Hashable, Sendable {
    /// The fill behind the initials and the icon: the tone's `color`.
    public var container: Color?
    /// The initials' and the icon's colour: the tone's `onColor`, or the colour that reads on a `container` that is
    /// given.
    public var content: Color?
    /// The edge, drawn over a picture too: none unless given.
    public var border: Color?

    /// Colours that set what they are given of `container`, `content` and `border`.
    public init(container: Color? = nil, content: Color? = nil, border: Color? = nil) {
        self.container = container
        self.content = content
        self.border = border
    }
}
