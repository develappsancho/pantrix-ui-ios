import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A button that is only an icon: close, refresh, search. It is square, as tall as a `PantrixButton` of the same size,
/// and fully round by default. As it has no label, `accessibilityLabel` says what it does.
///
/// - **Six variants.** `variant` picks the button's colours: they are `PantrixButton`'s variants. The default is
///   `.text`: it has no surface, and is for the actions in a toolbar.
/// - **Five sizes.** `size` picks the button's side and its icon's size together: the button from 24 points to 56, its
///   icon from 16 to 32.
/// - **Touch target.** At least 44 points each way are kept for the button: one that is drawn small can be pressed with
///   a finger too.
/// - **Shape.** It is fully round; `shape` gives it one of the theme's shapes, or any `PantrixShape`.
/// - **Description.** `accessibilityLabel` is the name VoiceOver reads, and it names the action, not the icon: "Close",
///   not "cross".
/// - **A button without a description.** `nil` is given only to a button that repeats what something VoiceOver already
///   reaches does. Such a button is hidden from it; a finger and a pointer still press it.
/// - **Its own content.** There is a second `PantrixIconButton` that takes content in place of an icon: an icon with a
///   badge, a symbol of Apple's, an icon that moves. VoiceOver reads the description alone.
/// - **Colours.** By default `colors` is the variant's colours in the `primary` role, and for `.destructive` in the
///   `danger` role; `PantrixColor.buttonColors(_:)` gives them in another role, and `PantrixButtonColors` in a colour
///   entirely its own.
/// - **Disabled.** `.disabled(true)`, SwiftUI's own, draws the button faded, and the button takes no press. A variant
///   with no fill stays without one when disabled.
enum IconButtonSamples: DemoSamples {
    static let api = [
        "PantrixIconButton", "PantrixButtonVariant", "PantrixButtonSize", "PantrixButtonColors",
        "PantrixButtonVariant.colors", "PantrixColor.buttonColors", "PantrixIconButtonStyle",
        "PantrixIconButtonSizeStyle"
    ]

    static let examples = [
        DemoExample("At its plainest") { IconButtonPlainSample() },
        DemoExample("Variants") { IconButtonVariantsSample() },
        DemoExample("Sizes") { IconButtonSizesSample() },
        DemoExample("Shape and style") { IconButtonShapeAndStyleSample() },
        DemoExample("Disabled") { IconButtonDisabledSample() },
        DemoExample("In another role and in a colour of its own") { IconButtonRolesAndOwnColorsSample() },
        DemoExample("Its own content: an icon with a badge") { IconButtonOwnContentSample() },
        DemoExample("A button without a description") { IconButtonWithoutADescriptionSample() }
    ]
}

/// The least it takes: an icon, a description that says what it does, and the action to run when it is pressed. Its
/// variant is `.text` and its size `.medium`: a round button of 40 points with no fill.
///
/// Press the button: the line under it says how many times it was pressed. As it has no fill, the button's circle shows
/// while it is pressed and while a pointer is over it.
private struct IconButtonPlainSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var refreshed = 0

    var body: some View {
        PantrixIconButton(.refresh, accessibilityLabel: String(localized: "Refresh"), tagKey: "refresh") {
            refreshed += 1
        }
        PantrixText(
            String(localized: "Times refreshed: \(refreshed)"),
            color: theme.colors.textSecondary,
            tagKey: "refreshed"
        )
    }
}

/// `variant` picks the button's colours; all six are `PantrixButton`'s variants. `.solid` is the main action on a
/// screen, `.outline`, `.soft` and `.subtle` are secondary actions, and `.destructive` says the action cannot be
/// undone.
///
/// The default is `.text`: it has no surface, and only its icon is drawn. It is for the actions in a toolbar.
private struct IconButtonVariantsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                PantrixIconButton(
                    .star,
                    accessibilityLabel: String(localized: "Button in the \("\(variant)") variant"),
                    variant: variant,
                    tagKey: "variant_\(variant)"
                ) {}
            }
        }
    }
}

/// `size` picks one of five sizes: the button is a square of 24, 32, 40, 48 or 56 points, and its icon is 16, 20, 24,
/// 28 or 32 points. The default is `.medium`. Beside a `PantrixButton` of the same size, the two are the same height.
///
/// The room around the small buttons is the touch target: a button is drawn small but takes up at least the 44 points a
/// finger needs.
private struct IconButtonSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                PantrixIconButton(
                    .plus,
                    accessibilityLabel: String(localized: "Button in the \("\(size)") size"),
                    variant: .soft,
                    size: size,
                    tagKey: "size_\(size)"
                ) {}
            }
        }
    }
}

/// An icon button is fully round. `shape` changes that: the second button has the theme's medium roundness
/// (`shapes.md`), and the third has square corners (`shapes.none`).
///
/// `style` changes the button's dimensions: an icon button's own style is `PantrixIconButtonStyle`, apart from the text
/// buttons' `PantrixButtonStyle`. The last button is still `.medium`, but its icon is drawn at the scale's `md` (16
/// points) instead of its `xl` (24 points). Only the field that is set changes, and the rest comes from the theme's
/// style.
private struct IconButtonShapeAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixIconButton(
                .folder,
                accessibilityLabel: String(localized: "Fully round button"),
                variant: .soft,
                tagKey: "pill"
            ) {}
            PantrixIconButton(
                .folder,
                accessibilityLabel: String(localized: "Slightly round button"),
                variant: .soft,
                shape: theme.shapes.md,
                tagKey: "rounded"
            ) {}
            PantrixIconButton(
                .folder,
                accessibilityLabel: String(localized: "Square-cornered button"),
                variant: .soft,
                shape: theme.shapes.none,
                tagKey: "square"
            ) {}
            PantrixIconButton(
                .folder,
                accessibilityLabel: String(localized: "Button with a small icon"),
                variant: .soft,
                style: PantrixIconButtonStyle(medium: PantrixIconButtonSizeStyle(iconSize: .medium)),
                tagKey: "small_icon"
            ) {}
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the button faded, and the button takes no press. A variant with a fill takes
/// the theme's disabled fill; `.text` and `.outline`, which have no fill, stay without one when disabled, and do not
/// turn into a grey shape.
private struct IconButtonDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let variants: [PantrixButtonVariant] = [.text, .outline, .soft, .solid]

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach(variants, id: \.self) { variant in
                PantrixIconButton(
                    .calendar,
                    accessibilityLabel: String(localized: "Add to calendar"),
                    variant: variant,
                    tagKey: "disabled_\(variant)"
                ) {}
            }
        }
        .disabled(true)
    }
}

/// A variant's colours come from the theme's `primary` role, and `.destructive`'s from the `danger` role.
/// `PantrixColor.buttonColors(_:)` gives the same variant in another role: the first two buttons are in the `success`
/// and `danger` roles.
///
/// The last button's colour is in none of the theme's roles: `PantrixButtonColors` takes the fill and the icon's colour
/// directly. The icon is given no colour of its own: it takes the button's content colour by itself.
private struct IconButtonRolesAndOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixIconButton(
                .check,
                accessibilityLabel: String(localized: "Approve"),
                variant: .soft,
                colors: theme.colors.success.buttonColors(.soft),
                tagKey: "approve"
            ) {}
            PantrixIconButton(
                .close,
                accessibilityLabel: String(localized: "Reject"),
                variant: .outline,
                colors: theme.colors.danger.buttonColors(.outline),
                tagKey: "reject"
            ) {}
            PantrixIconButton(
                .star,
                accessibilityLabel: String(localized: "Add to collection"),
                colors: PantrixButtonColors(container: theme.ownColor.color, content: theme.ownColor.onColor),
                tagKey: "own_colors"
            ) {}
        }
    }
}

/// The `PantrixIconButton` that takes content in place of an icon: here an icon with a badge at its corner. The content
/// is drawn in the button's content colour.
///
/// What is in the button is a picture of what the description says: VoiceOver reads the description alone. So the
/// badge's count is written in the description, "Inbox, 3 unread"; the badge itself is not read. "New message" raises
/// the count, and a press on the icon button resets it.
private struct IconButtonOwnContentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var unread = 3

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixIconButton(
                accessibilityLabel: unread > 0
                    ? String(localized: "Inbox, \(unread) unread") : String(localized: "Inbox"),
                tagKey: "inbox"
            ) {
                unread = 0
            } content: {
                PantrixBadgedBox {
                    PantrixIcon(.inbox)
                } badge: {
                    if unread > 0 { PantrixBadge(count: unread) }
                }
            }
            PantrixButton(String(localized: "New message"), variant: .outline, size: .small, tagKey: "new_message") {
                unread += 1
            }
        }
    }
}

/// `accessibilityLabel: nil` is given only to a button that repeats what something else already does. Here the whole
/// card is pressed and opens the order; the arrow at its end does the same thing and is a sign for the eye alone.
///
/// Such a button is hidden from VoiceOver: what would be read there has no name, and it says nothing the card has not
/// said. A finger and a pointer still press it. A button that is the only way to its action always has a description.
private struct IconButtonWithoutADescriptionSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var opened = 0

    var body: some View {
        PantrixCard(variant: .outlined, tagKey: "order") {
            opened += 1
        } content: {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText(String(localized: "Order 8F2A-19C4"), style: theme.typography.callout)
                    PantrixText(String(localized: "Arrives tomorrow"), color: theme.colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                PantrixIconButton(.chevronForward, accessibilityLabel: nil, tagKey: "open_order") { opened += 1 }
            }
        }
        .frame(maxWidth: 360)
        PantrixText(
            String(localized: "Times the order was opened: \(opened)"),
            color: theme.colors.textSecondary,
            tagKey: "order_opened"
        )
    }
}
