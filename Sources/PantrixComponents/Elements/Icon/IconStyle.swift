import CoreGraphics
import PantrixFoundation

/// `PantrixIcon`'s geometry.
public struct PantrixIconStyle: PantrixStyleKey {
    /// The icon's width and height: the icon size scale's `xl`, 24 points on Pantrix's own, unless a brand or a theme
    /// sets another.
    public var size: PantrixIconSizeSpec?

    /// A style that sets the icon's `size`, or leaves it.
    public init(size: PantrixIconSizeSpec? = nil) { self.size = size }

    public static let name = "icon"
    public static let preset = PantrixIconStyle(size: .extraLarge)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixIconStyle? {
        overrides.hasOverrides(for: name) ? PantrixIconStyle(size: overrides.iconSize("icon.size")) : nil
    }

    public func merged(with other: PantrixIconStyle?) -> PantrixIconStyle {
        PantrixIconStyle(size: other?.size ?? size)
    }

    /// Nothing here is air: an icon is as large at any density.
    public func scaled(by scale: CGFloat) -> PantrixIconStyle { self }
}
