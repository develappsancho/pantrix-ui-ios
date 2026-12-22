import CoreGraphics
import PantrixFoundation

/// `PantrixSpinner`'s geometry.
public struct PantrixSpinnerStyle: PantrixStyleKey {
    /// The spinner's width and height: 18 points unless a brand or a theme sets another.
    public var size: CGFloat?

    /// A style that sets the spinner's `size`, or leaves it.
    public init(size: CGFloat? = nil) { self.size = size }

    public static let name = "spinner"
    public static let preset = PantrixSpinnerStyle(size: 18)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSpinnerStyle? {
        overrides.hasOverrides(for: name) ? PantrixSpinnerStyle(size: overrides.dimension("spinner.size")) : nil
    }

    public func merged(with other: PantrixSpinnerStyle?) -> PantrixSpinnerStyle {
        PantrixSpinnerStyle(size: other?.size ?? size)
    }

    /// Nothing here is air: a spinner is as large at any density.
    public func scaled(by scale: CGFloat) -> PantrixSpinnerStyle { self }
}
