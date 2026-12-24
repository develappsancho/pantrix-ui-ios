import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A thin line that separates content: between the rows of a list, the sections of a card, the groups of a toolbar. It
/// is drawn horizontal or vertical; a horizontal one can carry a label, like the "or" between two ways in on a sign-in
/// screen.
///
/// It is three views: `PantrixHorizontalDivider`, `PantrixVerticalDivider`, and `PantrixDivider`, which takes its
/// orientation in `orientation`.
///
/// - **Horizontal and vertical.** A horizontal line is as wide as its container, a vertical one as tall.
/// - **Label.** `label` puts a text on a horizontal line. `align` says where the text sits: at the start, in the centre
///   or at the end. At the start or the end, a short stretch of line stays on the label's side.
/// - **Thickness.** `thickness` is how thick the line is; its default is 1 point.
/// - **Dashed.** `dash` breaks the line into the dashes and gaps of a `PantrixDividerDash`, from the line's start.
/// - **Indent.** `startIndent` leaves a gap before a horizontal line and above a vertical one. It is not used on a
///   labelled line.
/// - **The colour of where it stands.** A line that is given no colour is the theme's `divider` on the theme's own
///   grounds. On a fill, where that colour would not read, it is a share of the colour that is written there: on a
///   role's surface, in a filled card, between the rows of a menu that has a colour of its own.
/// - **Its own colour.** `color` draws the line in the colour it is given. It does not change the label's colour: the
///   label is `textSecondary` on the theme's grounds, and the colour that is written there on a fill.
/// - **Screen reader.** A line without a label is decorative and hidden from VoiceOver. A labelled line's label is
///   read.
/// - **Right to left.** `.start` and a horizontal line's `startIndent` go by the side a line starts on: in a
///   right-to-left interface that is the right.
enum DividerSamples: DemoSamples {
    static let api = [
        "PantrixDivider", "PantrixHorizontalDivider", "PantrixVerticalDivider", "PantrixDividerOrientation",
        "PantrixDividerAlign", "PantrixDividerDash"
    ]

    static let examples = [
        DemoExample("Between rows") { DividerBetweenRowsSample() },
        DemoExample("Labelled") { DividerWithALabelSample() },
        DemoExample("Where the label sits") { DividerLabelAlignSample() },
        DemoExample("Thickness") { DividerThicknessSample() },
        DemoExample("Dashed") { DividerDashedSample() },
        DemoExample("Indent") { DividerStartIndentSample() },
        DemoExample("Vertical") { DividerVerticalSample() },
        DemoExample("Its orientation as a parameter") { DividerByOrientationSample() },
        DemoExample("In its own colour") { DividerOwnColorSample() },
        DemoExample("On a fill") { DividerOnAFillSample() },
        DemoExample("Right to left") { DividerRightToLeftSample() }
    ]
}

/// At its plainest: a `PantrixDivider` with no parameters. It is horizontal, as wide as its container, 1 point thick
/// and in the theme's `divider` colour. It is decorative: VoiceOver reads only the rows.
private struct DividerBetweenRowsSample: View {
    var body: some View {
        PantrixText(String(localized: "Profile"))
        PantrixDivider()
        PantrixText(String(localized: "Security"))
        PantrixDivider()
        PantrixText(String(localized: "Notifications"))
    }
}

/// `label` puts a text on the line: the line runs on both sides of the text. On a sign-in screen, the "or" between two
/// ways in is written like this.
///
/// The label is in the theme's `label` style and its secondary text colour. A labelled line is not decorative:
/// VoiceOver reads the label.
private struct DividerWithALabelSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.md) {
            PantrixButton(String(localized: "Sign in with email"), fullWidth: true, tagKey: "email") {}
            PantrixHorizontalDivider(label: String(localized: "or"))
            PantrixButton(
                String(localized: "Sign in with phone"),
                variant: .outline,
                fullWidth: true,
                tagKey: "phone"
            ) {}
        }
        .frame(maxWidth: 360)
    }
}

/// `align` says where along the line the label sits; its default is `.center`. `.start` and `.end` move the label to
/// one side, but not right up to the edge: a short stretch of line stays on that side.
private struct DividerLabelAlignSample: View {
    var body: some View {
        PantrixHorizontalDivider(label: String(localized: "Start"), align: .start)
        PantrixHorizontalDivider(label: String(localized: "Centre"), align: .center)
        PantrixHorizontalDivider(label: String(localized: "End"), align: .end)
    }
}

/// `thickness` is how thick the line is: 1 point (the default), twice that and four times that, in that order. On a
/// labelled line the lines on both sides of the text are that thick too.
private struct DividerThicknessSample: View {
    var body: some View {
        PantrixHorizontalDivider(thickness: 1)
        PantrixHorizontalDivider(thickness: 2)
        PantrixHorizontalDivider(thickness: 4)
        PantrixHorizontalDivider(label: String(localized: "Labelled"), thickness: 2)
    }
}

/// `dash` breaks the line into dashes: `PantrixDividerDash` is how long a dash and the gap after it are, the gap as
/// long as the dash unless given. The dashed rule that sets a form's actions or a list's rows apart is drawn so. The
/// dashes start at the line's start; on a labelled line both sides of the words are dashed, and a vertical line from
/// its top down.
private struct DividerDashedSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixHorizontalDivider(dash: PantrixDividerDash(3))
        PantrixHorizontalDivider(thickness: 2, dash: PantrixDividerDash(8, gap: 4))
        PantrixHorizontalDivider(label: String(localized: "Or"), dash: PantrixDividerDash(4))
        PantrixVerticalDivider(dash: PantrixDividerDash(3)).frame(height: theme.spacing.xl)
    }
}

/// `startIndent` leaves a gap before the line: the line starts level with the text, not under the icon. Here the icon
/// is 24 points and the gap to the text 16; the indent is the sum of the two, 40.
///
/// The line at the end of the list has no indent (`startIndent` is not given): the list ends there.
///
/// `startIndent` is not used on a labelled line. On a vertical line the gap is above the line.
private struct DividerStartIndentSample: View {
    var body: some View {
        DividerListRow(icon: .inbox, text: String(localized: "Inbox"))
        PantrixHorizontalDivider(startIndent: 40)
        DividerListRow(icon: .star, text: String(localized: "Starred"))
        PantrixHorizontalDivider(startIndent: 40)
        DividerListRow(icon: .folder, text: String(localized: "Archive"))
        PantrixHorizontalDivider()
    }
}

/// `PantrixVerticalDivider` is as tall as its container, so it is put where the height is known. In the top row the row
/// gives the height: `.fixedSize(horizontal: false, vertical: true)` brings the row down to the height of the text in
/// it, and the line is as tall. In the bottom row the height was given to the line itself: `theme.spacing.xl`, 24
/// points at the default density.
///
/// A vertical line carries no label and is hidden from VoiceOver.
private struct DividerVerticalSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixText(String(localized: "12 posts"))
            PantrixVerticalDivider()
            PantrixText(String(localized: "340 followers"))
            PantrixVerticalDivider()
            PantrixText(String(localized: "28 following"))
        }
        .fixedSize(horizontal: false, vertical: true)
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Bold"), variant: .text, size: .small, tagKey: "bold") {}
            PantrixButton(String(localized: "Italic"), variant: .text, size: .small, tagKey: "italic") {}
            PantrixVerticalDivider().frame(height: theme.spacing.xl)
            PantrixButton(String(localized: "Link"), variant: .text, size: .small, tagKey: "link") {}
        }
    }
}

/// `PantrixDivider` takes its orientation as a value: `.horizontal` draws a `PantrixHorizontalDivider`, `.vertical` a
/// `PantrixVerticalDivider`. Where the orientation depends on a condition, one call covers both.
///
/// Here the lines inside the two columns are horizontal, and the one between the columns is vertical. `label` and
/// `align` apply to a horizontal line only.
private struct DividerByOrientationSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.lg) {
            AddressColumn(
                title: String(localized: "Delivery address"),
                address: String(localized: "Atatürk Cad. No: 12, İzmir")
            )
            PantrixDivider(orientation: .vertical)
            AddressColumn(
                title: String(localized: "Billing address"),
                address: String(localized: "Same as delivery address")
            )
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// `color` draws the line in the colour it is given: the top one in the app's own purple, which is in none of the
/// theme's roles; the bottom one in the theme's `danger` role.
///
/// `color` paints the line alone. The label of the bottom line is still in the theme's secondary text colour.
private struct DividerOwnColorSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixHorizontalDivider(color: theme.ownColor.color, thickness: 2)
        PantrixHorizontalDivider(
            color: theme.colors.danger.color,
            label: String(localized: "Actions that cannot be undone")
        )
    }
}

/// No line here was given a colour. The theme's `divider` colour is for the theme's own grounds; on a fill the line is
/// a share of the colour that is written there (thirty per cent of it), and the label is that colour itself.
///
/// The surface at the top is in the theme's `primary` colour: the line comes from the role's `onColor`. The one below
/// is a filled card (`variant: .filled`): the line comes from the card's content colour.
private struct DividerOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.color) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText(String(localized: "Monthly plan"))
                PantrixHorizontalDivider()
                PantrixText(String(localized: "Yearly plan"))
                PantrixHorizontalDivider(label: String(localized: "or"))
                PantrixText(String(localized: "Lifetime"))
            }
            .padding(theme.spacing.lg)
        }
        PantrixCard(variant: .filled) {
            PantrixText(String(localized: "Order summary"))
            PantrixHorizontalDivider()
            PantrixText(String(localized: "Total: 240 TL"))
        }
    }
}

/// `.start` and `startIndent` go by the side a line starts on, not by the left. This example turns the reading
/// direction to right-to-left inside itself: the label sits on the right, and the second line's indent is on the right.
private struct DividerRightToLeftSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.md) {
            PantrixHorizontalDivider(label: String(localized: "Start"), align: .start)
            PantrixHorizontalDivider(startIndent: 56)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

/// A row of a list: an icon of 24 points and, 16 points after it, the row's name.
private struct DividerListRow: View {
    let icon: PantrixVector
    let text: String

    var body: some View {
        HStack(spacing: 16) {
            PantrixIcon(icon, size: 24)
            PantrixText(text)
        }
    }
}

/// An address under its title, with a line between the two.
private struct AddressColumn: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let address: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(title)
            PantrixDivider(orientation: .horizontal)
            PantrixText(address, color: theme.colors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
