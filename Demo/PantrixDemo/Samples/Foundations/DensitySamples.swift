import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The interface density: how much air a screen has. The density multiplies the components' heights, paddings and gaps,
/// the theme's spacing scale and the page margins together; lines, borders, icons and shadows stay as they are.
///
/// - **Three densities.** `compact` 0.85, `comfortable` 1, `spacious` 1.15 times (`scale`). The default is
///   `comfortable`; a screen used with a pointer can take the compact density.
/// - **A whole theme.** `PantrixTheme(density:)` gives the density to everything in it: a settings screen or a data
///   table can be compact, a welcome screen spacious. `theme.density` is the nearest theme's.
/// - **Touch target.** The spacious density enlarges the touch target; the compact density does not shrink it.
/// - **Your own measure.** The app's own measure can be multiplied by the density too: `theme.density.scale`.
enum DensitySamples: DemoSamples {
    static let api = ["PantrixDensity"]

    static let examples = [
        DemoExample("Three densities") { DensityThreeSample() },
        DemoExample("Your own measure too") { DensityOwnMeasureSample() }
    ]
}

/// The same form at three densities. Choose a density: the inner theme gives it to the text field, the checkbox, the
/// buttons and the space between them together. Text and icons stay the same size; what changes is the air between
/// them.
private struct DensityThreeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var density = PantrixDensity.compact

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: .compact, label: String(localized: "Compact"), tagKey: "compact"),
                    PantrixSegmentOption(
                        value: .comfortable,
                        label: String(localized: "Comfortable"),
                        tagKey: "comfortable"
                    ),
                    PantrixSegmentOption(value: .spacious, label: String(localized: "Spacious"), tagKey: "spacious")
                ],
                selected: $density,
                accessibilityLabel: String(localized: "Density"),
                tagKey: "density"
            )
            PantrixTheme(density: density) { SignInForm() }
        }
        .frame(maxWidth: 400)
    }
}

private struct SignInForm: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var email = ""
    @State private var isRemembered = true

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(
                String(
                    localized: "\("\(theme.density)"): \(Int((theme.density.scale * 100).rounded()))% of the measures"
                ),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
            PantrixTextField(text: $email, label: String(localized: "E-mail"), tagKey: "density_email")
            PantrixCheckbox(
                checked: $isRemembered,
                label: String(localized: "Remember me"),
                tagKey: "density_remember"
            )
            HStack(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Sign in"), tagKey: "density_sign_in") {}
                PantrixButton(String(localized: "Cancel"), variant: .outline, tagKey: "density_cancel") {}
            }
        }
    }
}

/// The app's own row follows the density too: its height is 56 points, and `theme.density.scale` multiplies it by the
/// nearest theme's density. The first theme is compact, the second at the library's default, `comfortable`, and the
/// last spacious.
private struct DensityOwnMeasureSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.md) {
            ForEach(PantrixDensity.allCases, id: \.self) { density in PantrixTheme(density: density) { OwnRow() } }
        }
    }
}

/// A row 56 points high, scaled by the density.
private struct OwnRow: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let height = 56 * theme.density.scale
        PantrixText(
            "\(theme.density)\n\(Int(height)) pt",
            style: theme.typography.footnote,
            color: theme.colors.primary.onContainer
        )
        .padding(.horizontal, theme.spacing.sm)
        .frame(maxWidth: 120, alignment: .leading)
        .frame(height: height)
        .background(theme.colors.primary.container, in: theme.shapes.md)
    }
}
