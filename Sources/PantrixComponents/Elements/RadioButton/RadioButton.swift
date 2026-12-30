import PantrixFoundation
import SwiftUI

/// A radio button: a ring that is selected or not, and the label it is the ring of. One of several, of which one is
/// chosen.
///
/// It is almost always used through `PantrixRadioGroup`, which lays the options out, moves the selection with the arrow
/// keys and binds it to a form's field. By itself it is for options in a layout a group cannot make.
public struct PantrixRadioButton: View {
    private var around = Surroundings()
    private let selected: Bool
    private let isReadOnly: Bool
    private let label: String?
    private let supportingText: String?
    private let error: Bool
    private let style: PantrixRadioStyle?
    private let colors: PantrixRadioColors?
    private let accessibilityLabel: String?
    private let controlPosition: PantrixControlPosition
    private let labelStyle: PantrixTextStyle?
    private let supportingTextStyle: PantrixTextStyle?
    private let tagKey: String?
    private let action: () -> Void

    /// - Parameters:
    ///   - selected: Whether this is the option that is chosen.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press, no focus and no finger's room, and
    ///     is not drawn as disabled.
    ///   - label: The text beside the ring: part of the target, and the radio button's name for a screen reader.
    ///   - supportingText: Help under the label in a smaller type, or the message while there is an error.
    ///   - error: Whether the choice is wrong or missing: the ring and the supporting text turn to the danger role.
    ///   - style: This radio button's own changes to the theme's `PantrixRadioStyle`.
    ///   - colors: The radio button's own colours, in place of the theme's. A disabled ring and one in error keep the
    ///     theme's.
    ///   - accessibilityLabel: What a screen reader calls the radio button in place of its label, for one that has
    ///     none.
    ///   - controlPosition: Where the ring stands beside its label.
    ///   - labelStyle: The type the label is set in: the theme's `label` unless given.
    ///   - supportingTextStyle: The type the supporting text is set in: the theme's `footnote` unless given. A colour
    ///     in it is the help's while the radio button can be used and is not in error.
    ///   - tagKey: The radio button's automation key: it is `RadioButton_<tagKey>`. Without one it has no tag.
    ///   - action: Chooses the option.
    public init(
        selected: Bool,
        readOnly: Bool = false,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixRadioStyle? = nil,
        colors: PantrixRadioColors? = nil,
        accessibilityLabel: String? = nil,
        controlPosition: PantrixControlPosition = .start,
        labelStyle: PantrixTextStyle? = nil,
        supportingTextStyle: PantrixTextStyle? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        self.selected = selected
        isReadOnly = readOnly
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.style = style
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.controlPosition = controlPosition
        self.labelStyle = labelStyle
        self.supportingTextStyle = supportingTextStyle
        self.tagKey = tagKey
        self.action = action
    }

    public var body: some View {
        let theme = around.theme
        let tag = around.tag("RadioButton", tagKey)
        Radio(
            selected: selected,
            words: SelectionWords(
                label: label,
                supportingText: supportingText,
                isInError: error,
                labelStyle: labelStyle ?? theme.typography.label,
                supportingStyle: supportingTextStyle ?? theme.typography.footnote,
                controlPosition: controlPosition,
                accessibilityLabel: accessibilityLabel
            ),
            isRingInError: error,
            style: theme.style(PantrixRadioStyle.self, override: style),
            colors: colors,
            tag: tag,
            press: isReadOnly
                ? nil
                : {
                    theme.haptics.perform(.selection)
                    around.track("RadioButton", "select", tag: tag)
                    action()
                }
        )
    }
}

/// One option of a `PantrixRadioGroup`.
public struct PantrixRadioOption<Value: Hashable> {
    /// What the group's selection is once the option is chosen.
    public let value: Value
    /// The visible text, and the option's name for a screen reader.
    public let label: String
    /// What is written under the label in a smaller type, to say what the option is: a price, how long a delivery
    /// takes.
    public let supportingText: String?
    /// Whether the option can be chosen. The arrow keys pass by one that cannot.
    public let enabled: Bool
    /// The option's automation key: the option is `RadioButton_<tagKey>` inside the tag of its group.
    public let tagKey: String?

    /// - Parameters:
    ///   - value: What the group's selection is once the option is chosen.
    ///   - label: The visible text, and the option's name for a screen reader.
    ///   - supportingText: What is written under the label in a smaller type, or nil for nothing.
    ///   - enabled: Whether the option can be chosen.
    ///   - tagKey: The option's automation key, or nil for its place in the group.
    public init(
        value: Value,
        label: String,
        supportingText: String? = nil,
        enabled: Bool = true,
        tagKey: String? = nil
    ) {
        self.value = value
        self.label = label
        self.supportingText = supportingText
        self.enabled = enabled
        self.tagKey = tagKey
    }
}

/// A choice of one among some options, under a label, with help or an error's message below.
///
/// The options stand one under another, or side by side: as many on a line as the width takes, and the rest on the
/// next. The arrow keys of a keyboard move the choice.
///
/// ```swift
/// PantrixRadioGroup(
///     options: plans.map { .init(value: $0.id, label: $0.name, tagKey: $0.id) },
///     selected: $plan,
///     label: String(localized: "Plan"),
///     tagKey: "plan"
/// )
/// ```
public struct PantrixRadioGroup<Value: Hashable>: View {
    private var around = Surroundings()
    @FocusState private var focused: Int?
    private let options: [PantrixRadioOption<Value>]
    private let selected: Value?
    private let onSelect: (Value) -> Void
    private let orientation: Axis
    private let label: String?
    private let supportingText: String?
    private let error: Bool
    private let style: PantrixRadioStyle?
    private let colors: PantrixRadioColors?
    private let controlPosition: PantrixControlPosition
    private let tagKey: String?
    private let field: (any AnyFormField)?

    /// - Parameters:
    ///   - options: The options, in order.
    ///   - selected: The value of the option that is chosen. Nil, or a value no option has, chooses none.
    ///   - orientation: Whether the options stand one under another or side by side.
    ///   - label: What the choice is, written over the options: the group's name for a screen reader.
    ///   - supportingText: Help under the options in a smaller type, or the message while there is an error.
    ///   - error: Whether the choice is wrong or missing: the rings and the supporting text turn to the danger role.
    ///   - style: This group's own changes to the theme's `PantrixRadioStyle`.
    ///   - colors: The colours every option is drawn in, in place of the theme's.
    ///   - controlPosition: Where each option's ring stands beside its label. After it, one under another, the rings
    ///     line up at the group's end.
    ///   - tagKey: The group's automation key: the group is `RadioGroup_<tagKey>`, and its options are named inside it.
    public init(
        options: [PantrixRadioOption<Value>],
        selected: Binding<Value?>,
        orientation: Axis = .vertical,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixRadioStyle? = nil,
        colors: PantrixRadioColors? = nil,
        controlPosition: PantrixControlPosition = .start,
        tagKey: String? = nil
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelect = { selected.wrappedValue = $0 }
        self.orientation = orientation
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.style = style
        self.colors = colors
        self.controlPosition = controlPosition
        self.tagKey = tagKey
        field = nil
    }

    /// Makes a group one of whose options is always chosen.
    ///
    /// - Parameters:
    ///   - options: The options, in order.
    ///   - selected: The value of the option that is chosen.
    ///   - orientation: Whether the options stand one under another or side by side.
    ///   - label: What the choice is, written over the options: the group's name for a screen reader.
    ///   - supportingText: Help under the options in a smaller type, or the message while there is an error.
    ///   - error: Whether the choice is wrong: the rings and the supporting text turn to the danger role.
    ///   - style: This group's own changes to the theme's `PantrixRadioStyle`.
    ///   - colors: The colours every option is drawn in, in place of the theme's.
    ///   - controlPosition: Where each option's ring stands beside its label.
    ///   - tagKey: The group's automation key: the group is `RadioGroup_<tagKey>`, and its options are named inside it.
    public init(
        options: [PantrixRadioOption<Value>],
        selected: Binding<Value>,
        orientation: Axis = .vertical,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixRadioStyle? = nil,
        colors: PantrixRadioColors? = nil,
        controlPosition: PantrixControlPosition = .start,
        tagKey: String? = nil
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelect = { selected.wrappedValue = $0 }
        self.orientation = orientation
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.style = style
        self.colors = colors
        self.controlPosition = controlPosition
        self.tagKey = tagKey
        field = nil
    }

    /// Makes a group that is a form's field, nothing chosen at first: its value, its error and its key are the field's.
    ///
    /// - Parameters:
    ///   - field: The form's field.
    ///   - options: The options, in order.
    ///   - orientation: Whether the options stand one under another or side by side.
    ///   - label: What the choice is, written over the options: the group's name for a screen reader.
    ///   - supportingText: Help under the options, while the field has no error to show there.
    ///   - style: This group's own changes to the theme's `PantrixRadioStyle`.
    ///   - colors: The colours every option is drawn in, in place of the theme's.
    ///   - controlPosition: Where each option's ring stands beside its label.
    public init(
        field: PantrixFormField<Value?>,
        options: [PantrixRadioOption<Value>],
        orientation: Axis = .vertical,
        label: String? = nil,
        supportingText: String? = nil,
        style: PantrixRadioStyle? = nil,
        colors: PantrixRadioColors? = nil,
        controlPosition: PantrixControlPosition = .start
    ) {
        self.options = options
        selected = field.value
        onSelect = { value in
            field.value = value
            field.onFocusLost()
        }
        self.orientation = orientation
        self.label = label
        self.supportingText = field.error ?? supportingText
        error = field.error != nil
        self.style = style
        self.colors = colors
        self.controlPosition = controlPosition
        tagKey = field.id
        self.field = field
    }

    /// Makes a group that is a form's field, one of whose options is always chosen.
    ///
    /// - Parameters:
    ///   - field: The form's field.
    ///   - options: The options, in order.
    ///   - orientation: Whether the options stand one under another or side by side.
    ///   - label: What the choice is, written over the options: the group's name for a screen reader.
    ///   - supportingText: Help under the options, while the field has no error to show there.
    ///   - style: This group's own changes to the theme's `PantrixRadioStyle`.
    ///   - colors: The colours every option is drawn in, in place of the theme's.
    ///   - controlPosition: Where each option's ring stands beside its label.
    public init(
        field: PantrixFormField<Value>,
        options: [PantrixRadioOption<Value>],
        orientation: Axis = .vertical,
        label: String? = nil,
        supportingText: String? = nil,
        style: PantrixRadioStyle? = nil,
        colors: PantrixRadioColors? = nil,
        controlPosition: PantrixControlPosition = .start
    ) {
        self.options = options
        selected = field.value
        onSelect = { value in
            field.value = value
            field.onFocusLost()
        }
        self.orientation = orientation
        self.label = label
        self.supportingText = field.error ?? supportingText
        error = field.error != nil
        self.style = style
        self.colors = colors
        self.controlPosition = controlPosition
        tagKey = field.id
        self.field = field
    }

    public var body: some View {
        let theme = around.theme
        let tag = around.tag("RadioGroup", tagKey)
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            if let label {
                PantrixText(
                    label,
                    style: theme.typography.label,
                    color: around.isEnabled ? nil : theme.colors.textDisabled,
                    role: .label
                )
                // The group is named by it.
                .accessibilityHidden(true)
            }
            choices(in: tag)
            if let supportingText {
                PantrixText(
                    supportingText,
                    style: theme.typography.footnote,
                    color: !around.isEnabled
                        ? theme.colors.textDisabled : error ? theme.colors.danger.color : theme.colors.textSecondary
                )
            }
        }
        .arrowKeys(among: $focused, count: options.count) {
            options[$0].enabled
        } select: {
            select($0, tag: tag)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label ?? "")
        // Said, and not only shown: a screen reader does not see the danger role's colour.
        .accessibilityValue(error ? theme.strings.invalidInput : "")
        .pantrixTestTag(tag)
        .formField(field)
    }

    @ViewBuilder
    private func choices(in tag: String?) -> some View {
        let spacing = around.theme.spacing
        let rows = ForEach(options.indices, id: \.self) { option(at: $0, in: tag) }
        switch orientation {
        case .vertical: VStack(alignment: .leading, spacing: spacing.xs) { rows }
        case .horizontal: FlowLayout(spacing: spacing.md, lineSpacing: spacing.xs) { rows }
        }
    }

    private func option(at index: Int, in tag: String?) -> some View {
        let theme = around.theme
        let option = options[index]
        return Radio(
            selected: option.value == selected,
            words: SelectionWords(
                label: option.label,
                supportingText: option.supportingText,
                labelStyle: theme.typography.label,
                supportingStyle: theme.typography.footnote,
                // Side by side, a ring after its label follows it: there is no width for it to stand at the end of.
                controlPosition: controlPosition
            ),
            // The group says what is wrong, once, under its options: what is under a label says what it is.
            isRingInError: error,
            style: theme.style(PantrixRadioStyle.self, override: style),
            colors: colors,
            tag: around.partTag("RadioButton", option.tagKey, at: index, in: tag)
        ) {
            select(index, tag: tag)
        }
        .fixedSize(horizontal: orientation == .horizontal && controlPosition == .end, vertical: false)
        .focused($focused, equals: index)
        .disabled(!option.enabled)
    }

    private func select(_ index: Int, tag: String?) {
        around.theme.haptics.perform(.selection)
        around.track("RadioGroup", "select", tag: tag, props: ["index": "\(index)"])
        onSelect(options[index].value)
    }
}

private struct Radio: View {
    private var around = Surroundings()
    private let selected: Bool
    private let words: SelectionWords
    private let isRingInError: Bool
    private let style: PantrixRadioStyle
    private let colors: PantrixRadioColors?
    private let tag: String?
    private let press: (() -> Void)?

    init(
        selected: Bool,
        words: SelectionWords,
        isRingInError: Bool,
        style: PantrixRadioStyle,
        colors: PantrixRadioColors?,
        tag: String?,
        press: (() -> Void)?
    ) {
        self.selected = selected
        self.words = words
        self.isRingInError = isRingInError
        self.style = style
        self.colors = colors
        self.tag = tag
        self.press = press
    }

    var body: some View {
        let theme = around.theme
        let isEnabled = around.isEnabled
        let error = isRingInError ? theme.colors.danger.color : nil
        let disabled = isEnabled ? nil : theme.colors.disabledContent
        let on = disabled ?? error ?? colors?.selected ?? theme.colors.primary.color
        let off = disabled ?? error ?? colors?.unselected ?? theme.colors.borderStrong
        SelectionRow(component: "RadioButton", words: words, tag: tag, press: press) { state in
            let stroke = style.strokeWidth ?? 0
            Circle().inset(by: stroke / 2)
                .stroke(selected ? on : off, lineWidth: stroke)
                .opacity(stroke > 0 ? 1 : 0)
                .overlay {
                    Circle().fill(selected ? on : off)
                        .frame(width: style.dotSize, height: style.dotSize)
                        .scaleEffect(selected ? 1 : 0)
                }
                .frame(width: style.size, height: style.size)
                .focusRing(
                    state.isFocused,
                    shape: .capsule,
                    color: around.ring,
                    width: theme.platform.focusRingWidth
                )
                .animation(theme.motion.animation(theme.motion.fast), value: selected)
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
        .checkContrast("RadioButton") {
            guard isEnabled else { return [] }
            return [
                .init("unselected on its ground", off, on: .clear, need: .mark),
                .init("selected on its ground", on, on: .clear, need: .mark)
            ]
        }
    }
}
