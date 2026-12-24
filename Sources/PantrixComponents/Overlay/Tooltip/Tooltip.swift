import PantrixFoundation
import SwiftUI

/// A short label that names the control it is anchored to: an icon button's name, or a label that is cut short in full.
///
/// It shows what the control already says. A screen reader reads the control itself: a tooltip is a way of showing a
/// name, not a place for anything new. Holding a finger on the control brings it up, and so does resting a pointer on
/// it. The next press puts it away, and what is pressed keeps working.
///
/// ```swift
/// PantrixTooltip(String(localized: "Refresh")) {
///     PantrixIconButton(.refresh, accessibilityLabel: String(localized: "Refresh")) { reload() }
/// }
/// ```
public struct PantrixTooltip<Anchor: View>: View {
    private var around = Surroundings()
    private let text: String
    private let side: PantrixPopoverSide
    private let enabled: Bool
    private let state: PantrixTooltipState?
    private let style: PantrixTooltipStyle?
    private let colors: PantrixTooltipColors?
    private let tagKey: String?
    private let anchor: Anchor

    /// - Parameters:
    ///   - text: What the control is called: a few words, and the ones the control itself says.
    ///   - side: The side of the control the tooltip prefers.
    ///   - enabled: Whether the tooltip comes up at all: not for a control whose name is already in view.
    ///   - state: Whether the tooltip is up, and what shows and hides it: the tooltip's own unless given.
    ///   - style: This tooltip's own changes to the theme's `PantrixTooltipStyle`.
    ///   - colors: The tooltip's own colours, in place of the theme's.
    ///   - tagKey: The tooltip's automation key: its label is `Tooltip_<tagKey>`. Without one it has no tag.
    ///   - anchor: The control the tooltip names. One with a long press of its own would have it taken from it.
    public init(
        _ text: String,
        side: PantrixPopoverSide = .top,
        enabled: Bool = true,
        state: PantrixTooltipState? = nil,
        style: PantrixTooltipStyle? = nil,
        colors: PantrixTooltipColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder anchor: () -> Anchor
    ) {
        self.text = text
        self.side = side
        self.enabled = enabled
        self.state = state
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.anchor = anchor()
    }

    public var body: some View {
        anchor.modifier(
            TooltipModifier(
                text: text,
                side: side,
                isEnabled: enabled,
                given: state,
                style: style,
                colors: colors,
                tag: around.tag("Tooltip", tagKey)
            )
        )
    }
}

/// A tooltip on what it names, for the library's own components as well.
struct TooltipModifier: ViewModifier {
    let text: String
    var side = PantrixPopoverSide.top
    var isEnabled = true
    var given: PantrixTooltipState?
    var style: PantrixTooltipStyle?
    var colors: PantrixTooltipColors?
    var tag: String?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(\.isUnderPantrixModal) private var isUnderModal
    @State private var own = PantrixTooltipState()
    @State private var pointer = PointerOver()

    private var state: PantrixTooltipState { given ?? own }

    func body(content: Content) -> some View {
        let resolved = theme.style(PantrixTooltipStyle.self, override: style)
        let paint = TooltipPaint(colors, in: theme.colors)
        let isHeard = isEnabled && !isUnderModal
        let isUp = isHeard && state.visible
        content
            .onHover { rested in pointer.over(.control, rested, rest: resolved.pointerRestMillis ?? 0, state: state) }
            .modifier(HeldPress(isOn: isHeard) { state.show() })
            .anchoredOverlay(
                isShown: isUp,
                traits: AnchoredTraits(
                    placement: AnchoredPlacement(side: side, gap: resolved.gap ?? 0, margin: resolved.margin ?? 0),
                    isLabel: true,
                    tag: tag
                ),
                onDismiss: putAway
            ) { _ in
                TooltipLabel(text: text, style: resolved, paint: paint)
                    .onHover { pointer.over(.label, $0, rest: 0, state: state) }
                    .onDisappear { pointer.labelGone() }
                    .checkName("Tooltip", name: text)
                    .checkContrast("Tooltip") {
                        [.init("content on container", paint.content, on: paint.container, need: .text)]
                    }
            }
            // In a dialog the Escape key puts the label away before the dialog.
            .background { if isUp { Color.clear.frame(width: 0, height: 0).onLayerEscape(perform: putAway) } }
            // While it is up it is the window's one tooltip: another that comes up puts it away.
            .pantrixTransient(isUp, onDismiss: putAway)
            .onChange(of: isHeard) { if !isHeard { putAway() } }
            .onChange(of: window.size) { putAway() }
    }

    private func putAway() {
        pointer.stop()
        state.dismiss()
    }
}

/// A finger held on a control. A shorter press is the control's own, and one that is held is not.
private struct HeldPress: ViewModifier {
    let isOn: Bool
    let perform: () -> Void
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content.highPriorityGesture(
            LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                theme.haptics.perform(.longPress)
                perform()
            },
            isEnabled: isOn
        )
    }
}

/// What a pointer rests on: the control, or the label it brought up.
@MainActor
final class PointerOver {
    enum Part: Hashable {
        case control
        case label
    }

    private var parts: Set<Part> = []
    private var waiting: Task<Void, Never>?

    /// Tells that the pointer came over a part, or left it. The tooltip goes once it is over neither for a moment,
    /// which leaves it the way from the one to the other.
    func over(_ part: Part, _ isOver: Bool, rest: Int, state: PantrixTooltipState) {
        guard parts.contains(part) != isOver else { return }
        if isOver { parts.insert(part) } else { parts.remove(part) }
        waiting?.cancel()
        if isOver, part == .label { return }
        waiting = Task {
            try? await Task.sleep(for: .milliseconds(isOver ? rest : 150))
            guard !Task.isCancelled else { return }
            if isOver { state.show() } else if parts.isEmpty { state.dismiss() }
        }
    }

    func labelGone() { parts.remove(.label) }

    func stop() { waiting?.cancel() }
}

/// The label itself, as it stands beside what it names.
struct TooltipLabel: View {
    let text: String
    let style: PantrixTooltipStyle
    let paint: TooltipPaint
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.accessibilityVoiceOverEnabled) private var isRead

    var body: some View {
        PantrixSurface(
            color: paint.container,
            contentColor: paint.content,
            shape: theme.shape(style.shape ?? .small),
            elevation: style.elevation ?? 0
        ) {
            HuggingFrame(maxWidth: style.maxWidth ?? .infinity) {
                PantrixText(text, style: theme.typography.caption)
                    .padding(.horizontal, style.horizontalPadding)
                    .padding(.vertical, style.verticalPadding)
            }
        }
        // The control says the same.
        .accessibilityHidden(isRead)
    }
}
