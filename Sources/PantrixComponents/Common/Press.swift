import PantrixFoundation
import SwiftUI

/// What is being done with a control at this moment.
struct PressState: Hashable {
    var isPressed = false
    /// Whether a pointer is over it, on an iPad with a mouse or a trackpad.
    var isHovered = false
    /// Whether it has the keyboard's focus.
    var isFocused = false
}

/// A button that is drawn by what is being done with it, and in no way of SwiftUI's own.
struct PressStyle<Look: View>: ButtonStyle {
    /// Draws the button: its label, and what is being done with it.
    @ViewBuilder let look: (_ label: Configuration.Label, _ state: PressState) -> Look

    func makeBody(configuration: Configuration) -> some View {
        PressLook(label: configuration.label, isPressed: configuration.isPressed, look: look)
    }
}

private struct PressLook<Label: View, Look: View>: View {
    let label: Label
    let isPressed: Bool
    let look: (Label, PressState) -> Look
    @State private var isHovered = false
    @Environment(\.isFocused) private var isFocused
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        look(label, PressState(isPressed: isPressed, isHovered: isHovered && isEnabled, isFocused: isFocused))
            .onHover { isHovered = $0 }
    }
}

/// The light cover a pointer lays on a control and the stronger one a press does, in the colour of what is written on
/// it.
struct PressCover: View {
    let state: PressState
    let ink: Color
    let shape: PantrixShape
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let share = (state.isHovered ? PantrixOpacity.hover : 0) + (state.isPressed ? PantrixOpacity.press : 0)
        shape.fill(ink)
            .opacity(share)
            .animation(theme.motion.animation(theme.motion.fast), value: share)
            .allowsHitTesting(false)
    }
}

extension View {
    /// Draws a control's edge inside its outline.
    ///
    /// - Parameters:
    ///   - color: The edge's colour, or nil for none.
    ///   - width: How thick the edge is. No width is no edge.
    ///   - shape: The control's outline.
    ///   - dash: How the edge is broken into dashes, or nil for a solid one.
    func edge(_ color: Color?, width: CGFloat, in shape: PantrixShape, dash: PantrixDividerDash? = nil) -> some View {
        overlay {
            if let color, width > 0 {
                shape.inset(by: width / 2)
                    .stroke(color, style: StrokeStyle(lineWidth: width, dash: dash?.pattern ?? []))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}

/// How thick an edge is where a component's style does not say.
let hairline: CGFloat = 1
