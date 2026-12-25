import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Accessibility helpers for the app's own control: the ones the library's components use.
///
/// - **Focus ring.** `focusRing(_:shape:color:width:)` draws the ring round the view while it has the focus, past a gap
///   as wide as the ring; `inset: true` draws it inside the edge, for a view that is clipped where it ends. Whether the
///   view has the focus is what a `@FocusState` tells. Under a modal no ring is drawn: what stands there cannot be
///   reached (`isUnderPantrixModal`).
/// - **Touch target.** `minTouchTarget(_:)` gives a control at least that much room in the layout without changing what
///   is drawn, and has it pressed in all of it: an icon of 24 points is pressed in an area of 44. The value comes from
///   the theme, `theme.platform.minTouchTarget`; the spacious density makes it larger.
enum AccessibilitySamples: DemoSamples {
    static let api = ["View.focusRing", "View.minTouchTarget"]

    static let examples = [
        DemoExample("Your own control's focus and touch target") { AccessibilityOwnControlSample() }
    ]
}

/// Your own control's focus ring and touch target. The star is 24 points; `minTouchTarget` makes it pressable in the 44
/// points a finger needs. `focusRing` draws the ring, in the theme's `focusRing` colour and as thick as
/// `theme.platform.focusRingWidth` says: 2 points, and 3 while iOS is set to more contrast.
///
/// With a keyboard attached and Full Keyboard Access turned on, come to the star with Tab: the ring shows, and the line
/// beside it says so. A press with a finger gives the star no focus, and no ring shows.
private struct AccessibilityOwnControlSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isUnderPantrixModal) private var isUnderModal
    @FocusState private var isFocused: Bool
    @State private var isStarred = false

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            Button {
                isStarred.toggle()
            } label: {
                PantrixIcon(
                    isStarred ? .starFilled : .star,
                    accessibilityLabel: isStarred ? String(localized: "Starred") : String(localized: "Not starred"),
                    size: 24,
                    tint: isStarred ? theme.colors.warning.color : theme.colors.textSecondary
                )
                .minTouchTarget(theme.platform.minTouchTarget)
            }
            .buttonStyle(PantrixPressIndication(shape: theme.shapes.full))
            .focused($isFocused)
            .focusRing(
                isFocused,
                shape: theme.shapes.full,
                color: theme.colors.focusRing,
                width: theme.platform.focusRingWidth
            )
            PantrixText(
                isFocused && !isUnderModal
                    ? String(localized: "Ring visible: yes") : String(localized: "Ring visible: no"),
                style: theme.typography.footnote
            )
        }
    }
}
