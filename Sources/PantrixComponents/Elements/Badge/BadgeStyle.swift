import PantrixFoundation
import SwiftUI

/// `PantrixBadge`'s geometry.
public struct PantrixBadgeStyle: PantrixStyleKey {
    /// The width and height of a badge without a number.
    public var dotSize: CGFloat?
    /// The least a badge with a number is tall.
    public var height: CGFloat?
    /// The least it is wide.
    public var minWidth: CGFloat?
    /// The room on each side of a number of two digits or more. One digit sits in a circle.
    public var horizontalPadding: CGFloat?

    /// A style that sets what it is given of `dotSize`, `height`, `minWidth` and `horizontalPadding`.
    public init(
        dotSize: CGFloat? = nil,
        height: CGFloat? = nil,
        minWidth: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil
    ) {
        self.dotSize = dotSize
        self.height = height
        self.minWidth = minWidth
        self.horizontalPadding = horizontalPadding
    }

    public static let name = "badge"
    public static let preset = PantrixBadgeStyle(dotSize: 8, height: 18, minWidth: 18, horizontalPadding: 5)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixBadgeStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixBadgeStyle(
            dotSize: overrides.dimension("badge.dotSize"),
            height: overrides.dimension("badge.height"),
            minWidth: overrides.dimension("badge.minWidth"),
            horizontalPadding: overrides.dimension("badge.horizontalPadding")
        )
    }

    public func merged(with other: PantrixBadgeStyle?) -> PantrixBadgeStyle {
        PantrixBadgeStyle(
            dotSize: other?.dotSize ?? dotSize,
            height: other?.height ?? height,
            minWidth: other?.minWidth ?? minWidth,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding
        )
    }

    /// The room round a number is air. A dot is a mark, and as large at any density.
    public func scaled(by scale: CGFloat) -> PantrixBadgeStyle {
        PantrixBadgeStyle(
            dotSize: dotSize,
            height: height.map { $0 * scale },
            minWidth: minWidth.map { $0 * scale },
            horizontalPadding: horizontalPadding.map { $0 * scale }
        )
    }
}

/// What a `PantrixBadge` is painted with, for one that does not take its tone's: a colour that is set is used, and one
/// that is left out stays the tone's.
public struct PantrixBadgeColors: Hashable, Sendable {
    /// The fill: the tone's `color`.
    public var container: Color?
    /// The number's colour: the tone's `onColor`, or the colour that reads on a `container` that is given.
    public var content: Color?

    /// Colours that set what they are given of `container` and `content`.
    public init(container: Color? = nil, content: Color? = nil) {
        self.container = container
        self.content = content
    }
}
