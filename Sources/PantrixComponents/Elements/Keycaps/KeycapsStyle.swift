import PantrixFoundation
import SwiftUI

/// The room one keycap has round its key.
public struct PantrixKeycapSizeStyle: PantrixStyle {
    /// The least a cap is wide: a comma's is no narrower than a letter's.
    public var minWidth: CGFloat?
    /// The room on each side of the key.
    public var horizontalPadding: CGFloat?
    /// The room over and under the key.
    public var verticalPadding: CGFloat?

    /// A style that sets what it is given of `minWidth`, `horizontalPadding` and `verticalPadding`.
    public init(minWidth: CGFloat? = nil, horizontalPadding: CGFloat? = nil, verticalPadding: CGFloat? = nil) {
        self.minWidth = minWidth
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
    }

    public func merged(with other: PantrixKeycapSizeStyle?) -> PantrixKeycapSizeStyle {
        PantrixKeycapSizeStyle(
            minWidth: other?.minWidth ?? minWidth,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixKeycapSizeStyle {
        PantrixKeycapSizeStyle(
            minWidth: minWidth.map { $0 * scale },
            horizontalPadding: horizontalPadding.map { $0 * scale },
            verticalPadding: verticalPadding.map { $0 * scale }
        )
    }
}

/// `PantrixKeycaps`' geometry.
public struct PantrixKeycapsStyle: PantrixStyleKey {
    /// A cap's corners.
    public var shape: PantrixShapeSpec?
    /// How thick a cap's edge is.
    public var borderWidth: CGFloat?
    /// The room between two caps.
    public var gap: CGFloat?
    /// The room in a small cap.
    public var small: PantrixKeycapSizeStyle
    /// The room in a medium one.
    public var medium: PantrixKeycapSizeStyle

    /// A style that sets what it is given of `shape`, `borderWidth` and `gap`, and of the sizes `small` and `medium`.
    public init(
        shape: PantrixShapeSpec? = nil,
        borderWidth: CGFloat? = nil,
        gap: CGFloat? = nil,
        small: PantrixKeycapSizeStyle = PantrixKeycapSizeStyle(),
        medium: PantrixKeycapSizeStyle = PantrixKeycapSizeStyle()
    ) {
        self.shape = shape
        self.borderWidth = borderWidth
        self.gap = gap
        self.small = small
        self.medium = medium
    }

    public static let name = "keycaps"

    public static let preset = PantrixKeycapsStyle(
        shape: .small,
        borderWidth: 1,
        gap: 4,
        small: .init(minWidth: 18, horizontalPadding: 5, verticalPadding: 1),
        medium: .init(minWidth: 22, horizontalPadding: 6, verticalPadding: 2)
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixKeycapsStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        func size(_ name: String) -> PantrixKeycapSizeStyle {
            PantrixKeycapSizeStyle(
                minWidth: overrides.dimension("keycaps.size.\(name).minWidth"),
                horizontalPadding: overrides.dimension("keycaps.size.\(name).horizontalPadding"),
                verticalPadding: overrides.dimension("keycaps.size.\(name).verticalPadding")
            )
        }
        return PantrixKeycapsStyle(
            shape: overrides.shape("keycaps.shape"),
            borderWidth: overrides.dimension("keycaps.borderWidth"),
            gap: overrides.dimension("keycaps.gap"),
            small: size("small"),
            medium: size("medium")
        )
    }

    public func merged(with other: PantrixKeycapsStyle?) -> PantrixKeycapsStyle {
        PantrixKeycapsStyle(
            shape: other?.shape ?? shape,
            borderWidth: other?.borderWidth ?? borderWidth,
            gap: other?.gap ?? gap,
            small: small.merged(with: other?.small),
            medium: medium.merged(with: other?.medium)
        )
    }

    /// The edge stays a hairline: it is a key's outline, which a denser screen does not need thinner.
    public func scaled(by scale: CGFloat) -> PantrixKeycapsStyle {
        PantrixKeycapsStyle(
            shape: shape,
            borderWidth: borderWidth,
            gap: gap.map { $0 * scale },
            small: small.scaled(by: scale),
            medium: medium.scaled(by: scale)
        )
    }
}

/// What `PantrixKeycaps` are painted with, where they do not take the theme's: a colour that is set is used, and one
/// that is left out stays the theme's role.
public struct PantrixKeycapsColors: Hashable, Sendable {
    /// A cap's fill: the theme's `background`.
    public var container: Color?
    /// A cap's edge: the theme's `border`.
    public var border: Color?
    /// The key's colour: the theme's `textSecondary`.
    public var content: Color?

    /// Colours that set what they are given of `container`, `border` and `content`.
    public init(container: Color? = nil, border: Color? = nil, content: Color? = nil) {
        self.container = container
        self.border = border
        self.content = content
    }
}
