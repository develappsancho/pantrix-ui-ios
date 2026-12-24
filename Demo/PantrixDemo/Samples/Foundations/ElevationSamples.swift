import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The elevation scale: how far a surface stands out from what is under it, by its shadow. A card, a menu, a dialog
/// stands at a step of this scale; the app's own surface takes its step from here too.
///
/// - **Steps.** `none` 0, `sm` 1, `md` 2, `lg` 4, `xl` 8 points. `theme.elevation` is the nearest theme's scale.
/// - **Your own scale.** `PantrixTheme(elevation:)` changes the steps; a step not given keeps its default.
///   `PantrixElevation()` is the library's own scale.
/// - **Density.** Density does not scale shadows: a compact screen is a screen with less air, not one with shallower
///   shadows.
enum ElevationSamples: DemoSamples {
    static let api = ["PantrixElevation"]

    static let examples = [
        DemoExample("Five steps") { ElevationStepsSample() },
        DemoExample("Your own scale") { ElevationOwnScaleSample() }
    ]
}

/// The scale's five steps: each square is a `PantrixSurface` at one step's elevation.
private struct ElevationStepsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let elevation = theme.elevation
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: theme.spacing.lg)], spacing: theme.spacing.lg) {
            ElevationSwatch(name: "none", elevation: elevation.none)
            ElevationSwatch(name: "sm", elevation: elevation.sm)
            ElevationSwatch(name: "md", elevation: elevation.md)
            ElevationSwatch(name: "lg", elevation: elevation.lg)
            ElevationSwatch(name: "xl", elevation: elevation.xl)
        }
    }
}

/// The same two surfaces on two scales. The surfaces read their elevation by name, `md` and `xl`. The first two are on
/// the library's own scale (`PantrixElevation()`); the theme of the others doubles the steps, and the surfaces stand
/// out more.
private struct ElevationOwnScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            PantrixTheme(elevation: PantrixElevation()) { TwoSteps() }
            PantrixTheme(elevation: PantrixElevation(sm: 2, md: 4, lg: 8, xl: 16)) { TwoSteps() }
        }
    }
}

private struct TwoSteps: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            ElevationSwatch(name: "md", elevation: theme.elevation.md)
            ElevationSwatch(name: "xl", elevation: theme.elevation.xl)
        }
    }
}

/// An elevation's specimen: a surface at it, with the step's name and its measure inside.
private struct ElevationSwatch: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let elevation: CGFloat

    var body: some View {
        PantrixSurface(elevation: elevation) {
            PantrixText("\(name)\n\(elevation.formatted()) pt", style: theme.typography.footnote)
                .frame(width: 88, height: 88)
        }
    }
}
