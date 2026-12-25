import PantrixFoundation
import SwiftUI

/// `PantrixCard`'s geometry: its corners, and the shadow of its elevated variant. None of it follows the density: a
/// corner and a shadow are not air.
public struct PantrixCardStyle: PantrixStyleKey {
    /// The card's corners.
    public var shape: PantrixShapeSpec?
    /// The shadow under an elevated card: none, as iOS sets a card apart by its fill.
    public var elevation: CGFloat?
    /// A shadow drawn as a web page draws one, under an elevated card and under an outlined one, in place of
    /// `elevation`.
    public var shadow: PantrixShadowSpec?
    /// Whether an elevated card has the hairline an outlined one has.
    public var hairline: Bool?

    /// A style that sets what it is given of `shape`, `elevation`, `shadow` and `hairline`.
    public init(
        shape: PantrixShapeSpec? = nil,
        elevation: CGFloat? = nil,
        shadow: PantrixShadowSpec? = nil,
        hairline: Bool? = nil
    ) {
        self.shape = shape
        self.elevation = elevation
        self.shadow = shadow
        self.hairline = hairline
    }

    public static let name = "card"

    public static let preset = PantrixCardStyle(shape: .large, elevation: 0)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCardStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCardStyle(
            shape: overrides.shape("card.shape"),
            elevation: overrides.dimension("card.elevation"),
            hairline: overrides.flag("card.hairline")
        )
    }

    public func merged(with other: PantrixCardStyle?) -> PantrixCardStyle {
        PantrixCardStyle(
            shape: other?.shape ?? shape,
            elevation: other?.elevation ?? elevation,
            shadow: other?.shadow ?? shadow,
            hairline: other?.hairline ?? hairline
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixCardStyle { self }
}

/// What a `PantrixCard` is painted with, for one that does not take its variant's colours: a colour that is set is
/// used, and one that is left out stays the variant's.
public struct PantrixCardColors: Hashable, Sendable {
    /// The card's fill: the theme's `surface`, or the neutral role's `container` in a filled card.
    public var container: Color?
    /// What the card holds is drawn in, where it sets no colour of its own: what reads on `container` unless given.
    public var content: Color?
    /// The hairline round the card: the theme's `divider` on an outlined card, or on a fill that is no ground of the
    /// theme's a share of what is written there. The other variants have none unless one is given.
    public var border: Color?

    /// Colours that set what they are given of `container`, `content` and `border`.
    public init(container: Color? = nil, content: Color? = nil, border: Color? = nil) {
        self.container = container
        self.content = content
        self.border = border
    }
}

/// What a card is painted with, every colour of it.
struct CardPaint: Hashable {
    let container: Color
    /// What the card holds is drawn in, or nil on the theme's surface, where each thing has a colour of its own.
    let content: Color?
    let border: Color?

    init(_ own: PantrixCardColors?, _ variant: PantrixCardVariant, hasHairline: Bool, in theme: PantrixColors) {
        let usual = variant == .filled ? theme.neutral.container : theme.surface
        container = own?.container ?? usual
        if let content = own?.content {
            self.content = content
        } else if let given = own?.container, given != usual {
            // On a fill no role has, a text's own colour, in which the card's edge is drawn as well.
            content =
                theme.contentColor(for: given)
                ?? (variant == .filled && !theme.isGround(given) ? theme.neutral.onContainer : theme.textPrimary)
        } else {
            content = variant == .filled ? theme.neutral.onContainer : nil
        }
        if let border = own?.border {
            self.border = border
        } else if variant == .outlined || (variant == .elevated && hasHairline) {
            border =
                own?.container.map(theme.isGround) ?? true
                ? theme.divider : (content ?? theme.textPrimary).asLineOnAFill
        } else {
            border = nil
        }
    }
}
