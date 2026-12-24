import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A link on its own: not a word inside a sentence, but a text by itself. It runs an action or opens a web page: the
/// "Forgot my password" under a sign-in form, the "Privacy policy" at the bottom of a page. It is underlined, and in
/// the theme's `primary` colour.
///
/// - **Two initializers.** A link that is given an action runs it. One that takes `url` has the system open the
///   address: in the browser, or in the app that handles the address. An app that opens its own addresses gives
///   SwiftUI's `openURL` action.
/// - **Underlined.** A link is not told apart by its colour alone: someone who cannot tell the two colours apart knows
///   it by the line under it. The line is always there.
/// - **Its own colour.** `color` sets the text, the underline, and the tint that appears under the link while a pointer
///   is over it or it is pressed. Left out, it is the theme's `primary` colour, on a fill too: there the caller gives
///   the colour that reads.
/// - **Text style.** Left out, `style` is the base text, as it is for a `PantrixText` given none: a link beside a text
///   is as large as that text. The theme starts the base text at its `label` style.
/// - **Touch target.** It is never shorter than the 44 points a finger needs. It is as wide as its text, and starts
///   where a text above it starts.
/// - **Disabled.** `.disabled(true)`, SwiftUI's own, draws the link in the theme's disabled text colour, and the link
///   takes no press. It keeps its underline: it reads as a link that cannot be followed, not as plain text.
/// - **Pointer and keyboard.** While a pointer is over the link and while it is pressed, a faint tint in the link's
///   colour appears under its text. While the link has the keyboard's focus, that tint is in the focus ring's colour.
/// - **Analytics.** Every click is reported to the theme's `analytics` as the `Link` component's `click` event. The
///   event says whether the link opens an address, and never the address itself.
/// - **Automation.** `tagKey` sets the test tag: a link given `tagKey: "forgot_password"` has the tag
///   `Link_forgot_password`.
enum LinkSamples: DemoSamples {
    static let api = ["PantrixLink"]

    static let examples = [
        DemoExample("A link that runs an action") { LinkRunsAnActionSample() },
        DemoExample("A link that opens an address") { LinkOpensAnAddressSample() },
        DemoExample("In its own colour") { LinkOwnColorSample() },
        DemoExample("On a fill") { LinkOnAFillSample() },
        DemoExample("Beside a text, and its text style") { LinkTextStyleSample() },
        DemoExample("Inside a sentence") { LinkInsideASentenceSample() },
        DemoExample("Touch target") { LinkTouchTargetSample() },
        DemoExample("Disabled") { LinkDisabledSample() },
        DemoExample("Reporting a click") { LinkReportsItsClickSample() }
    ]
}

/// At its plainest: a text and an action that runs when it is pressed. The link is written underlined, in the theme's
/// `primary` colour. Press "Forgot my password": the app's snackbar lets you know.
///
/// It is given a `tagKey`: automation finds this link by the tag `Link_forgot_password`.
private struct LinkRunsAnActionSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixLink(String(localized: "Forgot my password"), tagKey: "forgot_password") {
            Task { await snackbars?.show(String(localized: "Reset link sent")) }
        }
    }
}

/// The second initializer takes `url` in place of an action. When the link is pressed the system opens the address: in
/// the browser, or in the app that handles the address. Its look and its other parameters are the same as the first
/// one's.
private struct LinkOpensAnAddressSample: View {
    private let privacy = URL(string: "https://example.com/privacy")

    var body: some View {
        if let privacy { PantrixLink(String(localized: "Privacy policy"), url: privacy, tagKey: "privacy_policy") }
    }
}

/// `color` is the link's own colour: it sets its text, its underline, and the tint that appears under it when a pointer
/// comes over it or it is pressed. The first link's colour is the app's own purple, which is in none of the theme's
/// roles; the second's is the theme's `danger` role.
private struct LinkOwnColorSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixLink(
                String(localized: "Campaign terms"),
                color: theme.ownColor.color,
                tagKey: "campaign_terms"
            ) {
                Task { await snackbars?.show(String(localized: "Campaign terms opened")) }
            }
            PantrixLink(
                String(localized: "Delete my account"),
                color: theme.colors.danger.color,
                tagKey: "delete_account"
            ) {}
        }
    }
}

/// A link does not look at the content colour around it: given no colour, it is in the theme's `primary` colour on a
/// fill too. Where the fill is `primary` itself, that colour cannot be read; the caller gives the colour that reads
/// there with `color`, here the role's `onColor`.
///
/// The `PantrixText` beside it is given no colour: it takes the fill's content colour by itself.
private struct LinkOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let primary = theme.colors.primary
        PantrixSurface(color: primary.color) {
            HStack(spacing: theme.spacing.sm) {
                PantrixText(String(localized: "A new version is ready."))
                PantrixLink(String(localized: "Learn more"), color: primary.onColor, tagKey: "learn_more") {}
            }
            .padding(.horizontal, theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A link given no `style` is in the base text, like a `PantrixText` given no style; here that is the theme's `label`
/// style. In the top row the two stand side by side, at the same size.
///
/// The link below is given `style: theme.typography.footnote`: the small link under a form. Though its text is smaller,
/// the link is never shorter than the 44 points a finger needs; it is as wide as its text, and starts where the row
/// above it starts.
private struct LinkTextStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.xs) {
            PantrixText(String(localized: "Don't have an account?"))
            PantrixLink(String(localized: "Sign up"), tagKey: "sign_up") {}
        }
        PantrixLink(
            String(localized: "Terms of use"),
            style: theme.typography.footnote,
            tagKey: "terms_of_use"
        ) {}
    }
}

/// A link inside a sentence is not a `PantrixLink` but a part of the text: `PantrixText` takes an `AttributedString`
/// and gives its links the same look, the theme's `primary` colour and an underline. The sentence here is written in
/// Markdown, link and all: a translation puts the link where its own words are.
///
/// A press on such a link goes to SwiftUI's `openURL`. Given an action of the app's own, as here, nothing opens and the
/// app does what it wants: the line below counts the presses.
private struct LinkInsideASentenceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var opened = 0

    private var sentence: AttributedString {
        let text = String(localized: "By continuing you accept [the privacy policy](https://example.com/privacy).")
        return (try? AttributedString(markdown: text)) ?? AttributedString(text)
    }

    var body: some View {
        PantrixText(sentence, style: theme.typography.body, tagKey: "sentence")
            .environment(
                \.openURL,
                OpenURLAction { _ in
                    opened += 1
                    return .handled
                }
            )
        PantrixText(
            String(localized: "Opened: \(opened)"),
            color: theme.colors.textSecondary,
            tagKey: "sentence_opened"
        )
    }
}

/// The area a link takes up is painted here. It is at least as tall as the 44 points a finger needs, and as wide as its
/// text.
///
/// The second link is in the `caption` style: the text is smaller, and the area stays as tall.
private struct LinkTouchTargetSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let area = theme.colors.neutral.container
        HStack(spacing: theme.spacing.xl) {
            PantrixLink(String(localized: "Help"), tagKey: "help_body") {}.background(area)
            PantrixLink(String(localized: "Help"), style: theme.typography.caption, tagKey: "help_caption") {}
                .background(area)
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the link in the theme's disabled text colour, and the link takes no press.
/// It keeps its underline: without it, it would read as plain text. Press "Resend code": the link is disabled for five
/// seconds.
///
/// The second link is given a `color` as well. A disabled link is in the theme's disabled colour whatever is given.
private struct LinkDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isWaiting = false

    var body: some View {
        HStack(spacing: theme.spacing.xl) {
            PantrixLink(String(localized: "Resend code"), tagKey: "resend_code") { resend() }.disabled(isWaiting)
            PantrixLink(String(localized: "Coming soon"), color: theme.ownColor.color, tagKey: "coming_soon") {}
                .disabled(true)
        }
    }

    private func resend() {
        isWaiting = true
        Task {
            try? await Task.sleep(for: .seconds(5))
            isWaiting = false
        }
    }
}

/// Every click is reported to the theme's `analytics` as an event: its component is `Link` and its action `click`. The
/// event's `external` value says whether the link ran an action (`false`) or opened an address (`true`); the address
/// itself is not in the event.
///
/// The two links here are inside a theme that is given only `analytics`: the last event to arrive is written under
/// them. Press one.
private struct LinkReportsItsClickSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var events = LastEvent()
    private let support = URL(string: "https://example.com/support")

    var body: some View {
        PantrixTheme(analytics: events) {
            HStack(spacing: theme.spacing.xl) {
                PantrixLink(String(localized: "Help"), tagKey: "help") {}
                if let support { PantrixLink(String(localized: "Support page"), url: support, tagKey: "support") }
            }
        }
        PantrixText(
            events.last ?? String(localized: "No event yet"),
            color: theme.colors.textSecondary,
            tagKey: "link_event"
        )
    }
}

/// Keeps the last event the components report, in words.
@Observable
private final class LastEvent: PantrixAnalytics {
    private(set) var last: String?

    func track(_ event: PantrixUIEvent) {
        let parts = [event.component, event.action, event.testTag, event.props["external"].map { "external=\($0)" }]
        last = parts.compactMap(\.self).joined(separator: " · ")
    }
}
