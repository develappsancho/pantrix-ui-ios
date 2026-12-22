import CoreGraphics

/// The elevation scale: how far a surface stands out from what is under it.
public struct PantrixElevation: Hashable, Sendable {
    /// Flat on what is under it.
    public var none: CGFloat
    /// 1 point by default.
    public var sm: CGFloat
    /// 2 points by default.
    public var md: CGFloat
    /// 4 points by default.
    public var lg: CGFloat
    /// 8 points by default, the highest step.
    public var xl: CGFloat

    /// Makes a scale of its steps, from `none` through `sm`, `md` and `lg` to `xl`: Pantrix's own but for the ones that
    /// are given.
    public init(none: CGFloat = 0, sm: CGFloat = 1, md: CGFloat = 2, lg: CGFloat = 4, xl: CGFloat = 8) {
        self.none = none
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
    }
}
