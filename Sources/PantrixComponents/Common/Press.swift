import PantrixFoundation
import SwiftUI

/// What is being done with a control at this moment.
package struct PressState: Hashable {
    package var isPressed = false
    /// Whether a pointer is over it, on an iPad with a mouse or a trackpad.
    package var isHovered = false
    /// Whether it has the keyboard's focus.
    package var isFocused = false

    package init(isPressed: Bool = false, isHovered: Bool = false, isFocused: Bool = false) {
        self.isPressed = isPressed
        self.isHovered = isHovered
        self.isFocused = isFocused
    }
}

/// A button that is drawn by what is being done with it, and in no way of SwiftUI's own.
package struct PressStyle<Look: View>: ButtonStyle {
    /// Draws the button: its label, and what is being done with it.
    private let look: (_ label: Configuration.Label, _ state: PressState) -> Look

    package init(@ViewBuilder look: @escaping (_ label: Configuration.Label, _ state: PressState) -> Look) {
        self.look = look
    }

    package func makeBody(configuration: Configuration) -> some View {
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
    @Environment(\.pressesBeyond) private var pressesBeyond

    var body: some View {
        look(label, PressState(isPressed: isPressed, isHovered: isHovered && isEnabled, isFocused: isFocused))
            .modifier(ReachesBeyond(reach: pressesBeyond))
            .onHover { isHovered = $0 }
    }
}

/// The light cover a pointer lays on a control and the stronger one a press does, in the colour of what is written on
/// it.
package struct PressCover: View {
    private let state: PressState
    private let ink: Color
    private let shape: PantrixShape
    @Environment(\.pantrixTheme) private var theme

    package init(state: PressState, ink: Color, shape: PantrixShape) {
        self.state = state
        self.ink = ink
        self.shape = shape
    }

    package var body: some View {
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
    package func edge(
        _ color: Color?,
        width: CGFloat,
        in shape: PantrixShape,
        dash: PantrixDividerDash? = nil
    ) -> some View {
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
package let hairline: CGFloat = 1
