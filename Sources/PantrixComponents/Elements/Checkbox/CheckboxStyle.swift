import PantrixFoundation
import SwiftUI

/// `PantrixCheckbox`'s box, its size, its corners, its edge and its tick, and the type of the words beside it.
public struct PantrixCheckboxStyle: PantrixStyleKey {
    /// The box's width and height, its edge included.
    public var size: CGFloat?
    /// The box's corners: a step of the brand's shape scale, so that a brand with square corners has square boxes.
    public var shape: PantrixShapeSpec?
    /// How thick the box's edge is, and the tick's and the dash's line unless `checkStrokeWidth` is given.
    public var strokeWidth: CGFloat?
    /// How thick the tick's and the dash's line is.
    public var checkStrokeWidth: CGFloat?
    /// The role of the type scale the label is set in: `label` unless given.
    public var labelRole: PantrixTypeRole?
    /// The label's weight: its role's own unless given.
    public var labelWeight: Font.Weight?
    /// The role the help under the label and an error's message are set in: `footnote` unless given.
    public var supportingRole: PantrixTypeRole?

    /// A style that sets what it is given of `size`, `shape`, `strokeWidth`, `checkStrokeWidth`, `labelRole`,
    /// `labelWeight` and `supportingRole`.
    public init(
        size: CGFloat? = nil,
        shape: PantrixShapeSpec? = nil,
        strokeWidth: CGFloat? = nil,
        checkStrokeWidth: CGFloat? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil,
        supportingRole: PantrixTypeRole? = nil
    ) {
        self.size = size
        self.shape = shape
        self.strokeWidth = strokeWidth
        self.checkStrokeWidth = checkStrokeWidth
        self.labelRole = labelRole
        self.labelWeight = labelWeight
        self.supportingRole = supportingRole
    }

    public static let name = "checkbox"
    public static let preset = PantrixCheckboxStyle(size: 22, shape: .small, strokeWidth: 2)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCheckboxStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCheckboxStyle(
            size: overrides.dimension("checkbox.size"),
            shape: overrides.shape("checkbox.shape"),
            strokeWidth: overrides.dimension("checkbox.strokeWidth")
        )
    }

    public func merged(with other: PantrixCheckboxStyle?) -> PantrixCheckboxStyle {
        PantrixCheckboxStyle(
            size: other?.size ?? size,
            shape: other?.shape ?? shape,
            strokeWidth: other?.strokeWidth ?? strokeWidth,
            checkStrokeWidth: other?.checkStrokeWidth ?? checkStrokeWidth,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight,
            supportingRole: other?.supportingRole ?? supportingRole
        )
    }

    /// Nothing here is air: the box, its corners, its edge and its tick stay, and the type scales by itself.
    public func scaled(by scale: CGFloat) -> PantrixCheckboxStyle { self }

    func label(in typography: PantrixTypography) -> PantrixTextStyle {
        typography[labelRole ?? .label].merged(with: PantrixTextStyle(weight: labelWeight))
    }

    func supporting(in typography: PantrixTypography) -> PantrixTextStyle { typography[supportingRole ?? .footnote] }
}

/// What a `PantrixCheckbox` is painted with, for one that does not take the theme's: a colour that is set is used, and
/// one that is left out stays the theme's role.
public struct PantrixCheckboxColors: Hashable, Sendable {
    /// The box's fill when it is checked or indeterminate: the theme's `primary`.
    public var checked: Color?
    /// The tick and the dash on the fill: the colour that reads on `checked`.
    public var checkmark: Color?
    /// The box's edge when it is not checked: the theme's `borderStrong`, since an empty box is nothing but its edge.
    public var border: Color?

    /// Colours that set what they are given of `checked`, `checkmark` and `border`.
    public init(checked: Color? = nil, checkmark: Color? = nil, border: Color? = nil) {
        self.checked = checked
        self.checkmark = checkmark
        self.border = border
    }
}
