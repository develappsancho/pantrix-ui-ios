import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Case study: a screen with a marketing panel at its start and a sign-in form at its end. In a narrow window the
/// marketing panel goes and the form stays.
///
/// This is a screen, so it asks the window (`@Environment(\.pantrixWindow)`). Its most important rule: the form is made
/// in a single place. The marketing panel comes and goes with an `if`, while the form is the same `SignInForm()` in
/// every layout. That is why the text typed into the email field stays where it is as the window narrows and widens, or
/// as the phone is turned. A form made in two places, one for the narrow layout and one for the wide, would lose what
/// was typed when the class changes.
///
/// In a real app this screen fills the whole window; here it stands inside the page, in a frame. The library gives this
/// layout ready-made too: `PantrixShowcaseScaffold` (the "Showcase Scaffold" page). This page shows building it by
/// hand, by asking the window.
///
/// - **The marketing panel only where there is room.** `if !window.isNarrow { MarketingPanel() }`: the marketing panel
///   is shown only in a window that is not narrow. For an extra that comes and goes and has nothing to remember, a
///   plain `if` is enough.
/// - **The form in one place.** SwiftUI ties what a view keeps in `@State` to the view's place in the code: since the
///   form always stands in the same place, its state stays while the marketing panel comes and goes.
/// - **Share and type style by class.** `window.byWidth(compact: 1, large: 1.25)`: the marketing panel's share grows
///   from `large` on. The type style of its title is a value picked by class too. A class that is given no value takes
///   that of the class before it.
/// - **Padding.** `.padding(window.byWidth(compact: 16, medium: 24, large: 40))`: the padding grows with the class.
/// - **A short window.** The marketing panel's items are inside `if !window.isShort`: one `Benefit` for each of them. A
///   phone on its side has enough width but not enough height; there is no room for the items, and the title stays.
/// - **A value by height.** `window.byHeight(compact: 300, medium: 460)`: the screen's height shrinks in a short
///   window, and so does the spacing between the form's rows.
/// - **The form does not widen.** `.frame(maxWidth: 360)`: the form is 360 points wide at most and stands in the middle
///   of the room set aside for it; where that room is short, it scrolls within itself. Not everything is settled by a
///   class.
enum AdaptiveLoginSamples: DemoSamples {
    static let api = [
        "EnvironmentValues.pantrixWindow", "PantrixWindow", "PantrixWindow.isNarrow", "PantrixWindow.isShort",
        "PantrixWindow.byWidth", "PantrixWindow.byHeight", "PantrixWindowWidthClass", "PantrixWindowHeightClass"
    ]

    static let examples = [
        DemoExample("Marketing panel and sign-in form", windowed: true) { AdaptiveLoginScreenSample() },
        DemoExample("A field made in two places and in one", windowed: true) { AdaptiveLoginCallSitesSample() }
    ]
}

/// The whole screen, in a frame. A narrow window has the form alone. In a window that is not narrow the marketing panel
/// comes beside the form: with a share equal to the form's up to `large`, and from `large` on wider and with a larger
/// title. In a short window, that is a phone on its side, the marketing panel's items go and its title stays; the frame
/// gets lower and the form's rows draw closer together.
///
/// Pick "Narrow" in the card's window selector, type your email, then pick "Wide": the marketing panel comes, and what
/// you typed stays. In an app it stays in the same way as the phone is turned or an iPad's window is made narrower.
///
/// The selector gives the example a window of a fixed size and leaves the app's own as it is. "Narrow" is a phone of
/// 360 × 800 points, "Medium" an iPad held upright of 768 × 1024, "Short" a phone on its side of 880 × 400 and "Wide" a
/// window of 1280 × 800, as on a large iPad on its side; "Real" is the app's window. The frame is laid out as wide as
/// the window that is picked: even on a wide screen "Narrow" is as wide as a phone. The two-pane layout is not squeezed
/// into a narrow room. A window that does not fit the card is drawn smaller and whole, and the line under the selector
/// says the scale; where it would have to be drawn smaller than 60%, as "Wide" would on a phone, it keeps its own size
/// and scrolls sideways.
private struct AdaptiveLoginScreenSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        // The frame's height follows the window too: on a phone on its side the page itself is short.
        SignInScreen().frame(height: window.byHeight(compact: 300, medium: 460))
    }
}

/// The sign-in screen: the marketing panel and the form side by side, the form alone in a narrow window.
private struct SignInScreen: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        PantrixSurface(shape: theme.shapes.lg, border: theme.colors.border) {
            SharedWidth {
                // An extra that comes and goes and has nothing to remember: a plain `if` is enough.
                if !window.isNarrow {
                    // A value by class: an equal share with the form from compact to expanded, wider from large on.
                    // Medium and expanded are left out and take compact's value.
                    MarketingPanel().widthShare(window.byWidth(compact: 1, large: 1.25))
                }
                // The form hangs on no condition: it is the same view in every layout, and keeps its state.
                SignInForm()
            }
        }
    }
}

/// The marketing panel: a ground in the brand's colour, a title, a sentence and, where there is room, three items.
private struct MarketingPanel: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    private var benefits: [String] {
        [
            String(localized: "Real-time stock"), String(localized: "One-click invoices"),
            String(localized: "Team notes")
        ]
    }

    var body: some View {
        // A surface whose ground is the brand's container: it gives its text the colour paired with that ground by
        // itself.
        PantrixSurface(color: theme.colors.primary.container, shape: theme.shapes.none) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText(
                    String(localized: "Get on the same page as your team"),
                    // The type style is a value picked by class too.
                    style: window.byWidth(compact: theme.typography.title, large: theme.typography.headline),
                    tagKey: "marketing_title"
                )
                PantrixText(String(localized: "Manage orders, stock and customers from one place."))
                // A short window, that is a phone on its side: enough width, but not enough height. The items go.
                if !window.isShort {
                    ForEach(Array(benefits.enumerated()), id: \.offset) { index, benefit in
                        Benefit(text: benefit, tagKey: "benefit_\(index)")
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(window.byWidth(compact: 16, medium: 24, large: 40))
        }
    }
}

/// An item of the marketing panel: a tick and a sentence.
private struct Benefit: View {
    @Environment(\.pantrixTheme) private var theme
    let text: String
    let tagKey: String

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixIcon(.check)
            PantrixText(text, tagKey: tagKey)
        }
    }
}

/// The sign-in form. Its state is its own: the email, the password and "Remember me". It is 360 points wide at most and
/// stands in the middle of the room set aside for it; where that room is short, it scrolls within itself.
private struct SignInForm: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var email = ""
    @State private var password = ""
    @State private var isRemembered = true

    var body: some View {
        ScrollView {
            // A value by height: in a short window the rows draw closer together.
            VStack(alignment: .leading, spacing: window.byHeight(compact: theme.spacing.sm, medium: theme.spacing.md)) {
                PantrixText(String(localized: "Sign in"), style: theme.typography.title)
                PantrixTextField(
                    text: $email,
                    label: String(localized: "Email"),
                    placeholder: String(localized: "name@example.com"),
                    tagKey: "sign_in_email"
                )
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                PantrixSecureTextField(
                    text: $password,
                    label: String(localized: "Password"),
                    tagKey: "sign_in_password"
                )
                PantrixCheckbox(
                    checked: $isRemembered,
                    label: String(localized: "Remember me"),
                    tagKey: "keep_signed_in"
                )
                PantrixButton(String(localized: "Sign in"), fullWidth: true, tagKey: "sign_in") {}
                PantrixLink(String(localized: "Forgot password?"), tagKey: "forgot_password") {}
            }
            .padding(window.byWidth(compact: 16, medium: 24))
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxWidth: 360)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Lays views side by side, as tall as the room it is given, each with its share of the width.
private struct SharedWidth: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let shares = subviews.map { $0[WidthShare.self] }
        var start = bounds.minX
        for (subview, share) in zip(subviews, shares) {
            let width = bounds.width * share / shares.reduce(0, +)
            subview.place(
                at: CGPoint(x: start, y: bounds.minY),
                proposal: ProposedViewSize(width: width, height: bounds.height)
            )
            start += width
        }
    }
}

/// How much of the width a view takes beside the others: one share unless it is given another.
private nonisolated struct WidthShare: LayoutValueKey {
    static let defaultValue: CGFloat = 1
}

extension View {
    /// Gives the view its share of a `SharedWidth`.
    fileprivate func widthShare(_ share: CGFloat) -> some View { layoutValue(key: WidthShare.self, value: share) }
}

/// This screen's real lesson, with a single field. The upper field is made in two separate places, one for the narrow
/// layout and one for the wide; SwiftUI counts them as two separate fields. The lower one is the same field in every
/// layout: only the marketing panel beside it comes and goes.
///
/// Pick "Narrow" in the card's window selector, type something into both fields, then pick "Wide": the field made in
/// two places is emptied, and the one made in one place keeps what you typed. For a user, the first is the email they
/// typed being wiped when they turn the phone.
private struct AdaptiveLoginCallSitesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        // WRONG: the field is made in two separate places. What was typed is wiped when the window changes class.
        if window.isNarrow {
            EmailField(label: String(localized: "Made in two places"), tagKey: "two_sites_email")
        } else {
            HStack(alignment: .bottom, spacing: theme.spacing.md) {
                MarketingStub()
                EmailField(label: String(localized: "Made in two places"), tagKey: "two_sites_email")
            }
        }
        // RIGHT: the field is the same view in every layout. What comes and goes is the marketing panel beside it.
        HStack(alignment: .bottom, spacing: theme.spacing.md) {
            if !window.isNarrow { MarketingStub() }
            EmailField(label: String(localized: "Made in one place"), tagKey: "one_site_email")
        }
    }
}

/// An email field that keeps what is typed itself: made in another place, it starts empty.
private struct EmailField: View {
    @State private var email = ""
    let label: String
    let tagKey: String

    var body: some View {
        PantrixTextField(text: $email, label: label, tagKey: tagKey)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
    }
}

/// A surface that stands in for the marketing panel: it has nothing to remember.
private struct MarketingStub: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.container) {
            PantrixText(String(localized: "Marketing"))
                .padding(theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
