import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The shape scale: how round the corners are, from square to fully round. A component's style names not a shape but a
/// step of the scale (`PantrixShapeRole`); how round the step is, the brand gives.
///
/// - **Steps.** `xs` 2, `sm` 4, `md` 8, `lg` 12, `xl` 16 points; the two ends, `none` (square) and `full` (fully
///   round), are the same on every brand. `theme.shapes` is the nearest theme's scale.
/// - **Ready scales.** `PantrixShapes.sharp` squares every step off, `PantrixShapes.pill` makes every step fully round.
///   `PantrixShapes()` is the library's own scale.
/// - **Role and shape.** `.role(_:)` is a step of the scale, and `.large` is short for one; `.fixed(_:)` is a single
///   shape off the scale. Both are a `PantrixShapeSpec`, and `theme.shape(_:)` turns it into a shape on the theme's
///   scale.
enum ShapesSamples: DemoSamples {
    static let api = [
        "PantrixShapes", "PantrixShape", "PantrixShapeRole", "PantrixShapeSpec", "PantrixThemeValues.shape"
    ]

    static let examples = [
        DemoExample("The scale") { ShapesScaleSample() },
        DemoExample("Sharp and pill") { ShapesPresetsSample() },
        DemoExample("A role's shape and a fixed one") { ShapesRoleAndFixedSample() }
    ]
}

/// The scale's seven shapes, as the theme gives them: the brand's five steps between the two ends.
private struct ShapesScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var steps: [(String, PantrixShape)] {
        let shapes = theme.shapes
        return [
            ("none", shapes.none), ("xs", shapes.xs), ("sm", shapes.sm), ("md", shapes.md), ("lg", shapes.lg),
            ("xl", shapes.xl), ("full", shapes.full)
        ]
    }

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: theme.spacing.md)], spacing: theme.spacing.md) {
            ForEach(steps, id: \.0) { name, shape in
                VStack(spacing: theme.spacing.xs) {
                    shape.fill(theme.colors.primary.container).frame(width: 56, height: 56)
                    PantrixText(name, style: theme.typography.footnote)
                }
            }
        }
    }
}

/// The same three components on three scales: the library's own (`PantrixShapes()`), `PantrixShapes.sharp` and
/// `PantrixShapes.pill`. The components were given no shape: each reads the step its style names from the theme's
/// scale. That is why the card, the text field and the tag change their corners with the brand.
private struct ShapesPresetsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: theme.spacing.lg)], spacing: theme.spacing.lg) {
            PantrixTheme(shapes: PantrixShapes()) {
                ShapedParts(title: String(localized: "Default"), tagKey: "default")
            }
            PantrixTheme(shapes: .sharp) { ShapedParts(title: "Sharp", tagKey: "sharp") }
            PantrixTheme(shapes: .pill) { ShapedParts(title: "Pill", tagKey: "pill") }
        }
    }
}

/// A card, a text field and a tag that take their shapes from the theme's scale.
private struct ShapedParts: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var query = ""
    let title: String
    let tagKey: String

    var body: some View {
        PantrixCard {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(title, style: theme.typography.title)
                PantrixTextField(
                    text: $query,
                    placeholder: String(localized: "Search"),
                    accessibilityLabel: String(localized: "Search"),
                    tagKey: tagKey
                )
                PantrixTag(String(localized: "New"), tagKey: tagKey)
            }
        }
    }
}

/// The app's own box takes its shape from the scale too. `PantrixShapeSpec.large` names a step: `theme.shape(_:)` gives
/// the nearest theme's `lg`, and it changes with the brand. A shape off the scale is given with `.fixed(_:)`: here a
/// ticket with two round corners, the same on every brand. Both are a `PantrixShapeSpec`: a component's style is given
/// one the same way.
private struct ShapesRoleAndFixedSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// A shape that is not on the scale, the same on every brand.
    private static let ticket = PantrixShapeSpec.fixed(.rounded(topLeading: 24, bottomTrailing: 24))

    var body: some View {
        let specs: [(String, PantrixShapeSpec)] = [(".large", .large), (".fixed(_:)", Self.ticket)]
        HStack(spacing: theme.spacing.md) {
            ForEach(specs, id: \.0) { name, spec in
                PantrixText(name, style: theme.typography.footnote, color: theme.colors.info.onContainer)
                    .frame(maxWidth: 160)
                    .frame(height: 72)
                    .background(theme.colors.info.container, in: theme.shape(spec))
            }
        }
    }
}
