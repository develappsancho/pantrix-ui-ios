import PantrixFoundation
import SwiftUI

/// A snackbar on the screen: it comes in, stays for its time, and is swiped away to either side.
struct SnackbarBar: View {
    let snackbar: PantrixSnackbarData
    let style: PantrixSnackbarStyle
    let paint: SnackbarPaint
    let isInPlace: Bool
    let isAtTheTop: Bool
    private var around = Surroundings()
    @State private var swiped: CGFloat = 0
    @State private var width: CGFloat = 0
    /// Whether a finger is on it, moving or not.
    @GestureState private var isHeld = false
    @State private var isDragged = false
    @State private var isHovered = false
    @Environment(\.layoutDirection) private var direction

    init(
        snackbar: PantrixSnackbarData,
        style: PantrixSnackbarStyle,
        paint: SnackbarPaint,
        isInPlace: Bool,
        isAtTheTop: Bool
    ) {
        self.snackbar = snackbar
        self.style = style
        self.paint = paint
        self.isInPlace = isInPlace
        self.isAtTheTop = isAtTheTop
    }

    private var tag: String? { around.tag("Snackbar", snackbar.tagKey) }

    var body: some View {
        let motion = around.theme.motion
        SnackbarContent(
            snackbar: snackbar,
            style: style,
            paint: paint,
            onAction: act,
            onClose: { leave("close") }
        )
        .frame(maxWidth: style.maxWidth)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
        .onHover { isHovered = $0 }
        .gesture(swipe)
        .simultaneousGesture(DragGesture(minimumDistance: 0).updating($isHeld) { _, isHeld, _ in isHeld = true })
        .accessibilityAction(.escape) { leave("back") }
        .pantrixTestTag(tag)
        .padding(style.margin ?? 0)
        .offset(x: direction == .rightToLeft ? -swiped : swiped)
        .opacity(width > 0 ? 1 - min(1, abs(swiped) / width) : 1)
        .visualEffect { [isInPlace, isAtTheTop] content, place in
            content.offset(y: isInPlace ? 0 : place.size.height / (isAtTheTop ? -2 : 2))
        }
        .opacity(isInPlace ? 1 : 0)
        .animation(
            isInPlace ? motion.animation(motion.normal, motion.emphasizedEasing) : motion.animation(motion.fast),
            value: isInPlace
        )
        .onAppear(perform: opened)
        // A finger or a pointer on it holds it. Once they are gone its whole time starts again.
        .task(id: isDragged || isHeld || isHovered) {
            guard !isDragged, !isHeld, !isHovered, let seconds = snackbar.duration.seconds else { return }
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { leave("timeout") }
        }
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged {
                isDragged = true
                swiped = $0.translation.width
            }
            .onEnded { drag in
                let motion = around.theme.motion
                isDragged = false
                let isGone = abs(drag.translation.width) > 56 || abs(drag.velocity.width) > 125
                withAnimation(motion.animation(isGone ? motion.normal : motion.fast)) {
                    swiped = isGone ? (drag.translation.width < 0 ? -width : width) : 0
                }
                if isGone { leave("swipe") }
            }
    }

    private func opened() {
        around.track(
            "Snackbar",
            "open",
            tag: tag,
            props: [
                "action": "\(snackbar.actionLabel != nil)",
                "duration": eventWord(snackbar.duration),
                "tone": eventWord(snackbar.tone)
            ]
        )
        announce(snackbar.message, isUrgent: snackbar.tone == .danger, waits: true)
    }

    private func act() {
        guard snackbar.isShowing else { return }
        around.track("Snackbar", "action", tag: tag)
        snackbar.performAction()
    }

    private func leave(_ via: String) {
        guard snackbar.isShowing else { return }
        around.track("Snackbar", "dismiss", tag: tag, props: ["via": via])
        snackbar.dismiss()
    }
}

/// What a snackbar is drawn as: its icon, its message, its action and its cross.
struct SnackbarContent: View {
    let snackbar: PantrixSnackbarData
    let style: PantrixSnackbarStyle
    let paint: SnackbarPaint
    let onAction: () -> Void
    let onClose: () -> Void
    private var around = Surroundings()

    init(
        snackbar: PantrixSnackbarData,
        style: PantrixSnackbarStyle,
        paint: SnackbarPaint,
        onAction: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.snackbar = snackbar
        self.style = style
        self.paint = paint
        self.onAction = onAction
        self.onClose = onClose
    }

    var body: some View {
        let theme = around.theme
        let spacing = theme.spacing
        let hasControls = snackbar.actionLabel != nil || snackbar.closeButton
        PantrixSurface(
            color: paint.container,
            contentColor: paint.content,
            shape: theme.shape(style.shape ?? .large),
            elevation: style.elevation ?? 0
        ) {
            HStack(spacing: spacing.xs) {
                if let icon = snackbar.tone.icon {
                    PantrixIcon(icon, tint: paint.content).padding(.trailing, spacing.xs)
                }
                PantrixText(snackbar.message, style: theme.typography.body, color: paint.content)
                    .padding(.vertical, spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let label = snackbar.actionLabel {
                    control(shape: theme.shapes.xs, tag: "SnackbarAction", action: onAction) {
                        PantrixText(label, style: theme.typography.label, color: paint.content, role: .label)
                            .padding(.horizontal, spacing.sm)
                    }
                }
                if snackbar.closeButton {
                    control(shape: .capsule, tag: "SnackbarClose", action: onClose) {
                        PantrixIcon(.close, tint: paint.content)
                    }
                    .accessibilityLabel(theme.strings.close)
                }
            }
            .padding(.leading, spacing.lg)
            .padding(.trailing, hasControls ? spacing.xs : spacing.lg)
            .frame(minHeight: style.minHeight)
        }
        .accessibilityElement(children: .contain)
        .checkContrast("Snackbar") { [paint] in
            [.init("content on container", paint.content, on: paint.container, need: .text)]
        }
    }

    private func control(
        shape: PantrixShape,
        tag: String,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> some View
    ) -> some View {
        let theme = around.theme
        return Button(action: action, label: label)
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .padding(theme.spacing.xs)
                        .background { PressCover(state: state, ink: paint.content, shape: shape) }
                        .focusRing(
                            state.isFocused,
                            shape: shape,
                            color: paint.content,
                            width: theme.platform.focusRingWidth
                        )
                        .minTouchTarget(theme.platform.minTouchTarget)
                }
            )
            .pantrixTestTag(around.tag(tag, snackbar.tagKey))
    }
}
