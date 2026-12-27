import PantrixFoundation
import SwiftUI

/// What a caller writes round a field's text.
struct FieldParts {
    var label: String?
    var placeholder: String?
    var supportingText: String?
    var accessibilityLabel: String?
    var isOptional = false
    var isRequired = false
    var prefix: String?
    var suffix: String?
    var showsClearButton = false
    /// The most characters the text may have, where the field shows how many there are.
    var countLimit: Int?
    /// Whether the count says in words how far past its limit the text is.
    var countsInWords = false
    /// What a screen reader is told of an empty field in place of `placeholder`, where that is no words.
    var placeholderSaid: String?
}

/// How a field is typed into.
struct FieldInput {
    enum Kind: Equatable {
        case plain
        /// Drawn as dots, with a button that shows the text or without one.
        case secure(showsReveal: Bool)
    }

    /// The type of a field that sets its text smaller to fit, where it differs from the field's own.
    struct Fit {
        var style: PantrixTextStyle?
        var least: CGFloat?
    }

    /// A picker that what is typed can be chosen from as well.
    struct Picker {
        /// Where the field's box is told to stand, for what opens beside it.
        let place: AnchorPlace
        /// How often it was closed after the keys had opened it: the field takes the focus back each time.
        let returns: Int
        /// Opens it: a press on the box of a field that is only read does, and `⌥↓`.
        let open: (_ byKeys: Bool) -> Void
        /// Is told as the field takes the focus and as it loses it.
        let onFocusChange: (_ isFocused: Bool) -> Void
    }

    var kind = Kind.plain
    var rules = FieldRules()
    var selection: Binding<TextSelection?>?
    var isReadOnly = false
    /// How many lines the field shows, or nil for one that never has more than one.
    var lines: ClosedRange<Int>?
    var fit: Fit?
    /// A limit that an edit may pass: past it the text is wrong.
    var softLimit: Int?
    /// What `⌘↩` does in a field of several lines.
    var onSubmit: (() -> Void)?
    var picker: Picker?

    var isOneLine: Bool { lines == nil }

    /// The lines of a field that may have several, or nil for one line.
    static func lines(isOneLine: Bool, _ least: Int, _ most: Int) -> ClosedRange<Int>? {
        guard !isOneLine else { return nil }
        precondition(
            least >= 1 && least <= most,
            "A field has from 1 line up to its most, and was given \(least) to \(most)"
        )
        return least...most
    }
}

/// The two ways a field is drawn.
indirect enum FieldSkin {
    case outlined(PantrixTextFieldStyle?, PantrixTextFieldColors?)
    case filled(PantrixFilledTextFieldStyle?, PantrixFilledTextFieldColors?)
}

/// What a field is in at a moment.
struct FieldState: Hashable {
    var isEnabled = true
    var isFocused = false
    var isHovered = false
    var isInError = false
}

/// All that a field is drawn with in the state it is in.
struct FieldLook {
    var isFilled = false
    var shape = PantrixShape.rectangle
    var height: CGFloat = 0
    var width: CGFloat = 0
    var sidePadding: CGFloat = 0
    var linePadding: CGFloat = 0
    var iconPadding: CGFloat = 0
    var iconSize: CGFloat = 0
    var labelGap: CGFloat = 0
    /// How wide the label's column is, or nil where the label stands over the box.
    var labelColumn: CGFloat?
    var isCountAtLabel = false
    /// Whether a filled box's label is small over an empty field too.
    var keepsLabelRaised = false

    var typed = PantrixTextStyle()
    var placeholderStyle = PantrixTextStyle()
    var labelStyle = PantrixTextStyle()
    var supportingStyle = PantrixTextStyle()

    var fill = Color.clear
    var edge = Color.clear
    var edgeWidth: CGFloat = 0
    var text = Color.clear
    var placeholder = Color.clear
    /// The label's colour, or nil for what a text is drawn in where the field stands.
    var label: Color?
    var supporting = Color.clear
    var count = Color.clear
    var error = Color.clear
    var icon = Color.clear
    var cursor = Color.clear
    /// What is written on the box's fill, where the fill is none of the theme's grounds.
    var inkOnTheFill: Color?

    /// How wide and tall an icon's slot is.
    var slot: CGFloat { iconSize + iconPadding * 2 }

    /// The room between the text and a slot beside it.
    var besideSlot: CGFloat { max(0, sidePadding - iconPadding) }

    /// What is written in the field and round it, on what it stands on.
    ///
    /// - Parameters:
    ///   - parts: What the caller wrote round the text.
    ///   - state: What the field is in.
    ///   - hasIcons: Whether something stands in a slot.
    func pairs(_ parts: FieldParts, _ state: FieldState, hasIcons: Bool) -> [PantrixContrastPair] {
        guard state.isEnabled else { return [] }
        var pairs = [PantrixContrastPair("text on container", text, on: fill, need: .text)]
        if parts.placeholder != nil || parts.prefix != nil || parts.suffix != nil {
            pairs.append(.init("placeholder on container", placeholder, on: fill, need: .text))
        }
        if hasIcons || parts.showsClearButton { pairs.append(.init("icon on container", icon, on: fill, need: .mark)) }
        if parts.label != nil, let label {
            pairs.append(.init("label on its ground", label, on: isFilled ? fill : .clear, need: .text))
        }
        if parts.supportingText != nil || state.isInError {
            let what = state.isInError ? "error on its ground" : "supportingText on its ground"
            pairs.append(.init(what, supporting, on: .clear, need: .text))
        }
        return pairs
    }
}

extension FieldSkin {
    /// - Parameters:
    ///   - theme: The theme.
    ///   - around: The colours the screen around gives its fields.
    ///   - state: What the field is in.
    ///   - isOneLine: Whether the field has one line.
    func look(
        in theme: PantrixThemeValues,
        around: PantrixTextFieldColors,
        state: FieldState,
        isOneLine: Bool
    ) -> FieldLook {
        switch self {
        case .outlined(let style, let colors):
            Self.outlined(
                theme.style(PantrixTextFieldStyle.self, override: style),
                (colors ?? PantrixTextFieldColors()).merged(over: around),
                theme,
                state,
                isOneLine
            )
        case .filled(let style, let colors):
            Self.filled(
                theme.style(PantrixFilledTextFieldStyle.self, override: style),
                colors ?? PantrixFilledTextFieldColors(),
                theme,
                state,
                isOneLine
            )
        }
    }

    private static func outlined(
        _ style: PantrixTextFieldStyle,
        _ own: PantrixTextFieldColors,
        _ theme: PantrixThemeValues,
        _ state: FieldState,
        _ isOneLine: Bool
    ) -> FieldLook {
        let colors = theme.colors
        let type = theme.typography
        var look = FieldLook()
        look.shape = theme.shape((style.shape ?? .medium).forAField(ofOneLine: isOneLine))
        look.height = style.height ?? 0
        look.width = style.minWidth ?? 0
        look.sidePadding = style.horizontalPadding ?? 0
        look.linePadding = style.verticalPadding ?? 0
        look.iconPadding = style.iconPadding ?? 0
        look.iconSize = theme.iconSize(style.iconSize ?? .large)
        let isBeside = style.labelPlacement == .start
        look.labelColumn = isBeside ? style.labelWidth ?? labelColumnWidth : nil
        look.labelGap = style.labelGap ?? (isBeside ? theme.spacing.lg : theme.spacing.xs)
        look.isCountAtLabel = style.countPlacement == .label
        look.placeholderStyle = type[style.textRole ?? .body]
        look.typed = look.placeholderStyle.merged(with: PantrixTextStyle(weight: style.textWeight))
        look.labelStyle = type[style.labelRole ?? .label].merged(with: PantrixTextStyle(weight: style.labelWeight))
        look.supportingStyle = type[style.supportingRole ?? .footnote]
            .merged(with: PantrixTextStyle(weight: state.isInError ? style.errorWeight : nil))

        let container = own.container ?? colors.surface
        look.error = own.error ?? colors.danger.color
        let ink = own.text ?? colors.textPrimary
        let quiet = own.placeholder ?? colors.textSecondary
        let help = own.supportingText ?? colors.textSecondary
        let icon = own.icon ?? colors.textSecondary
        look.inkOnTheFill = colors.areGrounds(container) ? nil : ink
        look.cursor = state.isInError ? look.error : own.cursor ?? colors.primary.color
        look.edgeWidth = (state.isFocused ? style.focusedBorderWidth : style.borderWidth) ?? 0
        guard state.isEnabled else {
            // A disabled field keeps the theme's soft edge: its fill says that it cannot be used. Its label and its
            // help stand on what the field is put on, and are disabled texts there.
            look.fill = colors.disabledContainer
            look.edge = colors.border
            (look.text, look.placeholder, look.icon) =
                (colors.disabledContent, colors.disabledContent, colors.disabledContent)
            (look.label, look.supporting, look.count) = (colors.textDisabled, colors.textDisabled, colors.textDisabled)
            return look
        }
        look.fill = container
        look.edge =
            state.isInError
            ? look.error
            : state.isFocused
                ? own.focusedBorder ?? colors.primary.color
                : state.isHovered ? own.hoveredBorder ?? colors.borderHover : own.border ?? colors.border
        (look.text, look.placeholder, look.icon) = (ink, quiet, icon)
        look.label = state.isInError ? own.errorLabel ?? look.error : own.label
        (look.supporting, look.count) = (state.isInError ? look.error : help, help)
        return look
    }

    private static func filled(
        _ style: PantrixFilledTextFieldStyle,
        _ own: PantrixFilledTextFieldColors,
        _ theme: PantrixThemeValues,
        _ state: FieldState,
        _ isOneLine: Bool
    ) -> FieldLook {
        let colors = theme.colors
        var look = FieldLook()
        look.isFilled = true
        look.shape = theme.shape((style.shape ?? .large).forAField(ofOneLine: isOneLine))
        look.height = style.height ?? 0
        look.width = style.minWidth ?? 0
        look.sidePadding = style.horizontalPadding ?? 0
        look.linePadding = style.verticalPadding ?? 0
        look.iconPadding = style.iconPadding ?? 0
        look.iconSize = theme.iconSize(style.iconSize ?? .extraLarge)
        look.labelStyle = theme.typography[style.textRole ?? .body]
        look.placeholderStyle = look.labelStyle.merged(with: PantrixTextStyle(weight: style.placeholderWeight))
        look.typed = look.labelStyle.merged(with: PantrixTextStyle(weight: style.textWeight ?? .medium))
        look.keepsLabelRaised = style.keepsLabelRaised == true
        look.supportingStyle = theme.typography.footnote

        let container = own.container ?? colors.neutral.container
        look.error = own.error ?? colors.danger.color
        let ink = own.text ?? colors.textPrimary
        let quiet = own.placeholder ?? colors.textSecondary
        let help = own.supportingText ?? colors.textSecondary
        let icon = own.icon ?? colors.textSecondary
        let label = own.label ?? colors.textSecondary
        look.inkOnTheFill = colors.areGrounds(container) ? nil : ink
        look.cursor = state.isInError ? look.error : own.cursor ?? colors.primary.color
        look.edgeWidth = style.borderWidth ?? 0
        // No fill and no outline are their own colours with nothing of them left, and not a clear black, through which
        // a fade would turn grey.
        let noOutline = (own.outline ?? own.hoveredOutline ?? colors.borderHover).opacity(0)
        guard state.isEnabled else {
            look.fill = container.opacity(0)
            look.edge = noOutline
            (look.text, look.placeholder, look.icon) = (colors.textDisabled, colors.textDisabled, colors.textDisabled)
            (look.label, look.supporting, look.count) = (colors.textDisabled, colors.textDisabled, colors.textDisabled)
            return look
        }
        look.fill = state.isInError || state.isFocused ? own.focusedContainer ?? colors.surface : container
        look.edge =
            state.isInError
            ? look.error
            : state.isFocused
                ? own.focusedOutline ?? colors.primary.color
                : state.isHovered ? own.hoveredOutline ?? colors.borderHover : own.outline ?? noOutline
        (look.text, look.placeholder, look.icon, look.label) = (ink, quiet, icon, label)
        (look.supporting, look.count) = (state.isInError ? look.error : help, help)
        return look
    }

    /// How wide the label's column is where a style has no width for it.
    private static let labelColumnWidth: CGFloat = 160
}

extension PantrixColors {
    /// Whether the theme writes its own inks on a field's fill.
    fileprivate func areGrounds(_ container: Color) -> Bool {
        container.isClear || [surface, background, neutral.container].contains(container)
    }
}

extension PantrixShapeSpec {
    /// The shape of a field with one line or several. A pill's curve would run into the first of several.
    fileprivate func forAField(ofOneLine isOneLine: Bool) -> PantrixShapeSpec {
        !isOneLine && self == .full ? .large : self
    }
}
