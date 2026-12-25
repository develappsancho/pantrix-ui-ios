import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// The conventions the components follow on iOS, and the system's accessibility settings. The theme reads them itself
/// and tells the components; the app can read them from the same place.
///
/// - **The system's conventions.** `PantrixPlatform` is accessibility decisions: the smallest touch target, the focus
///   ring's width and whether it is meant for the keyboard alone. `PantrixPlatform.of(highContrast:)` gives iOS's own:
///   44 points, and a ring 2 points thick, 3 while the system asks for more contrast. `theme.platform` is the nearest
///   theme's; `PantrixTheme(platform:)` gives others to what is in it.
/// - **System settings.** Reducing motion, high contrast, telling apart by marks other than colour and the system's
///   language are in SwiftUI's environment; `PantrixLocale` makes the components' language of the last. The offset of
///   the device's clock from UTC is `PantrixClock.systemUTCOffset`.
/// - **Under a pointer.** SwiftUI gives an app on iOS no pointer shapes. What is dragged to make something larger or
///   smaller answers the pointer of a trackpad or a mouse with SwiftUI's `hoverEffect(_:)`.
enum PlatformSamples: DemoSamples {
    static let api = ["PantrixPlatform", "PantrixThemeValues.platform", "PantrixLocale", "PantrixClock.systemUTCOffset"]

    static let examples = [
        DemoExample("This device") { PlatformThisDeviceSample() },
        DemoExample("System settings") { PlatformSystemSettingsSample() },
        DemoExample("Other conventions") { PlatformOtherRulesSample() },
        DemoExample("A handle under a pointer") { PlatformResizePointerSample() }
    ]
}

/// This device: its operating system, and the conventions the components follow on it
/// (`PantrixPlatform.of(highContrast:)`). The touch target the theme says (`theme.platform`) can be another: a density
/// is chosen in this app's "Settings", and the spacious one enlarges it; the device's own does not change.
private struct PlatformThisDeviceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let device = PantrixPlatform.of(highContrast: contrast == .increased)
        let system = "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
        let ring = theme.strings.decimal(device.focusRingWidth)
        let isForTheKeyboard = device.showFocusRingOnlyForKeyboard.yesOrNo
        let themeTarget = theme.strings.decimal(theme.platform.minTouchTarget, fractionDigits: 1)
        Lines([
            String(localized: "Operating system: \(system)"),
            String(localized: "Smallest touch target: \(theme.strings.decimal(device.minTouchTarget)) pt"),
            String(localized: "Focus ring: \(ring) pt, for the keyboard alone: \(isForTheKeyboard)"),
            String(localized: "The theme's touch target: \(themeTarget) pt")
        ])
    }
}

/// The system's settings, as they are when read: reducing motion, increasing contrast, telling apart by marks other
/// than colour ("Differentiate Without Color" on iOS), the system's language and its clock's offset from UTC. All but
/// the offset are values of SwiftUI's environment: when a setting changes the lines change too.
private struct PlatformSystemSettingsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiatesWithoutColor
    @Environment(\.locale) private var locale

    var body: some View {
        let hours = PantrixClock.systemUTCOffset(Date()) / 3600
        let offset = (hours < 0 ? "" : "+") + theme.strings.decimal(hours)
        Lines([
            String(localized: "Reduce motion: \(reducesMotion.yesOrNo)"),
            String(localized: "Increase contrast: \((contrast == .increased).yesOrNo)"),
            String(localized: "Differentiate without colour: \(differentiatesWithoutColor.yesOrNo)"),
            String(localized: "The system's language: \(PantrixLocale(locale).languageTag)"),
            String(localized: "Offset from UTC: \(offset) hours")
        ])
    }
}

/// Other conventions for a part of a screen: the inner theme was given `PantrixPlatform(minTouchTarget:)`, as a screen
/// that is pressed with gloves on asks for. The components are drawn as large as before; what grows is the room a
/// finger presses them in, from 44 points to 64. Choose "Larger" and look at the room round the switch and the button.
/// The text field stays as it is: its 44 points are its style's.
private struct PlatformOtherRulesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var target: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: 44, label: String(localized: "As on iOS"), tagKey: "ios"),
                    PantrixSegmentOption(value: 64, label: String(localized: "Larger"), tagKey: "large")
                ],
                selected: $target,
                accessibilityLabel: String(localized: "Touch target"),
                tagKey: "platform"
            )
            PantrixTheme(platform: PantrixPlatform(minTouchTarget: target)) { ProfileForm() }
        }
        .frame(maxWidth: 400)
    }
}

/// A small form, which says the touch target of the theme it is in.
private struct ProfileForm: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var name = ""
    @State private var isNotified = true

    var body: some View {
        let target = theme.strings.decimal(theme.platform.minTouchTarget, fractionDigits: 1)
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(
                String(localized: "Touch target: \(target) pt"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
            PantrixTextField(text: $name, label: String(localized: "Name"), tagKey: "platform_name")
            PantrixSwitchButton(
                checked: $isNotified,
                label: String(localized: "Notifications"),
                tagKey: "platform_notify"
            )
            PantrixButton(String(localized: "Save"), tagKey: "platform_save") {}
        }
    }
}

/// Making a panel wider by dragging its edge and taller by dragging its bottom edge. A strip is as wide as a finger
/// needs, `theme.platform.minTouchTarget`, though its mark is thin. On an iPad the strip answers the pointer of a
/// trackpad or a mouse with `hoverEffect(.automatic)`; under a finger there is no pointer. The shapes that say what a
/// drag will change, SwiftUI's `pointerStyle(_:)`, are not there on iOS.
///
/// VoiceOver hears each strip as a value that is turned up and down. A real handle is open to a keyboard too: the
/// handle of `PantrixListDetailScaffold(resizable: true)` is.
private struct PlatformResizePointerSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var size = CGSize(width: 240, height: 120)

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            PantrixText("\(Int(size.width)) × \(Int(size.height)) pt", style: theme.typography.footnote)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: size.width, height: size.height)
        .overlay(alignment: .trailing) {
            ResizeGrip(name: String(localized: "Width"), axis: .horizontal, range: 160...320, length: $size.width)
        }
        .overlay(alignment: .bottom) {
            ResizeGrip(name: String(localized: "Height"), axis: .vertical, range: 120...200, length: $size.height)
        }
    }
}

/// A strip along an edge with a short mark by it. Dragged, it makes the length it is given larger and smaller.
private struct ResizeGrip: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction
    /// The length as the drag began.
    @State private var before: CGFloat?
    let name: String
    let axis: Axis
    let range: ClosedRange<CGFloat>
    @Binding var length: CGFloat

    var body: some View {
        let isAcross = axis == .horizontal
        let room = theme.platform.minTouchTarget
        Capsule()
            .fill(theme.colors.textSecondary)
            .frame(width: isAcross ? 4 : 24, height: isAcross ? 24 : 4)
            .padding(theme.spacing.xs)
            .frame(
                width: isAcross ? room : nil,
                height: isAcross ? nil : room,
                alignment: isAcross ? .trailing : .bottom
            )
            .frame(maxWidth: isAcross ? nil : .infinity, maxHeight: isAcross ? .infinity : nil)
            .contentShape(.rect)
            .hoverEffect(.automatic)
            .gesture(drag)
            .accessibilityElement()
            .accessibilityLabel(name)
            .accessibilityValue(String(localized: "\(Int(length)) points"))
            .accessibilityAdjustableAction { set(length + ($0 == .increment ? 16 : -16)) }
    }

    private var drag: some Gesture {
        // Measured on the screen: the strip itself moves with the edge.
        DragGesture(minimumDistance: 2, coordinateSpace: .global)
            .onChanged { drag in
                let start = before ?? length
                before = start
                // In a language read from the right the panel's end is its left edge; the panel grows to the left.
                let across = direction == .rightToLeft ? -drag.translation.width : drag.translation.width
                set(start + (axis == .horizontal ? across : drag.translation.height))
            }
            .onEnded { _ in before = nil }
    }

    private func set(_ wanted: CGFloat) { length = min(max(wanted, range.lowerBound), range.upperBound) }
}

/// Small lines one under another.
private struct Lines: View {
    @Environment(\.pantrixTheme) private var theme
    private let lines: [String]

    init(_ lines: [String]) { self.lines = lines }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            ForEach(lines, id: \.self) { PantrixText($0, style: theme.typography.footnote) }
        }
    }
}

extension Bool {
    /// "yes" or "no".
    fileprivate var yesOrNo: String { self ? String(localized: "yes") : String(localized: "no") }
}
