import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One of several options: a ring and the label beside it. It is almost always used through `PantrixRadioGroup`: the
/// group lays the options out, moves the selection with the arrow keys and binds to a form's field. On its own,
/// `PantrixRadioButton` is for a layout a group cannot make, such as a list where each option is a card.
///
/// The group selects nothing by itself: whichever value `selected` says is the one selected. A press and the arrow keys
/// write the value of the option that is wanted into the binding; the caller holds the selection.
///
/// - **Options.** An option is a `PantrixRadioOption`: its value, its label, the text under the label that says what it
///   is, whether it can be selected, and its automation key.
/// - **One under another or side by side.** `orientation` lays the options out one under another (`.vertical`, the
///   default) or side by side (`.horizontal`): as many on a line as the width takes, and the rest on the next line.
/// - **Keyboard.** While an option has the focus, the arrow keys select the next and the previous one and take the
///   focus along. They wrap around from the last to the first and skip one that cannot be selected; in a right-to-left
///   layout left and right change places.
/// - **One target.** The ring, the label and the text under it are one target: a press on the words selects too.
///   However small the ring is, the row takes the 44 points a finger needs.
/// - **Error.** `error` turns the rings and the text under the group to the theme's `danger` role; the group tells
///   VoiceOver of the error, once.
/// - **Form.** The `PantrixRadioGroup` that takes a `field` gets its selection, its error and its name from the form's
///   field. A choice that has to be made is built with a field that starts at nil and the rule `.required`.
/// - **Disabled and read-only.** `PantrixRadioOption(enabled: false)` disables a single option, and `.disabled(true)`
///   on the group all of them. A `PantrixRadioButton` with `readOnly: true` takes no press and no focus, and says
///   whether it is selected.
/// - **Its own colours and style.** `PantrixRadioColors` gives the colour of the selected ring and of the unselected
///   one; `PantrixRadioStyle` gives the size of the ring, the size of the dot in it and the thickness of the line. The
///   ring is 22 points and its dot 12.
/// - **The ring at the end.** `controlPosition: .end` puts the ring after the label; in a group one under another, the
///   options take the group's width and the rings stand in a column.
/// - **VoiceOver.** Each option is a button that says whether it is selected; the group's name is `label`. Buttons used
///   on their own are put in a container with a name, so that they are heard as one choice.
/// - **Motion.** The dot of a ring that is selected grows, and the ring turns to the `primary` colour with it. In a
///   theme with reduced motion both happen at once.
enum RadioSamples: DemoSamples {
    static let api = [
        "PantrixRadioButton", "PantrixRadioGroup", "PantrixRadioOption", "PantrixRadioStyle", "PantrixRadioColors"
    ]

    static let examples = [
        DemoExample("A group and its options") { RadioButtonGroupOfOptionsSample() },
        DemoExample("Side by side") { RadioButtonSideBySideSample() },
        DemoExample("A choice of size bound to a form") { RadioButtonInAFormSample() },
        DemoExample("Error") { RadioButtonErrorSample() },
        DemoExample("Disabled and read-only") { RadioButtonDisabledAndReadOnlySample() },
        DemoExample("On its own: inside cards") { RadioButtonInCardsSample() },
        DemoExample("Its own colours") { RadioButtonOwnColorsSample() },
        DemoExample("Style") { RadioButtonOwnStyleSample() },
        DemoExample("The rings at the end") { RadioButtonAtTheEndSample() },
        DemoExample("The label's type") { RadioButtonLabelStyleSample() },
        DemoExample("The help's colour") { RadioSupportingColorSample() }
    ]
}

/// `PantrixRadioGroup` lays the options out one under another below `label`, and writes `supportingText` at the very
/// bottom. Each option is a `PantrixRadioOption`; here what each one means is written under it. "Store pickup" cannot
/// be selected (`enabled: false`): a press on it does nothing and the arrow keys skip it.
///
/// Try it with an attached keyboard: while an option has the focus, the down and up arrows move the selection and the
/// focus together, and wrap around from the last option to the first.
private struct RadioButtonGroupOfOptionsSample: View {
    @State private var delivery = "standard"

    var body: some View {
        PantrixRadioGroup(
            options: Delivery.options,
            selected: $delivery,
            label: String(localized: "Delivery"),
            supportingText: String(localized: "You can change it until the order ships"),
            tagKey: "delivery"
        )
    }
}

/// The ways of delivery: how long each takes is written under it, and the last one cannot be selected.
private enum Delivery {
    static var options: [PantrixRadioOption<String>] {
        [
            PantrixRadioOption(
                value: "standard",
                label: String(localized: "Standard"),
                supportingText: String(localized: "Three to five working days"),
                tagKey: "standard"
            ),
            PantrixRadioOption(
                value: "express",
                label: String(localized: "Express"),
                supportingText: String(localized: "Next working day"),
                tagKey: "express"
            ),
            PantrixRadioOption(
                value: "pickup",
                label: String(localized: "Store pickup"),
                supportingText: String(localized: "Not available in your city yet"),
                enabled: false,
                tagKey: "pickup"
            )
        ]
    }
}

/// `orientation: .horizontal` lays the options out side by side: as many on a line as the width takes, and the rest on
/// the next line. The rings are aligned on the first line of their labels, whether or not something is written under a
/// label.
///
/// The left and right arrows move the selection too; in a right-to-left layout they swap directions. The down and up
/// arrows are the next and the previous option in both orientations.
private struct RadioButtonSideBySideSample: View {
    @State private var digest = "weekly"

    var body: some View {
        PantrixRadioGroup(
            options: [
                PantrixRadioOption(value: "daily", label: String(localized: "Every day"), tagKey: "daily"),
                PantrixRadioOption(value: "weekly", label: String(localized: "Once a week"), tagKey: "weekly"),
                PantrixRadioOption(value: "monthly", label: String(localized: "Once a month"), tagKey: "monthly"),
                PantrixRadioOption(value: "never", label: String(localized: "Never"), tagKey: "never")
            ],
            selected: $digest,
            orientation: .horizontal,
            label: String(localized: "Digest email"),
            tagKey: "digest"
        )
    }
}

/// The `PantrixRadioGroup` that takes a `field` is bound to a form's field: it gets its selection, its error and its
/// name from the field. This is how a choice that has to be made is built: the field starts at nil and carries the rule
/// `.required`. The field's id is the automation key: the group is `RadioGroup_size`, and its options are named inside
/// it.
///
/// Press "Add to cart" without picking a size: the rule's message takes the place of the supporting text, the rings
/// turn to the error's colour and the group is brought into view. The sizes are laid out side by side; "XL" is sold out
/// and cannot be selected.
private struct RadioButtonInAFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()
    private let sizes = ["XS", "S", "M", "L", "XL", "XXL"].map { size in
        PantrixRadioOption(value: size.lowercased(), label: size, enabled: size != "XL", tagKey: size.lowercased())
    }

    var body: some View {
        PantrixRadioGroup(
            field: form.field("size", nil, .required(String(localized: "Choose a size to continue"))),
            options: sizes,
            orientation: .horizontal,
            label: String(localized: "Size"),
            supportingText: String(localized: "Runs small; if you are between sizes, choose the larger one")
        )
        PantrixButton(String(localized: "Add to cart"), form: form, tagKey: "add_to_cart") { addToCart() }
    }

    private func addToCart() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Added to cart"), tagKey: "added_to_cart")
        }
    }
}

/// `error` turns the rings and the text under the group to the theme's `danger` role; the group tells VoiceOver that
/// the input is invalid, once. The texts under the options keep their colour: they say what an option is, not what is
/// wrong.
///
/// Here the example works out the error itself: `error` is true while none is selected. Pick one: the rings and the
/// text below go back to how they were.
private struct RadioButtonErrorSample: View {
    @State private var invoice: String?

    var body: some View {
        PantrixRadioGroup(
            options: [
                PantrixRadioOption(
                    value: "personal",
                    label: String(localized: "Personal"),
                    supportingText: String(localized: "The invoice is issued in your name"),
                    tagKey: "personal"
                ),
                PantrixRadioOption(
                    value: "company",
                    label: String(localized: "Company"),
                    supportingText: String(localized: "A tax number is required"),
                    tagKey: "company"
                )
            ],
            selected: $invoice,
            label: String(localized: "Invoice type"),
            supportingText: invoice == nil
                ? String(localized: "Choose a type to continue") : String(localized: "You can change it later"),
            error: invoice == nil,
            tagKey: "invoice"
        )
    }
}

/// `.disabled(true)`, SwiftUI's own, on the group disables every option; the label and the supporting text are written
/// in the disabled text colour too. Which option is selected can still be seen.
///
/// A `PantrixRadioButton` given `readOnly: true` takes no press and no focus, its colours do not change, and it still
/// says its name and that it is selected.
private struct RadioButtonDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixRadioGroup(
            options: [
                PantrixRadioOption(value: "card", label: String(localized: "Card"), tagKey: "card"),
                PantrixRadioOption(value: "transfer", label: String(localized: "Bank transfer"), tagKey: "transfer")
            ],
            selected: .constant("card"),
            orientation: .horizontal,
            label: String(localized: "Payment"),
            supportingText: String(localized: "Disabled: your saved card will be charged"),
            tagKey: "payment"
        )
        .disabled(true)
        PantrixRadioButton(
            selected: true,
            readOnly: true,
            label: String(localized: "Read-only"),
            supportingText: String(localized: "Cannot be pressed; it only shows what was chosen"),
            tagKey: "read_only"
        ) {}
    }
}

/// On its own, `PantrixRadioButton` is for a layout a group cannot make: here each option is inside a card. The caller
/// holds the selection: each button is told whether it is selected through `selected`, and asks through its action when
/// it is pressed.
///
/// The column is a container with a name, `.accessibilityElement(children: .contain)` and `.accessibilityLabel(_:)`:
/// VoiceOver says the name on the way into it, and the buttons are heard as one choice. Moving with the arrow keys is
/// the group's work, and there is none of it here.
private struct RadioButtonInCardsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var plan = "monthly"

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            PantrixCard(variant: .outlined) {
                PantrixRadioButton(
                    selected: plan == "monthly",
                    label: String(localized: "Monthly"),
                    supportingText: String(localized: "Renews every month; you can cancel at any time"),
                    tagKey: "plan_monthly"
                ) {
                    plan = "monthly"
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            PantrixCard(variant: .outlined) {
                PantrixRadioButton(
                    selected: plan == "yearly",
                    label: String(localized: "Yearly"),
                    supportingText: String(localized: "Paid once a year"),
                    tagKey: "plan_yearly"
                ) {
                    plan = "yearly"
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: 360)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "Plan"))
    }
}

/// `colors` paints every option of the group. Here only the selected ring's colour was given
/// (`PantrixRadioColors(selected: …)`): the selected ring and its dot are in the app's own purple, and the others stay
/// in the theme's colour.
///
/// These are the colours of a ring that can be selected and is not in error. A disabled option and a group in error are
/// drawn in the theme's colours, even when colours are given.
private struct RadioButtonOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var wrapping = "gift"

    var body: some View {
        PantrixRadioGroup(
            options: [
                PantrixRadioOption(value: "plain", label: String(localized: "Plain"), tagKey: "plain"),
                PantrixRadioOption(value: "gift", label: String(localized: "Gift wrap"), tagKey: "gift")
            ],
            selected: $wrapping,
            orientation: .horizontal,
            label: String(localized: "Wrapping"),
            supportingText: String(
                localized: "The selected ring's colour was passed in; the others are in the theme's colour"
            ),
            colors: PantrixRadioColors(selected: theme.ownColor.color),
            tagKey: "wrapping"
        )
    }
}

/// `style` changes the ring of every option of the group: `size` is the size of the ring, `dotSize` that of the dot in
/// it, and `strokeWidth` how thick the ring's line is. Only the fields that are given change; the rest comes from the
/// theme's style.
///
/// The ring here is 28 points, its dot 14 and its line 3. The ring's colour is not part of the style: it comes from the
/// state and from `colors`.
private struct RadioButtonOwnStyleSample: View {
    @State private var seat = "window"

    var body: some View {
        PantrixRadioGroup(
            options: [
                PantrixRadioOption(value: "window", label: String(localized: "Window"), tagKey: "window"),
                PantrixRadioOption(value: "aisle", label: String(localized: "Aisle"), tagKey: "aisle")
            ],
            selected: $seat,
            orientation: .horizontal,
            label: String(localized: "Seat"),
            style: PantrixRadioStyle(size: 28, dotSize: 14, strokeWidth: 3),
            tagKey: "seat"
        )
    }
}

/// The rings after the labels (`controlPosition: .end`): options one under another take the group's width, and their
/// rings stand in a column at the group's end.
private struct RadioButtonAtTheEndSample: View {
    @State private var delivery = "standard"

    var body: some View {
        PantrixRadioGroup(
            options: Delivery.options,
            selected: $delivery,
            label: String(localized: "Delivery"),
            controlPosition: .end,
            tagKey: "delivery_end"
        )
        .frame(maxWidth: 360)
    }
}

/// `labelStyle` is the label's type; without it, the theme's `label`. Here the options are models' names and are
/// written in the code's type, the chosen one's name in `primary`. The ring stands on the label's first line whatever
/// the type. The type's colour is the label's while the button is enabled; a disabled button writes its label in the
/// disabled colour.
private struct RadioButtonLabelStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chosen = "sonnet"
    private let models = [(key: "sonnet", name: "claude-sonnet-4-6"), (key: "haiku", name: "claude-haiku-4-5")]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            ForEach(models, id: \.key) { model in
                PantrixRadioButton(
                    selected: model.key == chosen,
                    label: model.name,
                    labelStyle: theme.typography.code.merged(
                        with: PantrixTextStyle(
                            weight: .bold,
                            color: model.key == chosen ? theme.colors.primary.color : nil
                        )
                    ),
                    tagKey: model.key
                ) {
                    chosen = model.key
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "Model"))
    }
}

/// The supporting text's own colour (`supportingTextStyle`): the note of a provider that needs a key that cannot be
/// stored, in the warning's colour. The colour holds while the button is enabled and not in error; a disabled button
/// writes it in the disabled colour.
private struct RadioSupportingColorSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var provider = "pantrix"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixRadioButton(
                selected: provider == "pantrix",
                label: "Pantrix",
                supportingText: String(localized: "The server's own model"),
                tagKey: "pantrix"
            ) {
                provider = "pantrix"
            }
            PantrixRadioButton(
                selected: provider == "other",
                label: String(localized: "Outside provider"),
                supportingText: String(localized: "Needs a key this server can't store"),
                supportingTextStyle: theme.typography.footnote.merged(
                    with: PantrixTextStyle(color: theme.colors.warning.color)
                ),
                tagKey: "other"
            ) {
                provider = "other"
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "Provider"))
    }
}
