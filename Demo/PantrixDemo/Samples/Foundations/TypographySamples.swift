import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The theme's type scale: `theme.typography`. Nine styles, largest to smallest. A text asks for its size by its job,
/// not in points: a page's title is `display`, a card's title is `title`, a button's label is `label`. The theme says
/// what size and weight that job is set in.
///
/// The metrics on this page are not written by hand. The line above each specimen reads the style's name and its
/// metrics from the `PantrixTextStyle` in the theme: `size / line height · weight · letter spacing`. When the type
/// scale or the typeface changes, this page changes with it by itself.
///
/// - **Nine styles.** `display`, `headline` and `title` for headings; `callout`, `body`, `label`, `footnote` and
///   `caption` for text; `code` for identity-bearing text.
/// - **Text given no style is `label`.** `PantrixText`, `PantrixLink` and `PantrixAutoText` are set in the base text,
///   `pantrixTextStyle` of the environment, when they are given no `style`. The theme starts it at `label`: the style
///   of a control's label. Inside a card, a dialog and a popover the base text is `body`. A part gives its own base
///   text with the modifier `pantrixTextStyle(_:)`. SwiftUI's `Text` under the same modifier is set in it too.
/// - **A style named by its role.** `PantrixTypeRole` is a role of the scale; `theme.typography[.body]` is its style. A
///   component's style names the role without holding a typeface: text fields are set in
///   `PantrixTextFieldStyle.textRole`, which is `body`.
/// - **The scale and the typeface are separate.** `PantrixTypography(family:)` keeps the scale and changes the
///   typeface: a brand's family is passed, and the sizes and the weights stay the same.
/// - **Three families.** `family` is the family of the text, `headingFamily` that of `display`, `headline` and `title`,
///   and `codeFamily` that of `code`. A heading family that is not given is the text's; a code family that is not given
///   is `.monospaced`, the system's.
/// - **Pantrix's own typeface.** `PantrixTypography.standard` gives the scale in Plus Jakarta Sans, from the library's
///   own resources. It is what is used when the app's theme is given no typography.
/// - **Weights.** The library's typeface is one variable font: its weight axis runs from 200 to 800.
/// - **An app's typeface.** `PantrixTypeface` names a typeface by its font files; each file, with its weight, is a
///   `PantrixFont`. `PantrixTypography(typeface:)` gives the scale in that typeface; `codeTypeface` has code written in
///   a typeface of its own. The files need no line in the app's `Info.plist`.
/// - **A section's typeface.** `PantrixTheme(typography:)` gives that typography to every component inside it: to the
///   whole app, or to one section of it alone.
/// - **A style is a look, not a role.** Text set in a heading style is not a heading to VoiceOver: that is what the
///   `role` parameter of `PantrixText` says, `.heading(level:)`.
/// - **The system's text size.** The scale's sizes, line heights and letter spacings grow with Dynamic Type: when the
///   system's text size is raised, the text grows with it.
enum TypographySamples: DemoSamples {
    static let api = [
        "PantrixTypography", "PantrixTextStyle", "PantrixTypeRole", "EnvironmentValues.pantrixTextStyle",
        "View.pantrixTextStyle", "PantrixFontFamily", "PantrixTypeface", "PantrixFont"
    ]

    static let examples = [
        DemoExample("Headings") { TypographyHeadingsSample() },
        DemoExample("Text styles") { TypographyTextStylesSample() },
        DemoExample("Code and the monospace family") { TypographyCodeSample() },
        DemoExample("Text given no style") { TypographyNoStyleSample() },
        DemoExample("The base text of a part") { TypographyBaseOfAPartSample() },
        DemoExample("Weights") { TypographyWeightsSample() },
        DemoExample("Your own typeface") { TypographyOwnFontSample() },
        DemoExample("Headings in another family") { TypographyHeadingFamilySample() },
        DemoExample("The app's three typographies") { TypographyOfTheAppSample() },
        DemoExample("A style by its role") { TypographyByRoleSample() },
        DemoExample("A typeface from its files") { TypographyFromFilesSample() },
        DemoExample("The code's own typeface") { TypographyCodeTypefaceSample() }
    ]
}

/// The scale's three heading styles. `display` is the page's title, typically one per screen. `headline` is a section's
/// heading. `title` is the title of a card, a panel or a dialog.
///
/// The line above each specimen reads the style's name and its metrics from the theme. All three are set in the heading
/// family given when the scale is built (`headingFamily`).
private struct TypographyHeadingsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let type = theme.typography
        TypeSpecimen(name: "display", style: type.display, text: String(localized: "Design system"))
        TypeSpecimen(name: "headline", style: type.headline, text: String(localized: "Recent orders"))
        TypeSpecimen(name: "title", style: type.title, text: String(localized: "Payment method"))
    }
}

/// The five styles for text, largest to smallest, each with the kind of text it meets where it is used. `callout` is
/// emphasised body: a lead paragraph, the description of an empty screen. `body` is body text: a paragraph, a
/// description, what is typed in a field. `label` is a control's label: a button, a tab, the name of a form field.
/// `footnote` is supporting text: a form's help text, the explanation of an error. `caption` is metadata: a time, a
/// counter, a detail in a table cell.
///
/// The body specimen has every letter of the alphabet, and its paragraph runs over several lines: that is where the
/// line height shows.
private struct TypographyTextStylesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let type = theme.typography
        TypeSpecimen(
            name: "callout",
            style: type.callout,
            text: String(localized: "You have no orders yet. When you place your first order, it will appear here.")
        )
        TypeSpecimen(
            name: "body",
            style: type.body,
            text: String(
                localized: """
                    The quick brown fox jumps over the lazy dog. This paragraph shows how the line height holds over \
                    more than one line.
                    """
            )
        )
        TypeSpecimen(name: "label", style: type.label, text: String(localized: "Add to cart"))
        TypeSpecimen(
            name: "footnote",
            style: type.footnote,
            text: String(localized: "Your password must be at least 8 characters long.")
        )
        TypeSpecimen(
            name: "caption",
            style: type.caption,
            text: String(localized: "Updated 2 minutes ago · 3 / 5")
        )
    }
}

/// `code` is the style of identity-bearing text: an order number, an event name, a fragment of code. It is set in a
/// monospace family.
///
/// The family is the `codeFamily` parameter of `PantrixTypography(family:)`. For a single identifier inside a sentence,
/// only the family is taken and not the whole style: the number in the second line stands in the sentence at the
/// sentence's own size, in the font the style gives for an `AttributedString`, `font(for:)`.
private struct TypographyCodeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var sentence: AttributedString {
        var number = AttributedString("8F2A-19C4")
        let sentence = theme.typography.callout.merged(with: PantrixTextStyle(family: theme.typography.code.family))
        number.font = sentence.font(for: typeSize)
        return AttributedString(String(localized: "Order ")) + number
            + AttributedString(String(localized: " has shipped."))
    }

    var body: some View {
        TypeSpecimen(name: "code", style: theme.typography.code, text: "order_id = 8F2A-19C4")
        PantrixText(sentence, style: theme.typography.body)
    }
}

/// The first text is given no style and the second is given `label`: the two are drawn the same. A `PantrixText` that
/// is given no `style` is set in the theme's `label` style; so are `PantrixLink` and `PantrixAutoText`.
///
/// `label` is the style of a control's label. A paragraph, a heading or a footnote asks for its style explicitly:
/// `style: theme.typography.body`.
private struct TypographyNoStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(String(localized: "Style not given: Add to cart"), tagKey: "no_style")
        PantrixText(
            String(localized: "Style label: Add to cart"),
            style: theme.typography.label,
            tagKey: "label_style"
        )
        PantrixText(
            "label · \(theme.typography.label.metrics)",
            style: theme.typography.caption,
            color: theme.colors.textSecondary
        )
    }
}

/// A part gives the style of the text in it that is given none itself: `pantrixTextStyle(_:)`. Here a part of
/// paragraphs is set in `body`. A part inside it gives only the weight: what it gives goes over the one around it, and
/// the size and the line height it does not give stay as they are. Text given a style is still in its own style.
///
/// A part's base text is told by the environment, `pantrixTextStyle`: the last line reads it.
private struct TypographyBaseOfAPartSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(
                String(localized: "In this part, text given no style is set in the body."),
                tagKey: "part_body"
            )
            PantrixText(String(localized: "A part inside it changes only the weight."), tagKey: "part_bold")
                .pantrixTextStyle(PantrixTextStyle(weight: .bold))
            PantrixText(
                String(localized: "Text given a style is set in its own style."),
                style: theme.typography.footnote,
                tagKey: "part_footnote"
            )
            BaseTextLine()
        }
        .pantrixTextStyle(theme.typography.body)
    }
}

private struct BaseTextLine: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTextStyle) private var base

    var body: some View {
        PantrixText(
            String(localized: "This part's base text: \(base.metrics)"),
            style: theme.typography.caption,
            color: theme.colors.textSecondary
        )
    }
}

/// A style can be changed in place: a copy of it with another `weight` keeps the style's size and line height. Here is
/// the `body` style in seven weights.
///
/// The typeface here is not taken from the theme but from the library itself, with `PantrixTypography.standard`: it is
/// one variable font whose weight axis runs from 200 to 800, and each of the seven weights here is one point on that
/// axis. `thin` and `black` lie outside the axis: they are drawn in the nearest weights, 200 and 800.
private struct TypographyWeightsSample: View {
    private let weights: [Font.Weight] = [.ultraLight, .light, .regular, .medium, .semibold, .bold, .heavy]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(weights, id: \.self) { weight in
                PantrixText(
                    String(localized: "\(weight.name) · The quick brown fox jumps over the lazy dog"),
                    style: PantrixTypography.standard.body.merged(with: PantrixTextStyle(weight: weight))
                )
            }
        }
    }
}

/// The app's own typeface: `PantrixTypography(typeface:)` keeps Pantrix's scale and changes the typeface. Here it is
/// Poppins, from the app's own font files; `PantrixTheme(typography:)` gives it to every component inside it.
///
/// The line above each specimen shows that the metrics stay the same: the size, the line height, the weight and the
/// letter spacing are the scale's, and only the letters themselves change.
private struct TypographyOwnFontSample: View {
    var body: some View {
        PantrixTheme(typography: PantrixTypography(typeface: .poppins)) { OwnFontPart() }
    }
}

private struct OwnFontPart: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let type = theme.typography
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            TypeSpecimen(name: "headline", style: type.headline, text: String(localized: "Recent orders"))
            TypeSpecimen(
                name: "body",
                style: type.body,
                text: String(localized: "The quick brown fox jumps over the lazy dog.")
            )
            TypeSpecimen(name: "label", style: type.label, text: String(localized: "Add to cart"))
        }
    }
}

/// Headings and text can be in separate families. `headingFamily` is the family of `display`, `headline` and `title`
/// alone; the rest is set in `family`. Here the heading is in Poppins and the paragraph under it in Plus Jakarta Sans.
///
/// Unless `headingFamily` is given, the headings are set in `family` too.
private struct TypographyHeadingFamilySample: View {
    private let typography = PantrixTypography(family: .typeface(.standard), headingFamily: .typeface(.poppins))

    var body: some View {
        PantrixText(String(localized: "Recent orders"), style: typography.headline)
        PantrixText(
            String(localized: "You have no orders yet. When you place your first order, it will appear here."),
            style: typography.body
        )
    }
}

/// This app has three typographies: the library's own (`PantrixTypography.standard`), the system's San Francisco
/// (`PantrixTypography(family: .system)`), and Poppins from the app's own files. All three are the same scale. Here
/// each stands in a theme of its own, one under another; the one that says "selected" is the app's typography right
/// now.
///
/// The "Typeface" choice in "Settings" and the menu in the top bar switch the whole app to another one. The choice is a
/// state: when it changes the theme is made again, and every page is drawn in the new typeface.
private struct TypographyOfTheAppSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoSettings.self) private var settings

    var body: some View {
        ForEach(DemoTypeface.allCases, id: \.self) { typeface in
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText(
                    typeface == settings.typeface
                        ? String(localized: "\(typeface.title) · selected") : typeface.title,
                    style: typeface.typography.caption,
                    color: theme.colors.textSecondary
                )
                PantrixText(String(localized: "Recent orders"), style: typeface.typography.headline)
                PantrixText(
                    String(localized: "The quick brown fox jumps over the lazy dog."),
                    style: typeface.typography.body
                )
            }
        }
    }
}

/// The scale's nine roles, by their jobs: `PantrixTypeRole` says what a text is, `typography[role]` gives its style. A
/// component's style says its text the same way, by a role: when the theme changes, it is not the style but the role's
/// style that changes.
private struct TypographyByRoleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach(PantrixTypeRole.allCases, id: \.self) { role in
            PantrixText("\(role)", style: theme.typography[role], tagKey: "role_\(role)")
        }
    }
}

/// A typeface is built from its files: each `PantrixFont` is a font file and its weight, and a `PantrixTypeface` is a
/// list of them. The files are read the first time a text is set in them, and need no line in the app's `Info.plist`.
///
/// A character none of the files has is drawn in the system's own typeface, as anywhere on iOS: the `⌘` here, which
/// Poppins lacks.
private struct TypographyFromFilesSample: View {
    @Environment(\.pantrixTheme) private var theme

    private static let headings = PantrixTypeface(
        fonts: [("Poppins-Regular", Font.Weight.regular), ("Poppins-Bold", .bold)].compactMap { name, weight in
            Bundle.main.url(forResource: name, withExtension: "ttf").map { PantrixFont(resource: $0, weight: weight) }
        }
    )

    var body: some View {
        PantrixText(
            String(localized: "Winter collection ⌘K"),
            style: theme.typography.headline.merged(with: PantrixTextStyle(family: .typeface(Self.headings)))
        )
    }
}

/// The code's typeface is given apart from the text's: `PantrixTypography(typeface:codeTypeface:)` builds the scale in
/// `typeface` and the `code` style in `codeTypeface`. Without it, code is written in the system's monospaced one. A
/// brand gives its own monospaced typeface here; this demo carries only two typefaces, so the code is written in
/// Poppins.
private struct TypographyCodeTypefaceSample: View {
    private let typography = PantrixTypography(typeface: .standard, codeTypeface: .poppins)

    var body: some View {
        TypeSpecimen(
            name: "body",
            style: typography.body,
            text: String(localized: "The order has been shipped.")
        )
        TypeSpecimen(name: "code", style: typography.code, text: "order_id = 8F2A-19C4")
    }
}

/// A style's specimen: over it the style's name and the metrics that are read from the theme, and a text set in it.
private struct TypeSpecimen: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let style: PantrixTextStyle
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixText(
                "\(name) · \(style.metrics)",
                style: theme.typography.caption,
                color: theme.colors.textSecondary
            )
            PantrixText(text, style: style)
        }
    }
}

extension PantrixTextStyle {
    /// `44 / 48 · bold · letter spacing -1`: the size and the line height, the weight and the letter spacing.
    fileprivate var metrics: String {
        func number(_ value: CGFloat?) -> String { value.map { "\($0.formatted())" } ?? "-" }
        let spacing = String(localized: "letter spacing \(number(letterSpacing))")
        return "\(number(size)) / \(number(lineHeight)) · \(weight?.name ?? "-") · \(spacing)"
    }
}

extension Font.Weight {
    /// The weight's name in code.
    fileprivate var name: String {
        let names: [Font.Weight: String] = [
            .ultraLight: "ultraLight", .thin: "thin", .light: "light", .regular: "regular", .medium: "medium",
            .semibold: "semibold", .bold: "bold", .heavy: "heavy", .black: "black"
        ]
        return names[self] ?? "-"
    }
}
