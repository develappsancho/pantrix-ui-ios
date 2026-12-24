import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A square icon, drawn in one colour. It mostly finds its colour itself: it takes the content colour of where it
/// stands, and inside a button it is drawn in the same colour as the button's label.
///
/// An icon is not a picture: its source's own colours are not used, and all of it is painted in one colour. A photo, an
/// illustration or a logo to be drawn in its own colours is a `PantrixImage`.
///
/// - **Three sources.** An icon of the library's, `.check`; one of the app's own, a `PantrixVector` made of an SVG's
///   paths; or any `Image`: one of Apple's symbols, or a shape among the app's assets. All are drawn at the same size
///   and in one colour.
/// - **Size.** `size` is the icon's width and height; left out, it is the size in the theme's `PantrixIconStyle`, the
///   icon size scale's `xl`, 24 points on Pantrix's own. The icon is drawn at this size whatever the source's own size.
/// - **Colour.** An icon given no `tint` takes the content colour of where it stands: a button's label colour, a
///   disabled control's faded colour. Where nothing gives a colour it is drawn in the theme's `onSurface` colour.
/// - **VoiceOver.** An icon given an `accessibilityLabel` is read by it. One given none is decoration, and is hidden
///   from VoiceOver: it is for an icon beside a label that already says what it is.
/// - **The library's icons.** `PantrixVector` holds the components' own icons and a few for an app's screens: drawn on
///   a 24-unit grid with a 2-unit stroke, round at its ends and corners.
/// - **Right to left.** The six icons that point back or forward mirror in a right-to-left layout: `chevronBack`,
///   `chevronForward`, `firstPage`, `lastPage`, `arrowBack` and `arrowForward`. The others are drawn the same in every
///   language.
/// - **Automation.** An icon given a `tagKey` carries the tag `Icon_<tagKey>`. An icon given no key is not tagged.
enum IconSamples: DemoSamples {
    static let api = ["PantrixIcon", "PantrixVector", "PantrixIconStyle"]

    static let examples = [
        DemoExample("A decorative icon and a named one") { IconDecorativeAndNamedSample() },
        DemoExample("Sizes") { IconSizesSample() },
        DemoExample("Tint and the colour of where it stands") { IconTintAndContentColourSample() },
        DemoExample("Three sources: the library's, your own, an image") { IconSourcesSample() },
        DemoExample("Icons that mirror in right-to-left layouts") { IconRightToLeftSample() },
        DemoExample("All the icons") { IconGallerySample() },
        DemoExample("A default size by style") { IconStyleOverrideSample() }
    ]
}

/// The least it takes: the icon alone, `PantrixIcon(.check)`. An icon given no `accessibilityLabel` is decoration.
///
/// In the first row a label beside the icon says what it is. The icon is hidden from VoiceOver, which says only
/// "Saved". The icon in the second row stands alone and carries the meaning itself: its `accessibilityLabel` is
/// "Warning", and VoiceOver reads it out. A label says what the icon means, not what it looks like.
private struct IconDecorativeAndNamedSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixIcon(.check)
            PantrixText(String(localized: "Saved"))
        }
        PantrixIcon(.warning, accessibilityLabel: String(localized: "Warning"), tagKey: "alert")
    }
}

/// `size` is the icon's width and height: 16, 20, 24, 32 and 48 points. The icon in the middle was given no size: it is
/// the size in the theme's icon style, 24 points.
///
/// An icon is drawn at this size whatever its source's own size. Its stroke is relative to its grid, 2 units in 24: it
/// grows thicker and thinner with the icon.
private struct IconSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixIcon(.star, size: 16, tagKey: "size_16")
            PantrixIcon(.star, size: 20, tagKey: "size_20")
            PantrixIcon(.star, tagKey: "size_default")
            PantrixIcon(.star, size: 32, tagKey: "size_32")
            PantrixIcon(.star, size: 48, tagKey: "size_48")
        }
    }
}

/// The first row: an icon given no colour is drawn on the page in the theme's `onSurface` colour; `tint` gives it a
/// role's colour.
///
/// None of the icons in the second row was given a `tint`. Each took the content colour of where it stands: on a
/// surface filled with `primary`, the colour that reads on that fill; inside a button, the label's colour; in a
/// disabled button, that button's faded colour.
private struct IconTintAndContentColourSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        HStack(spacing: theme.spacing.lg) {
            PantrixIcon(.info)
            PantrixIcon(.info, tint: colors.info.color)
            PantrixIcon(.success, tint: colors.success.color)
            PantrixIcon(.warning, tint: colors.warning.color)
            PantrixIcon(.error, tint: colors.danger.color)
        }
        FlowRow(spacing: theme.spacing.md) {
            PantrixSurface(color: colors.primary.color) {
                PantrixIcon(.inbox, tagKey: "on_a_fill").padding(theme.spacing.sm)
            }
            PantrixButton(String(localized: "Refresh"), tagKey: "refresh") {
            } leadingIcon: {
                PantrixIcon(.refresh)
            }
            PantrixButton(String(localized: "Refresh"), tagKey: "refresh_disabled") {
            } leadingIcon: {
                PantrixIcon(.refresh)
            }
            .disabled(true)
        }
    }
}

/// Three sources, at the same size and in the same colour. The first icon is the library's. The second is the app's
/// own: a `PantrixVector` takes what stands in the `d` of an SVG's paths, on a grid of 24 units. Its `lines` are drawn
/// two units thick, as the library's icons are, and its `fills` are filled; one that points back or forward is given
/// `isMirrored: true`.
///
/// The third and the fourth are an `Image`: one of Apple's symbols, and a picture of the app's. `PantrixIcon` paints an
/// `Image` in one colour and brings it to its own size; a bitmap is given as `Image(uiImage:)`. The landscape is
/// painted from edge to edge, and nothing of it is left but a box: an icon is made of a shape on a clear ground. The
/// last one is the same landscape drawn with `PantrixImage`: a picture keeps its own colours.
private struct IconSourcesSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// The app's own icon: a ring, and a dot in its middle.
    private static let target = PantrixVector(
        "target",
        lines: ["M12 3a9 9 0 1 0 0 18 9 9 0 1 0 0-18z"],
        fills: ["M12 9a3 3 0 1 0 0 6 3 3 0 1 0 0-6z"]
    )

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixIcon(.star, size: 32, tagKey: "vector")
            PantrixIcon(Self.target, size: 32, tagKey: "own")
            PantrixIcon(Image(systemName: "leaf"), size: 32, tagKey: "symbol")
            PantrixIcon(Image(.landscape), size: 32, tagKey: "painter")
            PantrixImage(Image(.landscape), accessibilityLabel: nil).frame(width: 32, height: 32)
        }
    }
}

/// The icons that point back or forward follow the reading direction: they mirror in a right-to-left layout. The search
/// lens and the play triangle do not: they are drawn the same in every language.
///
/// Both rows are written with the same six icons in the same order. The second row is in a right-to-left layout: the
/// icons run from right to left and the arrows point the other way, while the search and play icons are drawn as they
/// are.
private struct IconRightToLeftSample: View {
    var body: some View {
        DirectionalIcons()
        DirectionalIcons().environment(\.layoutDirection, .rightToLeft)
    }
}

/// Four icons that point back or forward, and two that are drawn the same in every language.
private struct DirectionalIcons: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixIcon(.arrowBack, accessibilityLabel: String(localized: "Back"))
            PantrixIcon(.chevronBack, accessibilityLabel: String(localized: "Previous"))
            PantrixIcon(.chevronForward, accessibilityLabel: String(localized: "Next"))
            PantrixIcon(.arrowForward, accessibilityLabel: String(localized: "Forward"))
            PantrixIcon(.search, accessibilityLabel: String(localized: "Search"))
            PantrixIcon(.play, accessibilityLabel: String(localized: "Play"))
        }
    }
}

/// `PantrixVector.all`, every icon of the library, by its name. The name is as it is written in code:
/// `PantrixIcon(.check)`. Those that end in `Filled` are for the destination an app is at in a navigation bar. The ones
/// with "mirrors" under them are turned round in a right-to-left layout; that is read from the icon itself, its
/// `isMirrored`.
///
/// As their names are written under them, the icons are decoration and are hidden from VoiceOver.
private struct IconGallerySample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let column = GridItem(.adaptive(minimum: 96), spacing: theme.spacing.sm, alignment: .top)
        LazyVGrid(columns: [column], spacing: theme.spacing.lg) {
            ForEach(PantrixVector.all, id: \.name) { icon in
                VStack(spacing: theme.spacing.xs) {
                    PantrixIcon(icon, tagKey: icon.name)
                    PantrixText(icon.name, style: theme.typography.caption, maxLines: 1)
                    if icon.isMirrored {
                        PantrixText(
                            String(localized: "mirrors"),
                            style: theme.typography.caption,
                            color: theme.colors.textSecondary
                        )
                    }
                }
            }
        }
    }
}

/// The size of an icon that is given none is in its style: `PantrixIconStyle`. `pantrixStyles(_:)` changes it for a
/// part of the screen, and the `styles` parameter of `PantrixTheme` for the whole app. Here the first icon takes its
/// size from the style, the second is given a `size`: the parameter comes before the style.
private struct IconStyleOverrideSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixIcon(.star)
            PantrixIcon(.star, size: 16)
        }
        .pantrixStyles(PantrixIconStyle(size: .fixed(32)))
    }
}
