import SwiftUI

/// One shadow under a surface, as a web page's `box-shadow` draws one: the surface's shape moved, grown, blurred and
/// filled.
///
/// It falls the same way wherever the surface stands, and in either direction a language is written in, as light does.
public struct PantrixShadowLayer: Hashable, Sendable {
    /// The shadow's colour, its opacity the shadow's strength.
    public var color: Color
    /// How far the shadow falls to the right, or to the left where it is negative.
    public var offsetX: CGFloat
    /// How far the shadow falls down, or up where it is negative.
    public var offsetY: CGFloat
    /// How far the shadow's edge fades out.
    public var blur: CGFloat
    /// How much the shape grows before it is blurred, or shrinks where it is negative.
    public var spread: CGFloat

    /// - Parameters:
    ///   - color: The shadow's colour.
    ///   - offsetX: How far it falls to the right.
    ///   - offsetY: How far it falls down.
    ///   - blur: How far its edge fades out.
    ///   - spread: How much the shape grows before it is blurred.
    public init(color: Color, offsetX: CGFloat = 0, offsetY: CGFloat = 0, blur: CGFloat = 0, spread: CGFloat = 0) {
        self.color = color
        self.offsetX = offsetX
        self.offsetY = offsetY
        self.blur = blur
        self.spread = spread
    }
}

/// A shadow of one layer or more, the first drawn on top.
///
/// A soft wide layer and a tight one close under the surface make it stand off the page as a single shadow cannot.
public struct PantrixShadow: Hashable, Sendable {
    /// The layers, the topmost first. None is no shadow.
    public var layers: [PantrixShadowLayer]

    /// - Parameter layers: The layers, the topmost first.
    public init(layers: [PantrixShadowLayer]) { self.layers = layers }

    /// - Parameter layers: The layers, the topmost first.
    public init(_ layers: PantrixShadowLayer...) { self.layers = layers }

    /// No shadow.
    public static let none = PantrixShadow(layers: [])

    /// The shadow under a surface that stands a number of points off what is under it: a wide one that falls down, and
    /// a tight one all round.
    ///
    /// - Parameter elevation: How far it stands off.
    package static func elevation(_ elevation: CGFloat) -> PantrixShadow {
        guard elevation > 0 else { return .none }
        return PantrixShadow(
            PantrixShadowLayer(color: .black.opacity(0.2), offsetY: elevation / 2, blur: elevation * 2),
            PantrixShadowLayer(color: .black.opacity(0.06), blur: elevation)
        )
    }
}

/// The shadow scale: how far a surface lifts off what is under it.
///
/// A component's style asks for a step of it by a `PantrixShadowRole`, and a brand whose design writes its shadows
/// gives the theme its own.
public struct PantrixShadows: Hashable, Sendable {
    /// A hairline lift: a field or a control on a page.
    public var xs: PantrixShadow
    /// A card on a page.
    public var sm: PantrixShadow
    /// A card that is pressed or dragged, a panel over the page.
    public var md: PantrixShadow
    /// A menu, a popover or a sheet over the page.
    public var lg: PantrixShadow
    /// The largest step: a dialog over everything.
    public var xl: PantrixShadow

    /// Makes a scale of its steps, from `xs` through `sm`, `md` and `lg` to `xl`: Pantrix's own but for the ones that
    /// are given.
    public init(
        xs: PantrixShadow = PantrixShadow(.init(color: .black.opacity(0.05), offsetY: 1, blur: 2)),
        sm: PantrixShadow = PantrixShadow(
            .init(color: .black.opacity(0.10), offsetY: 1, blur: 3),
            .init(color: .black.opacity(0.06), offsetY: 1, blur: 2)
        ),
        md: PantrixShadow = PantrixShadow(
            .init(color: .black.opacity(0.10), offsetY: 4, blur: 6, spread: -1),
            .init(color: .black.opacity(0.06), offsetY: 2, blur: 4, spread: -1)
        ),
        lg: PantrixShadow = PantrixShadow(
            .init(color: .black.opacity(0.10), offsetY: 10, blur: 15, spread: -3),
            .init(color: .black.opacity(0.05), offsetY: 4, blur: 6, spread: -2)
        ),
        xl: PantrixShadow = PantrixShadow(
            .init(color: .black.opacity(0.10), offsetY: 20, blur: 25, spread: -5),
            .init(color: .black.opacity(0.04), offsetY: 8, blur: 10, spread: -6)
        )
    ) {
        self.xs = xs
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
    }
}

/// A step of the theme's shadow scale.
public enum PantrixShadowRole: CaseIterable, Hashable, Sendable {
    /// No shadow, on any scale.
    case none
    /// The scale's `xs`.
    case extraSmall
    /// The scale's `sm`.
    case small
    /// The scale's `md`.
    case medium
    /// The scale's `lg`.
    case large
    /// The scale's largest step, `xl`.
    case extraLarge

    /// The step's shadow on a scale.
    ///
    /// - Parameter shadows: The scale the step is read from.
    package func resolve(on shadows: PantrixShadows) -> PantrixShadow {
        switch self {
        case .none: .none
        case .extraSmall: shadows.xs
        case .small: shadows.sm
        case .medium: shadows.md
        case .large: shadows.lg
        case .extraLarge: shadows.xl
        }
    }
}

/// The shadow a component's style asks for: a step of the theme's shadow scale, `.role(.small)`, or a shadow of its
/// own.
///
/// A style that gives one draws it in place of the elevation it would otherwise take.
public enum PantrixShadowSpec: Hashable, Sendable {
    /// A step of the theme's scale.
    case role(PantrixShadowRole)
    /// A shadow that is the same in every theme.
    case fixed(PantrixShadow)

    /// The shadow itself.
    ///
    /// - Parameter shadows: The scale a step is read from.
    public func resolve(on shadows: PantrixShadows) -> PantrixShadow {
        switch self {
        case .role(let role): role.resolve(on: shadows)
        case .fixed(let shadow): shadow
        }
    }
}

extension View {
    /// Draws a shadow under the view, each layer as a page's `box-shadow` draws it and the first on top.
    ///
    /// It does not clip and takes no room: a shadow that falls past the view falls on what is around it.
    ///
    /// - Parameters:
    ///   - shadow: The shadow, such as `theme.shadows.sm`.
    ///   - shape: The shape the shadow takes, the surface's own.
    public func pantrixShadow(_ shadow: PantrixShadow, in shape: PantrixShape) -> some View {
        background {
            ShadowLayers(shadow: shadow, shape: shape).allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

private struct ShadowLayers: View {
    let shadow: PantrixShadow
    let shape: PantrixShape
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        // SwiftUI moves a view the other way in a language written from the right. Light does not.
        let side: CGFloat = direction == .rightToLeft ? -1 : 1
        ZStack {
            ForEach(Array(shadow.layers.enumerated().reversed()), id: \.offset) { _, layer in
                shape.inset(by: -layer.spread)
                    .fill(layer.color)
                    // A page's blur is twice the deviation its edge is blurred by, and SwiftUI's radius is that
                    // deviation.
                    .blur(radius: layer.blur / 2)
                    .offset(x: layer.offsetX * side, y: layer.offsetY)
            }
        }
    }
}
