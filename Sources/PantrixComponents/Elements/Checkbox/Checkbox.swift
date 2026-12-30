import PantrixFoundation
import SwiftUI

/// A checkbox: a box that is checked or not, and the label it is the box of.
///
/// The box, the label and the supporting text are one target: a press anywhere on them toggles the box, and a screen
/// reader hears one checkbox, named by its label.
///
/// ```swift
/// PantrixCheckbox(checked: $accepted, label: String(localized: "I accept the terms"), tagKey: "terms")
/// ```
public struct PantrixCheckbox: View {
    private let checked: Binding<Bool>
    private let isLeft: () -> Void
    private let row: (PantrixCheckboxState, @escaping () -> Void) -> CheckboxRow
    private let field: PantrixFormField<Bool>?

    /// - Parameters:
    ///   - checked: Whether the box is checked.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press, no focus and no finger's room, and
    ///     is not drawn as disabled.
    ///   - label: The text beside the box: part of the target, and the checkbox's name for a screen reader.
    ///   - supportingText: Help under the label in a smaller type, or the message while there is an error.
    ///   - error: Whether the value is wrong: the box and the supporting text turn to the danger role.
    ///   - style: This checkbox's own changes to the theme's `PantrixCheckboxStyle`.
    ///   - colors: The checkbox's own colours, in place of the theme's. A disabled box and one in error keep the
    ///     theme's.
    ///   - accessibilityLabel: What a screen reader calls the checkbox in place of its label, for one that has none.
    ///   - controlPosition: Where the box stands beside its label.
    ///   - tagKey: The checkbox's automation key: it is `Checkbox_<tagKey>`. Without one it has no tag.
    public init(
        checked: Binding<Bool>,
        readOnly: Bool = false,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixCheckboxStyle? = nil,
        colors: PantrixCheckboxColors? = nil,
        accessibilityLabel: String? = nil,
        controlPosition: PantrixControlPosition = .start,
        tagKey: String? = nil
    ) {
        self.checked = checked
        isLeft = {}
        field = nil
        row = { state, press in
            CheckboxRow(
                state: state,
                isReadOnly: readOnly,
                label: label,
                supportingText: supportingText,
                error: error,
                style: style,
                colors: colors,
                accessibilityLabel: accessibilityLabel,
                controlPosition: controlPosition,
                tagKey: tagKey,
                press: press
            )
        }
    }

    /// Makes a checkbox that is a form's field: its value, its error and its key are the field's.
    ///
    /// A rule's message shows after the first toggle, or once the form is submitted, and not on a form nobody has
    /// touched. It takes the place of the supporting text.
    ///
    /// - Parameters:
    ///   - field: The form's field.
    ///   - label: The text beside the box: part of the target, and the checkbox's name for a screen reader.
    ///   - supportingText: Help under the label, while the field has no error to show there.
    ///   - style: This checkbox's own changes to the theme's `PantrixCheckboxStyle`.
    ///   - colors: The checkbox's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the checkbox in place of its label, for one that has none.
    ///   - controlPosition: Where the box stands beside its label.
    public init(
        field: PantrixFormField<Bool>,
        label: String? = nil,
        supportingText: String? = nil,
        style: PantrixCheckboxStyle? = nil,
        colors: PantrixCheckboxColors? = nil,
        accessibilityLabel: String? = nil,
        controlPosition: PantrixControlPosition = .start
    ) {
        checked = Binding {
            field.value
        } set: {
            field.value = $0
        }
        isLeft = field.onFocusLost
        self.field = field
        row = { state, press in
            CheckboxRow(
                state: state,
                isReadOnly: false,
                label: label,
                supportingText: field.error ?? supportingText,
                error: field.error != nil,
                style: style,
                colors: colors,
                accessibilityLabel: accessibilityLabel,
                controlPosition: controlPosition,
                tagKey: field.id,
                press: press
            )
        }
    }

    public var body: some View {
        row(checked.wrappedValue ? .on : .off) {
            checked.wrappedValue.toggle()
            isLeft()
        }
        .formField(field)
    }
}

/// What a checkbox with a third state shows.
public enum PantrixCheckboxState: CaseIterable, Hashable, Sendable {
    /// The box is checked.
    case on
    /// The box is empty.
    case off
    /// Some of what the box stands for is chosen and some is not: a dash.
    case indeterminate
}

/// A checkbox with a third state: what a "select all" shows over a list that is partly selected.
///
/// What a press leads to is the caller's to say: `action` only asks. In everything else it is a `PantrixCheckbox`.
public struct PantrixTriStateCheckbox: View {
    private let row: CheckboxRow

    /// - Parameters:
    ///   - state: Checked, not checked, or some of both.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press, no focus and no finger's room, and
    ///     is not drawn as disabled.
    ///   - label: The text beside the box: part of the target, and the checkbox's name for a screen reader.
    ///   - supportingText: Help under the label in a smaller type, or the message while there is an error.
    ///   - error: Whether the value is wrong: the box and the supporting text turn to the danger role.
    ///   - style: This checkbox's own changes to the theme's `PantrixCheckboxStyle`.
    ///   - colors: The checkbox's own colours, in place of the theme's. A disabled box and one in error keep the
    ///     theme's.
    ///   - accessibilityLabel: What a screen reader calls the checkbox in place of its label, for one that has none.
    ///   - controlPosition: Where the box stands beside its label.
    ///   - tagKey: The checkbox's automation key: it is `Checkbox_<tagKey>`. Without one it has no tag.
    ///   - action: What a press does.
    public init(
        state: PantrixCheckboxState,
        readOnly: Bool = false,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixCheckboxStyle? = nil,
        colors: PantrixCheckboxColors? = nil,
        accessibilityLabel: String? = nil,
        controlPosition: PantrixControlPosition = .start,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        row = CheckboxRow(
            state: state,
            isReadOnly: readOnly,
            label: label,
            supportingText: supportingText,
            error: error,
            style: style,
            colors: colors,
            accessibilityLabel: accessibilityLabel,
            controlPosition: controlPosition,
            tagKey: tagKey,
            press: action
        )
    }

    public var body: some View { row }
}

private struct CheckboxRow: View {
    private var around = Surroundings()
    private let state: PantrixCheckboxState
    private let isReadOnly: Bool
    private let label: String?
    private let supportingText: String?
    private let error: Bool
    private let style: PantrixCheckboxStyle?
    private let colors: PantrixCheckboxColors?
    private let accessibilityLabel: String?
    private let controlPosition: PantrixControlPosition
    private let tagKey: String?
    private let press: () -> Void

    init(
        state: PantrixCheckboxState,
        isReadOnly: Bool,
        label: String?,
        supportingText: String?,
        error: Bool,
        style: PantrixCheckboxStyle?,
        colors: PantrixCheckboxColors?,
        accessibilityLabel: String?,
        controlPosition: PantrixControlPosition,
        tagKey: String?,
        press: @escaping () -> Void
    ) {
        self.state = state
        self.isReadOnly = isReadOnly
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.style = style
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.controlPosition = controlPosition
        self.tagKey = tagKey
        self.press = press
    }

    var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixCheckboxStyle.self, override: style)
        let tag = around.tag("Checkbox", tagKey)
        let paint = CheckboxPaint(colors, in: theme.colors, isEnabled: around.isEnabled, isInError: error)
        SelectionRow(
            component: "Checkbox",
            words: SelectionWords(
                label: label,
                supportingText: supportingText,
                isInError: error,
                labelStyle: resolved.label(in: theme.typography),
                supportingStyle: resolved.supporting(in: theme.typography),
                controlPosition: controlPosition,
                accessibilityLabel: accessibilityLabel
            ),
            value: value,
            tag: tag,
            press: isReadOnly
                ? nil
                : {
                    theme.haptics.perform(state == .on ? .toggleOff : .toggleOn)
                    around.track("Checkbox", "toggle", tag: tag, props: ["state": eventWord(state)])
                    press()
                }
        ) { press in
            CheckboxBox(state: state, paint: paint, style: resolved, isFocused: press.isFocused)
        }
        .accessibilityAddTraits(isReadOnly ? [] : .isToggle)
        .checkContrast("Checkbox") { [isEnabled = around.isEnabled] in
            guard isEnabled else { return [] }
            return [
                .init("edge on its ground", paint.edge, on: .clear, need: .mark),
                .init("checked on its ground", paint.fill, on: .clear, need: .mark),
                .init("checkmark on checked", paint.mark, on: paint.fill, need: .mark)
            ]
        }
    }

    private var value: String {
        let strings = around.theme.strings
        return switch state {
        case .on: strings.on
        case .off: strings.off
        case .indeterminate: strings.indeterminate
        }
    }
}

/// What a checkbox's box is painted with in the state it is in.
struct CheckboxPaint: Hashable {
    let fill: Color
    let edge: Color
    let mark: Color
    /// Whether the box is filled whether it is checked or not, as a disabled one is.
    let isAlwaysFilled: Bool

    init(_ own: PantrixCheckboxColors?, in theme: PantrixColors, isEnabled: Bool, isInError: Bool) {
        if !isEnabled {
            (fill, edge, mark) = (theme.disabledContainer, theme.disabledContent, theme.disabledContent)
        } else if isInError {
            (fill, edge, mark) = (theme.danger.color, theme.danger.color, theme.danger.onColor)
        } else {
            fill = own?.checked ?? theme.primary.color
            edge = own?.border ?? theme.borderStrong
            mark =
                own?.checkmark
                ?? theme.contentColor(on: own?.checked, usual: theme.primary.color, otherwise: theme.primary.onColor)
        }
        isAlwaysFilled = !isEnabled
    }
}

/// A checkbox's box, for a checkbox and for a row of a list that shows one.
struct CheckboxBox: View {
    private var around = Surroundings()
    private let state: PantrixCheckboxState
    private let paint: CheckboxPaint
    private let style: PantrixCheckboxStyle
    private let isFocused: Bool

    init(state: PantrixCheckboxState, paint: CheckboxPaint, style: PantrixCheckboxStyle, isFocused: Bool) {
        self.state = state
        self.paint = paint
        self.style = style
        self.isFocused = isFocused
    }

    var body: some View {
        let theme = around.theme
        let shape = theme.shape(style.shape ?? .small)
        let stroke = style.strokeWidth ?? 0
        let pen = StrokeStyle(lineWidth: style.checkStrokeWidth ?? stroke, lineCap: .round)
        let isFilled = state != .off
        shape.fill(paint.fill)
            .opacity(isFilled || paint.isAlwaysFilled ? 1 : 0)
            .edge(isFilled && !paint.isAlwaysFilled ? paint.fill : paint.edge, width: stroke, in: shape)
            .overlay { Tick(drawn: state == .on ? 1 : 0).stroke(paint.mark, style: pen) }
            .overlay { Dash(drawn: state == .indeterminate ? 1 : 0).stroke(paint.mark, style: pen) }
            .frame(width: style.size, height: style.size)
            .focusRing(isFocused, shape: shape, color: around.ring, width: theme.platform.focusRingWidth)
            .animation(theme.motion.animation(theme.motion.fast), value: state)
    }
}

/// A tick, drawn from its short end on.
private struct Tick: Shape {
    var drawn: CGFloat

    var animatableData: CGFloat {
        get { drawn }
        set { drawn = newValue }
    }

    /// A tick is the same in every language.
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        guard drawn > 0 else { return Path() }
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
        }
        var path = Path()
        path.move(to: point(0.22, 0.52))
        path.addLine(to: point(0.42, 0.72))
        path.addLine(to: point(0.78, 0.32))
        return drawn < 1 ? path.trimmedPath(from: 0, to: drawn) : path
    }
}

/// A dash, drawn from its middle out.
private struct Dash: Shape {
    var drawn: CGFloat

    var animatableData: CGFloat {
        get { drawn }
        set { drawn = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard drawn > 0 else { return Path() }
        let half = rect.width / 4 * drawn
        var path = Path()
        path.move(to: CGPoint(x: rect.midX - half, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX + half, y: rect.midY))
        return path
    }
}
