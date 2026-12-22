import SwiftUI

/// Shows a press by a light cover over what is pressed: black in a light theme, white in a dark one.
///
/// It is a button's style, for something of an app's own that is pressed as the library's cards and rows are:
/// `Button { … } label: { … }.buttonStyle(PantrixPressIndication())`.
public struct PantrixPressIndication: ButtonStyle {
    private let pressColor: Color?
    private let pressAlpha: Double
    private let shape: PantrixShape

    /// - Parameters:
    ///   - pressColor: The cover's colour, or nil for the one of the theme's tone.
    ///   - pressAlpha: How much of what is pressed the cover hides.
    ///   - shape: The shape of what is pressed.
    public init(pressColor: Color? = nil, pressAlpha: Double = 0.1, shape: PantrixShape = .rectangle) {
        self.pressColor = pressColor
        self.pressAlpha = pressAlpha
        self.shape = shape
    }

    /// Draws the button's `configuration` with the cover over it.
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(
            PressCover(isPressed: configuration.isPressed, color: pressColor, opacity: pressAlpha, shape: shape)
        )
    }
}

struct PressCover: ViewModifier {
    let isPressed: Bool
    let color: Color?
    let opacity: Double
    let shape: PantrixShape
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content
            .contentShape(shape)
            .overlay {
                shape.fill(color ?? (theme.isDark ? .white : .black))
                    .opacity(isPressed ? opacity : 0)
                    .animation(theme.motion.animation(theme.motion.fast), value: isPressed)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}
