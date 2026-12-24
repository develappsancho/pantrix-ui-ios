import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The button that starts an action: save, send, delete. It is the most pressed component of a screen. Its corners are
/// medium rounded, the theme's `shapes.md`, and it shrinks a little while it is pressed.
///
/// - **Six variants.** `variant` says how prominent the button is: the one primary action on a screen is `.solid`,
///   secondary actions are `.outline`, `.soft` and `.subtle`, tertiary actions are `.text`, and an action that cannot
///   be undone is `.destructive`.
/// - **Five sizes.** `size` picks the height, the padding and the label's text style together: from 24 points to 56, in
///   steps of 8. The height is a minimum height: when Dynamic Type makes the text larger, the button grows with its
///   label. A theme moves each size's label to another step of the scale with `PantrixButtonSizeStyle`'s `labelRole`,
///   and to another weight with its `labelWeight`.
/// - **Icons.** `leadingIcon` stands before the label and `trailingIcon` after it, and both take the label's colour.
/// - **Loading.** `loading` shows a spinner in place of the leading icon and stops presses until the action is done.
/// - **Inline.** `inline` draws the button as low as words in a line, with no room at its sides: a "Resend" under a
///   code field or a "← Back" over a card. It keeps no room for a finger, so some is left around it.
/// - **Form.** A press on a button given a `form` checks the form first: while a field is invalid the action does not
///   run, and that field takes the focus. While the form is being submitted, the button shows as loading by itself.
/// - **In any role.** The default colour is the theme's `primary` role, and for `.destructive` the `danger` role;
///   `PantrixColor.buttonColors(_:)` gives the same variant in another role, and `PantrixButtonColors` gives it in a
///   colour entirely its own.
/// - **Content of its own.** There is a second `PantrixButton` that takes content instead of a label: a counter, two
///   lines, a badge. In that one `accessibilityLabel` is required.
/// - **Accessibility.** `accessibilityLabel` is read in place of the label, not after it: give one only where the label
///   does not say what the button does, as a "+" does not.
enum ButtonSamples: DemoSamples {
    static let api = [
        "PantrixButton", "PantrixButtonVariant", "PantrixButtonSize", "PantrixButtonColors",
        "PantrixButtonVariant.colors", "PantrixColor.buttonColors", "PantrixButtonStyle", "PantrixButtonSizeStyle"
    ]

    static let examples = [
        DemoExample("Variants") { ButtonVariantsSample() },
        DemoExample("Sizes") { ButtonSizesSample() },
        DemoExample("Buttons with icons") { ButtonIconsSample() },
        DemoExample("Loading and disabled") { ButtonLoadingAndDisabledSample() },
        DemoExample("Inline") { ButtonInlineSample() },
        DemoExample("Full width") { ButtonFullWidthSample() },
        DemoExample("In another role and in a colour of its own") { ButtonRolesAndOwnColorsSample() },
        DemoExample("Shape and style") { ButtonShapeAndStyleSample() },
        DemoExample("Content of its own") { ButtonOwnContentSample() },
        DemoExample("A button that submits a form") { ButtonSubmitsAFormSample() }
    ]
}

/// `variant` picks the button's colour and how prominent it is. A screen has one `.solid`: the eye goes to it first.
/// `.outline`, `.soft` and `.subtle` are secondary actions; `.text` is a tertiary action with no surface, like
/// "Cancel". `.destructive` says the action cannot be undone, and is never the only button of a dialog.
private struct ButtonVariantsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                PantrixButton("\(variant)", variant: variant, tagKey: "variant_\(variant)") {}
            }
        }
    }
}

/// `size` picks one of five heights: 24, 32, 40, 48 and 56 points. The default is `.medium`. The two ends are for
/// particular places: `.extraSmall` in a dense table row or beside a field, `.extraLarge` for the single action a phone
/// screen is built around.
///
/// The height is the button's minimum height. When Dynamic Type makes the label taller than the button, the button
/// grows with it and the label is not cut.
private struct ButtonSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                PantrixButton("\(size)", variant: .outline, size: size, tagKey: "size_\(size)") {}
            }
        }
    }
}

/// `leadingIcon` stands before the label and `trailingIcon` after it. The icon is given no colour: it takes the
/// button's content colour by itself. Since it is decoration, it is given no `accessibilityLabel`; VoiceOver reads the
/// label alone.
private struct ButtonIconsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "New folder"), tagKey: "new_folder") {
            } leadingIcon: {
                PantrixIcon(.folder)
            }
            PantrixButton(String(localized: "Continue"), variant: .soft, tagKey: "continue") {
            } trailingIcon: {
                PantrixIcon(.arrowForward)
            }
            PantrixButton(String(localized: "Refresh"), variant: .outline, tagKey: "refresh") {
            } leadingIcon: {
                PantrixIcon(.refresh)
            }
        }
    }
}

/// `loading` shows a spinner in place of the leading icon and stops presses until the action is done: the same action
/// does not start twice. Press "Save": it shows as loading for two seconds, then the app's snackbar lets you know.
///
/// `.disabled(true)`, SwiftUI's own, draws the button faded, and the button takes no press. The two are not the same
/// thing: a loading button says an action is under way, a disabled one that the action cannot be done right now.
private struct ButtonLoadingAndDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var isSaving = false

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Save"), loading: isSaving, tagKey: "save") { save() }
            PantrixButton(
                String(localized: "Loading"),
                variant: .outline,
                loading: true,
                tagKey: "loading_outline"
            ) {}
            PantrixButton(String(localized: "Disabled"), tagKey: "disabled") {}.disabled(true)
            PantrixButton(String(localized: "Disabled"), variant: .outline, tagKey: "disabled_outline") {}
                .disabled(true)
        }
    }

    private func save() {
        isSaving = true
        Task {
            try? await Task.sleep(for: .seconds(2))
            isSaving = false
            await snackbars?.show(String(localized: "Saved"))
        }
    }
}

/// `inline` makes the button words in a line: as low as its label and its icon, with no room at its sides, so that its
/// words stand where the text beside it does. It keeps no room for a finger and pushes nothing around it away: leave
/// some room around it. Its variant is `.text`, `size` chooses its label's type, and `loading` works on it as well.
private struct ButtonInlineSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isSending = false

    var body: some View {
        PantrixButton(
            String(localized: "Back"),
            variant: .text,
            size: .small,
            inline: true,
            tagKey: "inline_back"
        ) {
        } leadingIcon: {
            PantrixIcon(.arrowBack)
        }
        HStack(spacing: theme.spacing.xs) {
            PantrixText(String(localized: "No code yet?"), style: theme.typography.footnote)
            PantrixButton(
                String(localized: "Resend"),
                variant: .text,
                size: .small,
                loading: isSending,
                inline: true,
                tagKey: "inline_resend"
            ) {
                resend()
            }
        }
    }

    private func resend() {
        isSending = true
        Task {
            try? await Task.sleep(for: .seconds(2))
            isSending = false
        }
    }
}

/// `fullWidth` stretches the button to the width of the space it is in: the submit button under a form, the two buttons
/// of a sheet. Here the column is 360 points wide at most, and the buttons fill it.
private struct ButtonFullWidthSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            PantrixButton(
                String(localized: "Complete order"),
                size: .large,
                fullWidth: true,
                tagKey: "complete_order"
            ) {}
            PantrixButton(
                String(localized: "Back to shopping"),
                variant: .text,
                fullWidth: true,
                tagKey: "back_to_shop"
            ) {}
        }
        .frame(maxWidth: 360)
    }
}

/// A variant's colours come from the theme's `primary` role, and `.destructive`'s from the `danger` role.
/// `PantrixColor.buttonColors(_:)` gives the same variant in another role: the first four buttons are four variants in
/// the `success` role.
///
/// The colour of the last button is in none of the theme's roles: `PantrixButtonColors` takes the fill, the content's
/// colour and, if wanted, the edge directly.
private struct ButtonRolesAndOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let variants: [PantrixButtonVariant] = [.solid, .soft, .outline, .text]

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(variants, id: \.self) { variant in
                PantrixButton(
                    String(localized: "Approve"),
                    variant: variant,
                    colors: theme.colors.success.buttonColors(variant),
                    tagKey: "confirm_\(variant)"
                ) {}
            }
        }
        PantrixButton(
            String(localized: "Join the campaign"),
            colors: PantrixButtonColors(container: theme.ownColor.color, content: theme.ownColor.onColor),
            tagKey: "own_colors"
        ) {}
    }
}

/// `shape` changes the corners of one button: one of the theme's shapes, or any `PantrixShape`. `style` changes the
/// button's geometry and its label's type: here, with `pressedScale`, a button that shrinks more than the others while
/// it is pressed, and with `PantrixButtonSizeStyle(labelWeight: .bold)`, a button whose label is set in bold. Only the
/// fields that are given change; the rest comes from the theme's style.
///
/// `PantrixButtonStyle(borderDash: …)` draws the edge of a button that has one in dashes: as a full-width "Add step"
/// that adds something under a list.
private struct ButtonShapeAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Square"), shape: theme.shapes.none, tagKey: "square") {}
            PantrixButton(String(localized: "Slightly rounded"), shape: theme.shapes.sm, tagKey: "rounded") {}
            PantrixButton(String(localized: "Fully rounded"), shape: theme.shapes.full, tagKey: "pill") {}
            PantrixButton(
                String(localized: "Shrinks more when pressed"),
                variant: .soft,
                style: PantrixButtonStyle(pressedScale: 0.9),
                tagKey: "press_scale"
            ) {}
            PantrixButton(
                String(localized: "Bold label"),
                variant: .outline,
                style: PantrixButtonStyle(medium: PantrixButtonSizeStyle(labelWeight: .bold)),
                tagKey: "bold_label"
            ) {}
        }
        PantrixButton(
            String(localized: "Add step"),
            variant: .outline,
            fullWidth: true,
            style: PantrixButtonStyle(borderDash: PantrixDividerDash(4, gap: 3)),
            tagKey: "add_step"
        ) {}
    }
}

/// The `PantrixButton` that takes content instead of a label: the content stands side by side in a row and is drawn in
/// the button's content colour. Here a counter beside the label goes up with every press.
///
/// In this form `accessibilityLabel` is required: whatever is in the button, VoiceOver reads one sentence, "Like, 12
/// likes".
private struct ButtonOwnContentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var likes = 12

    var body: some View {
        PantrixButton(
            accessibilityLabel: String(localized: "Like, \(likes) likes"),
            variant: .soft,
            tagKey: "like"
        ) {
            likes += 1
        } content: {
            PantrixIcon(.star)
            PantrixText(String(localized: "Like"))
            PantrixText(theme.strings.number(likes), style: theme.typography.footnote)
        }
    }
}

/// A button given a `form` is the form's submit button. A press checks the form first: while the field is empty the
/// action does not run, and the field shows its error and takes the focus. If the form is valid, `form.submit` runs,
/// and while it does the button shows as loading by itself: `loading` is not given separately.
///
/// Leave the field empty and press "Invite", then type a name and try again.
private struct ButtonSubmitsAFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixTextField(
                field: form.field("name", "", .notBlank(String(localized: "Enter the name of the person to invite"))),
                form: form,
                label: String(localized: "Name")
            )
            PantrixButton(String(localized: "Invite"), form: form, tagKey: "invite") { invite() }
        }
        .frame(maxWidth: 360)
    }

    private func invite() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(2)) }
            await snackbars?.show(String(localized: "Invitation sent"))
        }
    }
}
