import Observation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Haptic feedback: a component asks not for a vibration pattern but for what it means: a selection, a switch turned on
/// or off, a success, an error. The device plays iOS's own pattern for that meaning.
///
/// - **Meanings.** `PantrixHapticType` is the name of what is said: `selection`, `toggleOn`, `toggleOff`, `success`,
///   `warning`, `error`, `impact`, `longPress`.
/// - **The system's patterns.** `PantrixSystemHaptics.system` is the device itself, and what a theme plays unless it is
///   given another. iOS has no pattern of its own for a switch: on and off are felt as a selection. `PantrixNoHaptics`
///   plays nothing.
/// - **The theme's.** `PantrixTheme(haptics:)` gives the components' haptics somewhere else: to turn them off from a
///   setting with `.noOp`, or to count them in a test. `theme.haptics` is the nearest theme's.
enum HapticsSamples: DemoSamples {
    static let api = [
        "PantrixHaptics", "PantrixHapticType", "PantrixSystemHaptics", "PantrixNoHaptics", "PantrixThemeValues.haptics"
    ]

    static let examples = [
        DemoExample("The components' haptics") { HapticsOfComponentsSample() },
        DemoExample("The app's own haptic") { HapticsOfTheAppSample() }
    ]
}

/// The haptics the components ask for. The inner theme takes a `PantrixHaptics` that plays the device's patterns but
/// keeps their name first: change the switch and the checkbox, and the line underneath says what the component asked
/// for. In the simulator the line is written, but nothing vibrates.
private struct HapticsOfComponentsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var haptics = TellingHaptics()
    @State private var isNotified = true
    @State private var hasAgreed = false

    var body: some View {
        let last = haptics.last.map { "\($0)" } ?? String(localized: "none")
        PantrixTheme(haptics: haptics) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixSwitchButton(
                    checked: $isNotified,
                    label: String(localized: "Notifications"),
                    tagKey: "haptic_notify"
                )
                PantrixCheckbox(
                    checked: $hasAgreed,
                    label: String(localized: "I accept the terms"),
                    tagKey: "haptic_agree"
                )
            }
        }
        PantrixText(
            String(localized: "Last haptic: \(last)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// Keeps the name of the last haptic that was asked for, and plays it on the device.
@Observable
private final class TellingHaptics: PantrixHaptics {
    private(set) var last: PantrixHapticType?

    func perform(_ type: PantrixHapticType) {
        last = type
        PantrixSystemHaptics.system.perform(type)
    }
}

/// The app's own haptic: when a job is done or an error happens the app asks from the same place,
/// `theme.haptics.perform(_:)`. On an iPhone each button plays the pattern of its own meaning.
private struct HapticsOfTheAppSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(PantrixHapticType.allCases, id: \.self) { type in
                let name = "\(type)"
                PantrixButton(name, variant: .outline, size: .small, tagKey: "haptic_\(name.lowercased())") {
                    theme.haptics.perform(type)
                }
            }
        }
    }
}
