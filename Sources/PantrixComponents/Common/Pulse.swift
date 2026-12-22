import PantrixFoundation
import SwiftUI

/// A ring that grows out from behind a mark and fades, again and again: what says that something is going on now. It
/// does not move while the system asks for less motion, and is not drawn then.
struct Pulse: View {
    let color: Color
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if !theme.motion.reduceMotion {
            TimelineView(.animation) { time in
                let turn = time.date.timeIntervalSinceReferenceDate / Self.secondsAPulse
                let grown = Self.curve.value(at: turn.truncatingRemainder(dividingBy: 1))
                Circle().fill(color)
                    .opacity(0.5 * (1 - grown))
                    .scaleEffect(1 + grown * 1.4)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private static let secondsAPulse = 1.6
    /// Quick to start, gentle to stop.
    private static let curve = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0, y: 0),
        endControlPoint: UnitPoint(x: 0.2, y: 1)
    )
}
