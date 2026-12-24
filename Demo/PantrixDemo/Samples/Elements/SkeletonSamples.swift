import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A pale block that stands in for content that has not arrived yet: the lines of a paragraph that is loading, an
/// avatar's circle, an image's rectangle. It shows the shape and the place of the content to come ahead of time; a
/// fainter band moving across it says something is loading.
///
/// It is two components: `PantrixSkeleton` is a single block, `PantrixSkeletonText` the lines of a paragraph. The
/// placeholder for a whole card is a component of its own: `PantrixCardSkeleton`.
///
/// - **The caller gives the size.** `PantrixSkeleton` has no size of its own: it is given with `.frame`, the size of
///   the content it stands in for.
/// - **Shape.** `shape` is the block's corners. Its default is the theme's smallest rounding (`shapes.xs`); in place of
///   an avatar, `shapes.full` draws a circle.
/// - **Lines.** `PantrixSkeletonText` draws as many lines as `lines` says. The last line is shorter than the others:
///   the block reads as a paragraph. `lineHeight` is the height of the lines.
/// - **Band.** A fainter band moves across the block, from one end to the other and back. When the system asks for
///   reduced motion there is no band, and the block is in its own colour alone.
/// - **Colours.** `PantrixSkeletonColors` is two colours: the block's own (`base`) and the band that moves across it
///   (`highlight`). A colour that is left out stays the theme's role: `disabledContent` and `divider`.
/// - **On a fill.** A skeleton does not look at the content colour around it: on a fill that is not one of the theme's
///   grounds, the caller gives its colours.
/// - **Screen reader.** Every skeleton says its `accessibilityLabel`; the default is "Loading" in the theme's language.
///   `PantrixSkeletonText` says it once for all its lines.
/// - **Announcing once.** In a placeholder made of several skeletons the parent around them says once that it is
///   loading: `.accessibilityElement(children: .ignore)` silences the parts, and its `accessibilityLabel` names the
///   whole.
enum SkeletonSamples: DemoSamples {
    static let api = ["PantrixSkeleton", "PantrixSkeletonText", "PantrixSkeletonColors"]

    static let examples = [
        DemoExample("In place of a paragraph") { SkeletonParagraphSample() },
        DemoExample("In its own colour") { SkeletonOwnColorsSample() },
        DemoExample("A single block and its shape") { SkeletonShapesSample() },
        DemoExample("Line height") { SkeletonLineHeightSample() },
        DemoExample("A row announced once") { SkeletonAnnouncedOnceSample() },
        DemoExample("On a fill") { SkeletonOnAFillSample() },
        DemoExample("Until the content arrives") { SkeletonUntilContentArrivesSample() }
    ]
}

/// At its plainest: three lines standing in for a paragraph that is loading. `lines` is the number of lines; the last
/// line is shorter than the others, so the block reads as a paragraph.
///
/// The band that moves across them says something is loading; when the system asks for reduced motion there is no band.
/// VoiceOver says "Loading" once for the three lines.
private struct SkeletonParagraphSample: View {
    var body: some View { PantrixSkeletonText(lines: 3) }
}

/// `colors` puts the skeleton in the colours it is given, not the theme's. There are two: `base` is the block's own
/// colour, `highlight` the band that moves across it. Here both are pale versions of the app's own purple: they show
/// whatever the ground is. When the system asks for reduced motion there is no band and only `base` shows.
///
/// Only a colour that is set changes; one that is left out stays the theme's role.
private struct SkeletonOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor.color
        PantrixSkeletonText(
            lines: 3,
            colors: PantrixSkeletonColors(base: own.opacity(0.35), highlight: own.opacity(0.15))
        )
    }
}

/// `PantrixSkeleton` is a single block and has no size of its own: `.frame` gives it its size, that of the content it
/// stands in for. `shape` is the block's corners.
///
/// In order: an avatar's circle (`shapes.full`), an image's rectangle (`shapes.md`), a button's pill, and a line that
/// is given no shape. The default shape is the theme's smallest rounding: `shapes.xs`.
private struct SkeletonShapesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSkeleton(shape: theme.shapes.full).frame(width: 48, height: 48)
            PantrixSkeleton(shape: theme.shapes.md).frame(width: 96, height: 64)
            PantrixSkeleton(shape: theme.shapes.full).frame(width: 88, height: 32)
            PantrixSkeleton().frame(width: 120, height: 12)
        }
    }
}

/// `lineHeight` is the height of each line; its default is `theme.spacing.md`, 12 points. It is chosen to suit the size
/// of the text it stands in for: 8 points at the top for small text, the default in the middle, and 20 at the bottom
/// for a heading. The space between the lines does not change.
private struct SkeletonLineHeightSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSkeletonText(lines: 2, lineHeight: theme.spacing.sm)
        PantrixSkeletonText(lines: 2)
        PantrixSkeletonText(lines: 2, lineHeight: 20)
    }
}

/// An avatar and two lines: the skeleton of a list row. If both parts said "Loading", VoiceOver would say it twice for
/// the same row.
///
/// `.accessibilityElement(children: .ignore)` makes the row one element and silences its parts. The row as a whole says
/// once that it is loading, in the theme's own string: `theme.strings.loading`.
private struct SkeletonAnnouncedOnceSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixSkeleton(shape: theme.shapes.full).frame(width: 40, height: 40)
            PantrixSkeletonText(lines: 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.strings.loading)
    }
}

/// A skeleton does not look at the content colour around it: on a fill that is not one of the theme's grounds, the
/// caller gives its colours. The surface here is in the `info` role's `container`.
///
/// `base` is a pale version of the colour written on that surface (`onContainer`), and `highlight` is the surface's own
/// colour: the band looks like an opening that passes through the lines.
private struct SkeletonOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let info = theme.colors.info
        PantrixSurface(color: info.container) {
            PantrixSkeletonText(
                lines: 2,
                colors: PantrixSkeletonColors(base: info.onContainer.opacity(0.3), highlight: info.container)
            )
            .padding(theme.spacing.lg)
        }
    }
}

/// A skeleton resembles the content it stands in for: a circle of the same size in place of the avatar, two lines in
/// place of two lines of text. Press the button: the content arrives and takes the skeleton's place. The caller decides
/// which of the two is drawn.
///
/// While it loads, the circle is hidden from VoiceOver; the lines beside it say "Loading" once. The lines' tag
/// (`tagKey`) is what a test waits on: once `SkeletonText_profile` is gone, the content has arrived.
private struct SkeletonUntilContentArrivesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoading = true

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            if isLoading {
                PantrixSkeleton(shape: theme.shapes.full)
                    .frame(width: 40, height: 40)
                    .accessibilityHidden(true)
                PantrixSkeletonText(lines: 2, tagKey: "profile")
            } else {
                PantrixAvatar(accessibilityLabel: nil, initials: "AY", size: 40)
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText(String(localized: "Ayşe Yılmaz"), tagKey: "profile_name")
                    PantrixText(
                        String(localized: "Design team"),
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                }
            }
        }
        PantrixButton(
            isLoading ? String(localized: "Bring in the content") : String(localized: "Reload"),
            variant: .outline,
            size: .small,
            tagKey: "toggle_profile"
        ) {
            isLoading.toggle()
        }
    }
}
