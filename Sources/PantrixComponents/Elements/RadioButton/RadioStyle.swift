import PantrixFoundation
import SwiftUI

/// `PantrixRadioButton`'s ring and the dot in it.
public struct PantrixRadioStyle: PantrixStyleKey {
    /// The ring's width and height, its line included.
    public var size: CGFloat?
    /// The width and height of the dot in a selected ring.
    public var dotSize: CGFloat?
    /// How thick the ring's line is.
    public var strokeWidth: CGFloat?

    /// A style that sets what it is given of `size`, `dotSize` and `strokeWidth`.
    public init(size: CGFloat? = nil, dotSize: CGFloat? = nil, strokeWidth: CGFloat? = nil) {
        self.size = size
        self.dotSize = dotSize
        self.strokeWidth = strokeWidth
    }

    public static let name = "radio"
    public static let preset = PantrixRadioStyle(size: 22, dotSize: 12, strokeWidth: 2)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixRadioStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixRadioStyle(
            size: overrides.dimension("radio.size"),
            dotSize: overrides.dimension("radio.dotSize"),
            strokeWidth: overrides.dimension("radio.strokeWidth")
        )
    }

    public func merged(with other: PantrixRadioStyle?) -> PantrixRadioStyle {
        PantrixRadioStyle(
            size: other?.size ?? size,
            dotSize: other?.dotSize ?? dotSize,
            strokeWidth: other?.strokeWidth ?? strokeWidth
        )
    }

    /// Nothing here is air: the ring, its dot and its line stay as they are.
    public func scaled(by scale: CGFloat) -> PantrixRadioStyle { self }
}

/// What a `PantrixRadioButton` and the options of a `PantrixRadioGroup` are painted with, for ones that do not take the
/// theme's: a colour that is set is used, and one that is left out stays the theme's role.
public struct PantrixRadioColors: Hashable, Sendable {
    /// The ring and the dot of the option that is chosen: the theme's `primary`.
    public var selected: Color?
    /// The ring of an option that is not: the theme's `borderStrong`, since an empty ring is nothing but its line.
    public var unselected: Color?

    /// Colours that set what they are given of `selected` and `unselected`.
    public init(selected: Color? = nil, unselected: Color? = nil) {
        self.selected = selected
        self.unselected = unselected
    }
}
