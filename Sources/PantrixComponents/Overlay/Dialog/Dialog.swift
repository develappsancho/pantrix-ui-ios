import PantrixFoundation
import SwiftUI

extension View {
    /// Shows a dialog over the window: a decision or a message that stops the app until the person deals with it.
    ///
    /// The dialog stands in the middle of the window over a scrim, and is modal: nothing behind it takes a press, and a
    /// screen reader stays inside it. It closes on a press on the scrim, on Escape and by a screen reader's own way
    /// out, unless `dismissible` is false. What stands in `actions` does only what its own action does: one that ends
    /// the dialog sets `visible` to false there. Put the safe choice first: "Cancel" before "Delete".
    ///
    /// ```swift
    /// .pantrixDialog(
    ///     visible: $isDeleting,
    ///     title: String(localized: "Delete this file?"),
    ///     message: String(localized: "It cannot be brought back."),
    ///     tagKey: "delete"
    /// ) {
    ///     PantrixButton(String(localized: "Cancel"), variant: .text) { isDeleting = false }
    ///     PantrixButton(String(localized: "Delete")) { delete() }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - visible: Whether the dialog is shown. It is set to false as the person closes it; a binding of the app's own
    ///     can keep it open.
    ///   - title: What the dialog is about, as a short question or statement. Nil or blank for none: no line is kept
    ///     for it, and a screen reader says no name as the dialog appears.
    ///   - message: What stands under the title. It scrolls with `content` where the window is short.
    ///   - icon: An icon above the title, which stands in the middle then.
    ///   - dismissible: Whether a press on the scrim and Escape close it. Turn it off only where the person must choose
    ///     one of `actions`.
    ///   - style: This dialog's own changes to the theme's `PantrixDialogStyle`.
    ///   - colors: The dialog's own colours, in place of the theme's.
    ///   - tagKey: The dialog's automation key: it is `Dialog_<tagKey>`. Without one it has no tag.
    ///   - actions: The buttons at the dialog's end, which go on to another line where they do not fit.
    ///   - content: What else the dialog holds, under the message: a field of a form, a list of choices.
    public func pantrixDialog(
        visible: Binding<Bool>,
        title: String? = nil,
        message: String? = nil,
        icon: PantrixVector? = nil,
        dismissible: Bool = true,
        style: PantrixDialogStyle? = nil,
        colors: PantrixDialogColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder actions: @escaping () -> some View,
        @ViewBuilder content: @escaping () -> some View = { EmptyView() }
    ) -> some View {
        modifier(
            DialogModifier(
                visible: visible,
                head: DialogHead(title: title, message: message, icon: icon),
                isDismissible: dismissible,
                style: style,
                colors: colors,
                paneTitle: title,
                tagKey: tagKey,
                actions: actions,
                extra: content
            )
        )
    }
}

/// What a dialog says at its top.
struct DialogHead {
    var title: String?
    var message: String?
    var icon: PantrixVector?

    /// The title where there is something in it to read.
    var name: String? { title.flatMap { $0.isBlank ? nil : $0 } }
}

/// A dialog, for the library's own ones as well.
struct DialogModifier<Actions: View, Extra: View>: ViewModifier {
    @Binding var visible: Bool
    let head: DialogHead
    let isDismissible: Bool
    let style: PantrixDialogStyle?
    let colors: PantrixDialogColors?
    /// The room inside the dialog's edge, or nil for the theme's.
    var padding: CGFloat?
    let paneTitle: String?
    let tagKey: String?
    @ViewBuilder let actions: () -> Actions
    @ViewBuilder let extra: () -> Extra
    private var around = Surroundings()

    init(
        visible: Binding<Bool>,
        head: DialogHead,
        isDismissible: Bool,
        style: PantrixDialogStyle?,
        colors: PantrixDialogColors?,
        padding: CGFloat? = nil,
        paneTitle: String?,
        tagKey: String?,
        @ViewBuilder actions: @escaping () -> Actions,
        @ViewBuilder extra: @escaping () -> Extra
    ) {
        _visible = visible
        self.head = head
        self.isDismissible = isDismissible
        self.style = style
        self.colors = colors
        self.padding = padding
        self.paneTitle = paneTitle
        self.tagKey = tagKey
        self.actions = actions
        self.extra = extra
    }

    func body(content: Content) -> some View {
        let resolved = around.theme.style(PantrixDialogStyle.self, override: style)
        let paint = DialogPaint(colors, in: around.colors)
        let tag = around.tag("Dialog", tagKey)
        let margin = resolved.margin ?? 0
        content
            .modalHost(
                isShown: visible,
                traits: ModalTraits(
                    scrim: paint.scrim,
                    margin: EdgeInsets(top: margin, leading: margin, bottom: margin, trailing: margin),
                    dismissOnScrim: isDismissible,
                    dismissOnBack: isDismissible,
                    paneTitle: paneTitle,
                    tag: tag
                ),
                onDismiss: { dismissal in
                    around.track("Dialog", "dismiss", tag: tag, props: ["via": dismissal.rawValue])
                    visible = false
                }
            ) {
                DialogCard(
                    head: head,
                    style: resolved,
                    paint: paint,
                    padding: padding,
                    actions: actions,
                    content: extra
                )
                .checkName("Dialog", name: paneTitle ?? head.title)
            }
            .onChange(of: visible, initial: true) { if visible { around.track("Dialog", "open", tag: tag) } }
    }
}

/// The dialog itself, as it stands over the scrim.
struct DialogCard<Actions: View, Content: View>: View {
    let head: DialogHead
    let style: PantrixDialogStyle
    let paint: DialogPaint
    /// The room inside the dialog's edge, or nil for the theme's.
    var padding: CGFloat?
    @ViewBuilder let actions: () -> Actions
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme

    private var isCentred: Bool { head.icon != nil && style.headerAlignment != .leading }
    private var isFilled: Bool { Content.self != EmptyView.self }

    var body: some View {
        let spacing = theme.spacing
        let padding = padding ?? spacing.xl
        PantrixSurface(
            color: paint.container,
            shape: theme.shape(style.shape ?? .large),
            elevation: style.shadow == nil ? style.elevation ?? 0 : 0,
            shadow: style.shadow.map(theme.shadow) ?? .none
        ) {
            HuggingFrame(minWidth: style.minWidth ?? 0, maxWidth: style.maxWidth ?? .infinity) {
                HuggingColumn(minWidth: (style.minWidth ?? 0) - 2 * padding) {
                    icon.padding(.bottom, spacing.lg).columnAlignment(isCentred ? .center : .leading)
                    title.columnAlignment(isCentred ? .center : .leading)
                    if head.message != nil || isFilled {
                        text.padding(.top, head.name == nil && head.icon == nil ? 0 : spacing.lg).layoutPriority(-1)
                    }
                    if Actions.self != EmptyView.self {
                        FlowLayout(spacing: spacing.sm, lineSpacing: spacing.sm, alignment: .trailing) { actions() }
                            .padding(.top, isEmpty ? 0 : spacing.xl)
                            .columnAlignment(.trailing)
                    }
                }
                .padding(padding)
            }
        }
        .checkContrast("Dialog") { [head, paint, hasTile = style.iconContainerSize != nil] in
            (head.title == nil ? [] : [.init("title on container", paint.title, on: paint.container, need: .text)])
                + (head.message == nil
                    ? [] : [.init("message on container", paint.message, on: paint.container, need: .text)])
                + (head.icon == nil
                    ? []
                    : [
                        hasTile
                            ? .init("icon on its tile", paint.icon, on: paint.iconContainer, need: .mark)
                            : .init("icon on container", paint.icon, on: paint.container, need: .mark)
                    ])
        }
    }

    /// Whether nothing stands over the actions.
    private var isEmpty: Bool { head.name == nil && head.icon == nil && head.message == nil && !isFilled }

    @ViewBuilder
    private var icon: some View {
        if let icon = head.icon {
            let drawn = PantrixIcon(icon, size: theme.iconSize(style.iconSize ?? .extraLarge), tint: paint.icon)
            if let tile = style.iconContainerSize {
                drawn.frame(width: tile, height: tile)
                    .background(paint.iconContainer, in: theme.shape(style.iconShape ?? .medium))
            } else {
                drawn
            }
        }
    }

    @ViewBuilder
    private var title: some View {
        if let name = head.name {
            PantrixText(
                name,
                style: theme.typography.title,
                color: paint.title,
                textAlign: isCentred ? .center : nil,
                role: .heading(level: 2)
            )
        }
    }

    private var text: some View {
        HuggingScroll(reach: EdgeInsets(all: theme.platform.focusRingReach)) {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                if let message = head.message {
                    PantrixText(message, style: theme.typography.body, color: paint.message)
                }
                if isFilled {
                    content()
                        .environment(\.pantrixTextStyle, theme.typography.body)
                        .written(in: paint.content, on: paint.container, theme.colors)
                }
            }
            // As wide as the dialog, so that a drag beside a short line of the content scrolls it too.
            .frame(maxWidth: isFilled ? .infinity : nil, alignment: .leading)
        }
    }
}
