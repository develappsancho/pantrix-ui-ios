import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Durations and easings: how long a transition lasts and how it speeds up and slows down. Every animation of the
/// library takes its duration from here; an animation of the app's own that does too follows the system's "Reduce
/// Motion" setting by itself.
///
/// - **Durations.** `fast` 0.1, `normal` 0.2, `slow` 0.35 seconds. `theme.motion` is the nearest theme's.
/// - **Easings.** `standardEasing` is the curve of most transitions, `emphasizedEasing` that of a transition meant to
///   be noticed. `PantrixEasing` carries three curves: `standard`, `emphasized`, `linear`; `curve` is SwiftUI's
///   `UnitCurve`.
/// - **Less motion.** While `reduceMotion` is true, `duration(_:)` gives nought: transitions are skipped, a spinner or
///   a skeleton stops. A theme that is given no `motion` reads it from the system.
enum MotionSamples: DemoSamples {
    static let api = ["PantrixMotion", "PantrixEasing"]

    static let examples = [
        DemoExample("Durations and easings") { MotionDurationsAndEasingsSample() },
        DemoExample("Less motion") { MotionReducedSample() }
    ]
}

/// Three durations and three easings. Press "Play": the upper three dots go with the same easing in `fast`, `normal`
/// and `slow` time, the lower three in the same time with three easings. The duration is taken with `duration(_:)`:
/// where the system has reduced motion, the dots move to their place without waiting.
private struct MotionDurationsAndEasingsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isMoved = false

    var body: some View {
        let motion = theme.motion
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            dot("fast", motion.fast, motion.standardEasing)
            dot("normal", motion.normal, motion.standardEasing)
            dot("slow", motion.slow, motion.standardEasing)
            ForEach(PantrixEasing.allCases, id: \.self) { easing in
                MovingDot(
                    label: "\(easing) · slow",
                    isMoved: isMoved,
                    seconds: motion.duration(motion.slow),
                    easing: easing
                )
            }
            PantrixButton(
                isMoved ? String(localized: "Bring back") : String(localized: "Play"),
                variant: .outline,
                tagKey: "play"
            ) { isMoved.toggle() }
        }
    }

    private func dot(_ name: String, _ seconds: TimeInterval, _ easing: PantrixEasing) -> some View {
        MovingDot(
            label: "\(name) · \(seconds.formatted()) s",
            isMoved: isMoved,
            seconds: theme.motion.duration(seconds),
            easing: easing
        )
    }
}

/// A dot on a track, which goes to its end in a time and with an easing.
private struct MovingDot: View {
    @Environment(\.pantrixTheme) private var theme
    let label: String
    let isMoved: Bool
    let seconds: TimeInterval
    let easing: PantrixEasing

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixText(label, style: theme.typography.footnote)
            Circle()
                .fill(theme.colors.primary.color)
                .frame(width: 16, height: 16)
                .frame(width: 280, alignment: isMoved ? .trailing : .leading)
                .background(theme.colors.neutral.container, in: theme.shapes.full)
                .animation(seconds > 0 ? .timingCurve(easing.curve, duration: seconds) : nil, value: isMoved)
        }
    }
}

/// Less motion. A theme reads its motion from the system: the setting "Reduce Motion" is its `reduceMotion`. The switch
/// gives the same to an inner theme by hand, `PantrixMotion(reduceMotion: true)`: the spinner and the skeleton stop,
/// and the durations go to nought.
private struct MotionReducedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var isReducedBySystem
    @State private var isReduced = false

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(
                isReducedBySystem
                    ? String(localized: "Does the system reduce motion: yes")
                    : String(localized: "Does the system reduce motion: no"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
            PantrixSwitchButton(
                checked: $isReduced,
                label: String(localized: "Reduce motion in this section"),
                tagKey: "reduce_motion"
            )
            PantrixTheme(motion: isReduced ? PantrixMotion(reduceMotion: true) : nil) { MovingParts() }
        }
    }
}

private struct MovingParts: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let motion = theme.motion
        let (given, played) = (motion.normal.formatted(), motion.duration(motion.normal).formatted())
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(String(localized: "normal: \(given) s, played: \(played) s"), style: theme.typography.footnote)
            PantrixSpinner()
            PantrixSkeleton().frame(height: 16)
        }
    }
}
