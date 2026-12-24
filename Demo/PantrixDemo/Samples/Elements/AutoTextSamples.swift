import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Text that gets smaller to stay in view: an amount, a title, a name. It is as large as its style says while it fits
/// its room; when it does not, it goes down to the largest size in which all of it is in view, and it grows back as it
/// is shortened.
///
/// In everything else it is `PantrixText`: the theme's type scale, the colour of where it stands, the role it tells
/// VoiceOver.
///
/// - **One line.** The text is one line unless told (`maxLines: 1`), and is fitted to the width it is given.
/// - **More than one line.** With a larger `maxLines` the text wraps first, and is set smaller when its lines run out.
/// - **Text that fits its box.** `maxLines: .max` leaves the lines to the height: the text is fitted to the width and
///   the height it is given, both at once.
/// - **The smallest size.** At `minFontSize` the text stops shrinking, and what does not fit is cut where `overflow`
///   says. It is the theme's `footnote` size unless given; it is given in points, and grows with Dynamic Type as the
///   style's own size does.
/// - **A room to fit.** The text shrinks where its room is narrower than it is: in a `frame`, in a stack, in the
///   window; and where it may take any number of lines it needs a height too. A text that is offered all the width it
///   wants, in a `ScrollView` that goes sideways or under `fixedSize()`, never shrinks.
/// - **Styled text.** There is a second `PantrixAutoText`, which takes an `AttributedString`. A part with a font of its
///   own shrinks with the rest, and keeps its share of it.
/// - **In the first frame.** The size is found while the text is laid out: the first frame already shows the text
///   fitted.
/// - **Automation.** A text that is given a `tagKey` carries the tag `AutoText_<tagKey>`. A text without a key is not
///   tagged.
enum AutoTextSamples: DemoSamples {
    static let api = ["PantrixAutoText", "PantrixTextRole"]

    static let examples = [
        DemoExample("Text that fits its room") { AutoTextFitsItsRoomSample() },
        DemoExample("A balance that shrinks on one line") { AutoTextBalanceSample() },
        DemoExample("A heading on two lines at the most") { AutoTextTwoLinesSample() },
        DemoExample("A paragraph that fits its box") { AutoTextInABoxSample() },
        DemoExample("The smallest size") { AutoTextMinFontSizeSample() },
        DemoExample("In boxes side by side, on a fill") { AutoTextInTilesSample() }
    ]
}

/// The same name three times, each with less room than the one before, in the `title` style. While it has room enough,
/// the text is as large as its style says. When it has not, it goes down, on one line, to the largest size in which all
/// of it is in view. If it still does not fit at its smallest size, the theme's `footnote` size, it stops shrinking,
/// and what does not fit is cut with an ellipsis.
///
/// The text gets its room from the `frame` around it: here a width. The grey ground shows that room.
private struct AutoTextFitsItsRoomSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let name = "Selim Karaosmanoğlu"

    var body: some View {
        let room = theme.colors.neutral.container
        PantrixAutoText(name, style: theme.typography.title, tagKey: "name_wide")
            .frame(width: 320, alignment: .leading)
            .background(room)
        PantrixAutoText(name, style: theme.typography.title, tagKey: "name_narrow")
            .frame(width: 160, alignment: .leading)
            .background(room)
        PantrixAutoText(name, style: theme.typography.title, tagKey: "name_narrowest")
            .frame(width: 72, alignment: .leading)
            .background(room)
    }
}

/// A balance in the largest style. "Add digit" makes the amount longer: the amount is as large as its style says while
/// it fits the line, and when it does not, it gets as small as it takes to stay on one line; "Delete digit" lets it
/// grow back. The pale line under it is the same text without the shrinking, a `PantrixText`: it is cut when it does
/// not fit.
///
/// The decimal part and the currency are half the amount's size, in a font of their own. The text shrinks as a whole:
/// when the amount shrinks they shrink with it, and stay half of it. `@ScaledMetric` keeps them so at every Dynamic
/// Type size too.
private struct AutoTextBalanceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @ScaledMetric private var decimalSize: CGFloat = 18
    @State private var digits = 4

    private var balance: AttributedString {
        let amount = Decimal(sign: .plus, exponent: digits - 1, significand: 1)
        var decimals = AttributedString(",00 TL")
        decimals.font = .system(size: decimalSize, weight: .bold)
        return AttributedString(amount.formatted(.number.locale(Locale(identifier: "tr_TR")))) + decimals
    }

    var body: some View {
        PantrixAutoText(balance, style: theme.typography.display, tagKey: "balance")
        PantrixText(
            balance,
            style: theme.typography.display,
            color: theme.colors.textSecondary,
            maxLines: 1,
            tagKey: "balance_cut"
        )
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Add digit"), tagKey: "add_digit") { digits += 1 }
                .disabled(digits >= 24)
            PantrixButton(String(localized: "Delete digit"), variant: .outline, tagKey: "remove_digit") { digits -= 1 }
                .disabled(digits <= 1)
        }
    }
}

/// A heading fitted to two lines at the most: `maxLines: 2`. The text first wraps onto two lines; when two lines are
/// not enough it is set smaller. `minFontSize` is the theme's `body` size: the heading is never set smaller than that,
/// and if it still does not fit there it is cut with an ellipsis.
///
/// It is a heading even when it shrinks: with `role: .heading(level: 2)` VoiceOver is told so. The heading's room is
/// 420 points wide at the most.
private struct AutoTextTwoLinesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixAutoText(
            String(localized: "Your credit card statement is ready: pay by the twenty-eighth"),
            style: theme.typography.headline,
            minFontSize: theme.typography.body.size,
            maxLines: 2,
            role: .heading(level: 2),
            tagKey: "statement_title"
        )
        .frame(maxWidth: 420, alignment: .leading)
    }
}

/// A paragraph fitted to a box of a set height. `maxLines: .max` leaves the lines to the box's height: the text is set
/// in the largest size that fits the 96-point box in width and in height at once, and never larger than its style's
/// size. In a narrower window the box is narrower, and the text smaller.
///
/// The padding stands between the text and the box; the text is fitted to the room the padding leaves.
private struct AutoTextInABoxSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixAutoText(
            String(
                localized: """
                    A design system exists so that the same decision is not made again on every screen: it is made \
                    once and looks the same everywhere.
                    """
            ),
            style: theme.typography.title,
            textAlign: .center,
            maxLines: .max,
            tagKey: "quote"
        )
        .padding(theme.spacing.sm)
        .frame(maxWidth: .infinity)
        .frame(height: 96)
        .background(theme.colors.neutral.container)
    }
}

/// The same text three times, in the same room 200 points wide; only `minFontSize` differs. The text stops shrinking
/// when it gets down to that size: the smaller the smallest size, the further the text can shrink and the more of it is
/// in view.
///
/// The first one's smallest size is 16 points. The second is given none: it is the theme's `footnote` size. The third
/// one's is worked out from the style's own size: four tenths of the `title` size.
private struct AutoTextMinFontSizeSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        AirportName(minFontSize: 16, tagKey: "min_16sp")
        AirportName(minFontSize: nil, tagKey: "min_default")
        AirportName(minFontSize: theme.typography.title.size.map { $0 * 0.4 }, tagKey: "min_em")
    }
}

/// An airport's name in a room that is too narrow for it.
private struct AirportName: View {
    @Environment(\.pantrixTheme) private var theme
    let minFontSize: CGFloat?
    let tagKey: String

    var body: some View {
        PantrixAutoText(
            String(localized: "Sabiha Gökçen International Airport"),
            style: theme.typography.title,
            minFontSize: minFontSize,
            tagKey: tagKey
        )
        .frame(width: 200, alignment: .leading)
        .background(theme.colors.neutral.container)
    }
}

/// A number in each of two boxes side by side, in the `headline` style. The boxes share the width equally, and each
/// number is fitted to its own box: the short one stays as large as its style says, and the long one shrinks.
///
/// No colour is given. Like `PantrixText`, the text takes the content colour of where it stands: in the box filled with
/// `primary` it is written in the colour that reads on that fill.
private struct AutoTextInTilesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.md) {
            PantrixSurface(color: theme.colors.primary.color) {
                Figure(title: String(localized: "Revenue this month"), value: "1.284.500,75 TL", tagKey: "revenue")
            }
            PantrixSurface(border: theme.colors.divider) {
                Figure(title: String(localized: "Orders"), value: "32", tagKey: "orders")
            }
        }
        .frame(maxWidth: 360)
    }
}

/// A number under what it counts, as wide as its box.
private struct Figure: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let value: String
    let tagKey: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(title, style: theme.typography.footnote)
            PantrixAutoText(value, style: theme.typography.headline, tagKey: tagKey)
        }
        .padding(theme.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
