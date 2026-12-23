import PantrixFoundation
import SwiftUI

/// Where the count of a field with a limit stands.
public enum PantrixFieldCountPlacement: CaseIterable, Hashable, Sendable {
    /// Under the box, at its end.
    case below
    /// At the label's end, over the box. A field with no label keeps it under the box.
    case label
}

/// Where a field's label stands.
public enum PantrixFieldLabelPlacement: CaseIterable, Hashable, Sendable {
    /// Over the box.
    case above
    /// In a column at the box's start, as a wide form lines its names up.
    case start
}

/// The geometry and the type of `PantrixTextField` and of every field that is drawn as it is.
///
/// The height is the box's alone. It is the least it is tall: a field of several lines, or a larger type, makes it
/// taller and never cuts the text.
public struct PantrixTextFieldStyle: PantrixStyleKey {
    /// The box's shape. A fully round one is a pill while the field holds one line: a field of several takes `.large`,
    /// since a pill's curve runs into the first line of its text.
    public var shape: PantrixShapeSpec?
    /// The least the box is tall.
    public var height: CGFloat?
    /// The box's width where its place asks for none.
    public var minWidth: CGFloat?
    /// The room between the box's edge and its text, where no icon is.
    public var horizontalPadding: CGFloat?
    /// The room over the first line of the text and under the last.
    public var verticalPadding: CGFloat?
    /// The room round an icon in its slot.
    public var iconPadding: CGFloat?
    /// The size an icon in a slot should take. A slot does not size what is put in it.
    public var iconSize: PantrixIconSizeSpec?
    /// How thick the box's edge is.
    public var borderWidth: CGFloat?
    /// How thick the edge is while the field has the focus.
    public var focusedBorderWidth: CGFloat?
    /// The role the text is typed in, and the placeholder set in: the body's unless given.
    public var textRole: PantrixTypeRole?
    /// The role the label is set in: the label's unless given.
    public var labelRole: PantrixTypeRole?
    /// The label's weight: its role's own unless given.
    public var labelWeight: Font.Weight?
    /// The room between the label and the box.
    public var labelGap: CGFloat?
    /// The role the help under the box and an error's message are set in: the footnote's unless given.
    public var supportingRole: PantrixTypeRole?
    /// The weight of an error's message: its role's own unless given.
    public var errorWeight: Font.Weight?
    /// The weight of the typed text: its role's own unless given. The placeholder keeps its role's.
    public var textWeight: Font.Weight?
    /// Where the count of a field with a limit stands: under the box unless given.
    public var countPlacement: PantrixFieldCountPlacement?
    /// Where the label stands: over the box unless given.
    public var labelPlacement: PantrixFieldLabelPlacement?
    /// How wide the label's column is where it stands at the box's start: 160 points unless given.
    public var labelWidth: CGFloat?

    /// A style that sets what it is given of `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`,
    /// `iconPadding`, `iconSize`, `borderWidth`, `focusedBorderWidth`, `textRole`, `labelRole`, `labelWeight`,
    /// `labelGap`, `supportingRole`, `errorWeight`, `textWeight`, `countPlacement`, `labelPlacement` and `labelWidth`.
    public init(
        shape: PantrixShapeSpec? = nil,
        height: CGFloat? = nil,
        minWidth: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        iconPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        focusedBorderWidth: CGFloat? = nil,
        textRole: PantrixTypeRole? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil,
        labelGap: CGFloat? = nil,
        supportingRole: PantrixTypeRole? = nil,
        errorWeight: Font.Weight? = nil,
        textWeight: Font.Weight? = nil,
        countPlacement: PantrixFieldCountPlacement? = nil,
        labelPlacement: PantrixFieldLabelPlacement? = nil,
        labelWidth: CGFloat? = nil
    ) {
        self.shape = shape
        self.height = height
        self.minWidth = minWidth
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.iconPadding = iconPadding
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.focusedBorderWidth = focusedBorderWidth
        self.textRole = textRole
        self.labelRole = labelRole
        self.labelWeight = labelWeight
        self.labelGap = labelGap
        self.supportingRole = supportingRole
        self.errorWeight = errorWeight
        self.textWeight = textWeight
        self.countPlacement = countPlacement
        self.labelPlacement = labelPlacement
        self.labelWidth = labelWidth
    }

    public static let name = "textField"

    public static let preset = PantrixTextFieldStyle(
        shape: .medium,
        height: 44,
        minWidth: 280,
        horizontalPadding: 12,
        verticalPadding: 10,
        iconPadding: 8,
        iconSize: .large,
        borderWidth: 1,
        focusedBorderWidth: 2,
        textRole: .body
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTextFieldStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTextFieldStyle(
            shape: overrides.shape("textField.shape"),
            height: overrides.dimension("textField.height"),
            minWidth: overrides.dimension("textField.minWidth"),
            horizontalPadding: overrides.dimension("textField.horizontalPadding"),
            verticalPadding: overrides.dimension("textField.verticalPadding"),
            iconPadding: overrides.dimension("textField.iconPadding"),
            iconSize: overrides.iconSize("textField.iconSize"),
            borderWidth: overrides.dimension("textField.borderWidth"),
            focusedBorderWidth: overrides.dimension("textField.focusedBorderWidth"),
            labelGap: overrides.dimension("textField.labelGap"),
            labelWidth: overrides.dimension("textField.labelWidth")
        )
    }

    public func merged(with other: PantrixTextFieldStyle?) -> PantrixTextFieldStyle {
        PantrixTextFieldStyle(
            shape: other?.shape ?? shape,
            height: other?.height ?? height,
            minWidth: other?.minWidth ?? minWidth,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            iconPadding: other?.iconPadding ?? iconPadding,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            focusedBorderWidth: other?.focusedBorderWidth ?? focusedBorderWidth,
            textRole: other?.textRole ?? textRole,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight,
            labelGap: other?.labelGap ?? labelGap,
            supportingRole: other?.supportingRole ?? supportingRole,
            errorWeight: other?.errorWeight ?? errorWeight,
            textWeight: other?.textWeight ?? textWeight,
            countPlacement: other?.countPlacement ?? countPlacement,
            labelPlacement: other?.labelPlacement ?? labelPlacement,
            labelWidth: other?.labelWidth ?? labelWidth
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixTextFieldStyle {
        var style = self
        style.height = height.map { $0 * scale }
        style.minWidth = minWidth.map { $0 * scale }
        style.horizontalPadding = horizontalPadding.map { $0 * scale }
        style.verticalPadding = fieldPadding(verticalPadding, height: height, scale: scale)
        style.iconPadding = iconPadding.map { $0 * scale }
        style.labelGap = labelGap.map { $0 * scale }
        style.labelWidth = labelWidth.map { $0 * scale }
        return style
    }
}

/// The room over and under a field's text at a density. It gives up, or takes, half of what the height loses or gains:
/// a line of text is not air, and what the two leave of the height for it stays what it was.
func fieldPadding(_ padding: CGFloat?, height: CGFloat?, scale: CGFloat) -> CGFloat? {
    guard let padding, let height else { return padding.map { $0 * scale } }
    return max(0, padding + (height * scale - height) / 2)
}

/// What a `PantrixTextField` is painted with, for one that does not take the theme's: a colour that is set is used, and
/// one that is left out is the one of `pantrixTextFieldColors(_:)` around, or the theme's role.
///
/// They are the colours of a field that can be used. A disabled one is drawn in the theme's disabled roles whatever is
/// given.
public struct PantrixTextFieldColors: Hashable, Sendable {
    /// The box's fill: the theme's `surface`.
    public var container: Color?
    /// The box's edge at rest: the theme's `border`.
    public var border: Color?
    /// The edge under a pointer: the theme's `borderHover`.
    public var hoveredBorder: Color?
    /// The edge while the field has the focus: the theme's `primary`.
    public var focusedBorder: Color?
    /// What says that the text is wrong, the edge, the label, the message and the caret: the theme's `danger`.
    public var error: Color?
    /// The typed text: the theme's `textPrimary`.
    public var text: Color?
    /// The label: what a text is drawn in where the field stands.
    public var label: Color?
    /// The placeholder, the prefix and the suffix: the theme's `textSecondary`.
    public var placeholder: Color?
    /// The help under the box, and the count: the theme's `textSecondary`.
    public var supportingText: Color?
    /// An icon in a slot, unless it sets a tint of its own, and the clear button's cross: the theme's `textSecondary`.
    public var icon: Color?
    /// The caret, and with it the handles and the highlight of a selection: the theme's `primary`.
    public var cursor: Color?
    /// The label of a field whose text is wrong: `error` unless given.
    public var errorLabel: Color?

    /// Colours that set what they are given of `container`, `border`, `hoveredBorder`, `focusedBorder`, `error`,
    /// `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` and `errorLabel`.
    public init(
        container: Color? = nil,
        border: Color? = nil,
        hoveredBorder: Color? = nil,
        focusedBorder: Color? = nil,
        error: Color? = nil,
        text: Color? = nil,
        label: Color? = nil,
        placeholder: Color? = nil,
        supportingText: Color? = nil,
        icon: Color? = nil,
        cursor: Color? = nil,
        errorLabel: Color? = nil
    ) {
        self.container = container
        self.border = border
        self.hoveredBorder = hoveredBorder
        self.focusedBorder = focusedBorder
        self.error = error
        self.text = text
        self.label = label
        self.placeholder = placeholder
        self.supportingText = supportingText
        self.icon = icon
        self.cursor = cursor
        self.errorLabel = errorLabel
    }

    func merged(over around: PantrixTextFieldColors) -> PantrixTextFieldColors {
        PantrixTextFieldColors(
            container: container ?? around.container,
            border: border ?? around.border,
            hoveredBorder: hoveredBorder ?? around.hoveredBorder,
            focusedBorder: focusedBorder ?? around.focusedBorder,
            error: error ?? around.error,
            text: text ?? around.text,
            label: label ?? around.label,
            placeholder: placeholder ?? around.placeholder,
            supportingText: supportingText ?? around.supportingText,
            icon: icon ?? around.icon,
            cursor: cursor ?? around.cursor,
            errorLabel: errorLabel ?? around.errorLabel
        )
    }
}

extension EnvironmentValues {
    /// What the fields inside are painted with where they are given no colours of their own.
    @Entry var textFieldColors = PantrixTextFieldColors()
}

extension View {
    /// Gives the fields inside colours, over the ones around: a brand whose placeholders or error labels are drawn
    /// otherwise than the theme's roles gives them once, round its screens.
    ///
    /// - Parameter colors: The colours. A field's own stand before them.
    public func pantrixTextFieldColors(_ colors: PantrixTextFieldColors) -> some View {
        transformEnvironment(\.textFieldColors) { $0 = colors.merged(over: $0) }
    }
}
