import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A container for one subject: a header, a body and actions on a surface of their own, with a picture from edge to
/// edge above them. An order, an article, a group of settings.
///
/// A card is as wide as what it holds. Where something in it fills the width, a picture or a text given
/// `.frame(maxWidth: .infinity)`, the card fills the space it is in: its media spans that width and its actions stand
/// at its trailing edge.
///
/// - **Three variants.** `variant` says how the card is set apart from what it stands on: `.elevated` by the theme's
///   surface colour, `.filled` by a fill, `.outlined` by a hairline.
/// - **Slots.** `header` stands above the body and `footer` below it; `media` is drawn above them all, from edge to
///   edge, and takes none of the card's padding. The lines of the body have the theme's small spacing (`spacing.sm`)
///   between them.
/// - **Height.** In a card given a height, a `Spacer` in the body takes the room that is left over: what follows it,
///   and the `footer`, stand at the card's foot. The cards of a row are of one height this way.
/// - **One button.** Given an `action`, the whole card is one button: VoiceOver hears one target.
/// - **A card that cannot be pressed.** With `.disabled(true)` a card that has an `action` takes no press and gives its
///   content the theme's disabled colour; a view that sets a colour of its own keeps it.
/// - **Content colour.** On the theme's `surface`, that is, in an `.elevated` and an `.outlined` card, the card gives
///   its content no colour: each view is drawn in its own default. A `.filled` card, and a card given a role's fill,
///   gives the colour that reads on that fill.
/// - **Its own colours.** `PantrixCardColors` gives the fill, the content's colour and the edge; one that is left out
///   stays the variant's.
/// - **Corners and shadow.** `PantrixCardStyle` gives the card's corners, the theme's `.large`, and the shadow of an
///   `.elevated` card. There is none unless one is given: iOS sets a card apart by its fill.
/// - **Skeleton.** `PantrixCardSkeleton` stands in for a card whose data has not arrived: the card's own surface, with
///   bars in it where the header, the lines and the buttons will be. VoiceOver hears it once, for the whole card.
/// - **Automation.** `tagKey` gives the card the tag `Card_<tagKey>`; a press is reported as a `Card` event, along with
///   the card's variant.
enum CardSamples: DemoSamples {
    static let api = [
        "PantrixCard", "PantrixCardSkeleton", "PantrixCardVariant", "PantrixCardStyle", "PantrixCardColors"
    ]

    static let examples = [
        DemoExample("At its plainest") { CardPlainSample() },
        DemoExample("Three variants") { CardVariantsSample() },
        DemoExample("Media, header and actions") { CardSlotsSample() },
        DemoExample("Of one height in a row") { CardsOfOneHeightSample() },
        DemoExample("The whole card as one button") { CardAsAButtonSample() },
        DemoExample("In its own colours") { CardOwnColorsSample() },
        DemoExample("Shape, padding and style") { CardShapePaddingAndStyleSample() },
        DemoExample("Until the data arrives: the skeleton") { CardSkeletonSample() },
        DemoExample("A loading list") { CardSkeletonListSample() }
    ]
}

/// Its shortest form: a `PantrixCard` and its body. No variant was given, so it is `.elevated`. The lines of the body
/// stand one under another, with the theme's small spacing between them.
///
/// The first card is as wide as its widest line. In the second, a line was given `.frame(maxWidth: .infinity)`: it
/// fills the width, and the card fills the space it is in.
private struct CardPlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCard {
            PantrixText(String(localized: "Weekly summary"), style: theme.typography.title)
            PantrixText(String(localized: "Three new orders, one return"))
        }
        PantrixCard {
            PantrixText(String(localized: "Monthly summary"), style: theme.typography.title)
            PantrixText(String(localized: "This line fills the width: so does the card"))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `variant` picks how the card is set apart from what it stands on. `.elevated` is in the theme's `surface` colour,
/// and that colour alone sets it apart: it has a shadow only where its style gives it one. `.filled` is set apart by
/// the neutral role's fill: it is for a card on a surface that is already raised. `.outlined` is edged by a hairline in
/// the theme's `divider` colour: it is for dense lists of cards.
private struct CardVariantsSample: View {
    var body: some View {
        PantrixCard(variant: .elevated) {
            CardWords(
                title: String(localized: "Elevated card"),
                text: String(localized: "The default variant: set apart by the surface colour")
            )
        }
        PantrixCard(variant: .filled) {
            CardWords(
                title: String(localized: "Filled card"),
                text: String(localized: "Set apart by the neutral role's fill")
            )
        }
        PantrixCard(variant: .outlined) {
            CardWords(title: String(localized: "Outlined card"), text: String(localized: "Set apart by a hairline"))
        }
    }
}

/// The card's three slots. `media` stands at the very top, above the header too, and takes none of the card's padding:
/// it reaches the card's edges, and the card cuts its corners. `header` is above the body and is usually the card's
/// title. `footer` gathers the actions in a row at the card's trailing edge; the main action stands last.
///
/// The picture fills the width it is given, so the card is as wide as its room, 360 points at the most, and the actions
/// stand against its trailing edge.
private struct CardSlotsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCard(tagKey: "article") {
            PantrixText(String(localized: "Twelve kilometres from the village to the pass, and back along the river."))
        } header: {
            PantrixText(
                String(localized: "A day in the hills"),
                style: theme.typography.title,
                role: .heading(level: 3)
            )
        } media: {
            PantrixImage(Image(.landscape), accessibilityLabel: nil, contentMode: .fill).frame(height: 140)
        } footer: {
            PantrixButton(String(localized: "Later"), variant: .text, tagKey: "article_later") {}
            PantrixButton(String(localized: "Read"), tagKey: "article_read") {}
        }
        .frame(maxWidth: 360)
    }
}

/// The cards of a row are as tall as the tallest: `.fixedSize(horizontal: false, vertical: true)` keeps the row to that
/// height, and the row gives it to each card. The `Spacer` in the body takes the room that is left over: the price and
/// the button of the plan with the short summary stand at its card's foot too.
///
/// A card given no height is as tall as what it holds, and its `footer` stands right under its body.
private struct CardsOfOneHeightSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var plans: [CardPlan] {
        [
            CardPlan(
                key: "solo",
                name: String(localized: "Solo"),
                summary: String(localized: "For one app."),
                price: String(localized: "Free")
            ),
            CardPlan(
                key: "team",
                name: String(localized: "Team"),
                summary: String(localized: "For a team of up to five, with a shared theme and shared components."),
                price: String(localized: "400 ₺ a month")
            )
        ]
    }

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            ForEach(plans, id: \.key) { plan in
                PantrixCard(variant: .outlined, tagKey: "plan_\(plan.key)") {
                    PantrixText(plan.name, style: theme.typography.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PantrixText(plan.summary, color: theme.colors.textSecondary)
                    Spacer(minLength: 0)
                    PantrixText(plan.price, style: theme.typography.callout)
                } footer: {
                    PantrixButton(String(localized: "Choose"), tagKey: "plan_\(plan.key)") {}
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// A plan: its name, what it is for and its price.
private struct CardPlan {
    let key: String
    let name: String
    let summary: String
    let price: String
}

/// Given an `action`, the whole card is one button. That is the accessible way to build a card that opens something:
/// VoiceOver hears one target, with the card's text or, if one is given, with its `accessibilityLabel`. Press the first
/// card: the app's snackbar lets you know.
///
/// The second card was given `.disabled(true)`: it cannot be pressed and gives its content the theme's disabled colour;
/// this colour of its text is what says that it cannot be pressed. A card without an `action` keeps its colours when it
/// is disabled.
private struct CardAsAButtonSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixCard(
            variant: .outlined,
            accessibilityLabel: String(localized: "Open order 1043"),
            tagKey: "order_1043",
            action: open
        ) {
            PantrixText(String(localized: "Order #1043"), style: theme.typography.title)
            PantrixText(String(localized: "The whole card is one button"), color: theme.colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        PantrixCard(variant: .outlined, tagKey: "order_1039", action: {}) {
            CardWords(
                title: String(localized: "Order #1039"),
                text: String(localized: "Cancelled, cannot be opened")
            )
        }
        .disabled(true)
    }

    private func open() {
        Task { await snackbars?.show(String(localized: "Order #1043 opened"), tagKey: "order_opened") }
    }
}

/// With `colors` the card takes the given colours, not its variant's; a field that is left out stays the variant's.
///
/// The first card was given only a fill, and that fill is the colour of one of the theme's roles: the theme itself
/// pairs it with the colour that reads on it. The second card's fill is in none of the theme's roles; it is the app's
/// own purple, and the theme cannot know what reads on it, so `content` is given too. On the third card, which is
/// `.outlined`, only the edge changed.
private struct CardOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixCard(variant: .filled, colors: PantrixCardColors(container: theme.colors.info.container)) {
            CardWords(
                title: String(localized: "New feature"),
                text: String(localized: "Only the fill was given; the theme paired the text's colour with it")
            )
        }
        PantrixCard(
            variant: .filled,
            colors: PantrixCardColors(container: own.container, content: own.onContainer),
            tagKey: "own_colors"
        ) {
            CardWords(
                title: String(localized: "Membership"),
                text: String(localized: "Both the fill and the content colour were given")
            )
        }
        PantrixCard(variant: .outlined, colors: PantrixCardColors(border: own.color)) {
            CardWords(
                title: String(localized: "Selected plan"),
                text: String(localized: "Only the edge's colour was given")
            )
        }
    }
}

/// `shape` changes the corners of one card and wins over the style's corners. `contentPadding` is the room around the
/// header, the body and the actions; its default is `spacing.lg`, and the second card was given `spacing.sm`.
///
/// `style` changes the card's geometry: on the last card, a shadow with `PantrixCardStyle(elevation: 8)`. Only the
/// field that is given changes; the corners are still the theme's.
private struct CardShapePaddingAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let room = theme.spacing.sm
        PantrixCard(shape: theme.shapes.none) {
            CardWords(title: String(localized: "Square corners"), text: "shape: theme.shapes.none")
        }
        PantrixCard(
            variant: .outlined,
            contentPadding: EdgeInsets(top: room, leading: room, bottom: room, trailing: room)
        ) {
            CardWords(title: String(localized: "Tight padding"), text: "contentPadding: EdgeInsets(…)")
        }
        PantrixCard(style: PantrixCardStyle(elevation: 8)) {
            CardWords(title: String(localized: "With a shadow"), text: "style: PantrixCardStyle(elevation: 8)")
        }
    }
}

/// Press "Refresh": for two seconds the two cards are replaced by their skeletons. `PantrixCardSkeleton` is not drawn
/// to look like a card: it is built from the card's own shape, fill, shadow, padding and spacing. Its bars take the
/// room of what they stand in for: when the data arrives the card's height does not change, and nothing below it moves.
///
/// The skeleton cannot know what is in the card: `showHeader`, `lines`, `footerButtons` and `mediaHeight` are given to
/// match the card it stands in for. The first card has a header, one line and two buttons: `lines: 1`,
/// `footerButtons: 2`.
///
/// The fill and the content colour of the "Campaign" card were given by the caller. Its skeleton takes the card's
/// colours with `colors` too; its bars are drawn in the colours given with `skeletonColors`.
private struct CardSkeletonSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoading = false

    var body: some View {
        let own = theme.ownColor
        let campaign = PantrixCardColors(container: own.container, content: own.onContainer)
        if isLoading {
            PantrixCardSkeleton(lines: 1, footerButtons: 2)
            PantrixCardSkeleton(
                variant: .filled,
                colors: campaign,
                skeletonColors: PantrixSkeletonColors(
                    base: own.onContainer.opacity(0.3),
                    highlight: own.container
                ),
                lines: 1
            )
        } else {
            PantrixCard {
                PantrixText(String(localized: "Two items, delivery on Thursday"))
                    .frame(maxWidth: .infinity, alignment: .leading)
            } header: {
                PantrixText(String(localized: "Order #1042"), style: theme.typography.title, role: .heading(level: 3))
            } footer: {
                PantrixButton(String(localized: "Refresh"), variant: .text, tagKey: "reload", action: reload)
                PantrixButton(String(localized: "Track"), tagKey: "track") {}
            }
            PantrixCard(variant: .filled, colors: campaign, tagKey: "campaign") {
                CardWords(
                    title: String(localized: "Campaign"),
                    text: String(localized: "In colours of the caller's")
                )
            }
        }
    }

    private func reload() {
        Task {
            isLoading = true
            try? await Task.sleep(for: .seconds(2))
            isLoading = false
        }
    }
}

/// A loading list: the skeletons of two outlined cards. `mediaHeight` stands in for the media the card will show,
/// `lines` for the lines of the body, and `footerButtons` for the actions.
///
/// VoiceOver hears a skeleton that stands alone once, for the whole card: with the theme's own word, "Loading". Here
/// two would say it twice, so the list says it once: `.accessibilityElement(children: .ignore)` makes the list one
/// element and silences the skeletons in it, and `accessibilityLabel` names the whole.
private struct CardSkeletonListSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.md) {
            ForEach(0..<2, id: \.self) { _ in
                PantrixCardSkeleton(variant: .outlined, lines: 2, footerButtons: 1, mediaHeight: 96)
            }
        }
        .frame(maxWidth: 360)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.strings.loading)
    }
}

/// A card's title and a line under it, which fill the width the card is given.
private struct CardWords: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(title, style: theme.typography.title)
            PantrixText(text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
