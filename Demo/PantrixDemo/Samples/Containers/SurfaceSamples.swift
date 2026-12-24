import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The plainest container: it paints a colour in a shape and clips its content to that shape, with an optional border
/// one point thick and a shadow. A panel, a coloured band, the ground of a slide.
///
/// Its real work is the content colour. The library's rule is this: a fill says what colour is written on it; the
/// theme's own grounds do not. A `PantrixText` and a `PantrixIcon` inside a surface painted with a role's fill take the
/// colour that reads on that fill without being told.
///
/// - **Fill.** `color` is the surface's colour; left out, it is the theme's `surface`.
/// - **On a role's fill.** The content is drawn in `onColor` on the role's `color`, and in `onContainer` on its
///   `container`.
/// - **On the grounds.** On the theme's `surface` and its `background` the surface gives no content colour: each
///   component draws in its own default, a text in `textPrimary` and an icon in `onSurface`.
/// - **On a colour the theme does not know.** On a fill no role has, the surface gives no colour either; the colour
///   that reads on it is given with `contentColor`.
/// - **A ground inside a fill.** A ground-coloured surface that stands on a fill is a ground again: the colour the fill
///   gave its content ends there.
/// - **Shape.** `shape` sets the corners; its default is the theme's `md` shape. The content is clipped to that shape.
/// - **Border.** When `border` is given a colour, a line of one point is drawn around the surface.
/// - **Shadow.** `elevation` puts a shadow under the surface; its default is zero.
/// - **The content is in a stack.** `content` stands in a `ZStack`: the views stand one on top of another from the top
///   leading corner, and a `frame` with an `alignment` takes one elsewhere. The surface has no padding of its own.
enum SurfaceSamples: DemoSamples {
    static let api = ["PantrixSurface", "PantrixColors.contentColor", "EnvironmentValues.pantrixContentColor"]

    static let examples = [
        DemoExample("At its plainest") { SurfacePlainSample() },
        DemoExample("On a role's fill") { SurfaceOnARoleSample() },
        DemoExample("On the grounds and on a colour the theme does not know") { SurfaceOnGroundsSample() },
        DemoExample("A ground inside a fill") { SurfaceGroundOnAFillSample() },
        DemoExample("Reading the content colour") { SurfaceReadContentColorSample() },
        DemoExample("Shape and clipping") { SurfaceShapesSample() },
        DemoExample("Border") { SurfaceBorderSample() },
        DemoExample("Shadow") { SurfaceElevationSample() },
        DemoExample("The content is in a stack") { SurfaceBoxSample() }
    ]
}

/// The least there is to write: a `PantrixSurface` with its content. Its colour is the theme's `surface` and its shape
/// is the theme's `md` shape; it has no border and no shadow. The surface takes as much room as its content and has no
/// padding of its own: the padding comes from the text inside.
private struct SurfacePlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface { PantrixText(String(localized: "Default surface")).padding(theme.spacing.lg) }
    }
}

/// Where `color` is a role's fill, the surface gives its content the colour paired with that fill: `onColor` on the
/// role's `color`, `onContainer` on its `container`. The icon and the text in the rows are given no colour; both take
/// what the surface gives.
private struct SurfaceOnARoleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let primary = theme.colors.primary
        PantrixSurface(color: primary.color) {
            SurfaceLine(text: String(localized: "primary.color: what is inside is drawn in onColor"))
        }
        PantrixSurface(color: primary.container) {
            SurfaceLine(text: String(localized: "primary.container: what is inside is drawn in onContainer"))
        }
        PantrixSurface(color: theme.colors.success.container) {
            SurfaceLine(text: String(localized: "success.container: the rule is the same for every role"))
        }
    }
}

/// On the theme's own grounds, `surface` and `background`, the surface gives no content colour: each component draws in
/// its own default, a text in `textPrimary` and an icon in `onSurface`.
///
/// It is the same on a fill no role has: the theme cannot know what reads on that colour. The third surface is painted
/// in the app's own purple, and its content is again drawn in its own defaults. The fourth is given `contentColor`: on
/// a fill like this it is the caller who says what colour reads on it.
private struct SurfaceOnGroundsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        let own = theme.ownColor
        PantrixSurface(color: colors.surface, border: colors.divider) {
            SurfaceLine(text: String(localized: "surface: no content colour"))
        }
        PantrixSurface(color: colors.background, border: colors.divider) {
            SurfaceLine(text: String(localized: "background: no content colour"))
        }
        PantrixSurface(color: own.color) {
            SurfaceLine(text: String(localized: "A colour the theme does not know: no content colour"))
        }
        PantrixSurface(color: own.color, contentColor: own.onColor) {
            SurfaceLine(text: String(localized: "The same colour: contentColor given"))
        }
    }
}

/// A ground-coloured surface on a fill is a ground again. The outer surface gives its content `onColor`; the inner one
/// is the theme's `surface` and does not pass that colour on: the text inside it is drawn in `textPrimary` again, and
/// the icon in `onSurface`. The colour the fill gave would not read on that ground.
private struct SurfaceGroundOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.color) {
            VStack(alignment: .leading, spacing: 0) {
                SurfaceLine(text: String(localized: "On the fill"))
                PantrixSurface { SurfaceLine(text: String(localized: "On the inner surface: a ground again")) }
            }
            .padding(theme.spacing.md)
        }
    }
}

/// The content colour is an environment value, `\.pantrixContentColor`; something you draw yourself can read it too.
/// The dot here is a `Circle`, and takes its colour from there. On the grounds the value is nil: there the dot picks
/// its own default.
private struct SurfaceReadContentColorSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let danger = theme.colors.danger
        HStack(spacing: theme.spacing.md) {
            PantrixSurface(color: danger.color) { SurfaceDot() }
            PantrixSurface(color: danger.container) { SurfaceDot() }
            PantrixSurface(border: theme.colors.divider) { SurfaceDot() }
        }
    }
}

/// `shape` is the surface's corners: one of the theme's shapes, or a `PantrixShape` of your own, such as
/// `.rounded(20)`. The square surfaces show five of the theme's shapes; the default is `md`.
///
/// The content is clipped to the surface's shape. The band inside the bottom surface is a rectangle from edge to edge;
/// its corners were cut by the surface's `xl` shape.
private struct SurfaceShapesSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var shapes: [(String, PantrixShape)] {
        let shapes = theme.shapes
        return [
            ("none", shapes.none), ("sm", shapes.sm), ("md", shapes.md), ("xl", shapes.xl), ("full", shapes.full)
        ]
    }

    var body: some View {
        let info = theme.colors.info
        FlowRow(spacing: theme.spacing.md) {
            ForEach(shapes, id: \.0) { name, shape in
                PantrixSurface(color: info.container, shape: shape) {
                    PantrixText(name).frame(width: 72, height: 72)
                }
            }
        }
        PantrixSurface(shape: theme.shapes.xl, border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().fill(info.color).frame(height: 64)
                PantrixText(String(localized: "The surface's shape cut the band's corners"))
                    .padding(theme.spacing.lg)
            }
        }
        .frame(maxWidth: 360)
    }
}

/// When `border` is given a colour, a line of one point that follows the surface's shape is drawn around it; without
/// one there is no border. A panel's border is usually the theme's `divider` colour. The thickness does not change:
/// only the colour is given.
private struct SurfaceBorderSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixSurface(shape: theme.shapes.lg, border: colors.divider) {
            PantrixText(String(localized: "A border in the divider colour"))
                .padding(theme.spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        PantrixSurface(color: colors.primary.container, shape: theme.shapes.lg, border: colors.primary.color) {
            PantrixText(String(localized: "A fill, and a border in the role's colour"))
                .padding(theme.spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `elevation` puts a shadow under the surface, following its shape. Here are the five steps of the theme's elevation
/// scale: `theme.elevation`, from 0 to 8 points. The shadow is drawn outside the surface's bounds: it needs room around
/// the surface.
private struct SurfaceElevationSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var steps: [(String, CGFloat)] {
        let elevation = theme.elevation
        return [
            ("none", elevation.none), ("sm", elevation.sm), ("md", elevation.md), ("lg", elevation.lg),
            ("xl", elevation.xl)
        ]
    }

    var body: some View {
        FlowRow(spacing: theme.spacing.xl) {
            ForEach(steps, id: \.0) { name, depth in
                PantrixSurface(elevation: depth) { PantrixText(name).frame(width: 72, height: 72) }
            }
        }
    }
}

/// `content` stands in a `ZStack`: the views are not laid out one under another, they stand one on top of another. One
/// that is given nothing stands at the top leading corner; a `frame` that fills the surface puts it elsewhere, with its
/// `alignment`. To lay them out one under another, put a `VStack` inside.
private struct SurfaceBoxSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.neutral.container) {
            PantrixText(".topLeading").padding(theme.spacing.md)
            PantrixText(".center").frame(maxWidth: .infinity, maxHeight: .infinity)
            PantrixText(".bottomTrailing")
                .padding(theme.spacing.md)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .frame(height: 120)
    }
}

/// A row in a surface: an icon and a text. Neither is given a colour; they take the one the surface gives.
private struct SurfaceLine: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixIcon(.info)
            PantrixText(text)
        }
        .padding(theme.spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A dot in the content colour of where it stands; where nothing gave one, in the theme's `onSurface`.
private struct SurfaceDot: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixContentColor) private var contentColor

    var body: some View {
        Circle()
            .fill(contentColor ?? theme.colors.onSurface)
            .frame(width: 16, height: 16)
            .padding(theme.spacing.lg)
    }
}
