import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A text in the theme's type scale: a paragraph, a heading, a label. `style` says how the text is set, and `role` what
/// VoiceOver hears it as: they are two things, and neither stands in for the other.
///
/// The text is set in the size its style says, which follows Dynamic Type; what does not fit its room is cut. A text
/// that has to get smaller to fit is `PantrixAutoText`.
///
/// - **Type scale.** `style` takes one of the theme's nine styles: eight from `display` down to `caption`, largest to
///   smallest, and the monospaced `code`. A text given no style is set in the base text of where it stands, which the
///   theme starts at `label`.
/// - **Role.** `role` says what the text is: prose (`.paragraph`, the default), a heading (`.heading(level:)`), a label
///   (`.label`) or decoration (`.decorative`). A person who moves from heading to heading with VoiceOver does not stop
///   at a text that is set like a heading but not marked as one.
/// - **Colour.** In order: `color`, the style's own colour, the content colour of where the text stands, the theme's
///   `textPrimary`. On the page, on a surface and on a card a text is drawn in `textPrimary`; on a fill it takes the
///   colour that reads there by itself.
/// - **Lines and overflow.** `maxLines` says the most lines the text takes, and `minLines` the least. What does not fit
///   gives way to an ellipsis, where `overflow` says: at the end by default.
/// - **Alignment.** `textAlign` aligns the lines within the text's own width.
/// - **Selectable text.** With `selectable` a person can touch and hold the text and copy it.
/// - **Styled text.** There is a second `PantrixText` that takes an `AttributedString`: parts of a sentence that are
///   bold, coloured or of another size, and links. For an icon inside the line there is SwiftUI's own `Text`, which
///   takes an `Image` among its words and is set in the theme's style by `pantrixTextStyle(_:)`.
/// - **Automation.** A text given a `tagKey` carries the tag `Text_<tagKey>`. A text given no key is not tagged.
enum TextSamples: DemoSamples {
    static let api = ["PantrixText", "PantrixTextRole", "PantrixTypography"]

    static let examples = [
        DemoExample("A text given no style") { TextWithoutAStyleSample() },
        DemoExample("Type scale") { TextTypeScaleSample() },
        DemoExample("Roles") { TextRolesSample() },
        DemoExample("Colour, and the colour of where it stands") { TextColoursSample() },
        DemoExample("Maximum lines and overflow") { TextMaxLinesAndOverflowSample() },
        DemoExample("A text cut in its middle and at its start") { TextMiddleAndStartEllipsisSample() },
        DemoExample("Minimum lines") { TextMinLinesSample() },
        DemoExample("Alignment") { TextAlignmentSample() },
        DemoExample("Selectable text") { TextSelectableSample() },
        DemoExample("Styled text") { TextAnnotatedSample() }
    ]
}

/// The least there is to write: the text alone. Given no style, it is set in the theme's `label` style; given no
/// colour, it is drawn in the theme's `textPrimary` colour. The second line is the same text with the `label` style
/// given outright: the two are the same.
///
/// `label` is the style of a control's label. Giving a paragraph `body`, or a heading `title` or `headline`, is up to
/// you: the third line is set in `body`.
private struct TextWithoutAStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(String(localized: "Your order is on its way"), tagKey: "no_style")
        PantrixText(String(localized: "Your order is on its way"), style: theme.typography.label)
        PantrixText(String(localized: "Your order is on its way"), style: theme.typography.body)
    }
}

/// The theme's nine styles, largest to smallest: each line is set in its own style and says what that style is for. A
/// style carries the type's size, its line height, its weight and its letter spacing together.
///
/// `code` is set in a monospaced face. The styles' metrics are written on the "Typography" page, read from the theme.
private struct TextTypeScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let typography = theme.typography
        PantrixText(String(localized: "display: the page's title"), style: typography.display)
        PantrixText(String(localized: "headline: a section heading"), style: typography.headline)
        PantrixText(String(localized: "title: the title of a card, a panel, a dialog"), style: typography.title)
        PantrixText(
            String(localized: "callout: emphasised body text, the description of an empty screen"),
            style: typography.callout
        )
        PantrixText(String(localized: "body: body text, a paragraph, a description"), style: typography.body)
        PantrixText(String(localized: "label: a control's label, a text given no style"), style: typography.label)
        PantrixText(
            String(localized: "footnote: supporting text, the description under a field"),
            style: typography.footnote
        )
        PantrixText(String(localized: "caption: a small detail, a time, a counter"), style: typography.caption)
        PantrixText("code: order_id = 8F2A-19C4", style: typography.code)
    }
}

/// `role` says what the text is; `style` says how it looks. `.heading(level:)` tells VoiceOver that the text is a
/// heading: a person who moves from heading to heading with it stops there. `level` is the heading's depth: 1 for the
/// page's title, 2 for its sections. A text set large and bold but given no role is plain prose to VoiceOver.
///
/// `.paragraph` and `.label` are read as they are. A `.decorative` text is hidden from VoiceOver and its words are
/// never read: it is for text that repeats what something else already says. Here the large "72%" is a picture of the
/// sentence under it; VoiceOver reads only the sentence.
private struct TextRolesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(
            String(localized: "Account"),
            style: theme.typography.headline,
            role: .heading(level: 1),
            tagKey: "heading_account"
        )
        PantrixText(
            String(localized: "Storage"),
            style: theme.typography.title,
            role: .heading(level: 2),
            tagKey: "heading_storage"
        )
        PantrixText(
            String(localized: "72%"),
            style: theme.typography.display,
            role: .decorative,
            tagKey: "share"
        )
        PantrixText(String(localized: "72 per cent of the storage is full."), style: theme.typography.body)
        HStack(spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Plan"), role: .label)
            PantrixText(String(localized: "Monthly, 50 GB"), color: theme.colors.textSecondary)
        }
    }
}

/// On the page, a text given no colour is drawn in the theme's `textPrimary` colour. `color` changes that:
/// `textSecondary` for a secondary detail, the `danger` role's colour for an error.
///
/// On a fill, still no colour is given. When a `PantrixSurface` is filled with a role's colour, the text inside takes
/// the colour that reads on that fill by itself: `primary.onColor` in the first box, `success.onContainer` in the
/// second. The theme's own surface is not a fill but a ground: the text in the third box is drawn in `textPrimary`
/// again.
private struct TextColoursSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        PantrixText(String(localized: "No colour given"))
        PantrixText(String(localized: "Last updated: 2 minutes ago"), color: colors.textSecondary)
        PantrixText(String(localized: "Invalid card number"), color: colors.danger.color, tagKey: "error")
        FlowRow(spacing: theme.spacing.sm) {
            PantrixSurface(color: colors.primary.color) {
                PantrixText(String(localized: "On the primary fill")).padding(theme.spacing.md)
            }
            PantrixSurface(color: colors.success.container) {
                PantrixText(String(localized: "On the success.container fill")).padding(theme.spacing.md)
            }
            PantrixSurface(border: colors.divider) {
                PantrixText(String(localized: "On the theme's surface")).padding(theme.spacing.md)
            }
        }
    }
}

/// The same paragraph three times, in a column at most 320 points wide. The first takes as many lines as it wants. The
/// second stays at two lines with `maxLines: 2`, and what does not fit ends in an ellipsis: the default of `overflow`
/// is `.tail`. The third is given `softWrap: false`: it does not go on in another line where its width ends, and is cut
/// on its first.
private struct TextMaxLinesAndOverflowSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let paragraph = String(
            localized: """
                Your order has been shipped. It will reach the delivery address tomorrow between 09:00 and 18:00; \
                the courier will call you before coming to the door.
                """
        )
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(paragraph, style: theme.typography.body)
            PantrixText(paragraph, style: theme.typography.body, maxLines: 2, tagKey: "two_lines")
            PantrixText(paragraph, style: theme.typography.body, softWrap: false, tagKey: "clipped")
        }
        .frame(maxWidth: 320, alignment: .leading)
    }
}

/// A text of one line can be cut elsewhere than at its end: `overflow: .middle` cuts it in its middle, so that a file's
/// name keeps its extension; `overflow: .head` at its start, so that a path keeps the folder it ends in. VoiceOver
/// reads the whole text.
///
/// Turn the switch off: with more room the texts are written whole.
private struct TextMiddleAndStartEllipsisSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isNarrow = true

    var body: some View {
        PantrixSwitchButton(checked: $isNarrow, label: String(localized: "Narrow room"), tagKey: "narrow_room")
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(
                String(localized: "Third quarter report for the board.pdf"),
                maxLines: 1,
                overflow: .middle,
                tagKey: "middle_cut"
            )
            PantrixText(
                String(localized: "projects/pantrix/documents/reports"),
                maxLines: 1,
                overflow: .head,
                tagKey: "start_cut"
            )
        }
        .frame(maxWidth: isNarrow ? 200 : .infinity, alignment: .leading)
    }
}

/// `minLines` makes even a short text take the room of that many lines. The titles of the two boxes that stand side by
/// side are set with `minLines: 2` and `maxLines: 2`: one fits on one line and the other is longer than two, but both
/// take two lines of room. So the prices under them line up, and the boxes are the same height.
private struct TextMinLinesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            ProductBox(name: String(localized: "Tea"), price: String(localized: "45.00 TL"))
            ProductBox(
                name: String(localized: "Cold-brewed filter coffee with cinnamon and orange"),
                price: String(localized: "120.00 TL")
            )
        }
        .frame(maxWidth: 420)
    }
}

/// A product's name, which takes two lines however long it is, and its price.
private struct ProductBox: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let price: String

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText(name, style: theme.typography.callout, maxLines: 2, minLines: 2)
                PantrixText(price, color: theme.colors.textSecondary)
            }
            .padding(theme.spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `textAlign` aligns a text's lines with each other, within the text's own width: that of its longest line. Where a
/// text that is narrower than its room stands in it is up to the `alignment` of the `frame` that gives it the room.
/// That is why each text here is given both.
///
/// `.leading` and `.trailing` follow the reading direction: in a language written from the right a line starts on the
/// right.
private struct TextAlignmentSample: View {
    var body: some View {
        PantrixText(
            String(localized: "Aligned to the start,\nthe second line with the first"),
            textAlign: .leading
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        PantrixText(String(localized: "Centred,\nthe second line under the first"), textAlign: .center)
            .frame(maxWidth: .infinity, alignment: .center)
        PantrixText(
            String(localized: "Aligned to the end,\nthe second line with the first"),
            textAlign: .trailing
        )
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

/// With `selectable: true` a person touches and holds the text, and copies it from the menu that opens. It is for text
/// that will be taken somewhere else: an order number, an IBAN, an error code. VoiceOver reads it as it reads any other
/// text.
///
/// Touch and hold the number on the second line; the label above it cannot be copied.
private struct TextSelectableSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(String(localized: "Order number"), style: theme.typography.footnote, role: .label)
        PantrixText(
            "PX-2026-0001-8F2A-19C4",
            style: theme.typography.code,
            selectable: true,
            tagKey: "order_number"
        )
    }
}

/// The `PantrixText` that takes an `AttributedString`: parts styled differently inside one text. Its style, its colour,
/// its lines and its role are the same as a plain text's.
///
/// In the first line the decimal part of the amount has a `font` of its own: the system's, at 17 points beside the 28
/// of the `headline` style. `@ScaledMetric` has it grow with Dynamic Type, as the text around it does. In the second
/// line one part is bold, and one is in the `danger` role's colour.
///
/// The third line has a link. `PantrixText` draws it in the theme's `primary` colour and underlines it by itself,
/// because someone who cannot tell colours apart cannot see a link that differs from its sentence by colour alone. What
/// a press does is up to SwiftUI's `openURL`: the link's address is opened, unless the screen answers it itself, as
/// here. Press the link: the app's snackbar reports it.
private struct TextAnnotatedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @ScaledMetric private var decimalSize: CGFloat = 17

    private var price: AttributedString {
        var decimals = AttributedString(",00 TL")
        decimals.font = .system(size: decimalSize, weight: .bold)
        return AttributedString("1.250") + decimals
    }

    private var notice: AttributedString {
        var date = AttributedString(String(localized: "28 October"))
        date.inlinePresentationIntent = .stronglyEmphasized
        var warning = AttributedString(String(localized: "Your card is about to expire."))
        warning.foregroundColor = theme.colors.danger.color
        return AttributedString(String(localized: "On ")) + date
            + AttributedString(String(localized: " your payment will be taken. ")) + warning
    }

    private var terms: AttributedString {
        var link = AttributedString(String(localized: "terms of use"))
        link.link = URL(string: "https://example.com/terms")
        return AttributedString(String(localized: "By continuing you agree that the ")) + link
            + AttributedString(String(localized: " apply."))
    }

    var body: some View {
        PantrixText(price, style: theme.typography.headline, tagKey: "price")
        PantrixText(notice, style: theme.typography.body)
        PantrixText(terms, style: theme.typography.body, tagKey: "terms")
            .environment(
                \.openURL,
                OpenURLAction { _ in
                    Task { await snackbars?.show(String(localized: "Terms of use opened")) }
                    return .handled
                }
            )
    }
}
