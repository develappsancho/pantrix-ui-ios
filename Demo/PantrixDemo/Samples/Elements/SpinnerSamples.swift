import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A spinning arc that says something is in progress: while a page loads, while a save is under way. It does not say
/// how much of the work is done and takes no progress value; it only says to wait.
///
/// - **Size.** `size` is one side of the spinner; the spinner is square. If it is not given, it is the style's size: 18
///   points.
/// - **Thickness grows with size.** The arc's thickness is a ninth of the size: a spinner of 16 points inside a button
///   and one of 48 on an empty page read at the same weight.
/// - **Colour.** Without `color`, the spinner is in the content colour of where it sits, as in a solid button. Where
///   there is no content colour it is in the theme's `primary` colour: the theme's own grounds give no content colour,
///   so on the page, on a surface and in a card the spinner spins in the brand's colour.
/// - **Screen reader.** VoiceOver reads the spinner by its `accessibilityLabel`. Its default is "Loading" in the
///   theme's language.
/// - **Where it is already said.** Inside something that says by itself that it is loading, the spinner is hidden with
///   `.accessibilityHidden(true)`. `PantrixButton`'s `loading` does this for the spinner it puts inside the button.
/// - **Reduced motion.** When the system asks for reduced motion the arc does not spin; it keeps still.
/// - **Style.** `PantrixSpinnerStyle` holds the size of a spinner that is given none. A brand changes it with the path
///   `"spinner.size"`, a theme with `styles`, and a part of the screen with `pantrixStyles(_:)`. The app's density does
///   not scale it.
/// - **Automation.** `tagKey` builds the test tag: a spinner given `tagKey: "orders_loading"` has the tag
///   `Spinner_orders_loading`.
enum SpinnerSamples: DemoSamples {
    static let api = ["PantrixSpinner", "PantrixSpinnerStyle"]

    static let examples = [
        DemoExample("On its own") { SpinnerPlainSample() },
        DemoExample("Sizes") { SpinnerSizesSample() },
        DemoExample("Colours") { SpinnerInOtherColorsSample() },
        DemoExample("On a fill") { SpinnerOnAFillSample() },
        DemoExample("While a page loads") { SpinnerLoadingAPageSample() },
        DemoExample("Beside a text that says it is loading") { SpinnerBesideItsTextSample() },
        DemoExample("Default size from the style") { SpinnerStyleOverrideSample() }
    ]
}

/// At its plainest: no parameter is given. The spinner is the style's size (18 points), and VoiceOver reads it as
/// "Loading".
///
/// No colour is given either. The example stands on the theme's ground, and the ground gives no content colour: the
/// spinner spins in its own default, the brand's colour.
private struct SpinnerPlainSample: View {
    var body: some View { PantrixSpinner() }
}

/// `size` is the spinner's side: here 16, 24, 32 and 48 points. The arc's thickness grows with the size, so they all
/// read at the same weight.
///
/// The second one's size is not a number but a step of the theme's spacing scale: `theme.spacing.xl`, 24 points. A size
/// taken from the scale scales with the app's density; one given as a number does not.
private struct SpinnerSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixSpinner(size: 16)
            PantrixSpinner(size: theme.spacing.xl)
            PantrixSpinner(size: 32)
            PantrixSpinner(size: 48)
        }
    }
}

/// `color` draws the arc in the colour it is given. In order: the theme's `success` and `danger` roles, the secondary
/// text colour, and the app's own purple, which no role of the theme has.
private struct SpinnerInOtherColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixSpinner(size: 24, color: theme.colors.success.color)
            PantrixSpinner(size: 24, color: theme.colors.danger.color)
            PantrixSpinner(size: 24, color: theme.colors.textSecondary)
            PantrixSpinner(size: 24, color: theme.ownColor.color)
        }
    }
}

/// A spinner that is given no colour takes the content colour of where it sits. The first surface is in the theme's
/// `primary` colour: the spinner spins in the role's `onColor`. The second is in the `success` role's `container`: the
/// spinner is in `onContainer`. Neither is given a `color`.
///
/// The button's spinner is the button's own: `loading: true` puts it in place of the leading icon, in the button's
/// content colour.
private struct SpinnerOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSurface(color: theme.colors.primary.color) {
                PantrixSpinner(size: 24).padding(theme.spacing.md)
            }
            PantrixSurface(color: theme.colors.success.container) {
                PantrixSpinner(size: 24).padding(theme.spacing.md)
            }
            PantrixButton(String(localized: "Saving"), loading: true, tagKey: "saving") {}
        }
    }
}

/// A large spinner in the centre, standing in for the content until it arrives: `size: theme.spacing.xxl`, 32 points.
///
/// `accessibilityLabel` says what is loading: VoiceOver says "Loading orders" in place of "Loading". `tagKey` is given
/// too: automation finds the spinner by the tag `Spinner_orders_loading`. Press the button: the content arrives and the
/// spinner goes.
private struct SpinnerLoadingAPageSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLoading = true

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            Group {
                if isLoading {
                    PantrixSpinner(
                        size: theme.spacing.xxl,
                        accessibilityLabel: String(localized: "Loading orders"),
                        tagKey: "orders_loading"
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    PantrixText(String(localized: "Three orders are on their way."))
                        .padding(theme.spacing.lg)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .frame(height: 160)
        }
        PantrixButton(
            isLoading ? String(localized: "Finish loading") : String(localized: "Reload"),
            variant: .outline,
            size: .small,
            tagKey: "toggle_orders"
        ) {
            isLoading.toggle()
        }
    }
}

/// A spinner that is given `.accessibilityHidden(true)` says nothing to VoiceOver. The text beside it already says the
/// work is in progress: the spinner need not say it as well.
private struct SpinnerBesideItsTextSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixSpinner(size: 16).accessibilityHidden(true)
            PantrixText(String(localized: "Saving changes"), color: theme.colors.textSecondary)
        }
    }
}

/// `PantrixSpinnerStyle` holds the size of a spinner that is given none. `pantrixStyles(_:)` changes it for a part of
/// the screen; the same change is given to the whole app through `PantrixTheme`'s `styles` parameter.
///
/// The first spinner takes its size from the style: 28 points here. The second is given `size`: the parameter takes
/// precedence over the style.
private struct SpinnerStyleOverrideSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixSpinner()
            PantrixSpinner(size: 16)
        }
        .pantrixStyles(PantrixSpinnerStyle(size: 28))
    }
}
