import PantrixFoundation
import SwiftUI

/// How prominent a button is.
///
/// Four of them are a ladder, each one quieter than the one above it: `solid` is filled in the role's colour, `soft` in
/// the role's pale container, `outline` has no fill and an edge, and `text` has neither. Go down it until the button
/// stops competing with what is around it.
public enum PantrixButtonVariant: CaseIterable, Hashable, Sendable {
    /// The one primary action on a screen.
    case solid
    /// Secondary on a busy surface, where a filled shape would compete.
    case outline
    /// Secondary, still clearly a button: a pale fill in the role's container colour.
    case soft
    /// `soft` with a faint edge, so that the shape still shows where the pale fill alone would fade into what is around
    /// it.
    case subtle
    /// Tertiary, such as a toolbar's action or "Cancel": no surface at all.
    case text
    /// Destructive and irreversible. It is never the only action in a dialog.
    case destructive
}

/// How tall a button is: five heights, eight points apart, from 24 to 56.
public enum PantrixButtonSize: CaseIterable, Hashable, Sendable {
    /// 24 points tall: inside a dense table row, or beside a field.
    case extraSmall
    /// 32 points tall.
    case small
    /// 40 points tall: the one to reach for.
    case medium
    /// 48 points tall.
    case large
    /// 56 points tall: the single action a phone's screen is built around.
    case extraLarge
}

/// What a button is painted with. `PantrixButtonVariant.colors(in:on:)` gives a variant's in the theme's `primary`, and
/// `PantrixColor.buttonColors(_:)` the same prominences in any role.
public struct PantrixButtonColors: Hashable, Sendable {
    /// The fill: clear for an outlined button and one that is a text.
    public var container: Color
    /// The label's and the icon's colour.
    public var content: Color
    /// The edge's colour, or nil for a button without one.
    public var border: Color?

    /// - Parameters:
    ///   - container: The fill.
    ///   - content: The label's and the icon's colour.
    ///   - border: The edge's colour, or nil for a button without one.
    public init(container: Color, content: Color, border: Color? = nil) {
        self.container = container
        self.content = content
        self.border = border
    }

    /// The fill of a button that may not be used: one with no fill has none then either.
    func container(isEnabled: Bool, in theme: PantrixColors) -> Color {
        isEnabled || container.isClear ? container : theme.disabledContainer
    }
}

extension PantrixButtonVariant {
    /// The variant's colours, from the theme's `primary` role, and from `danger` for `destructive`: what a button is
    /// drawn in unless it is given others.
    ///
    /// - Parameters:
    ///   - theme: The theme's colours.
    ///   - written: What is written on the fill the button stands on, or nil on the theme's own grounds. A button with
    ///     no fill of its own, `outline` and `text`, is written as that is.
    public func colors(in theme: PantrixColors, on written: Color? = nil) -> PantrixButtonColors {
        let primary = theme.primary
        return switch self {
        case .solid: PantrixButtonColors(container: primary.color, content: primary.onColor)
        case .outline:
            PantrixButtonColors(
                container: .clear,
                content: written ?? primary.color,
                border: written ?? primary.color
            )
        case .soft: PantrixButtonColors(container: primary.container, content: primary.onContainer)
        case .subtle:
            PantrixButtonColors(
                container: primary.container,
                content: primary.onContainer,
                border: primary.onContainer.opacity(PantrixOpacity.lineOnFill)
            )
        case .text: PantrixButtonColors(container: .clear, content: written ?? primary.color)
        case .destructive: PantrixButtonColors(container: theme.danger.color, content: theme.danger.onColor)
        }
    }
}

extension PantrixColor {
    /// A button's prominences, drawn from this role instead of from `primary`: "Mark as paid" in `success`, "Retry" in
    /// `warning`. A button that deletes something is still a `destructive` one: a variant is what the button is, and
    /// this is only what it is painted with.
    ///
    /// - Parameter variant: The prominence the colours are for.
    public func buttonColors(_ variant: PantrixButtonVariant = .solid) -> PantrixButtonColors {
        switch variant {
        case .solid, .destructive: PantrixButtonColors(container: color, content: onColor)
        case .soft: PantrixButtonColors(container: container, content: onContainer)
        // The edge is what keeps `subtle` from being `soft` under another name.
        case .subtle: PantrixButtonColors(container: container, content: onContainer, border: color)
        case .outline: PantrixButtonColors(container: .clear, content: color, border: color)
        case .text: PantrixButtonColors(container: .clear, content: color)
        }
    }
}

/// One button size's height, horizontal padding, icon size and label's type.
public struct PantrixButtonSizeStyle: PantrixStyle {
    /// The button's height.
    public var height: CGFloat?
    /// The space between the button's sides and its content.
    public var horizontalPadding: CGFloat?
    /// The size of a button's spinner while it loads, and of the icon of an icon button that stands among text buttons
    /// of this style. An icon put in a button's own slot is as large as it is made.
    public var iconSize: PantrixIconSizeSpec?
    /// The step of the type scale the label takes its size and its line from.
    public var labelRole: PantrixTypeRole?
    /// The label's weight: the theme's `label` weight at every size unless given.
    public var labelWeight: Font.Weight?

    /// A style that sets what it is given of `height`, `horizontalPadding`, `iconSize`, `labelRole` and `labelWeight`.
    public init(
        height: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil
    ) {
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.iconSize = iconSize
        self.labelRole = labelRole
        self.labelWeight = labelWeight
    }

    public func merged(with other: PantrixButtonSizeStyle?) -> PantrixButtonSizeStyle {
        PantrixButtonSizeStyle(
            height: other?.height ?? height,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            iconSize: other?.iconSize ?? iconSize,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixButtonSizeStyle {
        var style = self
        style.height = height.map { $0 * scale }
        style.horizontalPadding = horizontalPadding.map { $0 * scale }
        return style
    }
}

/// `PantrixButton`'s geometry: its shape, its answer to a press, and a height, a padding, an icon size and a label's
/// type for each size.
///
/// An icon button has a style of its own, `PantrixIconButtonStyle`. One that stands in a row of text buttons takes this
/// one's sizes, so that it is as tall as they are.
public struct PantrixButtonStyle: PantrixStyleKey {
    /// The button's shape.
    public var shape: PantrixShapeSpec?
    /// How large the button is while it is pressed: 1 for no change, where the cover alone tells of the press.
    public var pressedScale: CGFloat?
    /// The geometry of a button 24 points tall.
    public var extraSmall: PantrixButtonSizeStyle
    /// The geometry of a button 32 points tall.
    public var small: PantrixButtonSizeStyle
    /// The geometry of a button 40 points tall.
    public var medium: PantrixButtonSizeStyle
    /// The geometry of a button 48 points tall.
    public var large: PantrixButtonSizeStyle
    /// The geometry of a button 56 points tall.
    public var extraLarge: PantrixButtonSizeStyle
    /// The shadow under a solid button that can be pressed, in the button's own fill at the opacity of each layer's
    /// colour: none on Pantrix's own. A design whose main buttons glow in their colour gives it.
    public var solidShadow: PantrixShadowSpec?
    /// The shadow under an outlined button that can be pressed, in its layers' own colours: none on Pantrix's own.
    public var outlineShadow: PantrixShadowSpec?
    /// How the edge of a button that has one is broken into dashes, or nil for a solid edge.
    public var borderDash: PantrixDividerDash?

    /// A style that sets what it is given of `shape`, `pressedScale`, `solidShadow`, `outlineShadow` and `borderDash`,
    /// and of the sizes `extraSmall`, `small`, `medium`, `large` and `extraLarge`.
    public init(
        shape: PantrixShapeSpec? = nil,
        pressedScale: CGFloat? = nil,
        extraSmall: PantrixButtonSizeStyle = PantrixButtonSizeStyle(),
        small: PantrixButtonSizeStyle = PantrixButtonSizeStyle(),
        medium: PantrixButtonSizeStyle = PantrixButtonSizeStyle(),
        large: PantrixButtonSizeStyle = PantrixButtonSizeStyle(),
        extraLarge: PantrixButtonSizeStyle = PantrixButtonSizeStyle(),
        solidShadow: PantrixShadowSpec? = nil,
        outlineShadow: PantrixShadowSpec? = nil,
        borderDash: PantrixDividerDash? = nil
    ) {
        self.shape = shape
        self.pressedScale = pressedScale
        self.extraSmall = extraSmall
        self.small = small
        self.medium = medium
        self.large = large
        self.extraLarge = extraLarge
        self.solidShadow = solidShadow
        self.outlineShadow = outlineShadow
        self.borderDash = borderDash
    }

    public static let name = "button"

    public static let preset = PantrixButtonStyle(
        shape: .medium,
        pressedScale: 0.97,
        extraSmall: .init(height: 24, horizontalPadding: 8, iconSize: .medium, labelRole: .caption),
        small: .init(height: 32, horizontalPadding: 12, iconSize: .large, labelRole: .footnote),
        medium: .init(height: 40, horizontalPadding: 16, iconSize: .extraLarge, labelRole: .label),
        large: .init(height: 48, horizontalPadding: 20, iconSize: .fixed(28), labelRole: .body),
        extraLarge: .init(height: 56, horizontalPadding: 24, iconSize: .fixed(32), labelRole: .callout)
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixButtonStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        func size(_ name: String) -> PantrixButtonSizeStyle {
            PantrixButtonSizeStyle(
                height: overrides.dimension("button.size.\(name).height"),
                horizontalPadding: overrides.dimension("button.size.\(name).horizontalPadding"),
                iconSize: overrides.iconSize("button.size.\(name).iconSize")
            )
        }
        return PantrixButtonStyle(
            shape: overrides.shape("button.shape"),
            extraSmall: size("extraSmall"),
            small: size("small"),
            medium: size("medium"),
            large: size("large"),
            extraLarge: size("extraLarge")
        )
    }

    public func merged(with other: PantrixButtonStyle?) -> PantrixButtonStyle {
        PantrixButtonStyle(
            shape: other?.shape ?? shape,
            pressedScale: other?.pressedScale ?? pressedScale,
            extraSmall: extraSmall.merged(with: other?.extraSmall),
            small: small.merged(with: other?.small),
            medium: medium.merged(with: other?.medium),
            large: large.merged(with: other?.large),
            extraLarge: extraLarge.merged(with: other?.extraLarge),
            solidShadow: other?.solidShadow ?? solidShadow,
            outlineShadow: other?.outlineShadow ?? outlineShadow,
            borderDash: other?.borderDash ?? borderDash
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixButtonStyle {
        var style = self
        for size in PantrixButtonSize.allCases { style[size] = self[size].scaled(by: scale) }
        return style
    }

    /// The geometry of a size.
    subscript(size: PantrixButtonSize) -> PantrixButtonSizeStyle {
        get { self[keyPath: Self.place(of: size)] }
        set { self[keyPath: Self.place(of: size)] = newValue }
    }

    private static func place(of size: PantrixButtonSize) -> WritableKeyPath<Self, PantrixButtonSizeStyle> {
        switch size {
        case .extraSmall: \.extraSmall
        case .small: \.small
        case .medium: \.medium
        case .large: \.large
        case .extraLarge: \.extraLarge
        }
    }

    /// The label's type at a size. The text is part of the size: its size and its line come from the step of the scale
    /// that suits the height, and its weight and the room between its letters are a label's at every size.
    func label(at size: PantrixButtonSize, in typography: PantrixTypography) -> PantrixTextStyle {
        var type = typography[self[size].labelRole ?? .label]
        type.weight = self[size].labelWeight ?? typography.label.weight
        type.letterSpacing = typography.label.letterSpacing
        return type
    }
}
