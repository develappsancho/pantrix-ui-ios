import PantrixFoundation
import SwiftUI

/// What the layer of an overlay does with presses, with the keyboard and with a screen reader.
struct OverlayBehaviour {
    var presses: LayerPresses
    /// Whether a screen reader is kept in the layer, and what stands under it cannot be reached.
    var isModal = true
    /// Whether the layer takes the keyboard from what is under it as it opens.
    var takesKeyboard = true
    /// What the Escape key and a screen reader's own way out do, or nil for an overlay they do not close.
    var onEscape: (() -> Void)?
}

extension View {
    /// Shows an overlay over the window, and lets it leave before it is taken away.
    ///
    /// - Parameters:
    ///   - isShown: Whether the overlay is open.
    ///   - leaving: How long it takes to leave.
    ///   - behaviour: What it does with presses, the keyboard and a screen reader, by whether it is still open: one on
    ///     its way out is in no one's way.
    ///   - content: Draws the overlay in the whole window, by whether it stands in its place: it is not there yet as it
    ///     is drawn for the first time, and not any more once it leaves.
    func overlayLayer(
        isShown: Bool,
        leaving: TimeInterval,
        behaviour: OverlayBehaviour,
        @ViewBuilder content: @escaping (_ isInPlace: Bool) -> some View
    ) -> some View {
        modifier(OverlayLayer(isShown: isShown, leaving: leaving, behaviour: behaviour, layer: content))
    }
}

private struct OverlayLayer<Layer: View>: ViewModifier {
    let isShown: Bool
    let leaving: TimeInterval
    let behaviour: OverlayBehaviour
    @ViewBuilder let layer: (Bool) -> Layer
    @State private var isPresent = false
    @Environment(\.isOfAField) private var isOfAField

    func body(content: Content) -> some View {
        content
            .windowLayer(
                isPresent: isShown || isPresent,
                presses: isShown ? behaviour.presses : .onContent(passesOutside: true),
                isModal: behaviour.isModal && isShown,
                takesKeyboard: behaviour.takesKeyboard && isShown,
                // What a field opens for itself does not: the keyboard would cover what was chosen.
                givesKeyboardBack: !isOfAField,
                onEscape: isShown ? behaviour.onEscape : nil
            ) {
                Passage(isShown: isShown, leaving: leaving, onGone: { isPresent = false }) { isInPlace in
                    if behaviour.isModal {
                        PantrixModalLayer { layer(isInPlace) }.environment(\.handsBarButtonsOver, false)
                    } else {
                        layer(isInPlace)
                    }
                }
            }
            .onChange(of: isShown, initial: true) { if isShown { isPresent = true } }
    }
}

/// The way of an overlay on to the window and off it.
private struct Passage<Content: View>: View {
    let isShown: Bool
    let leaving: TimeInterval
    let onGone: () -> Void
    @ViewBuilder let content: (Bool) -> Content
    @State private var isInPlace = false

    var body: some View {
        content(isInPlace)
            .task(id: isShown) {
                isInPlace = isShown
                guard !isShown else { return }
                if leaving > 0 { try? await Task.sleep(for: .seconds(leaving)) }
                // Shown again meanwhile, it stays.
                if !Task.isCancelled { onGone() }
            }
    }
}

extension EnvironmentValues {
    /// Whether what opens over the window is a field's own: the list of a select, the calendar of a date field.
    @Entry var isOfAField = false
}
