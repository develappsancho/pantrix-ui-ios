import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The picture of a person or a thing: a photograph, the initials of a name, or an icon standing for either. It stands
/// beside the name in a list's row, at the start of a comment, at the top of a profile.
///
/// An avatar is drawn and not pressed. One that opens a profile goes inside what takes the press: a button, a list's
/// row.
///
/// - **Initials, an icon or neither.** Where `initials` are given they are drawn; where they are not, the `icon` is;
///   with neither, the avatar is a plain shape filled with its tone's colour.
/// - **Photograph.** Pantrix loads no pictures. `image` is a slot: the app puts the picture there with its own loader,
///   from its assets, or as a drawing of its own. The picture is drawn over the initials: the letters show while it
///   loads and when it cannot be loaded.
/// - **Six tones.** `tone` fills the avatar with the colour of one of the theme's roles; `colors` gives a colour that
///   no role has. A tone says nothing by itself: VoiceOver reads the `accessibilityLabel`, not the colour.
/// - **Size.** `size` gives the avatar its width and height; without it they are the style's, 40 points. The initials
///   and the icon are a share of the avatar: they keep their proportion at every size.
/// - **Shape.** An avatar is a circle; `PantrixAvatarStyle(shape:)` changes its corners.
/// - **An edge and a weight.** `PantrixAvatarColors(border:)` draws an edge around the avatar, over its picture; its
///   width is the style's `borderWidth`, 1 point. The initials are set in the theme's `label` weight;
///   `PantrixAvatarStyle(initialsWeight:)` sets them heavier, as a brand's marks are.
/// - **As written.** Initials are not put in upper case. The first two letters are kept, without the spaces between
///   them.
/// - **VoiceOver.** With an `accessibilityLabel` the avatar is read as an image by that name. Given nil, it is hidden:
///   that is right for an avatar with its name written beside it. The initials are never read out.
/// - **Dynamic Type.** The initials keep their share when the system's text size is made larger, too: an avatar does
///   not grow with the text around it.
enum AvatarSamples: DemoSamples {
    static let api = ["PantrixAvatar", "PantrixAvatarTone", "PantrixAvatarStyle", "PantrixAvatarColors"]

    static let examples = [
        DemoExample("At its plainest") { AvatarPlainSample() },
        DemoExample("Beside a name") { AvatarBesideANameSample() },
        DemoExample("Tones") { AvatarTonesSample() },
        DemoExample("Sizes") { AvatarSizesSample() },
        DemoExample("Initials") { AvatarInitialsSample() },
        DemoExample("A photograph that comes later") { AvatarPhotoSample() },
        DemoExample("An avatar with an icon, and an empty one") { AvatarIconAndEmptySample() },
        DemoExample("An avatar with corners") { AvatarRoundedShapeSample() },
        DemoExample("A transparent logo") { AvatarTransparentLogoSample() },
        DemoExample("An edge and heavy letters") { AvatarEdgeAndWeightSample() },
        DemoExample("A colour of its own") { AvatarOwnColorsSample() }
    ]
}

/// The least it takes: a label for VoiceOver and initials. Its tone is `.neutral`, and its size the style's.
///
/// An avatar that stands alone takes its name from its `accessibilityLabel`: VoiceOver reads it as an image named "Ayşe
/// Yılmaz". The letters "AY" are not read out; they are what the label shortens.
private struct AvatarPlainSample: View {
    var body: some View {
        PantrixAvatar(accessibilityLabel: "Ayşe Yılmaz", initials: "AY", tagKey: "ayse")
    }
}

/// An avatar that stands beside its name has no label: `accessibilityLabel: nil`. The name is written beside it;
/// VoiceOver does not read the same name twice, and the avatar is hidden from it.
///
/// Initials are drawn as they are written, and are not put in upper case: the "ik" in the last row stays in lower case.
private struct AvatarBesideANameSample: View {
    var body: some View {
        ContactRow(
            name: "Ayşe Yılmaz",
            initials: "AY",
            lastTransfer: String(localized: "Sent yesterday: 250,00 TL"),
            tagKey: "contact_0"
        )
        ContactRow(
            name: "İbrahim Öztürk",
            initials: "İÖ",
            lastTransfer: String(localized: "Received on 3 September: 1.200,00 TL"),
            tone: .info,
            tagKey: "contact_1"
        )
        ContactRow(
            name: "ilker kaya",
            initials: "ik",
            lastTransfer: String(localized: "No transactions yet"),
            tone: .success,
            tagKey: "contact_2"
        )
    }
}

/// A person: the avatar, the name, and under it the last transfer.
private struct ContactRow: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let initials: String
    let lastTransfer: String
    var tone = PantrixAvatarTone.neutral
    let tagKey: String

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixAvatar(accessibilityLabel: nil, initials: initials, tone: tone, tagKey: tagKey)
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(name, style: theme.typography.label)
                PantrixText(lastTransfer, style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
    }
}

/// `tone` fills the avatar with the colour of one of the theme's roles, and writes the letters in the colour that reads
/// on it. The default is `.neutral`: a grey with no meaning at all.
///
/// In every tone the avatar is drawn in the role's solid colour, not in its pale `container`: a small circle of that
/// colour is lost on a light page. A tone says nothing by itself; what a colour is to mean has to be in the words
/// beside it.
private struct AvatarTonesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let initials = ["AL", "GH", "KJ", "MR", "ŞÖ", "WY"]
        HStack(spacing: theme.spacing.sm) {
            ForEach(Array(zip(PantrixAvatarTone.allCases, initials)), id: \.0) { tone, initials in
                PantrixAvatar(
                    accessibilityLabel: String(localized: "Avatar in the \("\(tone)") tone"),
                    initials: initials,
                    tone: tone,
                    tagKey: "tone_\(tone)"
                )
            }
        }
    }
}

/// `size` is the avatar's width and height: 24 points in a comment, 32 in a dense row, 40 in a row, 56 on a card, 72 on
/// a profile.
///
/// The initials are four tenths of the avatar and an icon is six tenths: the proportion stays the same whatever the
/// size, and no second style is needed.
private struct AvatarSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach([24, 32, 40, 56, 72], id: \.self) { size in
                PantrixAvatar(
                    accessibilityLabel: nil,
                    initials: "DK",
                    tone: .primary,
                    size: CGFloat(size),
                    tagKey: "size_\(size)"
                )
            }
        }
    }
}

/// Initials are drawn as they are written. They are not put in upper case: `i` becomes `İ` in Turkish and `I` in other
/// languages, and an avatar is not the place to get a name wrong. The first avatar was given "ik", and so it stayed.
///
/// The first two letters of what is given are kept, without the spaces between them: the avatar given "Ayşe Yılmaz"
/// writes "Ay", and the one given "D K" writes "DK". How a name is shortened is the app's to say, not the avatar's: the
/// app gives the letters to draw.
private struct AvatarInitialsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixAvatar(accessibilityLabel: "ilker kaya", initials: "ik", tagKey: "as_written")
            PantrixAvatar(accessibilityLabel: "Ayşe Yılmaz", initials: "Ayşe Yılmaz", tagKey: "first_two")
            PantrixAvatar(accessibilityLabel: "Deniz Kara", initials: "D K", tagKey: "without_spaces")
            PantrixAvatar(accessibilityLabel: "Zeynep", initials: "Z", tagKey: "one_letter")
        }
    }
}

/// A profile whose photograph comes later. The avatar is given its `image` slot from the start, but the slot draws
/// nothing until "Load photo" is pressed: until then the initials show. When the photograph comes it covers the
/// letters. An `AsyncImage` with a clear placeholder does the same while it loads, or when it fails.
///
/// The slot is as large as the avatar and is cut to its shape. This photograph is wider than it is tall: `contentMode:
/// .fill` has it fill the avatar, and what goes past the edge is cut. What the picture says of itself is not read: the
/// avatar's `accessibilityLabel` stands for both.
private struct AvatarPhotoSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoaded = false

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixAvatar(
                accessibilityLabel: String(localized: "Deniz Kara's profile photo"),
                initials: "DK",
                tone: .primary,
                size: 72,
                tagKey: "profile"
            ) {
                if isLoaded {
                    PantrixImage(Image(.landscape), accessibilityLabel: nil, contentMode: .fill)
                }
            }
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText("Deniz Kara", style: theme.typography.callout)
                PantrixButton(
                    isLoaded ? String(localized: "Remove photo") : String(localized: "Load photo"),
                    variant: .outline,
                    tagKey: "load_photo"
                ) {
                    isLoaded.toggle()
                }
            }
        }
    }
}

/// An avatar without initials draws its `icon`: a person, a group, a company. Like the letters, the icon is drawn in
/// the colour that reads on the tone.
///
/// The second is given neither letters nor an icon: it is a plain circle filled with its tone's colour. Its
/// `accessibilityLabel` still says its name.
private struct AvatarIconAndEmptySample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixAvatar(accessibilityLabel: String(localized: "Shared account"), icon: .person, tagKey: "shared")
            PantrixAvatar(accessibilityLabel: String(localized: "Unknown person"), tagKey: "unknown")
        }
    }
}

/// An avatar is a circle unless its style says another shape. `style` changes the style of this avatar alone:
/// `PantrixAvatarStyle(shape:)` takes the corners to a step of the theme's shape scale. Here a folder's avatar and a
/// company's are drawn with corners, by `.medium`.
///
/// Only the field that is set changes: the size and the letters' share come from the theme's style.
private struct AvatarRoundedShapeSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let rounded = PantrixAvatarStyle(shape: .medium)

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixAvatar(
                accessibilityLabel: String(localized: "Documents"),
                icon: .folder,
                tone: .info,
                style: rounded
            )
            PantrixAvatar(
                accessibilityLabel: "Pantrix A.Ş.",
                initials: "PX",
                tone: .primary,
                style: rounded,
                tagKey: "company"
            )
        }
    }
}

/// A picture that is transparent in places shows what is under it. Such a picture is given alone, without initials or
/// an icon: behind this logo there is only the tone's colour.
///
/// The logo is a drawing, a `PantrixVector`. In the `image` slot it is given the whole avatar; an `icon` takes six
/// tenths of it.
private struct AvatarTransparentLogoSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixAvatar(accessibilityLabel: String(localized: "Pantrix Travel"), tone: .primary, tagKey: "logo") {
            PantrixImage(.globe, accessibilityLabel: nil, tint: theme.colors.primary.onColor)
        }
    }
}

/// A project's mark: a picture on a card finds its place with an edge in the card's border colour.
/// `PantrixAvatarColors(border:)` gives the edge, which is drawn over the picture. A project with no picture stands as
/// its initial: here with `PantrixAvatarStyle(initialsWeight: .heavy)`, heavy as a brand's marks are. Both have the
/// corners of `.small`.
private struct AvatarEdgeAndWeightSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let mark = PantrixAvatarStyle(shape: .small, initialsWeight: .heavy)

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixAvatar(
                accessibilityLabel: String(localized: "Pantrix Travel"),
                colors: PantrixAvatarColors(border: theme.colors.border),
                style: mark,
                tagKey: "edged_logo"
            ) {
                PantrixImage(Image(.landscape), accessibilityLabel: nil, contentMode: .fill)
            }
            PantrixAvatar(
                accessibilityLabel: String(localized: "Pantrix Store"),
                initials: "P",
                tone: .primary,
                style: mark,
                tagKey: "heavy_mark"
            )
        }
    }
}

/// `colors` gives the avatar a fill of the given colour, not of a tone: a team's own colour, say, or a label's. The
/// first avatar's colour is in none of the theme's roles; both its fill and the colour of its letters are given,
/// because only whoever gives a fill the theme does not know can tell what reads on it.
///
/// The second is given a fill alone, and that fill is one of the theme's own colours, `success.container`. The letters
/// take the colour the theme pairs with that fill, without it being given.
private struct AvatarOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        HStack(spacing: theme.spacing.sm) {
            PantrixAvatar(
                accessibilityLabel: String(localized: "Design team"),
                initials: String(localized: "DT"),
                colors: PantrixAvatarColors(container: own.color, content: own.onColor),
                tagKey: "team"
            )
            PantrixAvatar(
                accessibilityLabel: String(localized: "Support team"),
                initials: String(localized: "ST"),
                colors: PantrixAvatarColors(container: theme.colors.success.container),
                tagKey: "support_team"
            )
        }
    }
}
