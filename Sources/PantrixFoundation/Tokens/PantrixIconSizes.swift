import CoreGraphics

/// The icon size scale: the sizes icons are drawn at, the ones a screen draws itself and the components' own.
///
/// The density does not scale it: an icon is part of what a control says, as its label's type is, and somebody who
/// asked for a tighter layout has not asked for smaller icons.
public struct PantrixIconSizes: Hashable, Sendable {
    /// 12 points by default: an icon beside a caption, in a tag or a badge.
    public var xs: CGFloat
    /// 14 points by default: an icon beside small text, in a small control.
    public var sm: CGFloat
    /// 16 points by default: an icon beside body text, in a field, a menu or a list.
    public var md: CGFloat
    /// 20 points by default: an icon in a control of the system's size, a tab or a navigation item.
    public var lg: CGFloat
    /// 24 points by default, the largest step: an icon that stands on its own, in a large control.
    public var xl: CGFloat

    /// Makes a scale of its steps, from `xs` through `sm`, `md` and `lg` to `xl`: Pantrix's own but for the ones that
    /// are given.
    public init(xs: CGFloat = 12, sm: CGFloat = 14, md: CGFloat = 16, lg: CGFloat = 20, xl: CGFloat = 24) {
        self.xs = xs
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
    }
}

/// A step of the theme's icon size scale.
///
/// A component's style names the step rather than a size, so one style serves every theme: an app that draws its icons
/// larger gives the theme a larger scale, and every component's icons follow it.
public enum PantrixIconSizeRole: CaseIterable, Hashable, Sendable {
    /// The scale's smallest step, `xs`.
    case extraSmall
    /// The scale's `sm`.
    case small
    /// The scale's `md`.
    case medium
    /// The scale's `lg`.
    case large
    /// The scale's largest step, `xl`.
    case extraLarge

    /// The step's size on a scale.
    ///
    /// - Parameter sizes: The scale the step is read from.
    package func resolve(on sizes: PantrixIconSizes) -> CGFloat {
        switch self {
        case .extraSmall: sizes.xs
        case .small: sizes.sm
        case .medium: sizes.md
        case .large: sizes.lg
        case .extraLarge: sizes.xl
        }
    }
}

/// The size a component's style asks for an icon at: a step of the theme's icon size scale, `.medium`, or a size of its
/// own, `.fixed(40)`.
public enum PantrixIconSizeSpec: Hashable, Sendable {
    /// A step of the theme's scale.
    case role(PantrixIconSizeRole)
    /// A size that is the same in every theme.
    case fixed(CGFloat)

    /// The scale's smallest step.
    public static let extraSmall = PantrixIconSizeSpec.role(.extraSmall)
    /// The scale's second step.
    public static let small = PantrixIconSizeSpec.role(.small)
    /// The scale's middle step.
    public static let medium = PantrixIconSizeSpec.role(.medium)
    /// The scale's fourth step.
    public static let large = PantrixIconSizeSpec.role(.large)
    /// The scale's largest step.
    public static let extraLarge = PantrixIconSizeSpec.role(.extraLarge)

    /// The size itself.
    ///
    /// - Parameter sizes: The scale a step is read from.
    public func resolve(on sizes: PantrixIconSizes) -> CGFloat {
        switch self {
        case .role(let role): role.resolve(on: sizes)
        case .fixed(let size): size
        }
    }
}
