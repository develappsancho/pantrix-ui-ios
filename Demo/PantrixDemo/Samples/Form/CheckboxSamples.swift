import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A box that is checked or not, and the label beside it. It is for options that are independent of each other:
/// subscribing to a newsletter, accepting a condition, selecting a few rows of a list. `PantrixTriStateCheckbox` shows
/// a third state too: the "select all" box, which is neither checked nor unchecked while some of the rows under it are
/// selected.
///
/// The box changes nothing by itself: it is whatever `checked` says. A press writes the value that is asked for into
/// the binding; the caller keeps the state.
///
/// - **One target.** The box, the label and the supporting text are one target: a press on the text changes the box
///   too. However small the box is, the row takes the 44 points a finger needs.
/// - **Label and supporting text.** `label` stands beside the box, and `supportingText` under it in smaller text. The
///   box is on the label's first line, however many lines the text runs to.
/// - **Three states.** `PantrixTriStateCheckbox` takes a `PantrixCheckboxState`: `.on`, `.off` or `.indeterminate`. An
///   indeterminate box draws a dash, and VoiceOver says "Partially selected", not that it is off. What a press leads to
///   is the caller's to say.
/// - **Error.** `error` turns the box and the supporting text to the theme's `danger` role; VoiceOver is told the input
///   is invalid.
/// - **Form.** The `PantrixCheckbox` that takes a `field` gets its value, its error and its name from the form's field.
///   The rule's message shows after the first change or on an attempt to submit the form, and takes the place of the
///   supporting text.
/// - **Read-only and disabled.** With `readOnly: true` the box takes no press and no focus, and still says its name and
///   its state. `.disabled(true)` draws the box in the disabled colours.
/// - **Colours of its own.** `PantrixCheckboxColors` takes the fill, the tick and the edge separately; one that is left
///   out stays in the theme's role. A disabled box and a box in error are drawn in the theme's colours even when
///   colours are given.
/// - **Style.** `PantrixCheckboxStyle` changes the box's size, its corners and the thickness of its lines, and the type
///   of the words beside it. The box is 22 points; its corners are the small step of the shape scale.
/// - **The box at the end.** `controlPosition: .end` puts the box after the label, at the end of the width the row is
///   given.
/// - **VoiceOver.** The row is heard as one control: its name is its label, and its state is said in the theme's
///   language. A box without a label gets its name from `accessibilityLabel`.
/// - **Motion.** The tick is drawn on and off, and the fill fades in and out with it. Where the theme's motion is
///   reduced, both happen at once.
enum CheckboxSamples: DemoSamples {
    static let api = [
        "PantrixCheckbox", "PantrixTriStateCheckbox", "PantrixCheckboxState", "PantrixCheckboxStyle",
        "PantrixCheckboxColors"
    ]

    static let examples = [
        DemoExample("Label and supporting text") { CheckboxLabelledSample() },
        DemoExample("Three states: select all") { CheckboxSelectAllSample() },
        DemoExample("Error") { CheckboxErrorSample() },
        DemoExample("Consent bound to a form") { CheckboxInAFormSample() },
        DemoExample("Disabled and read-only") { CheckboxDisabledAndReadOnlySample() },
        DemoExample("Without a label: in a row of a list") { CheckboxWithoutALabelSample() },
        DemoExample("Its own colours") { CheckboxOwnColorsSample() },
        DemoExample("Style") { CheckboxOwnStyleSample() },
        DemoExample("The box at the end") { CheckboxAtTheEndSample() }
    ]
}

/// Its plainest form: the `checked` binding gives the state and takes the value that is asked for. `label` stands
/// beside the box and `supportingText` under it, and the three are one target. Press the text: the box still changes.
private struct CheckboxLabelledSample: View {
    @State private var isSubscribed = true

    var body: some View {
        PantrixCheckbox(
            checked: $isSubscribed,
            label: String(localized: "Weekly newsletter"),
            supportingText: String(localized: "One email a week; you can unsubscribe at any time"),
            tagKey: "newsletter"
        )
    }
}

/// `PantrixTriStateCheckbox` draws a third state. While some of the boxes under it are selected, "All notifications" is
/// neither checked nor unchecked: it shows a dash, and VoiceOver says "Partially selected".
///
/// The caller works out the state, not the box: `.on` if all are selected, `.off` if none is selected, `.indeterminate`
/// in between. The action only tells that it was pressed; here it selects them all, and when all are selected it clears
/// them all.
private struct CheckboxSelectAllSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chosen: Set = [0]

    private var notifications: [String] {
        [
            String(localized: "Shipping status"),
            String(localized: "Promotions"),
            String(localized: "Account security")
        ]
    }

    private var all: PantrixCheckboxState {
        chosen.isEmpty ? .off : chosen.count == notifications.count ? .on : .indeterminate
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixTriStateCheckbox(
                state: all,
                label: String(localized: "All notifications"),
                tagKey: "all_notifications"
            ) {
                chosen = all == .on ? [] : Set(notifications.indices)
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(notifications.indices, id: \.self) { index in
                    PantrixCheckbox(
                        checked: isChosen(index),
                        label: notifications[index],
                        tagKey: "notification_\(index)"
                    )
                }
            }
            .padding(.leading, theme.spacing.xl)
        }
    }

    private func isChosen(_ index: Int) -> Binding<Bool> {
        Binding {
            chosen.contains(index)
        } set: { isOn in
            if isOn { chosen.insert(index) } else { chosen.remove(index) }
        }
    }
}

/// `error` turns the box and the supporting text to the theme's `danger` role, and VoiceOver is told the input is
/// invalid. While the error lasts, the supporting text is the message itself: it says what to put right.
///
/// Here the example works out the error itself: `error` is true while the box is unchecked. Check the box: the colour
/// and the text go back to what they were.
private struct CheckboxErrorSample: View {
    @State private var hasRead = false

    var body: some View {
        PantrixCheckbox(
            checked: $hasRead,
            label: String(localized: "I have read the privacy notice"),
            supportingText: hasRead
                ? String(localized: "Thank you") : String(localized: "Check this box to continue"),
            error: !hasRead,
            tagKey: "privacy"
        )
    }
}

/// The `PantrixCheckbox` that takes a `field` is bound to a field of a form: it gets its value, its error and its name
/// from the field, and is given no `checked`. The field's id is the automation key: this box is `Checkbox_terms`.
///
/// Press "Send" without checking the box: the message of the `.mustBeTrue` rule takes the place of the supporting text,
/// and the box is brought into view. When the box is checked the message goes away; when the form is submitted, the
/// app's snackbar lets you know.
private struct CheckboxInAFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixCheckbox(
            field: form.field("terms", false, .mustBeTrue(String(localized: "Accept the terms to continue"))),
            label: String(localized: "I accept the terms of use"),
            supportingText: String(localized: "You can read them before sending")
        )
        PantrixButton(String(localized: "Send"), form: form, tagKey: "send") { send() }
    }

    private func send() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Form sent"), tagKey: "form_sent")
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the box in the disabled colours: the box takes no press, and VoiceOver says
/// that it is dimmed.
///
/// With `readOnly: true` the box takes no press and no focus either, but its colours do not change, and it still says
/// its name and its state. It is only for showing what was selected.
private struct CheckboxDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixCheckbox(checked: .constant(true), label: String(localized: "Disabled"), tagKey: "off")
            .disabled(true)
        PantrixCheckbox(
            checked: .constant(true),
            readOnly: true,
            label: String(localized: "Read-only"),
            supportingText: String(localized: "Cannot be pressed; it only shows its state"),
            tagKey: "read_only"
        )
    }
}

/// A box without a label: in a row of a table or a list, the text is already in the row. `accessibilityLabel` tells
/// VoiceOver the box's name: "Select order 1042".
///
/// The text in the row is no part of the box: what is pressed is the box and the room for a finger reserved around it.
private struct CheckboxWithoutALabelSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var selected: Set = ["1042"]
    private let orders = ["1042", "1043", "1044"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(orders, id: \.self) { number in
                HStack(spacing: theme.spacing.sm) {
                    PantrixCheckbox(
                        checked: isSelected(number),
                        accessibilityLabel: String(localized: "Select order \(number)"),
                        tagKey: "order_\(number)"
                    )
                    PantrixText(String(localized: "Order \(number)"))
                    Spacer(minLength: 0)
                    PantrixText(String(localized: "Preparing"), color: theme.colors.textSecondary)
                }
            }
        }
        .frame(maxWidth: 360)
        PantrixText(String(localized: "Orders selected: \(selected.count)"), color: theme.colors.textSecondary)
    }

    private func isSelected(_ number: String) -> Binding<Bool> {
        Binding {
            selected.contains(number)
        } set: { isOn in
            if isOn { selected.insert(number) } else { selected.remove(number) }
        }
    }
}

/// `colors` changes only the fields that are given: the fill of the "Gift wrap" box is in the app's own purple, and its
/// tick in the colour that reads on that purple; its edge stays in the theme's colour. Uncheck the box: its edge is the
/// same as the other boxes'.
///
/// These are the colours of a box that can be pressed and is not in error. The second box was given the same colours
/// too, but it is disabled: it is drawn in the theme's disabled colours. A box in error stays in the theme's `danger`
/// role as well.
private struct CheckboxOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isWrapped = true

    var body: some View {
        let own = PantrixCheckboxColors(checked: theme.ownColor.color, checkmark: theme.ownColor.onColor)
        PantrixCheckbox(
            checked: $isWrapped,
            label: String(localized: "Gift wrap"),
            supportingText: String(localized: "The box's fill and tick were given by the caller"),
            colors: own,
            tagKey: "gift_wrap"
        )
        PantrixCheckbox(
            checked: .constant(true),
            label: String(localized: "Gift note"),
            supportingText: String(
                localized: "The same colours were given; a disabled box stays in the theme's colour"
            ),
            colors: own,
            tagKey: "gift_note"
        )
        .disabled(true)
    }
}

/// `style` changes the geometry of one box: `size` is the box's size, `shape` its corners, and `strokeWidth` the
/// thickness of the lines of the edge and the tick. Only the fields that are given change; the rest comes from the
/// theme's style.
///
/// The first box is 24 points and its line is 3 points; the second has square corners. The box's colour is no part of
/// the style: it comes from the state and from `colors`.
private struct CheckboxOwnStyleSample: View {
    @State private var isLarge = true
    @State private var isSquare = true

    var body: some View {
        PantrixCheckbox(
            checked: $isLarge,
            label: String(localized: "Large box, thick line"),
            style: PantrixCheckboxStyle(size: 24, strokeWidth: 3),
            tagKey: "large"
        )
        PantrixCheckbox(
            checked: $isSquare,
            label: String(localized: "Square box"),
            style: PantrixCheckboxStyle(shape: .fixed(.rectangle)),
            tagKey: "square"
        )
    }
}

/// The box after the label (`controlPosition: .end`): a list's options, with the boxes one under another at the
/// column's end. The rows take the column's width by themselves.
private struct CheckboxAtTheEndSample: View {
    @State private var backsUpPhotos = true
    @State private var backsUpContacts = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixCheckbox(
                checked: $backsUpPhotos,
                label: String(localized: "Back up photos"),
                controlPosition: .end,
                tagKey: "photos_end"
            )
            PantrixCheckbox(
                checked: $backsUpContacts,
                label: String(localized: "Back up contacts"),
                controlPosition: .end,
                tagKey: "contacts_end"
            )
        }
        .frame(maxWidth: 360)
    }
}
