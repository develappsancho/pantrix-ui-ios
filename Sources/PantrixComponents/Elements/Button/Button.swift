import PantrixFoundation
import SwiftUI

/// A button.
///
/// Its variant says how prominent it is and picks its colours, and its size its height, its padding and its label's
/// type. Where a reader's larger type makes the label taller than that, the button grows with it. A button that may not
/// be pressed takes SwiftUI's own `.disabled(_:)`.
///
/// ```swift
/// PantrixButton(String(localized: "Save"), loading: isSaving, tagKey: "save") {
///     save()
/// } leadingIcon: {
///     PantrixIcon(.check, size: 20)
/// }
/// ```
public struct PantrixButton<Leading: View, Trailing: View, Content: View>: View {
    private var around = Surroundings()
    private let text: String?
    private let accessibilityLabel: String?
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let loading: Bool
    private let fullWidth: Bool
    private let style: PantrixButtonStyle?
    private let shape: PantrixShape?
    private let colors: PantrixButtonColors?
    private let form: PantrixFormState?
    private let inline: Bool
    private let tagKey: String?
    private let action: () -> Void
    private let leadingIcon: Leading
    private let trailingIcon: Trailing
    private let content: Content

    public var body: some View {
        let resolved = around.theme.style(PantrixButtonStyle.self, override: style)
        let core = ButtonCore(
            accessibilityLabel: accessibilityLabel,
            variant: variant,
            size: size,
            loading: loading || form?.isSubmitting == true,
            fill: fullWidth ? .horizontal : [],
            style: resolved,
            shape: shape ?? around.theme.shape(resolved.shape ?? .medium),
            colors: colors ?? variant.colors(in: around.colors, on: around.written),
            form: form,
            tag: around.tag("Button", tagKey),
            touchTarget: inline ? 0 : around.theme.platform.minTouchTarget,
            inline: inline,
            action: action
        ) { isLoading in
            if let text {
                ButtonLabel(text: text, size: size, style: resolved, isLoading: isLoading) {
                    leadingIcon
                } trailing: {
                    trailingIcon
                }
            } else {
                content
            }
        }
        core
    }
}

extension PantrixButton where Content == EmptyView {
    /// Makes a button with a text label, the form most buttons take.
    ///
    /// - Parameters:
    ///   - text: The label.
    ///   - variant: How prominent the button is, and the colours that come with it.
    ///   - size: The button's height, its padding and the type its label is set in.
    ///   - loading: Whether the button shows a spinner in place of its leading icon and takes no press, while what it
    ///     began is under way.
    ///   - fullWidth: Whether the button is as wide as the room it is given, its content in the middle.
    ///   - style: This button's own changes to the theme's `PantrixButtonStyle`.
    ///   - shape: The button's shape: its style's unless given.
    ///   - colors: The button's own colours, in place of its variant's.
    ///   - accessibilityLabel: What a screen reader says in place of the label, where the label does not say what the
    ///     button does.
    ///   - form: The form the button submits: a press checks it first, and goes to what is wrong with it. The button
    ///     shows that it is loading while the form is submitting.
    ///   - inline: Whether the button is words in a line, as a "Resend" under a field is: as low as its label and with
    ///     no room at its sides. It keeps no room for a finger, so leave some around it.
    ///   - tagKey: The button's automation key: the button is `Button_<tagKey>`. Without one it has no tag.
    ///   - action: What a press does.
    ///   - leadingIcon: What stands before the label.
    ///   - trailingIcon: What stands after the label: an arrow, or a count.
    public init(
        _ text: String,
        variant: PantrixButtonVariant = .solid,
        size: PantrixButtonSize = .medium,
        loading: Bool = false,
        fullWidth: Bool = false,
        style: PantrixButtonStyle? = nil,
        shape: PantrixShape? = nil,
        colors: PantrixButtonColors? = nil,
        accessibilityLabel: String? = nil,
        form: PantrixFormState? = nil,
        inline: Bool = false,
        tagKey: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder leadingIcon: () -> Leading = { EmptyView() },
        @ViewBuilder trailingIcon: () -> Trailing = { EmptyView() }
    ) {
        self.text = text
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.loading = loading
        self.fullWidth = fullWidth
        self.style = style
        self.shape = shape
        self.colors = colors
        self.form = form
        self.inline = inline
        self.tagKey = tagKey
        self.action = action
        self.leadingIcon = leadingIcon()
        self.trailingIcon = trailingIcon()
        content = EmptyView()
    }
}

extension PantrixButton where Leading == EmptyView, Trailing == EmptyView {
    /// Makes a button that holds what a text cannot say.
    ///
    /// - Parameters:
    ///   - accessibilityLabel: What a screen reader says for the button, and all it says: what the button holds is
    ///     drawn, and not read after it.
    ///   - variant: How prominent the button is, and the colours that come with it.
    ///   - size: The button's height, its padding and the type its label is set in.
    ///   - loading: Whether the button takes no press while what it began is under way. What it shows meanwhile is up
    ///     to its content.
    ///   - fullWidth: Whether the button is as wide as the room it is given, its content in the middle.
    ///   - style: This button's own changes to the theme's `PantrixButtonStyle`.
    ///   - shape: The button's shape: its style's unless given.
    ///   - colors: The button's own colours, in place of its variant's.
    ///   - form: The form the button submits: a press checks it first, and goes to what is wrong with it.
    ///   - tagKey: The button's automation key: the button is `Button_<tagKey>`. Without one it has no tag.
    ///   - action: What a press does.
    ///   - content: What the button holds, one after another in a row.
    public init(
        accessibilityLabel: String,
        variant: PantrixButtonVariant = .solid,
        size: PantrixButtonSize = .medium,
        loading: Bool = false,
        fullWidth: Bool = false,
        style: PantrixButtonStyle? = nil,
        shape: PantrixShape? = nil,
        colors: PantrixButtonColors? = nil,
        form: PantrixFormState? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        text = nil
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.loading = loading
        self.fullWidth = fullWidth
        self.style = style
        self.shape = shape
        self.colors = colors
        self.form = form
        inline = false
        self.tagKey = tagKey
        self.action = action
        leadingIcon = EmptyView()
        trailingIcon = EmptyView()
        self.content = content()
    }
}

/// A button's label between its icons, the leading one a spinner while the button is loading.
struct ButtonLabel<Leading: View, Trailing: View>: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    let size: PantrixButtonSize
    let style: PantrixButtonStyle
    let isLoading: Bool
    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing

    var body: some View {
        if isLoading {
            PantrixSpinner(size: theme.iconSize(style[size].iconSize ?? .medium)).accessibilityHidden(true)
        } else {
            leading
        }
        PantrixText(text, style: style.label(at: size, in: theme.typography), maxLines: 1, role: .label)
        trailing
    }
}

/// The button every control that is made of buttons lays out: with a tag of the control's making, and with the room for
/// a finger around it, which is none where the control keeps that room itself.
struct ButtonCore<Content: View>: View {
    private var around = Surroundings()
    private let accessibilityLabel: String?
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let loading: Bool
    private let fill: Axis.Set
    private let style: PantrixButtonStyle
    private let shape: PantrixShape
    private let colors: PantrixButtonColors
    private let form: PantrixFormState?
    private let tag: String?
    private let touchTarget: CGFloat
    private let inline: Bool
    private let action: () -> Void
    private let content: (_ isLoading: Bool) -> Content

    init(
        accessibilityLabel: String?,
        variant: PantrixButtonVariant,
        size: PantrixButtonSize,
        loading: Bool,
        fill: Axis.Set,
        style: PantrixButtonStyle,
        shape: PantrixShape,
        colors: PantrixButtonColors,
        form: PantrixFormState? = nil,
        tag: String?,
        touchTarget: CGFloat,
        inline: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder content: @escaping (_ isLoading: Bool) -> Content
    ) {
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.loading = loading
        self.fill = fill
        self.style = style
        self.shape = shape
        self.colors = colors
        self.form = form
        self.tag = tag
        self.touchTarget = touchTarget
        self.inline = inline
        self.action = action
        self.content = content
    }

    var body: some View {
        Button(action: press) {
            HStack(spacing: around.theme.spacing.sm) { content(loading) }
        }
        .buttonStyle(PressStyle { label, state in look(label, state) })
        .disabled(loading)
        .modifier(AccessibilityName(accessibilityLabel))
        .accessibilityValue(loading ? around.theme.strings.loading : "")
        .checkName("Button", name: accessibilityLabel)
        .checkContrast("Button") { [colors, isEnabled = around.isEnabled] in
            isEnabled ? [.init("content on container", colors.content, on: colors.container, need: .text)] : []
        }
        .registerSubmit(for: form, perform: press)
        .pantrixTestTag(tag)
    }

    private func look(_ label: some View, _ state: PressState) -> some View {
        let theme = around.theme
        let isEnabled = around.isEnabled
        let container = colors.container(isEnabled: isEnabled, in: theme.colors)
        // A button that may not be used draws its label in the ink of the disabled fill. One with no fill has no such
        // fill either: its label is a disabled text on whatever the button stands on.
        let content =
            isEnabled ? colors.content : container.isClear ? theme.colors.textDisabled : theme.colors.disabledContent
        return
            label
            .environment(\.pantrixContentColor, content)
            .padding(.horizontal, inline ? 0 : style[size].horizontalPadding ?? 0)
            .frame(maxWidth: fill.contains(.horizontal) ? .infinity : nil)
            // The least it is tall: a label set in a reader's larger type makes it taller, and is not cut. Words in a
            // line are as low as they are.
            .frame(
                minHeight: inline ? 0 : style[size].height,
                maxHeight: fill.contains(.vertical) ? .infinity : nil
            )
            .background(container)
            .overlay { PressCover(state: state, ink: content, shape: .rectangle) }
            .clipShape(shape)
            .edge(
                colors.border.map { isEnabled ? $0 : theme.colors.disabledContent },
                width: hairline,
                in: shape,
                dash: style.borderDash
            )
            .pantrixShadow(shadow(of: container, isPressable: isEnabled && !loading), in: shape)
            .scaleEffect(state.isPressed ? style.pressedScale ?? 1 : 1)
            .animation(theme.motion.animation(theme.motion.fast), value: state.isPressed)
            .focusRing(state.isFocused, shape: shape, color: around.ring, width: theme.platform.focusRingWidth)
            .minTouchTarget(touchTarget)
    }

    private func shadow(of container: Color, isPressable: Bool) -> PantrixShadow {
        guard isPressable else { return .none }
        switch variant {
        case .solid:
            guard let given = style.solidShadow.map(around.theme.shadow) else { return .none }
            // The button's own fill, as strong as each layer's colour is.
            let layers = given.layers.map { layer in
                var layer = layer
                layer.color = container.opacity(ColorComponents(layer.color).alpha)
                return layer
            }
            return PantrixShadow(layers: layers)
        case .outline: return style.outlineShadow.map(around.theme.shadow) ?? .none
        default: return .none
        }
    }

    private func press() {
        around.track("Button", "click", tag: tag, props: ["variant": eventWord(variant)])
        guard let form, !form.validateAll() else {
            action()
            return
        }
        // To the problem, and felt: until the focus lands, nothing on the screen has changed.
        around.theme.haptics.perform(.error)
        form.focusFirstError()
    }
}

/// Gives a control a name for screen readers in place of what it shows, where it is given one.
struct AccessibilityName: ViewModifier {
    private let name: String?

    init(_ name: String?) { self.name = name }

    func body(content: Content) -> some View { content.accessibilityLabel(name ?? "", isEnabled: name != nil) }
}
