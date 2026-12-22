import CoreGraphics

/// The spacing scale: the gaps and paddings layouts are built from.
public struct PantrixSpacing: Hashable, Sendable {
    /// No space.
    public var none: CGFloat
    /// 4 points by default.
    public var xs: CGFloat
    /// 8 points by default: the gap between a button's icon and its label.
    public var sm: CGFloat
    /// 12 points by default.
    public var md: CGFloat
    /// 16 points by default.
    public var lg: CGFloat
    /// 24 points by default.
    public var xl: CGFloat
    /// 32 points by default, the widest step.
    public var xxl: CGFloat

    /// Makes a scale of its steps, from `none` through `xs`, `sm`, `md`, `lg` and `xl` to `xxl`: Pantrix's own but for
    /// the ones that are given.
    public init(
        none: CGFloat = 0,
        xs: CGFloat = 4,
        sm: CGFloat = 8,
        md: CGFloat = 12,
        lg: CGFloat = 16,
        xl: CGFloat = 24,
        xxl: CGFloat = 32
    ) {
        self.none = none
        self.xs = xs
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
        self.xxl = xxl
    }

    /// The scale with every step but `none` multiplied. The theme applies the density here, so that one switch rescales
    /// the whole interface.
    ///
    /// - Parameter factor: What each step is multiplied by.
    public func scaled(by factor: CGFloat) -> PantrixSpacing {
        PantrixSpacing(
            none: none,
            xs: xs * factor,
            sm: sm * factor,
            md: md * factor,
            lg: lg * factor,
            xl: xl * factor,
            xxl: xxl * factor
        )
    }
}
