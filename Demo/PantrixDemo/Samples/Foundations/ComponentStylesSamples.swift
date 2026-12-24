import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A component's measures and form are its style: its height, its padding, its corners, its icon's size. Each style has
/// a preset; on top of it come the brand's, the theme's and a section's, in that order. A component's own parameter
/// comes before all of them.
///
/// - **The whole app.** `PantrixTheme(styles: PantrixStyles(…))` gives the styles to everywhere in it. Each names only
///   the fields it changes: `PantrixButtonStyle(shape: .small)`.
/// - **A section.** The modifier `pantrixStyles(_:)` gives the styles to what is in it alone, on top of the outer ones.
/// - **The brand's paths.** `PantrixComponentTokenOverrides` says a brand's changes by path: `"button.shape"`,
///   `"icon.size"`. A preset carries them; `PantrixTheme(componentOverrides:)` gives them too.
/// - **Reading.** `theme.style(PantrixButtonStyle.self)` is a style as it holds at that place: the preset, the brand,
///   the theme, the section and the density together.
/// - **Your own component.** A `PantrixStyleKey` puts the app's own component in the same order: it has a preset, is
///   overridden in a theme and in a section, and scales with the density.
enum ComponentStylesSamples: DemoSamples {
    static let api = [
        "PantrixStyles", "View.pantrixStyles", "PantrixStyle", "PantrixStyleKey", "PantrixThemeValues.style",
        "PantrixComponentTokenOverrides", "PantrixOpacity"
    ]

    static let examples = [
        DemoExample("The app's styles") { ComponentStylesForTheAppSample() },
        DemoExample("A section's styles") { ComponentStylesForAPartSample() },
        DemoExample("The brand's paths") { ComponentStylesBrandPathsSample() },
        DemoExample("Your own component's style") { ComponentStylesOwnComponentSample() },
        DemoExample("The states of a control of your own") { ComponentStylesOwnStatesSample() }
    ]
}

/// Styles for the whole app: the outer `PantrixTheme` is given `styles`. Here an inner theme does the same for a
/// section: the buttons' corners are small (`.small`), the icons 28 points. No component was given a parameter; the
/// second row is the same components with their styles unchanged.
private struct ComponentStylesForTheAppSample: View {
    private let styles = PantrixStyles(PantrixButtonStyle(shape: .small), PantrixIconStyle(size: .fixed(28)))

    var body: some View {
        PantrixTheme(styles: styles) { StyledRow(tagKey: "styled") }
        StyledRow(tagKey: "plain")
    }
}

/// `pantrixStyles(_:)` gives the styles to what is in it alone, on top of the outer styles: the corners of the first
/// card are small (`.small`), and those of the second are as the theme has them.
private struct ComponentStylesForAPartSample: View {
    var body: some View {
        StyledCard(text: String(localized: "The card's corners come from this section's style"))
            .pantrixStyles(PantrixCardStyle(shape: .small))
        StyledCard(text: String(localized: "The card's corners come from the theme"))
    }
}

private struct StyledCard: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String

    var body: some View {
        PantrixCard {
            PantrixText(text, style: theme.typography.footnote, color: theme.colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A brand's changes are told by path: the first part is the style's name and the rest its field.
/// `PantrixComponentTokenOverrides` carries them as shapes, sizes, what is turned on or off (`flags`) and times
/// (`millis`); a brand's preset (`PantrixDesignPreset`) gives them so too. Here the buttons are medium round by
/// `"button.shape"`, the icons 16 points by `"icon.size"`, and the switch's thumb white in every state by
/// `"switch.thumbAlwaysLight"`. `theme.style(PantrixButtonStyle.self)` reads the style in force.
private struct ComponentStylesBrandPathsSample: View {
    /// A brand's changes, by their paths.
    private static let brand = PantrixComponentTokenOverrides(
        shapes: ["button.shape": .medium],
        dimensions: ["icon.size": 16],
        flags: ["switch.thumbAlwaysLight": true],
        millis: ["tooltip.pointerRestMillis": 100]
    )

    var body: some View {
        PantrixTheme(componentOverrides: Self.brand) { BrandedPart() }
    }
}

private struct BrandedPart: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOn = false

    var body: some View {
        let height = theme.style(PantrixButtonStyle.self).medium.height ?? 0
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            StyledRow(tagKey: "brand")
            PantrixSwitchButton(
                checked: $isOn,
                label: String(localized: "Notifications"),
                tagKey: "brand_switch"
            )
            PantrixText(
                String(localized: "A medium button's height: \(height.formatted()) pt"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
    }
}

/// The app's own component takes a style too. `PromoStyle` is a `PantrixStyleKey`: each of its fields may be left out,
/// `merged(with:)` takes what is given on top, and `scaled(by:)` multiplies its air by the density. The type itself is
/// the key: it holds the preset and reads the brand's paths (`"promo.padding"`). The component takes its style with
/// `theme.style(PromoStyle.self)`, and its shape with `theme.shape(_:)`.
///
/// The upper box is at its preset; the lower one's section turns it into a pill with `pantrixStyles(PromoStyle(…))`.
private struct ComponentStylesOwnComponentSample: View {
    var body: some View {
        Promo(text: String(localized: "Winter sale: free shipping"))
        Promo(text: String(localized: "Order today, delivered tomorrow")).pantrixStyles(PromoStyle(shape: .full))
    }
}

/// The style of the app's own announcement: its padding and its shape.
private nonisolated struct PromoStyle: PantrixStyleKey {
    var padding: CGFloat?
    var shape: PantrixShapeSpec?

    static let name = "promo"
    static let preset = PromoStyle(padding: 16, shape: .medium)

    static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PromoStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PromoStyle(padding: overrides.dimension("promo.padding"), shape: overrides.shape("promo.shape"))
    }

    func merged(with other: PromoStyle?) -> PromoStyle {
        PromoStyle(padding: other?.padding ?? padding, shape: other?.shape ?? shape)
    }

    func scaled(by scale: CGFloat) -> PromoStyle { PromoStyle(padding: padding.map { $0 * scale }, shape: shape) }
}

/// An announcement that takes its style from the theme.
private struct Promo: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String

    var body: some View {
        let style = theme.style(PromoStyle.self)
        let role = theme.colors.success
        PantrixSurface(color: role.container, shape: style.shape.map(theme.shape)) {
            PantrixText(text, color: role.onContainer).padding(style.padding ?? 0)
        }
    }
}

/// A control you draw yourself answers a pointer and a press as the library's do: `PantrixOpacity` gives the shares
/// they use. The box's content colour is laid over it by `hover` while a pointer is over it and by `press` while it is
/// pressed; its edge is `lineOnFill` of it, as the lines on a fill are. Press the box, or move a pointer over it.
private struct ComponentStylesOwnStatesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var count = 0

    var body: some View {
        Button {
            count += 1
        } label: {
            PantrixText(String(localized: "Pressed: \(count)"), color: theme.colors.primary.onContainer)
                .padding(theme.spacing.lg)
        }
        .buttonStyle(OwnPress())
        .pantrixTestTag("own_control")
    }
}

/// How the app's own control looks while it is left alone, under a pointer and under a finger.
private struct OwnPress: ButtonStyle {
    @Environment(\.pantrixTheme) private var theme
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        let role = theme.colors.primary
        let share = configuration.isPressed ? PantrixOpacity.press : isHovered ? PantrixOpacity.hover : 0
        configuration.label
            .background(role.onContainer.opacity(share))
            .background(role.container)
            .clipShape(theme.shapes.md)
            .overlay { theme.shapes.md.strokeBorder(role.onContainer.opacity(PantrixOpacity.lineOnFill)) }
            .onHover { isHovered = $0 }
    }
}

/// A row that takes its measures from the styles: two buttons and an icon.
private struct StyledRow: View {
    @Environment(\.pantrixTheme) private var theme
    let tagKey: String

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Save"), tagKey: "\(tagKey)_save") {}
            PantrixButton(String(localized: "Cancel"), variant: .outline, tagKey: "\(tagKey)_cancel") {}
            PantrixIcon(.star, accessibilityLabel: String(localized: "Star"))
        }
    }
}
