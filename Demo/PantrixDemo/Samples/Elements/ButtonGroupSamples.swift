import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A few actions of the same rank, drawn as one control or side by side with the same gap between them: a toolbar, a
/// stepper, the two buttons under a dialog.
///
/// The group chooses nothing and none of its buttons stays selected. Where one of several options stays selected, use a
/// `PantrixSegmentButton`: it says which one is selected.
///
/// - **Attached or apart.** With `attached` on, which is its default, the buttons touch: the group has one shape, one
///   edge around it and a line between each two buttons. With it off, the same buttons stand with a gap between them,
///   each with its own shape and edge.
/// - **Row or column.** `orientation` lays the buttons out side by side or one under another. In a column they are all
///   as wide as the widest.
/// - **Width.** In a row each button is as wide as what it says. In a narrow space the short ones stay whole and the
///   long ones share what is left; with `equalWidth` they all share the group's width equally.
/// - **A label or an icon alone.** `PantrixGroupButton` has two initializers: a label, with or without an icon before
///   it; or an icon alone. For a button that is an icon alone, `accessibilityLabel` is required.
/// - **Each button is a button.** VoiceOver stops at each of them and says its name and its role, and each draws its
///   own focus ring and reports its own press.
/// - **A button's own state.** `enabled`, `loading`, `variant` and `colors` can be given to each `PantrixGroupButton`
///   separately. The group's `variant`, `size` and `colors` are for all the buttons, and so is `.disabled(_:)` on the
///   group.
/// - **Touch target.** An attached group keeps the touch target of 44 points once, around itself; each of its buttons
///   is at least that long along the group.
/// - **Automation.** The buttons are named inside the group's tag: `ButtonGroup_clipboard.Button_copy`. A button that
///   is an icon alone is tagged as an `IconButton`, and a button without a key by its index.
enum ButtonGroupSamples: DemoSamples {
    static let api = [
        "PantrixButtonGroup", "PantrixGroupButton", "PantrixButtonVariant", "PantrixButtonSize",
        "PantrixButtonGroupStyle", "PantrixButtonColors", "PantrixColor.buttonColors"
    ]

    static let examples = [
        DemoExample("An attached toolbar") { ButtonGroupToolbarSample() },
        DemoExample("A stepper of icons alone") { ButtonGroupStepperSample() },
        DemoExample("Labels read by their description") { ButtonGroupDescribedLabelsSample() },
        DemoExample("Variants") { ButtonGroupVariantsSample() },
        DemoExample("Sizes") { ButtonGroupSizesSample() },
        DemoExample("A column of actions") { ButtonGroupColumnSample() },
        DemoExample("Apart and of equal width") { ButtonGroupApartAndEqualSample() },
        DemoExample("In a narrow space") { ButtonGroupNarrowRoomSample() },
        DemoExample("In a role's colours") { ButtonGroupRoleColorsSample() },
        DemoExample("In its own colour") { ButtonGroupOwnColorsSample() },
        DemoExample("Shape and style") { ButtonGroupShapeAndStyleSample() },
        DemoExample("A disabled group") { ButtonGroupDisabledSample() }
    ]
}

/// Its shortest form: a list of buttons. The group is attached and its variant is `.outline`: there is one edge around
/// it and a line between each two buttons, and the corners are only at the group's two ends.
///
/// The first button has an icon before its label; the last is an icon alone and says what it does with
/// `accessibilityLabel`. Each button is a button in its own right: VoiceOver stops at each of them and says its name.
/// Press a button: the line below names the last action.
private struct ButtonGroupToolbarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var last: String?

    var body: some View {
        let copy = String(localized: "Copy")
        let paste = String(localized: "Paste")
        let more = String(localized: "More actions")
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(copy, icon: .copy, tagKey: "copy") { last = copy },
                PantrixGroupButton(paste, tagKey: "paste") { last = paste },
                PantrixGroupButton(icon: .moreHorizontal, accessibilityLabel: more, tagKey: "more") { last = more }
            ],
            tagKey: "clipboard"
        )
        PantrixText(
            last.map { String(localized: "Last action: \($0)") } ?? String(localized: "No action pressed yet"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "clipboard_result"
        )
    }
}

/// A stepper made of icons alone, in the `.soft` variant. A button that is an icon alone is written with the second
/// initializer of `PantrixGroupButton`, and there `accessibilityLabel` is required: a button is never decoration.
///
/// `enabled` is given to each button separately: at the lower limit the minus button cannot be pressed, and the plus
/// button can.
private struct ButtonGroupStepperSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var count = 1

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixButtonGroup(
                buttons: [
                    PantrixGroupButton(
                        icon: .minus,
                        accessibilityLabel: String(localized: "Decrease"),
                        enabled: count > 1,
                        tagKey: "minus"
                    ) {
                        count -= 1
                    },
                    PantrixGroupButton(
                        icon: .plus,
                        accessibilityLabel: String(localized: "Increase"),
                        tagKey: "plus"
                    ) {
                        count += 1
                    }
                ],
                variant: .soft,
                tagKey: "stepper"
            )
            PantrixText(String(localized: "Quantity: \(count)"), tagKey: "stepper_count")
        }
    }
}

/// Two buttons that change the text size. Their labels are "A-" and "A+": enough for someone who sees them, but they
/// mean nothing read aloud. So each has an `accessibilityLabel`, and VoiceOver reads that alone, not the label: "Make
/// text smaller", "Make text larger".
private struct ButtonGroupDescribedLabelsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var percent = 100

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixButtonGroup(
                buttons: [
                    PantrixGroupButton(
                        String(localized: "A-"),
                        enabled: percent > 80,
                        accessibilityLabel: String(localized: "Make text smaller"),
                        tagKey: "smaller"
                    ) {
                        percent -= 10
                    },
                    PantrixGroupButton(
                        String(localized: "A+"),
                        enabled: percent < 150,
                        accessibilityLabel: String(localized: "Make text larger"),
                        tagKey: "larger"
                    ) {
                        percent += 10
                    }
                ],
                tagKey: "text_size"
            )
            PantrixText(String(localized: "Text size: \(percent)%"), tagKey: "text_size_percent")
        }
    }
}

/// `variant` is the variant of every button that has none of its own; when it is not given, it is `.outline`. In the
/// variants that have an edge, `.outline` and `.subtle`, there is one edge around the group and the lines between the
/// buttons are in its colour. In those without an edge, only the lines between the buttons are drawn.
private struct ButtonGroupVariantsSample: View {
    private let variants: [PantrixButtonVariant] = [.outline, .subtle, .soft, .solid, .text]

    var body: some View {
        ForEach(variants, id: \.self) { variant in
            PantrixButtonGroup(
                buttons: [
                    PantrixGroupButton(String(localized: "Previous"), tagKey: "previous") {},
                    PantrixGroupButton(String(localized: "Next"), tagKey: "next") {}
                ],
                variant: variant,
                tagKey: "variant_\(variant)"
            )
        }
    }
}

/// `size` is the size of every button in the group, so that they all line up: here `.small`, `.medium` and `.large`.
/// When it is not given, it is `.medium`.
private struct ButtonGroupSizesSample: View {
    private let sizes: [PantrixButtonSize] = [.small, .medium, .large]

    var body: some View {
        ForEach(sizes, id: \.self) { size in
            PantrixButtonGroup(
                buttons: [
                    PantrixGroupButton(String(localized: "Cut"), tagKey: "cut") {},
                    PantrixGroupButton(String(localized: "Copy"), tagKey: "copy") {},
                    PantrixGroupButton(String(localized: "Paste"), tagKey: "paste") {}
                ],
                size: size,
                tagKey: "size_\(size)"
            )
        }
    }
}

/// `orientation: .vertical` lays the buttons out one under another: they are all as wide as the widest. In an attached
/// column the corners are at the top and the bottom of the group, and the lines between the buttons are horizontal.
///
/// The action that deletes carries its own variant: on that button the `variant` of `PantrixGroupButton` takes the
/// place of the group's.
private struct ButtonGroupColumnSample: View {
    var body: some View {
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Rename"), tagKey: "rename") {},
                PantrixGroupButton(String(localized: "Duplicate"), tagKey: "duplicate") {},
                PantrixGroupButton(String(localized: "Delete"), variant: .destructive, tagKey: "delete") {}
            ],
            orientation: .vertical,
            tagKey: "record"
        )
    }
}

/// The two actions under a dialog. With `attached: false` they stand apart, each with its own shape and edge, with the
/// style's gap between them. With `equalWidth: true` they share the group's width equally; here the group is 360 points
/// wide at most.
///
/// `loading` is the button's own state: when "Delete" is pressed it shows as loading for a short while and cannot be
/// pressed in the meantime. "Cancel" stops the loading.
private struct ButtonGroupApartAndEqualSample: View {
    @State private var isDeleting = false

    var body: some View {
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Cancel"), tagKey: "cancel") { isDeleting = false },
                PantrixGroupButton(
                    String(localized: "Delete"),
                    loading: isDeleting,
                    variant: .destructive,
                    tagKey: "delete"
                ) {
                    isDeleting = true
                }
            ],
            attached: false,
            equalWidth: true,
            tagKey: "footer"
        )
        .frame(maxWidth: 360)
        .task(id: isDeleting) {
            guard isDeleting else { return }
            try? await Task.sleep(for: .seconds(1.5))
            if !Task.isCancelled { isDeleting = false }
        }
    }
}

/// The same three buttons, twice, in a space 280 points wide. In a row each button is as wide as what it says; where
/// there is not enough room the short ones stay whole and the long one takes what is left, its label cut off with an
/// ellipsis.
///
/// The second group has `equalWidth: true`: the three buttons share the width equally, and the long label is cut off
/// sooner.
private struct ButtonGroupNarrowRoomSample: View {
    private var buttons: [PantrixGroupButton] {
        [
            PantrixGroupButton(String(localized: "Save"), tagKey: "save") {},
            PantrixGroupButton(String(localized: "Exit without saving and delete the draft"), tagKey: "discard") {},
            PantrixGroupButton(String(localized: "Cancel"), tagKey: "cancel") {}
        ]
    }

    var body: some View {
        PantrixButtonGroup(buttons: buttons, tagKey: "narrow").frame(width: 280)
        PantrixButtonGroup(buttons: buttons, equalWidth: true, tagKey: "narrow_equal").frame(width: 280)
    }
}

/// `colors` draws the group's buttons in the given colours instead of a variant's `primary` colours. Here
/// `PantrixColor.buttonColors(.outline)` gives the outlined button colours of the `success` role. In an attached group
/// the colour given for the edge is the colour of the group's one edge and of the lines between the buttons.
private struct ButtonGroupRoleColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Approve"), icon: .check, tagKey: "approve") {},
                PantrixGroupButton(String(localized: "Approve all"), tagKey: "approve_all") {}
            ],
            colors: theme.colors.success.buttonColors(.outline),
            tagKey: "review"
        )
    }
}

/// The first group's colour is in none of the theme's roles: `PantrixButtonColors` takes the fill, the content's colour
/// and the edge directly.
///
/// In the second group only one button has a colour of its own. On that button the `colors` of `PantrixGroupButton`
/// take the place of the group's colours and of its own variant; the button still stands inside the group's edge.
private struct ButtonGroupOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Add to collection"), icon: .star, tagKey: "collect") {},
                PantrixGroupButton(String(localized: "Share"), tagKey: "share") {}
            ],
            colors: PantrixButtonColors(container: own.container, content: own.onContainer, border: own.color),
            tagKey: "own_colors"
        )
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Edit"), tagKey: "edit") {},
                PantrixGroupButton(
                    String(localized: "Feature"),
                    colors: PantrixButtonColors(container: own.color, content: own.onColor),
                    tagKey: "feature"
                ) {}
            ],
            tagKey: "one_own_button"
        )
    }
}

/// In an attached group `shape` is the shape of the whole group: each button carries only the corners at its own end.
/// In a group whose buttons stand apart it is the shape of each button. The first group was drawn in the theme's
/// slightly rounded shape (`shapes.sm`).
///
/// `style` changes the group's geometry: in the second group `PantrixButtonGroupStyle(gap: 16)` widens the gap between
/// the buttons that stand apart. The buttons' sizes come from the button's own style, not from the group's.
private struct ButtonGroupShapeAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Print"), tagKey: "print") {},
                PantrixGroupButton(String(localized: "Export"), tagKey: "export") {},
                PantrixGroupButton(String(localized: "Share"), tagKey: "share") {}
            ],
            shape: theme.shapes.sm,
            tagKey: "less_round"
        )
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Back"), tagKey: "back") {},
                PantrixGroupButton(String(localized: "Forward"), tagKey: "forward") {}
            ],
            attached: false,
            style: PantrixButtonGroupStyle(gap: 16),
            tagKey: "wide_gap"
        )
    }
}

/// `.disabled(true)` on the group, SwiftUI's own, disables every button: none of them takes a press, and their labels
/// and the group's edge are drawn faded.
private struct ButtonGroupDisabledSample: View {
    var body: some View {
        PantrixButtonGroup(
            buttons: [
                PantrixGroupButton(String(localized: "Undo"), tagKey: "undo") {},
                PantrixGroupButton(String(localized: "Redo"), tagKey: "redo") {}
            ],
            tagKey: "locked"
        )
        .disabled(true)
    }
}
