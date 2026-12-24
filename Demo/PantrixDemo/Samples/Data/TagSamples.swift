import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A short label on a piece of data: a status, a category, a version. A tag is read: something that is removed or
/// chosen is a chip, and a count or a dot on another element is a badge.
///
/// - **Six tones.** `tone` draws the tag in one of the theme's roles: `.primary`, `.info`, `.success`, `.warning`,
///   `.danger` and the default `.neutral`. When the brand's colour changes, every tag changes with it.
/// - **Three variants.** `.soft` is the role's pale fill and the default; `.solid` is the role's full colour, for the
///   state a row is about; `.outline` has no fill, and its edge and its words are in the role's full colour. The theme
///   picks that colour to read on its grounds in both of its modes.
/// - **Icon and dot.** `icon` stands before the words, in their colour. `dot` puts a small disc in the role's full
///   colour before the words: the state a row is in. Where an icon is given, no dot is drawn.
/// - **Words, not colour.** The words carry the meaning: a red "Overdue" says the same to someone who cannot see red.
///   VoiceOver hears the tag as one thing, its words; `accessibilityLabel` takes their place.
/// - **Not pressed.** A tag that is given no `action` takes no focus, has no touch target and is lower than a chip: it
///   stands inside a row without taking it over. Given one, it is a button, for a status that opens what changes it.
/// - **Four sizes.** `size` picks the tag's height, padding, icon, dot and type: `.medium` is a row's or a cell's tag
///   and the default; `.extraSmall` and `.small` stand beside a name, a count or a role, and `.large` stands alone over
///   a pane. Each size's measures and type are in `PantrixTagStyle`.
/// - **Type.** The words are one line, set in their size's type, the theme's `footnote` in `.medium`, and are cut with
///   "…" where the room ends. A `textStyle` given goes over it: the fields it sets take the place of the size's. A
///   larger type makes the tag taller; their colour is always the tag's.
/// - **On a fill.** `.soft` and `.solid` bring their own grounds and are drawn in their role's colours everywhere. On a
///   fill that is not the theme's ground, an `.outline`'s edge and words are in what is written there.
/// - **Colours of its own.** `colors` takes the place of the tone's colours: those given are used, the rest stay the
///   tone's. A role's fill given brings the colour the theme pairs with it.
/// - **Height and shape.** A `.medium` tag is 22 points tall, against a chip's 32, and its ends are round, as iOS's own
///   labels are.
enum TagSamples: DemoSamples {
    static let api = [
        "PantrixTag", "PantrixTagTone", "PantrixTagVariant", "PantrixTagSize", "PantrixTagStyle",
        "PantrixTagSizeStyle", "PantrixTagColors"
    ]

    static let examples = [
        DemoExample("Tones and variants") { TagTonesAndVariantsSample() },
        DemoExample("Icon and dot") { TagIconsAndDotsSample() },
        DemoExample("Sizes") { TagSizesSample() },
        DemoExample("The state of a row") { TagInARowSample() },
        DemoExample("Beside a title") { TagTopicsSample() },
        DemoExample("On a fill") { TagOnAFillSample() },
        DemoExample("Colours of its own and a description of its own") { TagOwnColorsSample() },
        DemoExample("A status that opens a menu") { TagWithAMenuSample() },
        DemoExample("In its own style") { TagOwnStyleSample() },
        DemoExample("A mark of its own and a live dot") { TagMarkAndLiveSample() }
    ]
}

/// One variant to a row, six tones in each: `.soft`, `.solid` and `.outline`. Each tag's words say what its tone means;
/// the colour only backs them up.
private struct TagTonesAndVariantsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach(PantrixTagVariant.allCases, id: \.self) { variant in
            FlowRow(spacing: theme.spacing.sm) {
                ForEach(PantrixTagTone.allCases, id: \.self) { tone in
                    PantrixTag(words(of: tone), tone: tone, variant: variant, tagKey: "\(variant)_\(tone)")
                }
            }
        }
    }

    /// What a tone means, in words.
    private func words(of tone: PantrixTagTone) -> String {
        switch tone {
        case .primary: String(localized: "Featured")
        case .info: String(localized: "Info")
        case .success: String(localized: "Paid")
        case .warning: String(localized: "Expiring")
        case .danger: String(localized: "Overdue")
        case .neutral: String(localized: "Draft")
        }
    }
}

/// The icon stands before the words, in their colour, and says nothing to VoiceOver. The dot is in the role's full
/// colour and tells a state: online, outage, offline. Where both are given, the icon is drawn.
private struct TagIconsAndDotsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixTag(String(localized: "Verified"), tone: .success, icon: .check)
            PantrixTag(String(localized: "Beta"), tone: .info, icon: .info)
            PantrixTag(String(localized: "Low stock"), tone: .warning, icon: .warning)
            PantrixTag(String(localized: "Featured"), tone: .primary, variant: .solid, icon: .star)
        }
        FlowRow(spacing: theme.spacing.sm) {
            PantrixTag(String(localized: "Online"), tone: .success, dot: true, tagKey: "online")
            PantrixTag(String(localized: "Outage"), tone: .danger, variant: .solid, dot: true)
            PantrixTag(String(localized: "Offline"), dot: true)
            PantrixTag(String(localized: "Active"), tone: .success, variant: .outline, dot: true)
        }
    }
}

/// Four sizes: a state in capitals beside a name is `.extraSmall`, a role or a count `.small`, a row's tag `.medium`,
/// and one that stands alone over a pane `.large`. Each size brings its own height, icon, dot and type: the theme's
/// `caption` in the small ones, its `footnote` in `.medium` and its `label` in `.large`.
private struct TagSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixTag(String(localized: "INACTIVE"), size: .extraSmall)
            PantrixTag(String(localized: "Owner"), tone: .primary, size: .small)
            PantrixTag(String(localized: "Paid"), tone: .success, dot: true)
            PantrixTag(String(localized: "Published"), tone: .success, icon: .check, size: .large)
        }
    }
}

/// A tag's own place is at the end of a row: an invoice's state. The row does not shrink to the tag; the tag stands
/// inside it without taking it over, and is not pressed. Where a press on the row does something, the row does it.
private struct TagInARowSample: View {
    @Environment(\.pantrixTheme) private var theme

    private let invoices = [
        Invoice(number: "1042", amount: "940 ₺", state: .paid),
        Invoice(number: "1043", amount: "860 ₺", state: .due),
        Invoice(number: "1044", amount: "325 ₺", state: .overdue),
        Invoice(number: "1045", amount: "410 ₺", state: .draft)
    ]

    var body: some View {
        ForEach(invoices, id: \.number) { invoice in
            HStack(spacing: theme.spacing.md) {
                PantrixText(String(localized: "Invoice #\(invoice.number)"), maxLines: 1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                PantrixText(invoice.amount, color: theme.colors.textSecondary, maxLines: 1)
                PantrixTag(
                    invoice.state.words,
                    tone: invoice.state.tone,
                    dot: true,
                    tagKey: "state_\(invoice.number)"
                )
            }
        }
    }
}

/// An invoice: its number, its amount and its state.
private struct Invoice {
    let number: String
    let amount: String
    let state: InvoiceState
}

/// The state of an invoice: its words and its tone.
private enum InvoiceState {
    case paid, due, overdue, draft

    var words: String {
        switch self {
        case .paid: String(localized: "Paid")
        case .due: String(localized: "Due soon")
        case .overdue: String(localized: "Overdue")
        case .draft: String(localized: "Draft")
        }
    }

    var tone: PantrixTagTone {
        switch self {
        case .paid: .success
        case .due: .warning
        case .overdue: .danger
        case .draft: .neutral
        }
    }
}

/// An article's topics, beside its title: tags with no fill, which do not shout on a page in colour. The tags that do
/// not fit go to the next line; `FlowRow` does that, not the tag. The last tag has little room, and its words are cut
/// with "…".
private struct TagTopicsSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var topics: [String] {
        ["Swift", String(localized: "Design"), String(localized: "Accessibility")]
    }

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Theming in SwiftUI"), style: theme.typography.title)
            ForEach(topics, id: \.self) { topic in
                PantrixTag(topic, variant: .outline)
            }
        }
        PantrixTag(
            String(localized: "Three changes are waiting for review"),
            tone: .warning,
            tagKey: "narrow"
        )
        .frame(maxWidth: 160, alignment: .leading)
    }
}

/// On a fill that is not the theme's ground, here the primary role's full colour: `.soft` and `.solid` bring their own
/// grounds and are drawn in their role's colours. The `.outline`, with no fill, is written in what is written there,
/// the primary role's `onColor`: its own role's colour may not read on that fill.
private struct TagOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.color) {
            FlowRow(spacing: theme.spacing.sm) {
                PantrixTag(String(localized: "New"), tone: .success)
                PantrixTag(String(localized: "Limited"), tone: .warning, variant: .solid)
                PantrixTag(String(localized: "Version 2.4"), variant: .outline, tagKey: "outline_on_fill")
                PantrixTag(String(localized: "Live"), variant: .outline, dot: true)
            }
            .padding(theme.spacing.md)
        }
    }
}

/// `colors` gives a colour none of the theme's roles has: here the app's own purple. The colours not given stay the
/// tone's. The last tag has an `accessibilityLabel`: VoiceOver says "Payment status: overdue" in place of "Overdue".
private struct TagOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        FlowRow(spacing: theme.spacing.sm) {
            PantrixTag(
                String(localized: "Campaign"),
                dot: true,
                colors: PantrixTagColors(container: own.container, content: own.onContainer, dot: own.color),
                tagKey: "own"
            )
            PantrixTag(
                String(localized: "Campaign"),
                variant: .outline,
                colors: PantrixTagColors(content: own.onContainer, border: own.color)
            )
            PantrixTag(
                String(localized: "Overdue"),
                tone: .danger,
                accessibilityLabel: String(localized: "Payment status: overdue"),
                tagKey: "described"
            )
        }
    }
}

/// A status that is pressed: an `action` makes the tag a button, and `trailingIcon` puts a chevron at its end. Here it
/// opens a menu that changes the status. The tag stays small, and is pressed from a little past its edges too, as far
/// as the 44 points a finger needs; it has a ring with the focus, and VoiceOver reads it as a button, with its status.
private struct TagWithAMenuSample: View {
    @State private var isOpen = false
    @State private var status = PublishingStatus.draft

    var body: some View {
        PantrixMenu(visible: $isOpen, title: String(localized: "Status"), tagKey: "status") {
            PantrixTag(
                status.words,
                tone: status.tone,
                dot: true,
                trailingIcon: .chevronDown,
                tagKey: "status"
            ) {
                isOpen = true
            }
        } content: {
            ForEach(PublishingStatus.allCases, id: \.self) { choice in
                PantrixMenuItem(choice.words, selected: choice == status, tagKey: "\(choice.tone)") {
                    status = choice
                }
            }
        }
    }
}

/// How an article stands: its words and its tone.
private enum PublishingStatus: CaseIterable {
    case published, draft, removed

    var words: String {
        switch self {
        case .published: String(localized: "Published")
        case .draft: String(localized: "Draft")
        case .removed: String(localized: "Removed")
        }
    }

    var tone: PantrixTagTone {
        switch self {
        case .published: .success
        case .draft: .warning
        case .removed: .danger
        }
    }
}

/// In its own style: `PantrixTagStyle` gives a tag's corners, and each of its sizes' height, padding, dot and type.
/// Here the `.medium` tags are 32 points tall, with a 10-point dot, and set in the theme's `label`, in bold. Their ends
/// are fully round with `.full`, which is the library's own shape too: it is for a theme whose tags have corners. Every
/// field not given is the theme's. A theme gives the same style to all its tags with `PantrixTheme(styles:)`.
///
/// `borderDash` breaks the tag's edge into dashes: a tag that marks what stands in for the real thing, a simulator or a
/// draft, is set apart so.
private struct TagOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = PantrixTagStyle(
            shape: .full,
            medium: PantrixTagSizeStyle(
                height: 32,
                horizontalPadding: 14,
                dotSize: 10,
                textRole: .label,
                textWeight: .bold
            )
        )
        FlowRow(spacing: theme.spacing.sm) {
            PantrixTag(
                String(localized: "Online"),
                tone: .success,
                dot: true,
                style: style,
                tagKey: "online_pill"
            )
            PantrixTag(
                String(localized: "Under maintenance"),
                tone: .warning,
                dot: true,
                style: style,
                tagKey: "maintenance_pill"
            )
            PantrixTag(
                String(localized: "Simulator"),
                variant: .outline,
                style: PantrixTagStyle(borderDash: PantrixDividerDash(3)),
                tagKey: "emulator_dashed"
            )
        }
    }
}

/// The tag's own mark (`leading`): a workspace's initials on a small tile. The dot of a live state pulses (`pulse`): a
/// ring that grows out of the dot and fades. Where the system asks for less motion the dot stands still.
private struct TagMarkAndLiveSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixTag(
                "Pantrix Shop",
                tagKey: "workspace",
                leading: { PantrixAvatar(accessibilityLabel: nil, initials: "PS", size: 16) }
            )
            PantrixTag(String(localized: "Live"), tone: .success, dot: true, pulse: true, tagKey: "live")
        }
    }
}
