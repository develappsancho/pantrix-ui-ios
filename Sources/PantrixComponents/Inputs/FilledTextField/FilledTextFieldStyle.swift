import PantrixFoundation
import SwiftUI

/// The geometry of `PantrixFilledTextField` and of every field that is drawn as it is: a filled box with the label
/// inside.
public struct PantrixFilledTextFieldStyle: PantrixStyleKey {
    /// The box's shape. A fully round one is a pill while the field holds one line, and `.large` with several.
    public var shape: PantrixShapeSpec?
    /// The least the box is tall, with the label's line and the text's in it.
    public var height: CGFloat?
    /// The box's width where its place asks for none.
    public var minWidth: CGFloat?
    /// The room between the box's edge and its text, where no icon is.
    public var horizontalPadding: CGFloat?
    /// The room over the label's line and under the text's last.
    public var verticalPadding: CGFloat?
    /// The room round an icon in its slot.
    public var iconPadding: CGFloat?
    /// The size an icon in a slot should take. A slot does not size what is put in it.
    public var iconSize: PantrixIconSizeSpec?
    /// How thick the outline is: under a pointer, with the focus, with an error, and at rest where the colours have an
    /// `outline`.
    public var borderWidth: CGFloat?
    /// The role the text is typed in, and the placeholder and the label at rest set in: the body's unless given.
    public var textRole: PantrixTypeRole?
    /// The weight of the typed text: medium unless given. The placeholder and the label keep their role's.
    public var textWeight: Font.Weight?
    /// The weight of the placeholder: its role's unless given.
    public var placeholderWeight: Font.Weight?
    /// Whether the label stays small at the box's top while the field is empty, with the placeholder under it, and does
    /// not fill the box at rest.
    public var keepsLabelRaised: Bool?

    /// A style that sets what it is given of `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`,
    /// `iconPadding`, `iconSize`, `borderWidth`, `textRole`, `textWeight`, `placeholderWeight` and `keepsLabelRaised`.
    public init(
        shape: PantrixShapeSpec? = nil,
        height: CGFloat? = nil,
        minWidth: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        iconPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        textRole: PantrixTypeRole? = nil,
        textWeight: Font.Weight? = nil,
        placeholderWeight: Font.Weight? = nil,
        keepsLabelRaised: Bool? = nil
    ) {
        self.shape = shape
        self.height = height
        self.minWidth = minWidth
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.iconPadding = iconPadding
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.textRole = textRole
        self.textWeight = textWeight
        self.placeholderWeight = placeholderWeight
        self.keepsLabelRaised = keepsLabelRaised
    }

    public static let name = "filledTextField"

    public static let preset = PantrixFilledTextFieldStyle(
        shape: .large,
        height: 56,
        minWidth: 280,
        horizontalPadding: 16,
        verticalPadding: 8,
        iconPadding: 12,
        iconSize: .extraLarge,
        borderWidth: 1,
        textRole: .body,
        textWeight: .medium,
        keepsLabelRaised: false
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixFilledTextFieldStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixFilledTextFieldStyle(
            shape: overrides.shape("filledTextField.shape"),
            height: overrides.dimension("filledTextField.height"),
            minWidth: overrides.dimension("filledTextField.minWidth"),
            horizontalPadding: overrides.dimension("filledTextField.horizontalPadding"),
            verticalPadding: overrides.dimension("filledTextField.verticalPadding"),
            iconPadding: overrides.dimension("filledTextField.iconPadding"),
            iconSize: overrides.iconSize("filledTextField.iconSize"),
            borderWidth: overrides.dimension("filledTextField.borderWidth")
        )
    }

    public func merged(with other: PantrixFilledTextFieldStyle?) -> PantrixFilledTextFieldStyle {
        PantrixFilledTextFieldStyle(
            shape: other?.shape ?? shape,
            height: other?.height ?? height,
            minWidth: other?.minWidth ?? minWidth,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            iconPadding: other?.iconPadding ?? iconPadding,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            textRole: other?.textRole ?? textRole,
            textWeight: other?.textWeight ?? textWeight,
            placeholderWeight: other?.placeholderWeight ?? placeholderWeight,
            keepsLabelRaised: other?.keepsLabelRaised ?? keepsLabelRaised
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixFilledTextFieldStyle {
        var style = self
        style.height = height.map { $0 * scale }
        style.minWidth = minWidth.map { $0 * scale }
        style.horizontalPadding = horizontalPadding.map { $0 * scale }
        style.verticalPadding = fieldPadding(verticalPadding, height: height, scale: scale)
        style.iconPadding = iconPadding.map { $0 * scale }
        return style
    }
}

/// What a `PantrixFilledTextField` is painted with, for one that does not take the theme's: a colour that is set is
/// used, and one that is left out stays the theme's role.
///
/// They are the colours of a field that can be used. A disabled one has no fill and is written in the theme's disabled
/// text.
public struct PantrixFilledTextFieldColors: Hashable, Sendable {
    /// The box's fill at rest: the neutral role's `container`.
    public var container: Color?
    /// The fill with the focus and with an error: the theme's `surface`.
    public var focusedContainer: Color?
    /// The outline under a pointer: the theme's `borderHover`.
    public var hoveredOutline: Color?
    /// The outline with the focus: the theme's `primary`.
    public var focusedOutline: Color?
    /// What says that the text is wrong, the outline, the message and the caret: the theme's `danger`.
    public var error: Color?
    /// The typed text: the theme's `textPrimary`.
    public var text: Color?
    /// The label: the theme's `textSecondary`.
    public var label: Color?
    /// The placeholder: the theme's `textSecondary`.
    public var placeholder: Color?
    /// The help under the box, and the count: the theme's `textSecondary`.
    public var supportingText: Color?
    /// An icon in a slot, unless it sets a tint of its own, and the clear button's cross: the theme's `textSecondary`.
    public var icon: Color?
    /// The caret, and with it the handles and the highlight of a selection: the theme's `primary`.
    public var cursor: Color?
    /// The outline at rest: none unless given.
    public var outline: Color?

    /// Colours that set what they are given of `container`, `focusedContainer`, `hoveredOutline`, `focusedOutline`,
    /// `error`, `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` and `outline`.
    public init(
        container: Color? = nil,
        focusedContainer: Color? = nil,
        hoveredOutline: Color? = nil,
        focusedOutline: Color? = nil,
        error: Color? = nil,
        text: Color? = nil,
        label: Color? = nil,
        placeholder: Color? = nil,
        supportingText: Color? = nil,
        icon: Color? = nil,
        cursor: Color? = nil,
        outline: Color? = nil
    ) {
        self.container = container
        self.focusedContainer = focusedContainer
        self.hoveredOutline = hoveredOutline
        self.focusedOutline = focusedOutline
        self.error = error
        self.text = text
        self.label = label
        self.placeholder = placeholder
        self.supportingText = supportingText
        self.icon = icon
        self.cursor = cursor
        self.outline = outline
    }
}
