import PantrixFoundation
import SwiftUI

/// A button that shows only an icon: square, as tall as a text button of its size, round unless told, with the room a
/// finger needs around it.
///
/// ```swift
/// PantrixIconButton(.close, accessibilityLabel: String(localized: "Close"), tagKey: "close") { dismiss() }
/// ```
public struct PantrixIconButton<Content: View>: View {
    private var around = Surroundings()
    private let icon: PantrixVector?
    private let accessibilityLabel: String?
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let shape: PantrixShape?
    private let colors: PantrixButtonColors?
    private let style: PantrixIconButtonStyle?
    private let tagKey: String?
    private let action: () -> Void
    private let content: Content

    /// Makes a button that shows something else than an icon of the library's: a symbol of Apple's, an icon that moves,
    /// or one with a badge.
    ///
    /// What it shows is a picture of what its name says, and a screen reader hears the name alone: a badge's count
    /// belongs in it, "Inbox, 3 unread".
    ///
    /// - Parameters:
    ///   - accessibilityLabel: What the button does, "Close" and not "X". A button without a name is hidden from screen
    ///     readers, for one that does what something beside it does too.
    ///   - variant: The button's colours: with no container unless told.
    ///   - size: How large the button is.
    ///   - shape: The button's shape: fully round unless given.
    ///   - colors: The button's own colours, in place of its variant's.
    ///   - style: This button's own changes to the theme's `PantrixIconButtonStyle`.
    ///   - tagKey: The button's automation key: the button is `IconButton_<tagKey>`. Without one it has no tag.
    ///   - action: What a press does.
    ///   - content: What the button shows.
    public init(
        accessibilityLabel: String?,
        variant: PantrixButtonVariant = .text,
        size: PantrixButtonSize = .medium,
        shape: PantrixShape? = nil,
        colors: PantrixButtonColors? = nil,
        style: PantrixIconButtonStyle? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        icon = nil
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.shape = shape
        self.colors = colors
        self.style = style
        self.tagKey = tagKey
        self.action = action
        self.content = content()
    }

    public var body: some View {
        let resolved = around.theme.style(PantrixIconButtonStyle.self, override: style)
        IconButtonCore(
            accessibilityLabel: accessibilityLabel,
            variant: variant,
            size: size,
            shape: shape ?? around.theme.shapes.full,
            colors: colors ?? variant.colors(in: around.colors, on: around.written),
            tag: around.tag("IconButton", tagKey),
            touchTarget: around.theme.platform.minTouchTarget,
            style: resolved,
            action: action
        ) {
            if let icon {
                PantrixIcon(icon, size: around.theme.iconSize(resolved[size].iconSize ?? .medium))
            } else {
                content
            }
        }
    }
}

extension PantrixIconButton where Content == EmptyView {
    /// - Parameters:
    ///   - icon: The icon the button shows.
    ///   - accessibilityLabel: What the button does, "Close" and not "X". A button without a name is hidden from screen
    ///     readers, for one that does what something beside it does too.
    ///   - variant: The button's colours: with no container unless told.
    ///   - size: How large the button is.
    ///   - shape: The button's shape: fully round unless given.
    ///   - colors: The button's own colours, in place of its variant's.
    ///   - style: This button's own changes to the theme's `PantrixIconButtonStyle`.
    ///   - tagKey: The button's automation key: the button is `IconButton_<tagKey>`. Without one it has no tag.
    ///   - action: What a press does.
    public init(
        _ icon: PantrixVector,
        accessibilityLabel: String?,
        variant: PantrixButtonVariant = .text,
        size: PantrixButtonSize = .medium,
        shape: PantrixShape? = nil,
        colors: PantrixButtonColors? = nil,
        style: PantrixIconButtonStyle? = nil,
        tagKey: String? = nil,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.shape = shape
        self.colors = colors
        self.style = style
        self.tagKey = tagKey
        self.action = action
        content = EmptyView()
    }
}

/// The icon button every control that is made of buttons lays out: with a tag of the control's making, and with the
/// room for a finger around it, which is none where the control keeps that room itself.
struct IconButtonCore<Content: View>: View {
    private var around = Surroundings()
    private let accessibilityLabel: String?
    private let variant: PantrixButtonVariant
    private let size: PantrixButtonSize
    private let shape: PantrixShape
    private let colors: PantrixButtonColors
    private let tag: String?
    private let touchTarget: CGFloat
    private let insetRing: Bool
    private let fill: Axis.Set
    private let style: PantrixIconButtonStyle
    private let disabledContent: Color?
    private let action: () -> Void
    private let content: () -> Content

    /// - Parameters:
    ///   - insetRing: Whether the focus ring stands inside the button, where the control leaves no room for one around
    ///     it.
    ///   - fill: The ways the button takes all the room it is given.
    ///   - disabledContent: What it is drawn in while it may not be used, where the control has a colour of its own for
    ///     it.
    init(
        accessibilityLabel: String?,
        variant: PantrixButtonVariant,
        size: PantrixButtonSize,
        shape: PantrixShape,
        colors: PantrixButtonColors,
        tag: String?,
        touchTarget: CGFloat,
        insetRing: Bool = false,
        fill: Axis.Set = [],
        style: PantrixIconButtonStyle,
        disabledContent: Color? = nil,
        action: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.accessibilityLabel = accessibilityLabel
        self.variant = variant
        self.size = size
        self.shape = shape
        self.colors = colors
        self.tag = tag
        self.touchTarget = touchTarget
        self.insetRing = insetRing
        self.fill = fill
        self.style = style
        self.disabledContent = disabledContent
        self.action = action
        self.content = content
    }

    var body: some View {
        Button {
            around.track("IconButton", "click", tag: tag, props: ["variant": eventWord(variant)])
            action()
        } label: {
            content()
        }
        .buttonStyle(PressStyle { label, state in look(label, state) })
        .accessibilityLabel(accessibilityLabel ?? "")
        .accessibilityHidden(accessibilityLabel == nil)
        .checkName("IconButton", name: accessibilityLabel)
        .checkContrast("IconButton") { [colors, isEnabled = around.isEnabled] in
            isEnabled ? [.init("content on container", colors.content, on: colors.container, need: .mark)] : []
        }
        .pantrixTestTag(tag)
    }

    private func look(_ label: some View, _ state: PressState) -> some View {
        let theme = around.theme
        let isEnabled = around.isEnabled
        let side = style[size].size
        let container = colors.container(isEnabled: isEnabled, in: theme.colors)
        // On a fill the theme's disabled colours do not read: there a share of what is written on it does.
        let faded = colors.container.isClear ? around.written?.disabledOnAFill : nil
        let content = isEnabled ? colors.content : disabledContent ?? faded ?? theme.colors.disabledContent
        return
            label
            .environment(\.pantrixContentColor, content)
            .frame(
                minWidth: side,
                maxWidth: fill.contains(.horizontal) ? .infinity : side,
                minHeight: side,
                maxHeight: fill.contains(.vertical) ? .infinity : side
            )
            // The fill is cut to the button's shape and what the button holds is not: a badge on its icon reaches past
            // a round button's edge.
            .background {
                shape.fill(container)
                    .overlay { PressCover(state: state, ink: content, shape: shape) }
                    .edge(
                        colors.border.map { isEnabled ? $0 : faded ?? theme.colors.disabledContent },
                        width: hairline,
                        in: shape
                    )
            }
            .focusRing(
                state.isFocused,
                shape: shape,
                color: around.ring,
                width: theme.platform.focusRingWidth,
                inset: insetRing
            )
            .minTouchTarget(touchTarget)
    }
}
