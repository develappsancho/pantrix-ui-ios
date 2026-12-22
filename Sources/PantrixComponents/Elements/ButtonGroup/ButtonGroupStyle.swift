import CoreGraphics
import PantrixFoundation

/// `PantrixButtonGroup`'s geometry.
public struct PantrixButtonGroupStyle: PantrixStyleKey {
    /// The group's shape while its buttons are attached, whose ends its first and its last button have, or each
    /// button's while they stand apart.
    public var shape: PantrixShapeSpec?
    /// How thick the line between two attached buttons is.
    public var dividerWidth: CGFloat?
    /// The room between two buttons that stand apart.
    public var gap: CGFloat?

    /// A style that sets what it is given of `shape`, `dividerWidth` and `gap`.
    public init(shape: PantrixShapeSpec? = nil, dividerWidth: CGFloat? = nil, gap: CGFloat? = nil) {
        self.shape = shape
        self.dividerWidth = dividerWidth
        self.gap = gap
    }

    public static let name = "buttonGroup"
    public static let preset = PantrixButtonGroupStyle(shape: .medium, dividerWidth: 1, gap: 8)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixButtonGroupStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixButtonGroupStyle(
            shape: overrides.shape("buttonGroup.shape"),
            dividerWidth: overrides.dimension("buttonGroup.dividerWidth"),
            gap: overrides.dimension("buttonGroup.gap")
        )
    }

    public func merged(with other: PantrixButtonGroupStyle?) -> PantrixButtonGroupStyle {
        PantrixButtonGroupStyle(
            shape: other?.shape ?? shape,
            dividerWidth: other?.dividerWidth ?? dividerWidth,
            gap: other?.gap ?? gap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixButtonGroupStyle {
        PantrixButtonGroupStyle(shape: shape, dividerWidth: dividerWidth, gap: gap.map { $0 * scale })
    }
}
