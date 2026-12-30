import PantrixFoundation
import SwiftUI

/// What a row of data is painted with where it is pressed: its fill, the ink of its press and its ring.
struct RowPaint {
    var fill: Color?
    let ink: Color
    let ring: Color
    var shape = PantrixShape.rectangle
}

/// Lays a row's fill behind it, and a button over the whole of that where the row is pressed.
///
/// The button stands behind what the row holds and not round it: a control in the row stays one of its own, for a
/// finger and for a screen reader. What of the row is only seen says so with `seenOnly()`, and lets a press through.
struct RowPress: ViewModifier {
    let paint: RowPaint
    /// What a screen reader is told of the row.
    let label: String
    var isSelected = false
    /// The state of a row that is a switch or a checkbox as a whole, in words, or nil for a row that is none.
    var state: String?
    let tag: String?
    let action: (() -> Void)?
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content.background {
            if let action {
                Button(action: action) { Color.clear }
                    .buttonStyle(
                        PressStyle { label, state in
                            label
                                .background(paint.fill ?? .clear, in: paint.shape)
                                .overlay { PressCover(state: state, ink: paint.ink, shape: paint.shape) }
                                .focusRing(
                                    state.isFocused,
                                    shape: paint.shape,
                                    color: paint.ring,
                                    width: theme.platform.focusRingWidth,
                                    inset: true
                                )
                                .contentShape(.rect)
                        }
                    )
                    .accessibilityLabel(label)
                    .accessibilityValue(state ?? "")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityAddTraits(state == nil ? [] : .isToggle)
                    .pantrixTestTag(tag)
            } else {
                (paint.fill ?? .clear).clipShape(paint.shape)
                    .accessibilityElement()
                    .accessibilityLabel(label)
                    .accessibilityValue(state ?? "")
                    .accessibilityAddTraits(isSelected ? [.isStaticText, .isSelected] : .isStaticText)
                    .pantrixTestTag(tag)
            }
        }
    }
}

extension View {
    /// Has a part of a row be seen alone: the row's own button is under it, and says what it says.
    func seenOnly() -> some View { allowsHitTesting(false).accessibilityHidden(true) }
}

/// A row's own press, behind what it holds: a button over the whole of it, or its fill alone where it is not pressed.
/// The row says to a screen reader what it is and does.
struct SilentPress: ViewModifier {
    let press: (() -> Void)?
    let fill: Color?
    let ink: Color
    var shape = PantrixShape.rectangle

    func body(content: Content) -> some View {
        content.background {
            if let press {
                Button(action: press) { Color.clear }
                    .buttonStyle(
                        PressStyle { label, state in
                            label
                                .background(fill ?? .clear, in: shape)
                                .overlay { PressCover(state: state, ink: ink, shape: shape) }
                                .contentShape(.rect)
                        }
                    )
                    .accessibilityHidden(true)
            } else if let fill {
                shape.fill(fill)
            }
        }
    }
}
