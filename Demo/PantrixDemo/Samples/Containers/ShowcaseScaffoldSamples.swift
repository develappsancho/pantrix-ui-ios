import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A screen that stands outside the app's shell: sign in, sign up, a password reset, an invitation, a welcome, a page
/// not found. A showcase stands on one side, a picture, a quote or slides, and the form on the other. In a narrow room
/// only the form is left. The screens on this page stand inside a bordered surface; the card's window picker shows the
/// same screen narrow and wide.
///
/// - **Showcase.** `showcase` stands beside the form once the scaffold is as wide as `showcaseFrom`, Expanded by
///   default; `showcaseSide` says which side it stands on. In a narrower room it is not made at all: its slides do not
///   turn and its pictures are not loaded. The scaffold goes by its own width, not the window's.
/// - **The showcase's background.** `showcaseBackground` fills the showcase to its edges, a picture or a gradient,
///   under the status bar and the home indicator too; what `showcase` holds keeps clear of them. `scrim` deepens the
///   background so that what is written on it reads. The showcase is drawn in its own colours
///   (`PantrixShowcaseScaffoldColors`).
/// - **Form.** `content` is the form, in the middle of its side and no wider than the style's `formMaxWidth`. `header`
///   stands above it, a heading; `footer` under it, a way to sign up. `formLayout` keeps the three together in the
///   middle of the side's height, or apart: the header at the top, the footer at the foot.
/// - **Bars.** `topBar` is a row across the top of the form's side, a logo at its start and a language at its end;
///   `bottomBar` a row across its foot, a line of copyright. They stay where they are as the form scrolls between them.
///   Where the showcase is not shown, a line parts each bar from the form; a bar with nothing in it takes no room. The
///   form and what stands around it are told whether the showcase is shown (`showcaseShown`): the logo the showcase
///   carries in a wide window moves to the start of the top bar in a narrow one.
/// - **Frame.** With `frame: .adaptive`, from Large on, the scaffold is a card in the middle of `backdrop`; a card with
///   no showcase is the form's width and as tall as what it holds. In a narrower window, and with `.edge` at every
///   width, it reaches the window's edges.
/// - **Foldable.** At an upright fold the showcase is in one half and the form in the other; the two meet at the fold.
///   At a fold lying across only the form is left.
/// - **Room and keyboard.** The scaffold stands outside the shell, so it keeps clear of the window's safe area itself.
///   Only the form's side scrolls; it ends above the keyboard, and a field that takes the focus stays in view.
/// - **What it remembers.** The form stays the same view whatever the layout: what is typed in a field stays as a phone
///   is turned on its side or the window widens into a card. A slide's place stays as long as the showcase is shown.
/// - **VoiceOver, event and tags.** `title` is not drawn: it is the screen's name for VoiceOver. The form is read
///   first, wherever the showcase stands. A screen given a `tagKey` reports a `show` event each time it opens; what is
///   put in it is inside `PantrixTestScope(tagKey)`.
enum ShowcaseScaffoldSamples: DemoSamples {
    static let api = [
        "PantrixShowcaseScaffold", "PantrixShowcaseSide", "PantrixShowcaseFrame", "PantrixShowcaseFormLayout",
        "PantrixShowcaseScrim", "PantrixShowcaseScaffoldStyle", "PantrixShowcaseScaffoldColors"
    ]

    static let examples = [
        DemoExample("Signing in to an admin panel", windowed: true) { ShowcaseScaffoldAdminSample() },
        DemoExample("Signing in beside slides", windowed: true, folds: true) { ShowcaseScaffoldSlidesSample() },
        DemoExample("Signing up on a picture", windowed: true) { ShowcaseScaffoldSignUpSample() },
        DemoExample("Password reset", windowed: true) { ShowcaseScaffoldResetSample() },
        DemoExample("A page not found", windowed: true) { ShowcaseScaffoldNotFoundSample() }
    ]
}

/// An admin panel's sign-in screen. The showcase is navy and reaches the edges (`frame: .edge`): the logo at the top, a
/// customer's words in the middle, the figures and the copyright line at the bottom. The language menu stands at the
/// end of the form side's top bar (`topBar`); the chosen language has a check at its end (`selected` of
/// `PantrixMenuItem`). Switch the window picker to "Short" or "Wide": the showcase comes beside the form. In "Narrow"
/// the showcase goes; the logo moves to the start of the top bar and the copyright line into the bottom bar
/// (`bottomBar`), each looking at whether the showcase is shown (`showcaseShown`), and a line parts each bar from the
/// form. "Sign in" is enabled once both fields are filled.
private struct ShowcaseScaffoldAdminSample: View {
    var body: some View {
        ShowcaseExampleFrame {
            PantrixShowcaseScaffold(
                title: String(localized: "Sign in"),
                frame: .edge,
                colors: PantrixShowcaseScaffoldColors(
                    showcase: PantrixPalette.blue.shade950,
                    showcaseContent: .white
                ),
                tagKey: "admin_sign_in"
            ) { _ in
                SignInForm()
            } showcase: {
                AdminShowcase()
            } topBar: { showcaseShown in
                if !showcaseShown { Logo() }
                Spacer(minLength: 0)
                LanguageMenu()
            } footer: { _ in
                SignUpInstead()
            } bottomBar: { showcaseShown in
                if !showcaseShown { Copyright(isInABar: true) }
            }
        }
    }
}

/// The place of an example's screen: a bordered surface with a height of its own, as a window has.
private struct ShowcaseExampleFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(border: theme.colors.divider) { content.frame(height: 640) }
    }
}

/// The admin panel's showcase: the logo, a customer's words, the figures and the copyright line.
private struct AdminShowcase: View {
    @Environment(\.pantrixTheme) private var theme

    private var quoteStyle: PantrixTextStyle {
        var style = theme.typography.title
        style.isItalic = true
        return style
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            Logo()
            Spacer(minLength: 0)
            PantrixText(
                String(
                    localized: """
                        “Pantrix changed how we understand our mobile users. The insights we gained helped us \
                        increase retention by 40 percent in three months.”
                        """
                ),
                style: quoteStyle
            )
            PantrixText(String(localized: "— Head of product, a game studio"))
            Spacer(minLength: 0)
            HStack(alignment: .top, spacing: theme.spacing.xxl) {
                figure("10M+", String(localized: "Events tracked"))
                figure("500+", String(localized: "Active projects"))
                figure(String(localized: "99.9%"), String(localized: "Uptime"))
            }
            Copyright().padding(.top, theme.spacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func figure(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixText(value, style: theme.typography.headline)
            PantrixText(label, style: theme.typography.footnote)
        }
    }
}

/// The app's logo: an icon in a square of the primary colour, and the app's name.
private struct Logo: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixIcon(.layers, tint: theme.colors.primary.onColor)
                .frame(width: 40, height: 40)
                .background(theme.colors.primary.color, in: theme.shapes.md)
            PantrixText("Pantrix", style: theme.typography.title)
        }
    }
}

/// The copyright line; in the form side's bar in the secondary text colour and centred, broken over two lines too.
private struct Copyright: View {
    @Environment(\.pantrixTheme) private var theme
    var isInABar = false

    var body: some View {
        PantrixText(
            String(localized: "© 2026 Pantrix. All rights reserved."),
            style: theme.typography.footnote,
            color: isInABar ? theme.colors.textSecondary : nil,
            textAlign: isInABar ? .center : nil
        )
        .frame(maxWidth: isInABar ? .infinity : nil)
    }
}

/// The language menu at the end of the form side's top bar: the chosen language has a check at its end.
private struct LanguageMenu: View {
    @State private var isOpen = false
    @State private var language = "tr"

    var body: some View {
        PantrixMenu(visible: $isOpen, alignment: .end, tagKey: "language") {
            PantrixIconButton(.globe, accessibilityLabel: String(localized: "Language"), tagKey: "language") {
                isOpen = true
            }
        } content: {
            PantrixMenuItem("Türkçe", selected: language == "tr", tagKey: "tr") { language = "tr" }
            PantrixMenuItem("English", selected: language == "en", tagKey: "en") { language = "en" }
        }
    }
}

/// The admin panel's sign-in form: its heading, the email and the password, the way for who forgot the password,
/// "Remember me" and the sign-in button.
private struct SignInForm: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var email = ""
    @State private var password = ""
    @State private var isRemembered = false

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            FormHeading(
                title: String(localized: "Welcome back"),
                line: String(localized: "Sign in to your account to continue")
            )
            PantrixTextField(
                text: $email,
                label: String(localized: "Email"),
                placeholder: String(localized: "name@example.com"),
                tagKey: "email"
            ) {
                PantrixIcon(.mail)
            }
            .emailKeyboard()
            PantrixSecureTextField(text: $password, label: String(localized: "Password"), tagKey: "password") {
                PantrixIcon(.lock)
            }
            PantrixLink(String(localized: "Forgot your password?"), tagKey: "forgot") {
                log(String(localized: "A password reset was asked for"))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            PantrixCheckbox(checked: $isRemembered, label: String(localized: "Remember me"), tagKey: "remember")
            PantrixButton(
                String(localized: "Sign in"),
                fullWidth: true,
                shape: theme.shapes.full,
                tagKey: "sign_in"
            ) {
                log(String(localized: "Signed in: \(email)"))
            }
            .disabled(email.isEmpty || password.isEmpty)
        }
    }
}

extension View {
    /// Has a field typed into with the keyboard for email addresses, which iOS may fill in.
    fileprivate func emailKeyboard() -> some View {
        keyboardType(.emailAddress)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
    }
}

/// The head of a form: its title and a line under it, both in the middle.
private struct FormHeading: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let line: String

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            PantrixText(title, style: theme.typography.headline, textAlign: .center, role: .heading(level: 1))
            PantrixText(line, color: theme.colors.textSecondary, textAlign: .center)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, theme.spacing.sm)
    }
}

/// The way to sign up under the form: a line with its question on it, and its button.
private struct SignUpInstead: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.lg) {
            PantrixHorizontalDivider(label: String(localized: "DON'T HAVE AN ACCOUNT?"))
            PantrixButton(
                String(localized: "Sign up"),
                variant: .outline,
                fullWidth: true,
                shape: theme.shapes.full,
                tagKey: "sign_up"
            ) {}
        }
    }
}

/// Slides that turn in the showcase (`PantrixCarousel`): each a heading and a sentence. With `showcaseFrom: .medium`
/// the showcase is shown from 600 points on, in "Medium" too. In "Book" the showcase is in one half and the form in the
/// other, and they meet at the fold; in "Table" only the form is left. In "Narrow" the showcase is not made at all: its
/// slides do not turn.
private struct ShowcaseScaffoldSlidesSample: View {
    var body: some View {
        ShowcaseExampleFrame {
            PantrixShowcaseScaffold(
                title: String(localized: "Sign in"),
                showcaseFrom: .medium,
                tagKey: "slides_sign_in"
            ) { _ in
                ShortSignIn()
            } showcase: {
                Highlights()
            } header: { _ in
                Logo()
            }
        }
    }
}

/// The showcase with slides: three features of the library, in turn.
private struct Highlights: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 0

    private var slides: [(title: String, line: String)] {
        [
            (
                String(localized: "One design on every platform"),
                String(localized: "The components are the same as on Android, the desktop and the web.")
            ),
            (
                String(localized: "A layout for the window"),
                String(localized: "Screens grow simpler in a narrow window and open up as it widens.")
            ),
            (
                String(localized: "Accessible from the start"),
                String(localized: "VoiceOver, the keyboard and contrast are inside every component.")
            )
        ]
    }

    var body: some View {
        PantrixCarousel(
            pageCount: slides.count,
            currentPage: $page,
            accessibilityLabel: String(localized: "Highlights"),
            loop: true,
            autoAdvanceMillis: 5000,
            tagKey: "highlights"
        ) { index in
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(slides[index].title, style: theme.typography.headline)
                PantrixText(slides[index].line)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.spacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The short form beside the slides: the email, the password and the button.
private struct ShortSignIn: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            FormHeading(
                title: String(localized: "Sign in"),
                line: String(localized: "Your team is waiting for you")
            )
            PantrixTextField(text: $email, label: String(localized: "Email"), tagKey: "email").emailKeyboard()
            PantrixSecureTextField(text: $password, label: String(localized: "Password"), tagKey: "password")
            PantrixButton(String(localized: "Sign in"), fullWidth: true, tagKey: "sign_in") {}
        }
    }
}

/// Signing up on a picture. A gradient stands where the picture would: the showcase's background (`showcaseBackground`)
/// and what the card stands on (`backdrop`). The showcase is at the end (`showcaseSide: .end`); `scrim: .bottom`
/// deepens the background towards its foot so that the line at the bottom reads. The showcase stands in the card with
/// corners of its own (`showcaseInset`). In "Wide" the layout is a card, which `frame: .adaptive`, the default, draws
/// from Large on; in "Short" it reaches the edges.
private struct ShowcaseScaffoldSignUpSample: View {
    var body: some View {
        ShowcaseExampleFrame {
            PantrixShowcaseScaffold(
                title: String(localized: "Sign up"),
                showcaseSide: .end,
                scrim: .bottom,
                colors: PantrixShowcaseScaffoldColors(showcaseContent: .white),
                style: PantrixShowcaseScaffoldStyle(showcaseInset: 12),
                tagKey: "sign_up"
            ) { _ in
                SignUpForm()
            } showcase: {
                PictureCaption()
            } showcaseBackground: {
                Sunset()
            } header: { _ in
                Logo()
            } footer: { _ in
                PantrixLink(String(localized: "Have an account? Sign in"), tagKey: "sign_in_instead") {}
                    .frame(maxWidth: .infinity)
            } backdrop: {
                Sunset()
            }
        }
    }
}

/// The gradient that stands where the picture would: a sunset.
private struct Sunset: View {
    var body: some View {
        LinearGradient(
            colors: [PantrixPalette.amber.shade500, PantrixPalette.pink.shade600, PantrixPalette.violet.shade900],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// What is written on the picture: a heading and a line at the showcase's foot.
private struct PictureCaption: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(String(localized: "Bring your team together"), style: theme.typography.headline)
            PantrixText(String(localized: "Your product, your data and your team in one place."))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }
}

/// The sign-up form: the name, the email, the password and the button.
private struct SignUpForm: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            FormHeading(
                title: String(localized: "Create an account"),
                line: String(localized: "Get started in a few steps")
            )
            PantrixTextField(text: $name, label: String(localized: "Name"), tagKey: "name").textContentType(.name)
            PantrixTextField(text: $email, label: String(localized: "Email"), tagKey: "email").emailKeyboard()
            PantrixSecureTextField(text: $password, label: String(localized: "Password"), tagKey: "password")
                .textContentType(.newPassword)
            PantrixButton(String(localized: "Sign up"), fullWidth: true, tagKey: "sign_up") {}
        }
    }
}

/// A screen with no showcase: the form alone. In "Wide" the form is a card of its own width in the middle of the
/// backdrop; in a narrower window it reaches the edges. `footer` is the way back to signing in.
private struct ShowcaseScaffoldResetSample: View {
    var body: some View {
        ShowcaseExampleFrame {
            PantrixShowcaseScaffold(title: String(localized: "Password reset"), tagKey: "reset") { _ in
                ResetForm()
            } header: { _ in
                Logo()
            } footer: { _ in
                PantrixLink(String(localized: "Back to sign in"), tagKey: "back_to_sign_in") {}
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

/// The form of the password reset: the email and the button that sends the link, which says so once it is sent.
private struct ResetForm: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var email = ""
    @State private var isSent = false

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            FormHeading(
                title: String(localized: "Reset your password"),
                line: String(localized: "We will send a link to your email address")
            )
            PantrixTextField(text: $email, label: String(localized: "Email"), tagKey: "email").emailKeyboard()
            PantrixButton(
                isSent ? String(localized: "Link sent") : String(localized: "Send the link"),
                fullWidth: true,
                tagKey: "send"
            ) {
                isSent = true
            }
            .disabled(email.isEmpty || isSent)
        }
    }
}

/// A page not found, with `formLayout: .spread`: the logo at the top, the words in the middle of the side, the help
/// link at its foot and the copyright line in the bottom bar (`bottomBar`). The showcase is a large "404" in the
/// theme's neutral colour: a colour that is the theme's brings the colour of what is written on it with it.
private struct ShowcaseScaffoldNotFoundSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ShowcaseExampleFrame {
            PantrixShowcaseScaffold(
                title: String(localized: "Page not found"),
                formLayout: .spread,
                colors: PantrixShowcaseScaffoldColors(showcase: theme.colors.neutral.container),
                tagKey: "not_found"
            ) { _ in
                PantrixText(
                    String(localized: "The page you are looking for is not here"),
                    style: theme.typography.headline,
                    role: .heading(level: 1)
                )
                PantrixText(
                    String(localized: "The address may be mistyped, or the page may have moved."),
                    color: theme.colors.textSecondary
                )
            } showcase: {
                PantrixText("404", style: theme.typography.display)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } header: { _ in
                Logo()
            } footer: { _ in
                PantrixLink(String(localized: "Help centre"), tagKey: "help") {}
            } bottomBar: { _ in
                Copyright(isInABar: true)
            }
        }
    }
}
