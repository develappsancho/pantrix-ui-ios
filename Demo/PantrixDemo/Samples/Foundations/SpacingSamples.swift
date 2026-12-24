import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The spacing scale: a screen's gaps and paddings are built from these seven steps. The components' own spacing is in
/// their styles; the scale is for the screen's own layout: a card's padding, the gap between two lines, a column's
/// margin.
///
/// - **Steps.** `none` 0, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `xxl` 32 points. `theme.spacing` is the nearest
///   theme's scale.
/// - **Density.** The theme multiplies the scale by the density (`scaled(by:)`): at the compact density each step is
///   0.85 times, at the spacious density 1.15 times; `none` stays nought.
/// - **Your own scale.** `PantrixTheme(spacing:)` changes some of the steps or all of them; a step not given keeps its
///   default. `PantrixSpacing()` is the library's own scale.
enum SpacingSamples: DemoSamples {
    static let api = ["PantrixSpacing"]

    static let examples = [
        DemoExample("Seven steps") { SpacingStepsSample() },
        DemoExample("Your own scale") { SpacingOwnScaleSample() }
    ]
}

/// The scale's seven steps, as the theme gives them: each bar is a step wide. A density scales the steps; on the
/// "Density" page the same bars grow shorter or longer inside a compact or a spacious theme.
private struct SpacingStepsSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var steps: [(String, CGFloat)] {
        let spacing = theme.spacing
        return [
            ("none", spacing.none), ("xs", spacing.xs), ("sm", spacing.sm), ("md", spacing.md), ("lg", spacing.lg),
            ("xl", spacing.xl), ("xxl", spacing.xxl)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ForEach(steps, id: \.0) { name, step in
                HStack(spacing: theme.spacing.md) {
                    PantrixText("\(name) · \(step.formatted()) pt", style: theme.typography.footnote)
                        .frame(width: 88, alignment: .leading)
                    theme.shapes.xs.fill(theme.colors.primary.color).frame(width: step, height: 12)
                }
            }
        }
    }
}

/// The same card on two scales. The card itself reads only the scale's steps, by name: its padding is `lg`, the gap
/// between its lines `sm`, the space before its button `md`. The first is on the library's own scale
/// (`PantrixSpacing()`); the theme of the second changes two steps, `PantrixSpacing(sm: 12, lg: 24)`, and the card gets
/// roomier without doing anything else.
private struct SpacingOwnScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: theme.spacing.lg) { cards }
            VStack(alignment: .leading, spacing: theme.spacing.lg) { cards }
        }
    }

    @ViewBuilder private var cards: some View {
        PantrixTheme(spacing: PantrixSpacing()) {
            SpacedCard(title: String(localized: "The library's scale"), tagKey: "library_scale")
        }
        PantrixTheme(spacing: PantrixSpacing(sm: 12, lg: 24)) {
            SpacedCard(title: String(localized: "Your own scale"), tagKey: "own_scale")
        }
    }
}

/// A card that reads its spacing from the theme's scale alone.
private struct SpacedCard: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let tagKey: String

    var body: some View {
        let spacing = theme.spacing
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: spacing.sm) {
                PantrixText(title, style: theme.typography.title)
                PantrixText(
                    String(localized: "Padding \(spacing.lg.formatted()) pt, line gap \(spacing.sm.formatted()) pt"),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
                PantrixButton(String(localized: "Open"), size: .small, tagKey: tagKey) {}.padding(.top, spacing.md)
            }
            .padding(spacing.lg)
            .frame(width: 230, alignment: .leading)
        }
    }
}
