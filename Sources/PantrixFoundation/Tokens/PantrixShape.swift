import SwiftUI

/// The outline of a surface: square corners, corners of a radius, or fully round ends.
///
/// It is a value that can be compared, which SwiftUI's own shapes behind `any Shape` are not, so that a theme and a
/// style can hold it. It draws as any `Shape` does.
public struct PantrixShape: InsettableShape, Hashable, Sendable {
    private enum Outline: Hashable, Sendable {
        case corners(Radii)
        case capsule
    }

    private struct Radii: Hashable, Sendable {
        var topLeading: CGFloat = 0
        var bottomLeading: CGFloat = 0
        var bottomTrailing: CGFloat = 0
        var topTrailing: CGFloat = 0
    }

    private var outline: Outline
    /// How far the outline stands inside the rectangle it is drawn in, or outside it where it is negative.
    private var insetAmount: CGFloat = 0

    private init(_ outline: Outline) { self.outline = outline }

    /// Square corners.
    public static let rectangle = PantrixShape(.corners(Radii()))

    /// Fully round ends: a circle where the sides are the same.
    public static let capsule = PantrixShape(.capsule)

    /// The same radius at every corner.
    ///
    /// - Parameter radius: The corners' radius. A side too short for two of them has them meet in its middle.
    public static func rounded(_ radius: CGFloat) -> PantrixShape {
        rounded(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius)
    }

    /// A radius for each corner, such as a tab's, which is square where it meets the page.
    ///
    /// - Parameters:
    ///   - topLeading: The radius over the side a line of text starts at.
    ///   - bottomLeading: The radius under it.
    ///   - bottomTrailing: The radius under the side a line ends at.
    ///   - topTrailing: The radius over it.
    public static func rounded(
        topLeading: CGFloat = 0,
        bottomLeading: CGFloat = 0,
        bottomTrailing: CGFloat = 0,
        topTrailing: CGFloat = 0
    ) -> PantrixShape {
        PantrixShape(
            .corners(
                Radii(
                    topLeading: topLeading,
                    bottomLeading: bottomLeading,
                    bottomTrailing: bottomTrailing,
                    topTrailing: topTrailing
                )
            )
        )
    }

    /// The outline in a rectangle. Its corners are arcs of a circle, as they are in the Compose Multiplatform library,
    /// and not iOS's continuous ones.
    ///
    /// - Parameter rect: The rectangle to draw in.
    public func path(in rect: CGRect) -> Path {
        let inner = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard inner.width > 0, inner.height > 0 else { return Path() }
        switch outline {
        case .capsule: return Capsule(style: .circular).path(in: inner)
        case .corners(let radii):
            let half = min(inner.width, inner.height) / 2
            /// A corner without a radius of its own is as round as it can be.
            func moved(_ radius: CGFloat) -> CGFloat {
                radius == .infinity ? half : radius == 0 ? 0 : max(0, radius - insetAmount)
            }
            let own = RectangleCornerRadii(
                topLeading: moved(radii.topLeading),
                bottomLeading: moved(radii.bottomLeading),
                bottomTrailing: moved(radii.bottomTrailing),
                topTrailing: moved(radii.topTrailing)
            )
            return UnevenRoundedRectangle(cornerRadii: own, style: .circular).path(in: inner)
        }
    }

    /// The outline of one part of a control that is made of several side by side: the first keeps the corners the
    /// control starts with, the last the ones it ends with, and where two parts meet they are square.
    ///
    /// - Parameters:
    ///   - isFirst: Whether the part is the control's first.
    ///   - isLast: Whether it is the last.
    ///   - axis: Which way the parts follow one another.
    package func part(isFirst: Bool, isLast: Bool, along axis: Axis) -> PantrixShape {
        var radii =
            switch outline {
            case .capsule:
                Radii(
                    topLeading: .infinity,
                    bottomLeading: .infinity,
                    bottomTrailing: .infinity,
                    topTrailing: .infinity
                )
            case .corners(let own): own
            }
        if !isFirst {
            radii.topLeading = 0
            if axis == .horizontal { radii.bottomLeading = 0 } else { radii.topTrailing = 0 }
        }
        if !isLast {
            radii.bottomTrailing = 0
            if axis == .horizontal { radii.topTrailing = 0 } else { radii.bottomLeading = 0 }
        }
        return PantrixShape(.corners(radii))
    }

    /// The outline of what stands inside this one, a distance from its edge: its corners smaller by as much, so that
    /// the two curve round the same centres.
    ///
    /// - Parameter distance: How far inside it stands.
    package func inner(by distance: CGFloat) -> PantrixShape {
        guard case .corners(var radii) = outline else { return self }
        for corner in [\Radii.topLeading, \.bottomLeading, \.bottomTrailing, \.topTrailing] {
            radii[keyPath: corner] = max(0, radii[keyPath: corner] - distance)
        }
        return PantrixShape(.corners(radii))
    }

    /// Whether the ends are fully round, however large what it is drawn round is.
    package var isCapsule: Bool { outline == .capsule }

    /// The outline moved inwards, its round corners staying even with the ones it had.
    ///
    /// - Parameter amount: How far, or how far outwards where it is negative.
    public func inset(by amount: CGFloat) -> PantrixShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}

/// The brand's corners, from square to fully round.
///
/// A component's style names a step by its `PantrixShapeRole`, so the brand decides how round that step is: `sharp`
/// squares every step off, and `pill` makes every step fully round. The two ends of the scale, `none` and `full`, are
/// the same on every brand.
public struct PantrixShapes: Hashable, Sendable {
    /// The smallest rounding, 2 points by default.
    public var xs: PantrixShape
    /// 4 points by default.
    public var sm: PantrixShape
    /// 8 points by default: a button's shape.
    public var md: PantrixShape
    /// 12 points by default.
    public var lg: PantrixShape
    /// 16 points by default, the largest rounding.
    public var xl: PantrixShape

    /// Makes a scale of its steps, from `xs` through `sm`, `md` and `lg` to `xl`: Pantrix's own but for the ones that
    /// are given.
    public init(
        xs: PantrixShape = .rounded(2),
        sm: PantrixShape = .rounded(4),
        md: PantrixShape = .rounded(8),
        lg: PantrixShape = .rounded(12),
        xl: PantrixShape = .rounded(16)
    ) {
        self.xs = xs
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
    }

    /// Square corners, on every brand.
    public var none: PantrixShape { .rectangle }

    /// Fully round ends, on every brand.
    public var full: PantrixShape { .capsule }

    /// Every step squared off. `full` stays round, as it does on every brand.
    public static let sharp = PantrixShapes(
        xs: .rectangle,
        sm: .rectangle,
        md: .rectangle,
        lg: .rectangle,
        xl: .rectangle
    )

    /// Every step fully round: pill buttons, circular avatars.
    public static let pill = PantrixShapes(xs: .capsule, sm: .capsule, md: .capsule, lg: .capsule, xl: .capsule)
}

/// A step of the brand's shape scale.
///
/// A component's style names the step rather than a shape, so one style serves every brand.
public enum PantrixShapeRole: CaseIterable, Hashable, Sendable {
    /// The brand's smallest rounding, `xs`.
    case extraSmall
    /// The brand's `sm`.
    case small
    /// The brand's `md`.
    case medium
    /// The brand's `lg`.
    case large
    /// The brand's largest rounding, `xl`.
    case extraLarge
    /// Fully round ends, the same on every brand.
    case full

    /// The step's shape on a scale.
    ///
    /// - Parameter shapes: The brand's scale.
    package func resolve(on shapes: PantrixShapes) -> PantrixShape {
        switch self {
        case .extraSmall: shapes.xs
        case .small: shapes.sm
        case .medium: shapes.md
        case .large: shapes.lg
        case .extraLarge: shapes.xl
        case .full: shapes.full
        }
    }
}

/// The shape a component's style asks for: a step of the brand's shape scale, `.medium`, or a shape of its own,
/// `.fixed(.rounded(10))`.
public enum PantrixShapeSpec: Hashable, Sendable {
    /// A step of the brand's scale.
    case role(PantrixShapeRole)
    /// A shape that is the same on every brand.
    case fixed(PantrixShape)

    /// The brand's smallest rounding.
    public static let extraSmall = PantrixShapeSpec.role(.extraSmall)
    /// The brand's second step.
    public static let small = PantrixShapeSpec.role(.small)
    /// The brand's middle step.
    public static let medium = PantrixShapeSpec.role(.medium)
    /// The brand's fourth step.
    public static let large = PantrixShapeSpec.role(.large)
    /// The brand's largest rounding.
    public static let extraLarge = PantrixShapeSpec.role(.extraLarge)
    /// Fully round ends.
    public static let full = PantrixShapeSpec.role(.full)

    /// The shape itself.
    ///
    /// - Parameter shapes: The brand's scale, which a step is read from.
    public func resolve(on shapes: PantrixShapes) -> PantrixShape {
        switch self {
        case .role(let role): role.resolve(on: shapes)
        case .fixed(let shape): shape
        }
    }
}
