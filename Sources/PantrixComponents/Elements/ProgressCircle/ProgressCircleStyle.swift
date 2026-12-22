import CoreGraphics
import PantrixFoundation

/// `PantrixProgressCircle`'s geometry.
public struct PantrixProgressCircleStyle: PantrixStyleKey {
    /// The circle's width and height, its ring included: 56 points unless a brand or a theme sets another.
    public var size: CGFloat?
    /// How thick the ring is.
    public var strokeWidth: CGFloat?

    /// A style that sets what it is given of `size` and `strokeWidth`.
    public init(size: CGFloat? = nil, strokeWidth: CGFloat? = nil) {
        self.size = size
        self.strokeWidth = strokeWidth
    }

    public static let name = "progressCircle"
    public static let preset = PantrixProgressCircleStyle(size: 56, strokeWidth: 6)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixProgressCircleStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixProgressCircleStyle(
            size: overrides.dimension("progressCircle.size"),
            strokeWidth: overrides.dimension("progressCircle.strokeWidth")
        )
    }

    public func merged(with other: PantrixProgressCircleStyle?) -> PantrixProgressCircleStyle {
        PantrixProgressCircleStyle(size: other?.size ?? size, strokeWidth: other?.strokeWidth ?? strokeWidth)
    }

    /// Nothing here is air: the ring is a mark, and as large at any density.
    public func scaled(by scale: CGFloat) -> PantrixProgressCircleStyle { self }
}
