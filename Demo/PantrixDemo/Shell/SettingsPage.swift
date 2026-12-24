import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The settings of the whole app, and what the device and its window are.
struct SettingsPage: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            Setting(
                title: String(localized: "Language"),
                summary: String(
                    localized: """
                        The app's language: the shell's texts, the pages and the examples change together. What the \
                        components say by themselves follows it too. The app opens in the device's language.
                        """
                )
            ) {
                PantrixSegmentButton(
                    options: DemoLanguage.allCases.map {
                        PantrixSegmentOption(value: $0, label: $0.title, tagKey: "\($0)")
                    },
                    selected: $settings.language,
                    accessibilityLabel: String(localized: "Language"),
                    tagKey: "language"
                )
            }
            Setting(
                title: String(localized: "Theme"),
                summary: String(
                    localized: """
                        "System" follows the device's light or dark mode. The colours come from the theme's roles: a \
                        component knows its role, not its colour, and changes by itself when the theme does.
                        """
                )
            ) {
                PantrixSegmentButton(
                    options: DemoAppearance.allCases.map {
                        PantrixSegmentOption(value: $0, label: $0.title, tagKey: $0.rawValue)
                    },
                    selected: $settings.appearance,
                    accessibilityLabel: String(localized: "Theme"),
                    tagKey: "theme"
                )
            }
            Setting(
                title: String(localized: "Typeface"),
                summary: String(
                    localized: """
                        The type scale stays as it is and only the typeface changes: every component takes its text \
                        from the scale, so none of them has to be touched.
                        """
                )
            ) {
                PantrixSegmentButton(
                    options: DemoTypeface.allCases.map {
                        PantrixSegmentOption(value: $0, label: $0.shortTitle, tagKey: $0.rawValue)
                    },
                    selected: $settings.typeface,
                    accessibilityLabel: String(localized: "Typeface"),
                    tagKey: "typography"
                )
            }
            Setting(
                title: String(localized: "Density"),
                summary: String(
                    localized: """
                        The scale of the room inside the components and between them. Touch targets never go below \
                        the platform's smallest.
                        """
                )
            ) {
                PantrixSegmentButton(
                    options: PantrixDensity.allCases.map {
                        PantrixSegmentOption(value: $0, label: $0.title, tagKey: "\($0)")
                    },
                    selected: $settings.density,
                    // The longest of the three names has room on the narrowest phone.
                    style: PantrixSegmentButtonStyle(segmentPadding: 6),
                    accessibilityLabel: String(localized: "Density"),
                    tagKey: "density"
                )
            }
            Setting(
                title: String(localized: "Reading direction"),
                summary: String(
                    localized: """
                        In an Arabic or a Hebrew interface everything is mirrored: the start edge is on the right, \
                        and the back arrow points right. The components know start and end, not left and right.
                        """
                )
            ) {
                PantrixSwitchButton(
                    checked: $settings.isRightToLeft,
                    label: String(localized: "Right to left"),
                    supportingText: String(localized: "Draws the whole app from right to left."),
                    tagKey: "right_to_left"
                )
            }
            Setting(
                title: String(localized: "Diagnostics"),
                summary: String(
                    localized: """
                        The theme's diagnostics look for the defects only a running screen shows: one tag on two \
                        views, colours that do not read, a squeezed touch target, a blank name. What they find shows \
                        on the button at the bottom end and in the log.
                        """
                )
            ) {
                PantrixSwitchButton(
                    checked: $settings.hasDiagnostics,
                    label: String(localized: "Diagnostics on"),
                    tagKey: "diagnostics"
                )
            }
            ThisDevice()
        }
    }
}

private struct Setting<Control: View>: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let summary: String
    @ViewBuilder let control: Control

    var body: some View {
        PantrixCard(variant: .outlined) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                    PantrixText(title, style: theme.typography.callout, role: .heading(level: 2))
                    PantrixText(summary, style: theme.typography.footnote, color: theme.colors.textSecondary)
                }
                control
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct ThisDevice: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        Setting(
            title: String(localized: "This device"),
            summary: String(
                localized: """
                    The components' measures are those of a touch screen, and their layouts are chosen by the \
                    window's class.
                    """
            )
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText("iOS \(UIDevice.current.systemVersion)", style: theme.typography.footnote)
                PantrixText(
                    String(localized: "Window width: \("\(window.widthClass)")"),
                    style: theme.typography.footnote
                )
                PantrixText(
                    String(localized: "Window height: \("\(window.heightClass)")"),
                    style: theme.typography.footnote
                )
            }
        }
    }
}
