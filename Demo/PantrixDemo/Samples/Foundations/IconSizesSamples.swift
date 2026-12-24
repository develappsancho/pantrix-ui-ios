import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The icon size scale: icons are drawn at these five steps, the ones a screen draws itself and the components' own.
/// The components ask for their icons with a step in their styles (`PantrixIconSizeSpec`); when the theme changes the
/// scale, they all follow it.
///
/// - **Steps.** `xs` 12, `sm` 14, `md` 16, `lg` 20, `xl` 24 points. `theme.iconSizes` is the nearest theme's scale; an
///   icon given no size is at `xl`.
/// - **Density.** The density does not change the scale: an icon, like type, is part of what a control says; somebody
///   who asked for a tighter layout has not asked for smaller icons.
/// - **A step or a fixed size.** A style's icon is a step (`.medium`) or a fixed size off the scale (`.fixed(28)`);
///   `theme.iconSize(_:)` reads it on the theme's scale.
/// - **Your own scale.** `PantrixTheme(iconSizes:)` changes some of the steps or all of them; a step that is not given
///   stays at its default. `PantrixIconSizes()` is the library's own scale.
enum IconSizesSamples: DemoSamples {
    static let api = [
        "PantrixIconSizes", "PantrixIconSizeSpec", "PantrixIconSizeRole", "PantrixThemeValues.iconSize"
    ]

    static let examples = [
        DemoExample("Five steps") { IconSizeStepsSample() },
        DemoExample("Your own scale") { IconSizesOwnScaleSample() },
        DemoExample("A step or a fixed size") { IconSizesStepOrFixedSample() }
    ]
}

/// The scale's five steps, as the theme gives them: each icon is a step's size. An icon given no size is at the largest
/// step, `xl`.
private struct IconSizeStepsSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var steps: [(String, CGFloat)] {
        let sizes = theme.iconSizes
        return [("xs", sizes.xs), ("sm", sizes.sm), ("md", sizes.md), ("lg", sizes.lg), ("xl", sizes.xl)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ForEach(steps, id: \.0) { name, size in
                HStack(spacing: theme.spacing.md) {
                    PantrixText("\(name) · \(size.formatted()) pt", style: theme.typography.footnote)
                        .frame(width: 88, alignment: .leading)
                    PantrixIcon(.star, size: size)
                }
            }
        }
    }
}

/// The same components on two scales. None of them is given a size: the icon is drawn at its style's step (`xl`), the
/// tag at `sm`, the small icon button at `lg`. The first are on the library's own scale (`PantrixIconSizes()`); the
/// theme of the second makes three steps larger, `PantrixIconSizes(sm: 16, lg: 24, xl: 28)`, and the components grow
/// without doing anything else.
private struct IconSizesOwnScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: theme.spacing.lg) { parts }
            VStack(alignment: .leading, spacing: theme.spacing.lg) { parts }
        }
    }

    @ViewBuilder private var parts: some View {
        PantrixTheme(iconSizes: PantrixIconSizes()) {
            ScaledParts(title: String(localized: "The library's scale"), tagKey: "library_scale")
        }
        PantrixTheme(iconSizes: PantrixIconSizes(sm: 16, lg: 24, xl: 28)) {
            ScaledParts(title: String(localized: "Your own scale"), tagKey: "own_scale")
        }
    }
}

/// Three components that read their icons from the theme's scale alone.
private struct ScaledParts: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let tagKey: String

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(title, style: theme.typography.title)
                HStack(spacing: theme.spacing.md) {
                    PantrixIcon(.star)
                    PantrixTag(String(localized: "New"), icon: .star)
                    PantrixIconButton(
                        .star,
                        accessibilityLabel: String(localized: "Star"),
                        size: .small,
                        tagKey: tagKey
                    ) {}
                }
            }
            .padding(theme.spacing.lg)
            .frame(width: 230, alignment: .leading)
        }
    }
}

/// A style's icon is a step or a fixed size. The first tag's style asks for its icon at the `md` step, the second at 18
/// points, off the scale; the screen's own icon reads the theme's `lg` with `theme.iconSize(.large)`. A size the style
/// does not give is `nil`, and `??` puts another in its place.
private struct IconSizesStepOrFixedSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let asked: PantrixIconSizeSpec? = nil
        HStack(spacing: theme.spacing.md) {
            PantrixTag(String(localized: "Step"), icon: .star)
                .pantrixStyles(PantrixTagStyle(medium: PantrixTagSizeStyle(iconSize: .medium)))
            PantrixTag(String(localized: "Fixed"), icon: .star)
                .pantrixStyles(PantrixTagStyle(medium: PantrixTagSizeStyle(iconSize: .fixed(18))))
            PantrixIcon(.star, size: theme.iconSize(.large))
            PantrixIcon(.star, size: theme.iconSize(asked ?? .small))
        }
    }
}
