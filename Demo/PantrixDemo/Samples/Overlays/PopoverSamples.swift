import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A layer that opens beside an element and shows more about it than the element itself can: what a status means, what
/// a field expects, a few controls for one row. There is no scrim, and the page stays in view around it; the popover
/// stands beside its anchor and moves with it as the content scrolls.
///
/// Whether the popover is open is the app's state, bound with `visible`. A press outside it, Escape and an anchor
/// scrolled out of view set it to false; a control inside the popover does not, unless its own `action` does. The first
/// press outside only closes: what is under it is not pressed, so a press on the anchor closes the popover and does not
/// open it again.
///
/// A closed popover draws nothing but its anchor: it stays in the view with `visible` false, and enters and leaves with
/// the theme's motion. A popover that is taken off the page while it is open goes at once, without motion.
///
/// - **Title.** `title` stands at the top of the popover and stays in place while the content scrolls. Every popover of
///   more than a line is given one.
/// - **Content.** `content` is a column under the title: a text, a link, a few buttons.
/// - **Side and alignment.** `side` says which side of the anchor the popover opens on, `alignment` how it lines up
///   along that side: left unsaid, it opens below the anchor and is centred on it. Where the side that is asked for has
///   no room, it takes the opposite side.
/// - **Inside the window.** It comes no closer than the style's `margin` to the edges of the window, its bars and the
///   keyboard, and is no larger than that room: its content wraps, and what does not fit scrolls under the title.
/// - **A popover that cannot be dismissed.** With `dismissible: false`, a press outside it, Escape and an anchor
///   scrolled out of view do not close it: only for a popover that something inside it closes.
/// - **Keyboard.** Escape closes it. A field under it that was being typed in gives up the keyboard as the popover
///   opens, and while it is open the page under it shows no focus.
/// - **Colours and style.** `colors` (`PantrixPopoverColors`) gives the fill and the colours of the title, of the
///   content and of the line around it; `style` (`PantrixPopoverStyle`) gives the corners, the widths, the tallest
///   height, the shadow and the distance to the anchor. Only the fields that are given change; the rest stay the
///   theme's.
/// - **Size.** Unless the style says otherwise it is 320 points wide and 320 points tall at the most, and its corners
///   are the theme's medium corner.
/// - **VoiceOver.** The popover's title is read as it opens; the title is the heading of the content. VoiceOver stays
///   in the popover while it is open, and since there is no scrim around it to press, the escape gesture closes it.
enum PopoverSamples: DemoSamples {
    static let api = [
        "PantrixPopover", "PantrixPopoverSide", "PantrixPopoverAlignment", "PantrixPopoverStyle",
        "PantrixPopoverColors", "PantrixOverlayPresentation"
    ]

    static let examples = [
        DemoExample("Information") { PopoverDetailsSample() },
        DemoExample("Side and alignment") { PopoverSideAndAlignmentSample() },
        DemoExample("At the edge") { PopoverAtTheEdgeSample() },
        DemoExample("Beside a field") { PopoverBesideAFieldSample() },
        DemoExample("Confirmation") { PopoverConfirmSample() },
        DemoExample("A required choice") { PopoverRequiredChoiceSample() },
        DemoExample("Long content") { PopoverLongContentSample() },
        DemoExample("Its own style") { PopoverOwnStyleSample() },
        DemoExample("Popovers side by side") { PopoverSideBySideSample() },
        DemoExample("Its own colours") { PopoverOwnColorsSample() },
        DemoExample("In a part in another theme") { PopoverInTheOtherThemeSample() },
        DemoExample("A sheet in a narrow window", windowed: true) { PopoverAdaptiveSample() },
        DemoExample("Its own room and shadow") { PopoverOwnRoomSample() }
    ]
}

/// At its plainest: an info button beside a row opens the popover; it holds more about the row, and a link. Whether the
/// popover is open is the screen's state, which `visible` is bound to: a press outside the popover and Escape set it to
/// false. A press on a control inside it does not: the link closes the popover in its own `action`.
///
/// The card's "Last event" line says what happened last. `onDismiss` is not the library's but this page's own: a few
/// lines on the binding, at the end of the code, that tell when the popover has closed itself.
private struct PopoverDetailsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        HStack(spacing: 0) {
            PantrixText(String(localized: "Delivery: Tuesday"))
            PantrixPopover(
                visible: $isOpen.onDismiss { log(String(localized: "Delivery popover closed")) },
                title: String(localized: "Delivery"),
                tagKey: "delivery"
            ) {
                PantrixIconButton(
                    .info,
                    accessibilityLabel: String(localized: "Delivery details"),
                    tagKey: "open_delivery"
                ) {
                    isOpen = true
                }
            } content: {
                PantrixText(
                    String(
                        localized: """
                            It arrives on Tuesday between 09:00 and 12:00. The courier calls ten minutes before.
                            """
                    )
                )
                PantrixLink(String(localized: "Track the parcel"), tagKey: "track") {
                    isOpen = false
                    log(String(localized: "Parcel tracking opened"))
                }
            }
        }
    }
}

extension Binding where Value == Bool {
    /// The same binding, which also runs `action` as what it opens closes itself.
    fileprivate func onDismiss(_ action: @escaping () -> Void) -> Binding<Bool> {
        Binding {
            wrappedValue
        } set: {
            wrappedValue = $0
            if !$0 { action() }
        }
    }
}

/// `side` says which side of the anchor the popover opens on, `alignment` how it lines up along that side. Left unsaid,
/// the popover opens below the anchor and is centred on it: `side: .bottom` and `alignment: .center`.
///
/// Start and End follow the reading direction: in a left-to-right layout Start is the left. While the popover is beside
/// the anchor (Start or End) the alignment is vertical: Start makes the top edges meet, End the bottom edges.
///
/// Where the side that is asked for has no room, the popover takes the opposite side: pick Top and open it while the
/// button is near the top edge of the window. With no room on either side the popover stays on the side that was asked
/// for and slides into the window, over the anchor.
private struct PopoverSideAndAlignmentSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var side = PantrixPopoverSide.bottom
    @State private var alignment = PantrixPopoverAlignment.center

    var body: some View {
        PantrixSegmentButton(options: sides, selected: $side, tagKey: "side")
        PantrixSegmentButton(options: alignments, selected: $alignment, tagKey: "alignment")
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "Popover closed")) },
            side: side,
            alignment: alignment,
            tagKey: "placed"
        ) {
            PantrixButton(String(localized: "Open"), variant: .outline, tagKey: "open_placed") { isOpen = true }
        } content: {
            PantrixText("side: .\(side), alignment: .\(alignment)")
        }
        .frame(maxWidth: .infinity)
    }

    /// Start and End are the left or the right by the reading direction.
    private var sides: [PantrixSegmentOption<PantrixPopoverSide>] {
        [
            PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
            PantrixSegmentOption(value: .bottom, label: String(localized: "Bottom"), tagKey: "bottom"),
            PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
            PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
        ]
    }

    private var alignments: [PantrixSegmentOption<PantrixPopoverAlignment>] {
        [
            PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
            PantrixSegmentOption(value: .center, label: String(localized: "Centre"), tagKey: "center"),
            PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
        ]
    }
}

/// An anchor near the end edge of the window. A popover is centred on its anchor; with the anchor near the edge, a
/// centred popover would run out of the window. It does not: it slides so that it stays the style's `margin` in from
/// the edge.
///
/// It is the window that counts, and not the card. In a window wide enough to have room for the popover beside the
/// card, as an iPad's can be, the popover does not slide, and is centred on the button.
private struct PopoverAtTheEdgeSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "Popover at the edge closed")) },
            title: String(localized: "Sharing"),
            tagKey: "shared"
        ) {
            PantrixIconButton(
                .moreHorizontal,
                accessibilityLabel: String(localized: "Sharing details"),
                tagKey: "open_shared"
            ) {
                isOpen = true
            }
        } content: {
            PantrixText(String(localized: "Three people can see this folder: Ada, Deniz and Umut."))
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

/// A popover that says what a field expects. The anchor is the whole field: the popover opens under the field, lined up
/// with its end by `alignment: .end`. What opens it is the info button at the end of the field.
///
/// While the popover is open the page under it shows no focus: open it while you are typing in the field, and the
/// keyboard goes away and the field is drawn at rest. Once the popover has closed, both come back.
private struct PopoverBesideAFieldSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var iban = ""

    var body: some View {
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "IBAN help closed")) },
            alignment: .end,
            title: "IBAN",
            tagKey: "iban_help"
        ) {
            PantrixTextField(
                text: $iban,
                label: "IBAN",
                placeholder: "TR00 0000 0000 0000 0000 0000 00",
                tagKey: "iban",
                trailingIcon: {
                    PantrixIconButton(
                        .info,
                        accessibilityLabel: String(localized: "What is an IBAN?"),
                        size: .small,
                        tagKey: "open_iban_help"
                    ) {
                        isOpen = true
                    }
                }
            )
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
        } content: {
            PantrixText(
                String(
                    localized: """
                        The 26-character account number that starts with TR. Your banking app shows it in the account \
                        details.
                        """
                )
            )
        }
    }
}

/// A small confirmation: beside the button the action starts from, in place of a dialog. It holds a sentence and two
/// buttons; each button closes the popover in its own `action`.
///
/// The safe choice, "Cancel", comes first, to the eye and to VoiceOver alike. `alignment: .start` lines the popover up
/// with the start of the button.
private struct PopoverConfirmSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "Delete confirmation closed")) },
            alignment: .start,
            title: String(localized: "Delete this file?"),
            tagKey: "delete_file"
        ) {
            PantrixButton(String(localized: "Delete file…"), variant: .outline, tagKey: "open_confirm") {
                isOpen = true
            }
        } content: {
            PantrixText(String(localized: "Report.pdf will be removed from every device."))
            HStack(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel_delete") {
                    isOpen = false
                    log(String(localized: "Deletion cancelled"))
                }
                PantrixButton(String(localized: "Delete"), variant: .destructive, tagKey: "confirm_delete") {
                    isOpen = false
                    log(String(localized: "File deleted"))
                }
            }
        }
    }
}

/// `dismissible: false`: a press outside it and Escape do nothing, and neither does VoiceOver's escape gesture. What
/// has to close it is inside it: the two buttons are the way out. `dismissible` is set to false only for a popover like
/// this, one that something inside it closes.
///
/// `visible` is bound to the state as it is, with nothing to hear of a dismissal: this popover never sets it to false.
private struct PopoverRequiredChoiceSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen,
            alignment: .start,
            title: String(localized: "Cookies"),
            dismissible: false,
            tagKey: "cookies"
        ) {
            PantrixButton(String(localized: "Cookie preferences"), variant: .outline, tagKey: "open_cookies") {
                isOpen = true
            }
        } content: {
            PantrixText(String(localized: "Do you allow analytics cookies?"))
            HStack(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Necessary only"), variant: .text, tagKey: "cookies_needed") {
                    isOpen = false
                    log(String(localized: "Necessary cookies only"))
                }
                PantrixButton(String(localized: "Allow"), tagKey: "cookies_all") {
                    isOpen = false
                    log(String(localized: "Cookies allowed"))
                }
            }
        }
    }
}

/// Thirty lines do not fit in the style's tallest height (`maxHeight` of `PantrixPopoverStyle`): the popover stays at
/// that height, the title stays where it is, and the content scrolls under it.
///
/// Where the window has less room than that, the popover is only as tall as the room, and scrolls in the same way.
private struct PopoverLongContentSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "Release notes closed")) },
            alignment: .start,
            title: String(localized: "Release notes"),
            tagKey: "notes"
        ) {
            PantrixButton(String(localized: "Release notes"), variant: .outline, tagKey: "open_notes") {
                isOpen = true
            }
        } content: {
            ForEach(1...30, id: \.self) { number in
                PantrixText(String(localized: "Change \(number): a small fix."))
            }
        }
    }
}

/// `style` changes the geometry of this popover alone: the fields of `PantrixPopoverStyle` that are given change, and
/// the rest comes from the theme's style. Here the popover is 220 points wide at the most and the text wraps at that
/// width; its corners are the theme's large corner (`shape: .large`), and it stands 16 points from its anchor.
///
/// The distance to the anchor (`gap`) scales with the theme's density; the widest width and the corners do not.
private struct PopoverOwnStyleSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen,
            alignment: .start,
            title: String(localized: "Shortcuts"),
            style: PantrixPopoverStyle(shape: .large, maxWidth: 220, gap: 16),
            tagKey: "shortcuts"
        ) {
            PantrixButton(String(localized: "Shortcuts"), variant: .outline, tagKey: "open_shortcuts") {
                isOpen = true
            }
        } content: {
            PantrixText(String(localized: "⌘F searches, ⌘R refreshes. ⌘⌫ deletes the selected file; ⌘Z undoes it."))
        }
    }
}

/// A row of filters that opens several popovers side by side: with `passesPresses: true` a press outside closes the
/// popover and reaches what it lands on too. Press "Status" while "Date" is open: one press goes from one to the other.
/// Without it the first press only closes, and the second one opens.
private struct PopoverSideBySideSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: ListFilter?

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            ForEach(ListFilter.allCases, id: \.self) { filter in
                PantrixPopover(
                    visible: isOpen(filter),
                    passesPresses: true,
                    tagKey: "filter_\(filter.rawValue)"
                ) {
                    PantrixButton(filter.name, variant: .outline, tagKey: "filter_\(filter.rawValue)") {
                        open = filter
                    }
                } content: {
                    PantrixText("\(filter.name): \(filter.value)")
                }
            }
        }
    }

    /// Whether a filter's popover is open. As it closes it leaves alone the one that the same press has opened.
    private func isOpen(_ filter: ListFilter) -> Binding<Bool> {
        Binding {
            open == filter
        } set: {
            if !$0, open == filter { open = nil }
        }
    }
}

/// What a list is filtered by, and what each filter is set to.
private enum ListFilter: Int, CaseIterable {
    case date, status, team

    var name: String {
        switch self {
        case .date: String(localized: "Date")
        case .status: String(localized: "Status")
        case .team: String(localized: "Team")
        }
    }

    var value: String {
        switch self {
        case .date: String(localized: "The last seven days")
        case .status: String(localized: "Open ones")
        case .team: String(localized: "Payments")
        }
    }
}

/// `colors` gives the popover the colours that are given, not the theme's: here the app's own purple, which none of the
/// theme's roles has. Only the fields of `PantrixPopoverColors` that are given change; the rest stay the theme's.
///
/// `content` is the colour of what is inside: a text and an icon with no colour of their own are written in it, a line
/// between them is a share of it, and the title has it too unless it is given another. Where the fill is a role's
/// colour of the theme's, such as `theme.colors.info.container`, all of them take that role's pair by themselves.
private struct PopoverOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let own = theme.ownColor
        PantrixPopover(
            visible: $isOpen.onDismiss { log(String(localized: "Pro popover closed")) },
            alignment: .start,
            title: "Pro",
            colors: PantrixPopoverColors(container: own.container, border: own.color, content: own.onContainer),
            tagKey: "pro"
        ) {
            PantrixButton(String(localized: "What is Pro?"), variant: .outline, tagKey: "open_pro") { isOpen = true }
        } content: {
            PantrixText(String(localized: "Unlimited projects, shared folders and priority support."))
        }
    }
}

/// A part in the opposite colours to the page, and a popover opened from inside it. The part is a second theme
/// (`PantrixTheme(darkTheme:)`): dark on a light page, light on a dark one. Because the popover is called inside that
/// theme it is in its colours: though it is drawn in a layer over the whole window, it carries the theme of the place
/// it is called from.
private struct PopoverInTheOtherThemeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixTheme(darkTheme: !theme.isDark) {
            PantrixSurface {
                PantrixPopover(
                    visible: $isOpen.onDismiss { log(String(localized: "The part's popover closed")) },
                    alignment: .start,
                    title: String(localized: "This part"),
                    tagKey: "in_part"
                ) {
                    PantrixButton(String(localized: "Open from this part"), tagKey: "open_in_part") { isOpen = true }
                } content: {
                    PantrixText(String(localized: "Opened in the part's theme."))
                }
                .padding(theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// `presentation: .adaptive`: in a narrow window the popover becomes a sheet from the bottom, its title the sheet's
/// title and its content under it; in a wider window it is a popover beside the button. Switch between "Narrow" and
/// "Wide" in the card's window selector. A popover's default is `.popover` in every window, a phone's too: an
/// information box should mostly stay beside what it is about.
private struct PopoverAdaptiveSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen,
            title: String(localized: "Delivery"),
            presentation: .adaptive,
            tagKey: "adaptive_popover"
        ) {
            PantrixButton(String(localized: "Delivery"), tagKey: "open_adaptive_popover") { isOpen = true }
        } content: {
            PantrixText(
                String(
                    localized: """
                        It arrives on Tuesday between nine and twelve; the courier calls ten minutes ahead.
                        """
                )
            )
            PantrixButton(String(localized: "Track the parcel"), tagKey: "adaptive_track") { isOpen = false }
        }
        // The card's window is as tall as the example: it is kept tall so that a sheet opened in it has room.
        .frame(height: 280, alignment: .top)
    }
}

/// The popover's own padding and shadow (`padding` and `shadow` of `PantrixPopoverStyle`): here 12 points inside its
/// edge and the large step of the theme's shadow scale, as a console's menus and dialogs have. A picker that holds a
/// list of its own takes less room.
private struct PopoverOwnRoomSample: View {
    @State private var isOpen = false

    var body: some View {
        PantrixPopover(
            visible: $isOpen,
            title: String(localized: "Projects"),
            style: PantrixPopoverStyle(padding: 12, shadow: .role(.large)),
            tagKey: "room_popover"
        ) {
            PantrixButton(String(localized: "Projects"), tagKey: "open_room_popover") { isOpen = true }
        } content: {
            PantrixText("Pantrix Shop")
            PantrixText("Pantrix Console")
        }
    }
}
