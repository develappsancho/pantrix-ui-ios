import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A small mark that stands on something else: a count, or just a dot. It tells of unread messages, of notifications
/// that are waiting, of whether a person is online. By itself it says nothing; it is read together with the icon or the
/// avatar it sits on.
///
/// - **A count or a dot.** With a `count` the badge is a pill that writes the number; without one, a dot. A number of
///   one digit sits in a circle.
/// - **A count that overflows.** A number above `maxCount` is written "99+", and the pill stops growing there.
/// - **A count written short.** `compact: true` writes the count short, by the thousand and in the theme's language:
///   "884.4K".
/// - **Zero is a count too.** Zero is drawn as "0": taking the badge away when there is nothing left to count is the
///   caller's to do. A number below zero is drawn as "0" as well.
/// - **Six tones.** `tone` fills the badge from one of the theme's roles; `colors` gives a colour that no role has.
/// - **On the corner of something.** `PantrixBadgedBox` sets the badge on a corner of its content; on round content it
///   sets it on the circle, not on the box (`overlap: .circular`).
/// - **VoiceOver.** Without an `accessibilityLabel` the badge is hidden from VoiceOver: a lone "3" read out says
///   nothing, and the number is said by the label of the element the badge sits on.
/// - **Dynamic Type.** The number is set in the theme's `caption` style and grows with the system's text size, and the
///   pill with it.
enum BadgeSamples: DemoSamples {
    static let api = [
        "PantrixBadge", "PantrixBadgedBox", "PantrixBadgeTone", "PantrixBadgeOverlap", "PantrixBadgeStyle",
        "PantrixBadgeColors"
    ]

    static let examples = [
        DemoExample("Dot and count") { BadgeDotAndCountSample() },
        DemoExample("A count that overflows") { BadgeMaxCountSample() },
        DemoExample("A count written short") { BadgeCompactSample() },
        DemoExample("Tones") { BadgeTonesSample() },
        DemoExample("On the corner of an icon") { BadgeOnAnIconSample() },
        DemoExample("On avatars") { BadgeOnAvatarsSample() },
        DemoExample("A colour and a label of its own") { BadgeOwnColorsSample() },
        DemoExample("Beside a text") { BadgeBesideTextSample() },
        DemoExample("A live dot") { BadgeLiveSample() }
    ]
}

/// Without a `count` the badge is a dot; with one it is a pill that grows wider with its number. A number of one digit
/// is a full circle, and the pill is never narrower than it is tall.
private struct BadgeDotAndCountSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixBadge()
            PantrixBadge(count: 3)
            PantrixBadge(count: 12)
            PantrixBadge(count: 128)
        }
    }
}

/// A number above `maxCount` is not written; the limit and a plus are written in its place: the default limit is 99.
/// The pill stops growing there, and does not cover the icon it sits on. The last badge's limit is 9.
private struct BadgeMaxCountSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixBadge(count: 99)
            PantrixBadge(count: 100)
            PantrixBadge(count: 2500)
            PantrixBadge(count: 12, maxCount: 9)
        }
    }
}

/// `compact: true` writes the count short, by the thousand and in the theme's language: "884.4K" in English, "884,4 B"
/// in Turkish. A count below a thousand is written whole, and `maxCount` does not cut it. A log's entries or a page's
/// views can run to billions, as on the last badge.
///
/// VoiceOver reads the `accessibilityLabel`: say the whole number in it, and the short one is not read after it.
private struct BadgeCompactSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixBadge(count: 999, compact: true)
            PantrixBadge(count: 884_400, compact: true)
            PantrixBadge(count: 1_250_000, tone: .info, compact: true)
            PantrixBadge(
                count: 3_200_000_000,
                tone: .neutral,
                accessibilityLabel: String(localized: "3,200,000,000 requests"),
                compact: true,
                tagKey: "requests"
            )
        }
    }
}

/// `tone` fills the badge with the colour of one of the theme's roles, and writes the number in the colour that reads
/// on it. The default tone is `.danger`: a badge mostly tells of something that needs looking at. The top row has a
/// number in every tone, and the one under it a dot in every tone.
private struct BadgeTonesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.md) {
            ForEach(Array(zip(PantrixBadgeTone.allCases, [1, 12, 5, 8, 120, 0])), id: \.0) { tone, count in
                PantrixBadge(count: count, tone: tone, tagKey: "tone_\(tone)")
            }
        }
        HStack(spacing: theme.spacing.md) {
            ForEach(PantrixBadgeTone.allCases, id: \.self) { PantrixBadge(tone: $0) }
        }
    }
}

/// `PantrixBadgedBox` sets the badge on a corner of its content: by default the top corner on the side where lines end.
///
/// The badge is hidden from VoiceOver; the icon's own label says the number ("Inbox, 5 unread"). When the number gets
/// down to zero no badge is put there at all: it is the caller that does this, not the badge. Raise the number with the
/// buttons: past 99 it reads "99+", and the pill grows away from the icon.
private struct BadgeOnAnIconSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var unread = 5

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixBadgedBox {
                PantrixIcon(
                    .inbox,
                    accessibilityLabel: unread > 0
                        ? String(localized: "Inbox, \(unread) unread")
                        : String(localized: "Inbox"),
                    tagKey: "inbox"
                )
            } badge: {
                if unread > 0 { PantrixBadge(count: unread, tagKey: "unread") }
            }
            PantrixButton("+1", variant: .outline, size: .small, tagKey: "one_more") { unread += 1 }
            PantrixButton("+50", variant: .outline, size: .small, tagKey: "many_more") { unread += 50 }
            PantrixButton(String(localized: "Mark as read"), variant: .text, size: .small, tagKey: "read") {
                unread = 0
            }
        }
    }
}

/// On round content the badge stands on the circle, not on the corner of the box: `overlap: .circular`. `alignment`
/// says which corner; the status dot is at the bottom, on the side where lines end.
///
/// The status dots are made larger with `PantrixBadgeStyle(dotSize: 12)`: large enough to be made out on an avatar. The
/// avatar's label says what the dot means ("İbrahim Öztürk, online"); the dot is hidden from VoiceOver.
private struct BadgeOnAvatarsSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let statusDot = PantrixBadgeStyle(dotSize: 12)

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixBadgedBox(overlap: .circular) {
                PantrixAvatar(
                    accessibilityLabel: String(localized: "Ayşe Yılmaz, 2 new messages"),
                    initials: "AY",
                    tagKey: "badged_ayse"
                )
            } badge: {
                PantrixBadge(count: 2, tagKey: "messages")
            }
            PantrixBadgedBox(alignment: .bottomTrailing, overlap: .circular) {
                PantrixAvatar(
                    accessibilityLabel: String(localized: "İbrahim Öztürk, online"),
                    initials: "İÖ",
                    tone: .info,
                    tagKey: "badged_ibrahim"
                )
            } badge: {
                PantrixBadge(tone: .success, style: statusDot, tagKey: "online")
            }
            PantrixBadgedBox(alignment: .bottomTrailing, overlap: .circular) {
                PantrixAvatar(
                    accessibilityLabel: String(localized: "ilker kaya, offline"),
                    initials: "ik",
                    tone: .success,
                    tagKey: "badged_ilker"
                )
            } badge: {
                PantrixBadge(tone: .neutral, style: statusDot, tagKey: "offline")
            }
            PantrixBadgedBox(overlap: .circular) {
                PantrixAvatar(
                    accessibilityLabel: String(localized: "Team, more than 99 new messages"),
                    icon: .person,
                    tone: .primary,
                    tagKey: "badged_team"
                )
            } badge: {
                PantrixBadge(count: 150, tagKey: "team")
            }
        }
    }
}

/// `colors` gives the badge a fill of the given colour, not of a tone: here the app's own purple, which is in none of
/// the theme's roles. Only the fields that are set change; the tone still decides the rest.
///
/// These badges stand alone, not on an icon. So they say what they mean themselves: each is given an
/// `accessibilityLabel`, and VoiceOver reads "4 new offers".
private struct BadgeOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        HStack(spacing: theme.spacing.md) {
            PantrixBadge(
                count: 3,
                accessibilityLabel: String(localized: "3 new notifications"),
                tagKey: "described"
            )
            PantrixBadge(
                count: 4,
                colors: PantrixBadgeColors(container: own.color, content: own.onColor),
                accessibilityLabel: String(localized: "4 new offers"),
                tagKey: "own_colors"
            )
        }
    }
}

/// A badge can stand on a text too. `PantrixBadgedBox` keeps the baseline of its content: in an `HStack` aligned to
/// `.firstTextBaseline` the "new" label stands on the same line as the title beside it, and the dot on the label's
/// corner.
private struct BadgeBesideTextSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Campaigns"), style: theme.typography.callout)
            PantrixBadgedBox {
                PantrixText(String(localized: "new"), style: theme.typography.footnote)
            } badge: {
                PantrixBadge(tone: .primary, tagKey: "new")
            }
        }
    }
}

/// A dot that pulses (`pulse`): the mark of something live, as a log that streams. The ring takes no room; it is not
/// drawn where the system asks for less motion. A badge with a count does not pulse.
private struct BadgeLiveSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixBadge(tone: .success, accessibilityLabel: String(localized: "Live"), pulse: true, tagKey: "live")
            PantrixText(String(localized: "The logs are streaming"))
        }
    }
}
