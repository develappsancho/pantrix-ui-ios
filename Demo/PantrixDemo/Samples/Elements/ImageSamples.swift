import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// A picture: a photo, an illustration, a logo. What sets it apart from `PantrixIcon` is its colours: an icon is
/// painted in the one colour of where it stands, and a picture keeps its own.
///
/// It does not load the picture itself: it takes a ready-made `Image`, or a drawing, a `PantrixVector`.
///
/// - **Two sources.** An `Image`, from the app's assets or of a `UIImage`, or a `PantrixVector`: there is a
///   `PantrixImage` for each, and their other parameters are the same but for `interpolation`.
/// - **Its own colours.** An `Image` is not painted in the content colour around it. Only `tint` changes its colours. A
///   `PantrixVector` has no colours of its own, and is drawn in that content colour unless it is given a `tint`.
/// - **Saying something, or decorating.** `accessibilityLabel` tells VoiceOver what the picture shows. A picture that
///   only decorates says so with `accessibilityLabel: nil`, and is hidden from it.
/// - **Size.** `frame` gives the size. Given none, the picture is as large as its room lets it be, whatever its
///   source's own size.
/// - **Fitting.** `contentMode` says how the picture fits the room it is given. The default is `.fit`: the whole
///   picture shows, with its proportions kept. A picture that fills its room, `.fill`, is given both a width and a
///   height.
/// - **Alignment.** `alignment` says where in its room the picture stands; the default is its centre.
/// - **Transparency.** `alpha` draws the picture faded.
/// - **Sampling.** For an `Image`, `interpolation` says how smoothly it is drawn at another size than its own.
/// - **Automation.** A picture carries a test tag only when it is given a `tagKey`: `Image_picture` for `tagKey:
///   "picture"`.
enum ImageSamples: DemoSamples {
    static let api = ["PantrixImage"]

    static let examples = [
        DemoExample("A picture") { ImagePlainSample() },
        DemoExample("As large as its room") { ImageOwnSizeSample() },
        DemoExample("A picture that says something and a decorative one") { ImageDescribedAndDecorativeSample() },
        DemoExample("Fitting") { ImageContentScaleSample() },
        DemoExample("Alignment") { ImageAlignmentSample() },
        DemoExample("Tint and transparency") { ImageColorFilterAndAlphaSample() },
        DemoExample("From a vector: how it differs from an icon") { ImageFromAVectorSample() },
        DemoExample("From a bitmap, and sampling") { ImageFromABitmapSample() },
        DemoExample("Shape and ground") { ImageShapeAndGroundSample() },
        DemoExample("Behind content, as decoration") { ImageBehindContentSample() }
    ]
}

/// At its plainest: an `Image` and a size. The picture is drawn in its own colours and fits the square it is given,
/// keeping its proportions: four to three.
///
/// Its `accessibilityLabel` says what it shows, and VoiceOver reads it out.
private struct ImagePlainSample: View {
    var body: some View {
        PantrixImage(Image(.landscape), accessibilityLabel: String(localized: "Hills under the sun"))
            .frame(width: 96, height: 96)
    }
}

/// A picture given no size does not stay at its source's own: it takes the width of its room, and the height that its
/// proportions ask for. The room here is 400 points wide at the most, so that the picture does not grow with a large
/// window.
///
/// Press the button: the picture appears; press it again and it is hidden.
private struct ImageOwnSizeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isShown = false

    var body: some View {
        PantrixButton(
            isShown ? String(localized: "Hide picture") : String(localized: "Show picture"),
            tagKey: "toggle_image"
        ) {
            withAnimation(.easeInOut(duration: theme.motion.duration(theme.motion.normal))) { isShown.toggle() }
        }
        if isShown {
            PantrixImage(
                Image(.landscape),
                accessibilityLabel: String(localized: "Hills under the sun"),
                tagKey: "landscape"
            )
            .frame(maxWidth: 400)
        }
    }
}

/// `accessibilityLabel` tells VoiceOver what the picture shows: the first one is read as "Hills under the sun". The
/// second is given `nil`: it says it is decoration, and is hidden from VoiceOver. A picture that says something is
/// given a label; one that only decorates is given `nil`.
///
/// A picture carries a test tag only when it is given a `tagKey`: the first one's tag is `Image_picture`, and the
/// second has no tag.
private struct ImageDescribedAndDecorativeSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixImage(
                Image(.landscape),
                accessibilityLabel: String(localized: "Hills under the sun"),
                tagKey: "picture"
            )
            .frame(width: 64, height: 64)
            PantrixImage(Image(.landscape), accessibilityLabel: nil).frame(width: 64, height: 64)
        }
    }
}

/// `contentMode` says how the picture fits the room it is given. The first two rooms are the same size, 144 by 72
/// points; the picture is four to three.
///
/// `.fit` (the default) shows the whole picture, with room left at its sides. `.fill` fills the room, and the top and
/// the bottom, which overflow, are cut off. In the third room, a square, the picture is wider than its room, and
/// `.fill` cuts its sides. Neither stretches the picture: its proportions are kept in both.
private struct ImageContentScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            FittedPicture(name: ".fit", contentMode: .fit, width: 144)
            FittedPicture(name: ".fill", contentMode: .fill, width: 144)
            FittedPicture(name: ".fill", contentMode: .fill, width: 72)
        }
    }
}

/// A picture in a room 72 points high, whose ground shows what the picture leaves empty.
private struct FittedPicture: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let contentMode: ContentMode
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixImage(Image(.landscape), accessibilityLabel: nil, contentMode: contentMode)
                .frame(width: width, height: 72)
                .background(theme.colors.neutral.container)
            PantrixText(name, style: theme.typography.footnote, color: theme.colors.textSecondary)
        }
    }
}

/// `alignment` says where in its room the picture stands; the default is its centre. Here the picture fits its room
/// with `.fit` and room is left at its sides: `.leading` rests the picture against the side where a line starts, and
/// `.trailing` against the side where it ends.
///
/// In a picture that fills its room with `.fill`, `alignment` picks which part shows.
private struct ImageAlignmentSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let places: [(String, Alignment)] = [(".leading", .leading), (".center", .center), (".trailing", .trailing)]
        FlowRow(spacing: theme.spacing.lg) {
            ForEach(places, id: \.0) { name, alignment in
                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                    PantrixImage(Image(.landscape), accessibilityLabel: nil, alignment: alignment)
                        .frame(width: 144, height: 72)
                        .background(theme.colors.neutral.container)
                    PantrixText(name, style: theme.typography.footnote, color: theme.colors.textSecondary)
                }
            }
        }
    }
}

/// A picture keeps its own colours; `tint` paints all of it in one. In order: the picture itself, the picture painted
/// with `tint`, in greyscale with SwiftUI's `grayscale(1)`, and faded with `alpha: 0.4`.
///
/// A tint keeps the picture's shape alone. The landscape is painted from edge to edge, and what is left of it is a box
/// in one colour: a tint is for a drawing on a clear ground, such as a logo.
private struct ImageColorFilterAndAlphaSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixImage(Image(.landscape), accessibilityLabel: nil).frame(width: 64, height: 64)
            PantrixImage(Image(.landscape), accessibilityLabel: nil, tint: theme.colors.textSecondary)
                .frame(width: 64, height: 64)
            PantrixImage(Image(.landscape), accessibilityLabel: nil).grayscale(1).frame(width: 64, height: 64)
            PantrixImage(Image(.landscape), accessibilityLabel: nil, alpha: 0.4).frame(width: 64, height: 64)
        }
    }
}

/// A drawing with colours of its own is an SVG among the app's assets, and comes as an `Image`: the first picture. With
/// "Preserve Vector Data" turned on in the asset catalogue it is as sharp at any size.
///
/// The second `PantrixImage` takes a `PantrixVector`, a drawing in one colour, and draws it as `PantrixIcon` does: in
/// the content colour of where it stands. The star drawn as a picture and the one drawn as an icon look the same. What
/// sets them apart is the size: an icon has one from its style, and a picture takes the room it is given, to fit it or
/// to fill it. A mark beside a text is a `PantrixIcon`, and a drawing that has a place of its own on the screen a
/// `PantrixImage`. The last star is given a `tint`.
private struct ImageFromAVectorSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixImage(Image(.landscape), accessibilityLabel: String(localized: "Hills under the sun"))
                .frame(width: 48, height: 48)
            PantrixImage(.star, accessibilityLabel: String(localized: "Star, as a picture"), tagKey: "star_image")
                .frame(width: 48, height: 48)
            PantrixIcon(
                .star,
                accessibilityLabel: String(localized: "Star, as an icon"),
                size: 48,
                tagKey: "star_icon"
            )
            PantrixImage(
                .star,
                accessibilityLabel: String(localized: "Star, as a tinted picture"),
                tint: theme.ownColor.color
            )
            .frame(width: 48, height: 48)
        }
    }
}

/// A bitmap is given as `Image(uiImage:)`. `interpolation` says how smoothly it is drawn when it is drawn larger or
/// smaller than its own size.
///
/// The bitmap here is a checkerboard of eight by eight pixels, enlarged to 96 points. The first one is given `.none`:
/// the pixels stay sharp. The second has the default, `.low`: the pixels blend into each other at their edges.
private struct ImageFromABitmapSample: View {
    @Environment(\.pantrixTheme) private var theme

    /// So small that, enlarged, it shows what the interpolation does.
    private static let checkerboard: UIImage = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let side = 8
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
            for place in 0..<side * side {
                let (row, column) = place.quotientAndRemainder(dividingBy: side)
                let isDark = (row + column).isMultiple(of: 2)
                UIColor(isDark ? PantrixPalette.violet.shade600 : PantrixPalette.violet.shade100).setFill()
                context.fill(CGRect(x: column, y: row, width: 1, height: 1))
            }
        }
    }()

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixImage(
                Image(uiImage: Self.checkerboard),
                accessibilityLabel: String(localized: "Checkerboard, sharp pixels"),
                interpolation: .none,
                tagKey: "checkerboard_sharp"
            )
            .frame(width: 96, height: 96)
            PantrixImage(
                Image(uiImage: Self.checkerboard),
                accessibilityLabel: String(localized: "Checkerboard, smoothed pixels"),
                tagKey: "checkerboard_smooth"
            )
            .frame(width: 96, height: 96)
        }
    }
}

/// A picture has no parameter for a shape, a ground or a padding: modifiers give all three. Here `padding` brings the
/// picture in from the edges, `background` paints the ground, and `clipShape` cuts it.
///
/// The first is a circle (`shapes.full`), the second a square with round corners (`shapes.lg`).
private struct ImageShapeAndGroundSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            ForEach([theme.shapes.full, theme.shapes.lg], id: \.self) { shape in
                PantrixImage(Image(.landscape), accessibilityLabel: String(localized: "Hills under the sun"))
                    .padding(theme.spacing.md)
                    .frame(width: 72, height: 72)
                    .background(theme.colors.neutral.container)
                    .clipShape(shape)
            }
        }
    }
}

/// A faded picture behind a heading: it stands in the `background` of the text, and covers it with `contentMode:
/// .fill`, which cuts off what overflows. `alpha` leaves it faded behind the text.
///
/// Its `accessibilityLabel` is `nil`: it is decoration, and VoiceOver reads the text alone.
private struct ImageBehindContentSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.container, shape: theme.shapes.lg) {
            PantrixText(String(localized: "A day in the hills"), style: theme.typography.title)
                .frame(maxWidth: .infinity)
                .frame(height: 120)
                .background {
                    PantrixImage(Image(.landscape), accessibilityLabel: nil, contentMode: .fill, alpha: 0.25)
                }
        }
        .frame(maxWidth: 360)
    }
}
