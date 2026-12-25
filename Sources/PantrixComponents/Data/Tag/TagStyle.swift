import PantrixFoundation
import SwiftUI

/// One `PantrixTagSize`'s geometry and type.
public struct PantrixTagSizeStyle: PantrixStyle {
    /// The least height of a tag. A larger type makes it taller.
    public var height: CGFloat?
    /// The room between the tag's sides and what it holds.
    public var horizontalPadding: CGFloat?
    /// The room between the icon or the dot and the words.
    public var iconPadding: CGFloat?
    /// How large the icon is.
    public var iconSize: PantrixIconSizeSpec?
    /// How large the dot is.
    public var dotSize: CGFloat?
    /// The step of the type scale the words are set in.
    public var textRole: PantrixTypeRole?
    /// The words' weight: their role's own unless given.
    public var textWeight: Font.Weight?

    /// A style that sets what it is given of `height`, `horizontalPadding`, `iconPadding`, `iconSize`, `dotSize`,
    /// `textRole` and `textWeight`.
    public init(
        height: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        iconPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        dotSize: CGFloat? = nil,
        textRole: PantrixTypeRole? = nil,
        textWeight: Font.Weight? = nil
    ) {
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.iconPadding = iconPadding
        self.iconSize = iconSize
        self.dotSize = dotSize
        self.textRole = textRole
        self.textWeight = textWeight
    }

    /// What a brand sets of one size, by its path.
    static func brand(_ overrides: PantrixComponentTokenOverrides, _ path: String) -> PantrixTagSizeStyle {
        PantrixTagSizeStyle(
            height: overrides.dimension("\(path).height"),
            horizontalPadding: overrides.dimension("\(path).horizontalPadding"),
            iconPadding: overrides.dimension("\(path).iconPadding"),
            iconSize: overrides.iconSize("\(path).iconSize"),
            dotSize: overrides.dimension("\(path).dotSize")
        )
    }

    public func merged(with other: PantrixTagSizeStyle?) -> PantrixTagSizeStyle {
        PantrixTagSizeStyle(
            height: other?.height ?? height,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            iconPadding: other?.iconPadding ?? iconPadding,
            iconSize: other?.iconSize ?? iconSize,
            dotSize: other?.dotSize ?? dotSize,
            textRole: other?.textRole ?? textRole,
            textWeight: other?.textWeight ?? textWeight
        )
    }

    /// The height and the room follow the density. The icon, the dot and the type do not.
    public func scaled(by scale: CGFloat) -> PantrixTagSizeStyle {
        var style = self
        style.height = height.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.iconPadding = iconPadding.scaled(by: scale)
        return style
    }
}

/// `PantrixTag`'s geometry: its corners, its edge, and a height, room, icon, dot and type for each `PantrixTagSize`.
///
/// A tag is lower than a chip, as a chip is pressed and a tag is read, and round at its ends as iOS's own labels are.
public struct PantrixTagStyle: PantrixStyleKey {
    /// The tag's corners.
    public var shape: PantrixShapeSpec?
    /// How thick the edge of an outlined tag is, and one given in `PantrixTagColors`.
    public var borderWidth: CGFloat?
    /// The smallest tag.
    public var extraSmall: PantrixTagSizeStyle
    /// A small tag.
    public var small: PantrixTagSizeStyle
    /// The tag of a row or a cell.
    public var medium: PantrixTagSizeStyle
    /// A large tag.
    public var large: PantrixTagSizeStyle
    /// How the edge is broken into dashes, or nil for a solid one: a tag that marks what is not quite the real thing, a
    /// draft, can be set apart by it.
    public var borderDash: PantrixDividerDash?

    /// A style that sets what it is given of `shape`, `borderWidth`, `extraSmall`, `small`, `medium`, `large` and
    /// `borderDash`.
    public init(
        shape: PantrixShapeSpec? = nil,
        borderWidth: CGFloat? = nil,
        extraSmall: PantrixTagSizeStyle = PantrixTagSizeStyle(),
        small: PantrixTagSizeStyle = PantrixTagSizeStyle(),
        medium: PantrixTagSizeStyle = PantrixTagSizeStyle(),
        large: PantrixTagSizeStyle = PantrixTagSizeStyle(),
        borderDash: PantrixDividerDash? = nil
    ) {
        self.shape = shape
        self.borderWidth = borderWidth
        self.extraSmall = extraSmall
        self.small = small
        self.medium = medium
        self.large = large
        self.borderDash = borderDash
    }

    public static let name = "tag"

    public static let preset = PantrixTagStyle(
        shape: .full,
        borderWidth: 1,
        extraSmall: .init(
            height: 18,
            horizontalPadding: 6,
            iconPadding: 4,
            iconSize: .extraSmall,
            dotSize: 5,
            textRole: .caption
        ),
        small: .init(
            height: 20,
            horizontalPadding: 6,
            iconPadding: 4,
            iconSize: .extraSmall,
            dotSize: 5,
            textRole: .caption
        ),
        medium: .init(
            height: 22,
            horizontalPadding: 8,
            iconPadding: 4,
            iconSize: .small,
            dotSize: 6,
            textRole: .footnote
        ),
        large: .init(height: 28, horizontalPadding: 12, iconPadding: 6, iconSize: .medium, dotSize: 8, textRole: .label)
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTagStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTagStyle(
            shape: overrides.shape("tag.shape"),
            borderWidth: overrides.dimension("tag.borderWidth"),
            extraSmall: .brand(overrides, "tag.size.extraSmall"),
            small: .brand(overrides, "tag.size.small"),
            medium: .brand(overrides, "tag.size.medium"),
            large: .brand(overrides, "tag.size.large")
        )
    }

    public func merged(with other: PantrixTagStyle?) -> PantrixTagStyle {
        PantrixTagStyle(
            shape: other?.shape ?? shape,
            borderWidth: other?.borderWidth ?? borderWidth,
            extraSmall: extraSmall.merged(with: other?.extraSmall),
            small: small.merged(with: other?.small),
            medium: medium.merged(with: other?.medium),
            large: large.merged(with: other?.large),
            borderDash: other?.borderDash ?? borderDash
        )
    }

    /// Each size's height and room follow the density. The edge and the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixTagStyle {
        var style = self
        style.extraSmall = extraSmall.scaled(by: scale)
        style.small = small.scaled(by: scale)
        style.medium = medium.scaled(by: scale)
        style.large = large.scaled(by: scale)
        return style
    }

    subscript(size: PantrixTagSize) -> PantrixTagSizeStyle {
        switch size {
        case .extraSmall: extraSmall
        case .small: small
        case .medium: medium
        case .large: large
        }
    }
}

/// What a `PantrixTag` is painted with, in place of its tone's colours: a colour that is set is used, and one that is
/// left out stays the tone's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the words, the
/// icon and the dot, unless those are given too. A fill no role has does not: what reads on it is the caller's to give.
public struct PantrixTagColors: Hashable, Sendable {
    /// The tag's fill: the role's `container` in a soft tag, its `color` in a solid one, and none in an outlined one.
    public var container: Color?
    /// The words and the icon: the colour that reads on `container`. An outlined tag on a fill that is not the theme's
    /// ground is written in what is written there.
    public var content: Color?
    /// The tag's edge: an outlined tag has one in its `content`, and a tag of another variant where it is given here.
    public var border: Color?
    /// The dot: the role's `color`, and on the role's full colour its `onColor`.
    public var dot: Color?

    /// Colours that set what they are given of `container`, `content`, `border` and `dot`.
    public init(container: Color? = nil, content: Color? = nil, border: Color? = nil, dot: Color? = nil) {
        self.container = container
        self.content = content
        self.border = border
        self.dot = dot
    }
}

/// What a tag is drawn in: the caller's colours, and its tone's where one is not set.
struct TagPaint: Hashable {
    /// The fill, or nil where the tag has none.
    let container: Color?
    let content: Color
    /// The edge, or nil where the tag has none.
    let border: Color?
    let dot: Color

    /// - Parameter around: What is written on the fill the tag stands on, or nil on the theme's own grounds.
    init(
        _ own: PantrixTagColors?,
        _ tone: PantrixTagTone,
        _ variant: PantrixTagVariant,
        around: Color?,
        in theme: PantrixColors
    ) {
        let role = tone.role(in: theme)
        // The role's full colour cannot stand on itself: there the dot is what is written there. An outlined tag stands
        // on what is behind it, and where that is a fill the role's colours may not read on it.
        let (usual, written, mark): (Color?, Color, Color) =
            switch variant {
            case .soft: (role.container, role.onContainer, role.color)
            case .solid: (role.color, role.onColor, role.onColor)
            case .outline: (nil, around ?? role.color, around ?? role.color)
            }
        container = own?.container ?? usual
        content =
            own?.content ?? theme.contentColor(on: own?.container, usual: usual ?? .clear, otherwise: written)
        border = own?.border ?? (variant == .outline ? content : nil)
        // On another fill the role's own colour may not read: the dot takes the colour that fill is paired with.
        let given = own?.container.flatMap { $0 == usual ? nil : theme.contentColor(for: $0) }
        dot = own?.dot ?? given ?? mark
    }
}
